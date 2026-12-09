// 絵つきワークシートテンプレート（未就学〜小1向け）
// 式の数とイラストの数をプログラムで必ず一致させる。
//
// 使い方:
//   #import "/templates/picture-worksheet.typ": *
//   #picture-sheet(theme: themes.fire, problems: ((a: 8, b: 1), (a: 9, b: 2)))
//
// テーマを差し替えれば、消防車以外（電車・動物など）にも流用できる。

// ==========================================
// テーマ
// ==========================================
// counter : 数えるアイコン（横長でも縦長でも可、高さで揃える）
// hero    : 左上の大きいイラスト
// mascot  : 右上のキャラクター
// footer  : 下部の飾り（建物・木）
// accent  : 枠や見出しの色
#let themes = (
  fire: (
    title: "ひきざんを してみよう！",
    subtitle: "えを みて、のこりは いくつかな？",
    bubble: [のこりの\ かずを\ かいてね！],
    counter: "/assets/themes/fire/truck.png",
    hero: "/assets/themes/fire/truck.png",
    mascot: "/assets/themes/fire/firefighter.png",
    building: "/assets/themes/fire/station.png",
    tree: "/assets/themes/fire/tree.png",
    accent: rgb("#5aaee8"),
    accent-light: rgb("#e6f3fc"),
    cross: rgb("#e53935"),
  ),
)

#let base-font = ("Hiragino Maru Gothic ProN", "Hiragino Sans")
#let number-font = ("Arial Rounded MT", "Hiragino Maru Gothic ProN")
#let ink = rgb("#4a3328") // 元画像に合わせた焦げ茶

// ==========================================
// 部品
// ==========================================

// 丸数字バッジ（①②…）
#let badge(n, theme) = box(
  circle(radius: 0.42cm, fill: rgb("#1e88e5"), stroke: none)[
    #set align(center + horizon)
    #text(fill: white, weight: "bold", size: 13pt, font: number-font)[#n]
  ],
  baseline: 30%,
)

// 解答欄
#let answer-box(theme, answer: none, show-answer: false) = box(
  width: 1.5cm,
  height: 1.5cm,
  radius: 0.25cm,
  stroke: 2pt + theme.accent,
  fill: white,
  baseline: 30%,
)[
  #if show-answer and answer != none {
    set align(center + horizon)
    text(size: 26pt, weight: "bold", fill: theme.cross, font: number-font)[#answer]
  }
]

// アイコン1個（crossed なら赤い斜線）
#let counter-icon(theme, size, crossed: false) = box(
  width: size * 1.55,
  height: size,
)[
  #image(theme.counter, height: size)
  #if crossed {
    place(top + left, line(
      start: (8%, 92%),
      end: (88%, 4%),
      stroke: (paint: theme.cross, thickness: 3pt, cap: "round"),
    ))
  }
]

// 引き算の絵: a 個並べて、最後の b 個に斜線。
// 5 個ずつ改行する（5 のまとまりで数えやすくするため）。
// group を変えれば 6 個並びや 10 個並びにもできる。
// size を省略すると段数に応じて自動調整（3段まで 0.6cm、4段 = 16〜20 個は 0.46cm）
#let subtraction-picture(theme, a, b, size: auto, group: 5) = {
  let size = if size != auto { size } else if calc.ceil(a / group) <= 3 { 0.6cm } else { 0.46cm }
  let rows = ()
  let row = ()
  for i in range(a) {
    row.push(counter-icon(theme, size, crossed: i >= a - b))
    if row.len() == group {
      rows.push(row)
      row = ()
    }
  }
  if row.len() > 0 { rows.push(row) }
  // 最終段も左詰め（10のまとまりの「左から埋まる」感覚に合わせる）
  stack(
    dir: ttb,
    spacing: 0.12cm,
    ..rows.map(r => stack(dir: ltr, spacing: 0.08cm, ..r)),
  )
}

