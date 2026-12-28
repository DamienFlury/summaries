// BM25 ranking where the relevant document shares no word with the query
// Scores: k1 = 1.2, b = 0.75, word stems compared, stop words in the query ignored
#let mark(color, content) = box(
  fill: color.lighten(65%),
  radius: 2pt,
  inset: (x: 2pt),
  outset: (y: 2.5pt),
  content,
)
#let borrow = mark.with(green)
#let book = mark.with(orange)

#let ranking = (
  ([C1], [#book[Books] may be #borrow[borrowed] for 28 days.], 1.56),
  ([C3], [#borrow[Borrowed] laptops must be returned on the same day.], 0.88),
  ([C2], [A #book[book] loan can be renewed once unless another reader has reserved the #book[book].], 0.64),
  ([C5], [Renew #book[books] through your online library account.], 0.59),
  ([C4], [The library opens Monday to Friday, 09:00--17:00.], 0.00),
)

#let row(rank, (id, body, score)) = {
  let retrieved = rank <= 2
  let missed = score == 0
  let color = if retrieved { blue } else if missed { red } else { gray }
  block(
    width: 100%,
    radius: 3pt,
    fill: color.lighten(if retrieved or missed { 85% } else { 90% }),
    stroke: 0.6pt + color.lighten(if missed { 20% } else { 50% }),
    inset: (x: 7pt, y: 5.5pt),
    grid(
      columns: (10pt, 16pt, 1fr, 62pt, 22pt),
      column-gutter: 5pt,
      align: (left + horizon, left + horizon, left + horizon, left + horizon, right + horizon),
      text(fill: luma(100))[#rank],
      strong(id),
      body,
      if missed { text(size: 8pt, fill: red.darken(20%), strong[relevant!]) } else {
        rect(width: score / 1.56 * 100%, height: 6pt, radius: 1.5pt, fill: if retrieved { blue } else { luma(170) })
      },
      if missed [0.00] else [#score],
    ),
  )
}

#block(breakable: false, width: 100%)[
  #set text(size: 8.5pt)
  #set par(justify: false, leading: 0.5em)
  #align(center, block(radius: 4pt, fill: luma(245), stroke: 0.6pt + luma(200), inset: 7pt, text(
    size: 9.5pt,
  )[*Query:* "When can I personally #borrow[borrow] a #book[book]?"]))
  #v(6pt, weak: true)
  #stack(
    spacing: 3pt,
    ..ranking.slice(0, 2).enumerate(start: 1).map(((rank, document)) => row(rank, document)),
    pad(y: 2pt, grid(
      columns: (1fr, auto, 1fr),
      column-gutter: 6pt,
      align: horizon,
      line(length: 100%, stroke: (paint: luma(140), thickness: 0.7pt, dash: "dashed")),
      text(size: 8pt, fill: luma(80))[#sym.arrow.t top 2 go to the LLM],
      line(length: 100%, stroke: (paint: luma(140), thickness: 0.7pt, dash: "dashed")),
    )),
    ..ranking.slice(2).enumerate(start: 3).map(((rank, document)) => row(rank, document)),
  )
]
