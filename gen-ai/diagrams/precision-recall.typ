// Precision@K and Recall@K side by side, with the same ranking (K = 2) as example
#let relevant = (true, false, true, false, false, true)
#let k = 2

// One ranked result; `focus` marks the ones that count in the denominator
#let result(color, rank, focus) = {
  let hit = relevant.at(rank - 1)
  let found = hit and rank <= k
  block(
    width: 100%,
    height: 24pt,
    radius: 3pt,
    fill: if found { color.lighten(35%) } else if focus { white } else { luma(238) },
    stroke: if focus { 1pt + color.darken(10%) } else { 0.5pt + luma(205) },
    align(center + horizon, stack(
      spacing: 3pt,
      text(size: 6pt, fill: if found { white } else { luma(110) }, [#rank]),
      text(size: 8pt, weight: "bold", fill: if found { white } else if hit { color.darken(20%) } else { luma(150) })[
        #if hit { sym.checkmark } else { sym.times }
      ],
    )),
  )
}

#let metric(color, title, question, formula, focus, legend, calculation) = block(
  width: 100%,
  height: 100%,
  radius: 5pt,
  fill: color.lighten(90%),
  stroke: 0.6pt + color.lighten(40%),
  inset: 9pt,
)[
  #set par(justify: false)
  #text(size: 11pt, fill: color.darken(45%), strong(title))
  #v(8pt, weak: true)
  #text(size: 9pt, style: "italic", question)
  #v(11pt, weak: true)
  #align(center, formula)
  #v(11pt, weak: true)
  #grid(
    columns: (1fr,) * k + (5pt,) + (1fr,) * (relevant.len() - k),
    column-gutter: 3pt,
    row-gutter: 4pt,
    ..range(1, k + 1).map(rank => result(color, rank, focus(rank))),
    align(center, line(angle: 90deg, length: 24pt, stroke: (paint: luma(120), thickness: 0.8pt, dash: "dashed"))),
    ..range(k + 1, relevant.len() + 1).map(rank => result(color, rank, focus(rank))),
    grid.cell(colspan: k, align(center, text(size: 7pt, fill: luma(90))[Top 2])),
    [],
    grid.cell(colspan: relevant.len() - k, align(center, text(size: 7pt, fill: luma(90))[not returned])),
  )
  #v(7pt, weak: true)
  #grid(
    columns: (1fr, auto),
    align: horizon,
    text(size: 8pt, legend), text(size: 10pt, fill: color.darken(35%), calculation),
  )
]

#block(breakable: false, grid(
  columns: (1fr, 1fr),
  rows: 134pt,
  column-gutter: 10pt,
  metric(
    blue,
    [Precision\@K],
    [How much of what was retrieved is relevant?],
    $ "relevant items in TopK" / K $,
    rank => rank <= k,
    [1 of the 2 returned is relevant],
    $1/2 = 0.5$,
  ),
  metric(
    green.darken(15%),
    [Recall\@K],
    [How much of the available relevant evidence did we find?],
    $ "relevant items in TopK" / "all relevant items" $,
    rank => relevant.at(rank - 1),
    [1 of the 3 relevant was found],
    $1/3 approx 0.33$,
  ),
))
