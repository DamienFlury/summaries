// One big call compared to a decomposed process
#let state(content) = box(inset: (x: 2pt, y: 5pt), text(size: 8.5pt, content))
#let call(color, content) = box(
  fill: color.lighten(80%),
  stroke: 0.6pt + color.lighten(40%),
  radius: 3pt,
  inset: (x: 6pt, y: 5pt),
  text(size: 8.5pt, fill: color.darken(40%), strong(content)),
)
#let arrow = text(size: 9pt, fill: luma(90), $->$)

#let panel(color, title, steps, pro, con) = block(
  width: 100%,
  height: 100%,
  radius: 4pt,
  stroke: 0.8pt + color.lighten(40%),
  inset: 8pt,
)[
  #text(size: 9.5pt, fill: color.darken(40%), strong(title))
  #v(7pt, weak: true)
  #align(center, steps.join([ #arrow ]))
  #v(1fr)
  #set text(size: 8.5pt)
  #text(fill: green.darken(30%))[*+*] #pro \
  #text(fill: red.darken(10%))[*--*] #con
]

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.55em)
  #grid(
    columns: (1fr, 1.75fr),
    rows: 72pt,
    column-gutter: 8pt,
    panel(
      gray,
      [One call],
      (state[problem], call(gray)[large prompt], state[answer]),
      [fast and simple],
      [one opaque failure point],
    ),
    panel(
      blue,
      [Decomposed process],
      (state[problem], call(orange)[subtask 1], call(blue)[subtask 2], call(green)[check / revise], state[answer]),
      [intermediate results can be observed, controlled and verified],
      [more calls and tokens],
    ),
  )
]
