// The three ideas behind the BM25 score, each with a small picture
#let card(color, title, picture, body) = block(
  width: 100%,
  height: 100%,
  radius: 4pt,
  fill: color.lighten(80%),
  stroke: 0.6pt + color.lighten(40%),
  inset: 7pt,
)[
  #text(size: 9.5pt, fill: color.darken(40%), strong(title))
  #v(6pt, weak: true)
  #block(width: 100%, height: 62pt, radius: 3pt, fill: white, inset: 5pt, align(center + horizon, picture))
  #v(6pt, weak: true)
  #text(size: 8.5pt, body)
]

#let label(content) = text(size: 7pt, fill: luma(80), content)

// Score of a term that occurs 1 to 5 times (k1 = 1.2, average length)
#let frequency(color) = grid(
  columns: 5,
  column-gutter: 5pt,
  row-gutter: 3pt,
  align: center + bottom,
  ..range(1, 6).map(n => {
    let score(n) = n * 2.2 / (n + 1.2)
    let unit = 22pt
    stack(
      rect(width: 15pt, height: (score(n) - score(n - 1)) * unit, fill: color, radius: (top: 1.5pt)),
      rect(width: 15pt, height: score(n - 1) * unit, fill: color.lighten(60%)),
    )
  }),
  ..range(1, 6).map(n => label[#n#sym.times]),
)

// In how many of the five library documents does the term occur?
#let page-icon(color, hit) = rect(
  width: 9pt,
  height: 12pt,
  radius: 1pt,
  fill: if hit { color } else { white },
  stroke: 0.6pt + if hit { color } else { luma(180) },
)
#let rarity(color) = grid(
  columns: 3,
  column-gutter: 6pt,
  row-gutter: 9pt,
  align: (right + horizon, center + horizon, left + horizon),
  ..(([online], 1, 1.39), ([book], 3, 0.54))
    .map(((term, count, weight)) => (
      text(size: 8pt, term),
      stack(dir: ltr, spacing: 2pt, ..range(5).map(i => page-icon(color, i < count))),
      rect(width: weight * 24pt, height: 7pt, radius: 1.5pt, fill: color),
    ))
    .flatten(),
  [], label[documents], label[weight],
)

// The same match in a short and in a long document
#let paper(color, lines, match) = rect(
  width: 34pt,
  radius: 1.5pt,
  stroke: 0.6pt + luma(160),
  inset: 3.5pt,
  stack(
    spacing: 2.4pt,
    ..range(lines).map(i => rect(
      width: if i == lines - 1 { 65% } else { 100% },
      height: 2.4pt,
      radius: 1pt,
      fill: if i == match { color } else { luma(215) },
    )),
  ),
)
#let length-norm(color) = grid(
  columns: 3,
  column-gutter: 9pt,
  row-gutter: 4pt,
  align: center + horizon,
  paper(color, 3, 1), text(size: 14pt, fill: color.darken(20%), strong[>]), paper(color, 8, 4),
  label[short], [], label[long],
)

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (1fr,) * 3,
    rows: 112pt,
    column-gutter: 6pt,
    card(blue, [Term frequency], frequency(blue))[More matches score higher, but each extra match adds less.],
    card(purple, [Inverse document frequency], rarity(purple))[Terms that occur in only a few documents count more.],
    card(green, [Length normalization], length-norm(green))[Longer documents don't win just because they have more text.],
  )
]
