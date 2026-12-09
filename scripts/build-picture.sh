#!/bin/bash
# 絵つきワークシート（A4横・10問/枚）を JSON 問題セットから生成する
#
# 使用例:
#   ./scripts/build-picture.sh problems/subtraction/minus2_intro_20.json
#   ./scripts/build-picture.sh problems/subtraction/minus2_intro_20.json --theme fire --answer
#
# 現状は引き算（subtraction）のみ対応。絵は 5 個ずつ 4 段まで（被減数 20 以下。4 段の問題はアイコンを縮小）。

set -e

usage() {
  echo "使用法: $0 <JSON問題セット> [--theme fire] [--answer]"
  exit 1
}
[ $# -eq 0 ] && usage

JSON_FILE=$1; shift
THEME="fire"
BUILD_ANSWER=false
while [[ $# -gt 0 ]]; do
  case $1 in
    --theme)  THEME="$2"; shift 2 ;;
    --answer) BUILD_ANSWER=true; shift ;;
    *) echo "不明なオプション: $1"; usage ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"
[ -f "$JSON_FILE" ] || { echo "エラー: JSONファイルが見つかりません: $JSON_FILE"; exit 1; }

NAME=$(basename "$JSON_FILE" .json)
SHEET_DIR="sheets/picture/${NAME}"
OUTPUT_DIR="output/picture/${NAME}/${THEME}"
mkdir -p "$SHEET_DIR" "$OUTPUT_DIR"

TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

MODES=("question")
[ "$BUILD_ANSWER" = true ] && MODES+=("answer")

for MODE in "${MODES[@]}"; do
  SHOW_ANSWER=$([ "$MODE" = "answer" ] && echo true || echo false)

  # JSON → 10問ずつの .typ を書き出し、ファイル名を1行ずつ返す
  SHEETS=$(python3 - "$JSON_FILE" "$SHEET_DIR" "$THEME" "$SHOW_ANSWER" "$MODE" <<'PYEOF'
import json, sys
json_file, sheet_dir, theme, show_answer, mode = sys.argv[1:]
data = json.load(open(json_file, encoding="utf-8"))
if data["metadata"]["operation"] != "subtraction":
    sys.exit("エラー: 絵つきシートは現在 subtraction のみ対応です")
probs = data["problems"]
for p in probs:
    if not (0 <= p["b"] <= p["a"] <= 20):
        sys.exit(f"エラー: 範囲外の問題があります（0 ≤ b ≤ a ≤ 20）: {p}")
for i in range(0, len(probs), 10):
    path = f"{sheet_dir}/{mode}-{i // 10 + 1:02d}.typ"
    items = ", ".join(f'(a: {p["a"]}, b: {p["b"]})' for p in probs[i:i + 10])
    with open(path, "w", encoding="utf-8") as f:
        f.write('#import "/templates/picture-worksheet.typ": *\n\n')
        f.write(f"#picture-sheet(\n  theme: themes.{theme},\n"
                f"  show-answer: {show_answer},\n  problems: ({items},),\n)\n")
    print(path)
PYEOF
)

  for SHEET in $SHEETS; do
    typst compile --root "$PROJECT_ROOT" "$SHEET" "$TEMP_DIR/$(basename "$SHEET" .typ).pdf"
  done

  gs -dBATCH -dNOPAUSE -q -sDEVICE=pdfwrite \
     -sOutputFile="$OUTPUT_DIR/$MODE.pdf" "$TEMP_DIR"/"$MODE"-*.pdf
  echo "  ✓ $OUTPUT_DIR/$MODE.pdf"
done
