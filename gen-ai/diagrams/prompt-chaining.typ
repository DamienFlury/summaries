// One complex task split into a chain of model calls
#let card(color, title, body, settings: none) = block(
  width: 100%,
  height: 100%,
  radius: 4pt,
  fill: color.lighten(80%),
  stroke: 0.6pt + color.lighten(40%),
  inset: 6pt,
  align(center + horizon)[
    #text(size: 9.5pt, fill: color.darken(40%), strong(title)) \
    #text(size: 8.5pt, body)
    #if settings != none {
      v(5pt, weak: true)
      block(width: 100%, fill: white, radius: 2pt, inset: 4pt, text(size: 7.5pt, settings))
    }
  ],
)
#let arrow = text(size: 12pt, fill: luma(90), $->$)

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (0.85fr, auto, 1fr, auto, 1fr, auto, 1fr),
    rows: 68pt,
    column-gutter: 5pt,
    align: horizon,
    card(gray, [Complex task], [one large objective]),
    arrow,
    card(orange, [Subtask A], [explore / create], settings: [`temperature = 0.9` \ `top_p = 0.95`]),
    arrow,
    card(blue, [Subtask B], [structure / transform], settings: [`temperature = 0.4` \ `max_tokens = 400`]),
    arrow,
    card(green, [Subtask C], [check / finalize], settings: [`temperature = 0.1` \ `max_tokens = 120`]),
  )
  #v(5pt, weak: true)
  #align(center, text(size: 8pt, fill: luma(90))[each output is the input of the next call (example settings)])
]
