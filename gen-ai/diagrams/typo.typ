// What the tokenizer and the Transformer do with a typo (token split and IDs are illustrative)
#let chip(color, content) = box(
  fill: color.lighten(80%),
  stroke: color.lighten(40%),
  radius: 3pt,
  inset: (x: 6pt, y: 4pt),
  content,
)
#let step(color, title, body, content) = {
  text(size: 10pt, fill: color.darken(30%), strong(title))
  linebreak()
  body
  v(9pt, weak: true)
  content
}

#block(
  breakable: false,
  width: 100%,
  stroke: 0.7pt + luma(200),
  radius: 5pt,
  inset: 12pt,
)[
  #set text(size: 9pt)
  #align(center, text(size: 11pt)[
    I went #box(fill: red.lighten(80%), radius: 3pt, outset: (y: 3pt), inset: (x: 4pt), text(fill: red.darken(20%), weight: "bold")[shtzopng]) for clothes yesterday.
  ])
  #v(14pt, weak: true)
  #grid(
    columns: (1fr, 1fr),
    inset: (x, _) => if x == 0 { (right: 12pt) } else { (left: 12pt) },
    step(purple, [Tokenizer], [Splits the typo into smaller tokens], grid(
      columns: 4,
      column-gutter: 6pt,
      row-gutter: 5pt,
      align: center,
      ..("sh", "tz", "op", "ng").map(t => chip(purple, raw(t))),
      ..("481", "9172", "403", "892").map(t => text(size: 7.5pt, fill: luma(110), t)),
    )),
    grid.vline(stroke: 0.6pt + luma(200)),
    step(green, [Transformer], [Guesses the meaning from context], [
      #chip(gray)[went \_\_\_ for clothes] #h(3pt) $->$ #h(3pt) #chip(green)[shopping]
    ]),
  )
]
