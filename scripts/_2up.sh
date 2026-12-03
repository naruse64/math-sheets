#!/bin/bash
# 2up（A4横に A5縦2面）生成の共通ヘルパー
#
# A5縦のシートPDFを、Typst でベクターのまま等倍で A4横に2面配置する。
# A5 は A4 のちょうど半分なので縮小なし・再ラスタライズなし。
# PDF を image() で読み込むため Typst 0.14 以降が必要。
#
# 使用法（source して使う）:
#   make_2up <シートPDFのあるディレクトリ> <出力PDFパス>
#   ディレクトリ内の sheet-*.pdf を名前順に2枚ずつ1ページへ並べる。
#   奇数枚の場合、最終ページの右面は空白になる。

make_2up() {
  local SRC_DIR=$1
  local OUT_PDF=$2
  local UP_TYP="$SRC_DIR/2up.typ"
  local SHEETS=("$SRC_DIR"/sheet-*.pdf)
  local i LEFT RIGHT

  if [ ! -e "${SHEETS[0]}" ]; then
    echo "    ✗ 2up対象の sheet-*.pdf がありません: $SRC_DIR"
    return 1
  fi

  {
    echo '#set page(paper: "a4", flipped: true, margin: 0pt)'
    for ((i=0; i<${#SHEETS[@]}; i+=2)); do
      if [ $i -gt 0 ]; then echo '#pagebreak()'; fi
      LEFT=$(basename "${SHEETS[$i]}")
      RIGHT=""
      if [ $((i+1)) -lt ${#SHEETS[@]} ]; then
        RIGHT=$(basename "${SHEETS[$((i+1))]}")
      fi
      echo '#grid(columns: (148.5mm, 148.5mm),'
      echo "  image(\"/$LEFT\", width: 148.5mm),"
      if [ -n "$RIGHT" ]; then
        echo "  image(\"/$RIGHT\", width: 148.5mm),"
      else
        echo '  [],'
      fi
      echo ')'
    done
  } > "$UP_TYP"

  typst compile --root "$SRC_DIR" "$UP_TYP" "$OUT_PDF"
}
