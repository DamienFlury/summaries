// Everything that shares the context window as one bar (proportions are illustrative)
#let parts = (
  (purple, [System], [instructions], 1.1fr),
  (red, [Tools], [definitions], 1.1fr),
  (green, [History], [previous turns], 1.9fr),
  (orange, [Memory / RAG], [selected information], 1.7fr),
  (blue, [User], [current request], 1.2fr),
  (gray, [Output], [generated tokens], 1.4fr),
)

#block(breakable: false, width: 100%)[
  #set text(size: 8.5pt)
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: parts.map(p => p.last()),
    rows: 36pt,
    column-gutter: 2pt,
    ..parts.map(((color, title, body, _)) => block(
      width: 100%,
      height: 100%,
      fill: color.lighten(80%),
      stroke: (top: 3pt + color),
      inset: 4pt,
      align(center + horizon)[
        #text(fill: color.darken(40%), strong(title)) \
        #text(size: 7.5pt, body)
      ],
    ))
  )
  #v(5pt, weak: true)
  #grid(
    columns: (1fr, auto, 1fr),
    column-gutter: 6pt,
    align: horizon,
    line(length: 100%, stroke: 0.6pt + luma(130)),
    text(fill: luma(90))[context window (illustrative proportions)],
    line(length: 100%, stroke: 0.6pt + luma(130)),
  )
]
