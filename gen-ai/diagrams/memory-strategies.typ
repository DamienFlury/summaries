// The same chat (U1 A1 ... U5) with four strategies.
// The orange frame holds what is sent to the model.
#let cell(color, label, width: 1fr, dropped: false) = (
  width,
  block(
    width: 100%,
    height: 17pt,
    radius: 2pt,
    fill: if not dropped { color.lighten(80%) },
    stroke: if dropped { (paint: luma(180), thickness: 0.6pt, dash: "dashed") } else { 0.6pt + color.lighten(40%) },
    align(center + horizon, text(size: 8pt, fill: if dropped { luma(150) } else { color.darken(40%) }, label)),
  ),
)

#let message(i, ..args) = cell(
  if calc.even(i) { blue } else { green },
  $#(if calc.even(i) { $upright(U)$ } else { $upright(A)$ })_#(calc.quo(i, 2) + 1)$,
  ..args,
)
#let messages(from, to, ..args) = range(from, to).map(i => message(i, ..args))

#let row(cells) = grid(
  columns: cells.map(c => c.first()),
  column-gutter: 2pt,
  ..cells.map(c => c.last()),
)
#let sent(width, cells) = (
  width,
  block(width: 100%, inset: 3pt, radius: 4pt, fill: orange.lighten(90%), stroke: 1.2pt + orange, row(cells)),
)

#let strategy(title, body, ..cells) = block(width: 100%)[
  #strong(title) #h(3pt) #text(size: 8.5pt, fill: luma(80), body)
  #v(5pt, weak: true)
  #grid(
    columns: cells.pos().map(c => c.first()),
    column-gutter: 3pt,
    align: horizon,
    ..cells.pos().map(c => c.last()),
  )
]

#block(breakable: false, width: 100%)[
  #set par(justify: false)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 16pt,
    row-gutter: 12pt,
    strategy([Replay], [send everything, context grows], sent(1fr, messages(0, 9))),
    strategy([Rolling window], [send only recent messages], ..messages(0, 4, dropped: true), sent(5fr, messages(4, 9))),
    strategy(
      [Summarize],
      [compress old messages],
      ..messages(0, 4, dropped: true),
      cell(gray, [...], dropped: true),
      sent(4fr, (cell(purple, [Summary], width: 3fr), message(8))),
    ),
    strategy(
      [Extract state],
      [store durable facts separately],
      ..messages(0, 2, dropped: true),
      cell(gray, [...], dropped: true),
      sent(6fr, (cell(teal, [name = Anna], width: 2.5fr), cell(teal, [pets = 2 dogs], width: 2.5fr), message(8))),
    ),
  )
  #v(8pt, weak: true)
  #align(center, text(size: 8pt, fill: luma(90))[
    #box(width: 9pt, height: 7pt, radius: 1.5pt, fill: orange.lighten(90%), stroke: 1.2pt + orange) sent to the model
    #h(10pt) #box(width: 9pt, height: 7pt, stroke: (paint: luma(150), dash: "dashed", thickness: 0.6pt)) not sent
    #h(10pt) U = user, A = assistant
  ])
]