// 1問ぶんのカード
#let problem-card(theme, index, prob, show-answer: false) = block(
  width: 100%,
  height: 100%,
  radius: 0.3cm,
  stroke: 1.5pt + theme.accent,
  fill: white,
  inset: (x: 0.35cm, y: 0.2cm),
)[
  #set align(horizon)
  #set text(font: number-font, size: 28pt, weight: "bold", fill: ink)
  #grid(
    columns: (auto, auto, 1fr, auto, auto),
    column-gutter: 0.25cm,
    align: horizon,
    badge(index, theme),
    // 数字の幅が変わっても「=」の位置が揃うよう固定幅の box に入れる
    grid(
      columns: (1.35cm, 0.75cm, 0.75cm, 0.75cm),
      align: (right, center, center, center),
      [#prob.a], [−], [#prob.b], [=],
    ),
    align(center + horizon, box(align(left, subtraction-picture(theme, prob.a, prob.b)))),
    [=],
    answer-box(theme, answer: prob.a - prob.b, show-answer: show-answer),
  )
]

// ヘッダー（大イラスト＋雲形タイトル＋キャラ＋吹き出し）
#let header(theme) = grid(
  columns: (3.6cm, 1fr, 2.8cm, 4.2cm),
  column-gutter: 0.2cm,
  align: horizon,
  image(theme.hero, height: 2.3cm),
  block(
    width: 100%,
    radius: 1.2cm,
    fill: theme.accent-light,
    stroke: 2pt + theme.accent,
    inset: (y: 0.3cm),
  )[
    #set align(center)
    // 丸ゴは W4 しかないので、細い縁取りで太字風にする
    #text(font: base-font, size: 26pt, fill: ink, stroke: 0.7pt + ink)[#theme.title] \
    #v(-0.2cm)
    #text(font: base-font, size: 12pt, fill: ink, stroke: 0.3pt + ink)[
      #text(fill: orange)[★] #theme.subtitle #text(fill: orange)[★]
    ]
  ],
  image(theme.mascot, height: 2.6cm),
  block(
    width: 100%,
    radius: 1cm,
    stroke: 2pt + theme.accent,
    inset: 0.3cm,
  )[
    #set align(center)
    #text(font: base-font, size: 13pt, fill: ink, stroke: 0.3pt + ink)[#theme.bubble]
  ],
)

// フッター（道路＋木＋建物）
#let footer(theme) = {
  let h = 1.3cm
  block(width: 100%, height: h)[
    // 道路
    #place(bottom, rect(width: 100%, height: 0.45cm, fill: theme.accent-light, stroke: none))
    #place(bottom + left, dy: -0.2cm, line(
      length: 100%,
      stroke: (paint: white, thickness: 2pt, dash: (12pt, 8pt)),
    ))
    // 木と建物
    #place(bottom + left, dx: 0.3cm, dy: -0.25cm, image(theme.tree, height: 1cm))
    #place(bottom + left, dx: 1.4cm, dy: -0.25cm, image(theme.tree, height: 0.8cm))
    #place(bottom + center, dx: -3cm, dy: -0.25cm, image(theme.tree, height: 0.9cm))
    #place(bottom + center, dy: -0.15cm, image(theme.building, height: 1.2cm))
    #place(bottom + center, dx: 3cm, dy: -0.25cm, image(theme.tree, height: 0.9cm))
    #place(bottom + right, dx: -1.4cm, dy: -0.25cm, image(theme.tree, height: 0.8cm))
    #place(bottom + right, dx: -0.3cm, dy: -0.25cm, image(theme.tree, height: 1cm))
  ]
}

// ==========================================
// シート本体: A4 横、2列×5段の10問
// problems: ((a: 8, b: 1), ...) の配列（最大10問）
// ==========================================
#let picture-sheet(
  theme: themes.fire,
  problems: (),
  show-answer: false,
) = {
  set page(paper: "a4", flipped: true, margin: (x: 0.8cm, top: 0.6cm, bottom: 0.3cm))
  set text(lang: "ja", font: base-font)

  let n = problems.len()
  let left = problems.slice(0, calc.min(5, n))
  let right = if n > 5 { problems.slice(5) } else { () }
  // 縦に並べる（①〜⑤が左列、⑥〜⑩が右列）＝ 既存 worksheet.typ と同じ並び順
  let cells = ()
  for r in range(5) {
    cells.push(if r < left.len() { problem-card(theme, r + 1, left.at(r), show-answer: show-answer) } else { [] })
    cells.push(if r < right.len() { problem-card(theme, r + 6, right.at(r), show-answer: show-answer) } else { [] })
  }

  header(theme)
  v(0.25cm)
  block(height: 1fr, grid(
    columns: (1fr, 1fr),
    rows: (1fr,) * 5,
    column-gutter: 0.3cm,
    row-gutter: 0.2cm,
    ..cells,
  ))
  footer(theme)
}
