// Components of a rich prompt, assembled into one model input
#let icon(paths) = color => image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
      + color.to-hex()
      + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>"
      + paths
      + "</svg>",
  ),
  format: "svg",
  width: 15pt,
)
#let person = icon("<circle cx='12' cy='7' r='4'/><path d='M4 21c0-4.500 3.500-7 8-7s8 2.500 8 7'/>")
#let target = icon("<circle cx='12' cy='12' r='10'/><circle cx='12' cy='12' r='6'/><circle cx='12' cy='12' r='2'/>")
#let book = icon("<path d='M2 4h6a4 4 0 0 1 4 4v13a3 3 0 0 0-3-3H2z'/><path d='M22 4h-6a4 4 0 0 0-4 4v13a3 3 0 0 1 3-3h7z'/>")
#let list = icon("<path d='M9 6h12M9 12h12M9 18h12M4 6h.01M4 12h.01M4 18h.01'/>")
#let people = icon("<circle cx='9' cy='7' r='4'/><path d='M2 21c0-4 3-6 7-6s7 2 7 6'/><path d='M16 3.500a4 4 0 0 1 0 7M18.500 15.500c2.200.800 3.500 2.700 3.500 5.500'/>")
#let sliders = icon("<path d='M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6'/>")
#let document = icon("<path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'/><path d='M14 2v6h6M8 13h8M8 17h5'/>")

#let chip(color, icon, title, body) = block(
  width: 100%,
  fill: color.lighten(85%),
  stroke: (left: 3pt + color),
  radius: (right: 3pt),
  inset: (x: 8pt, y: 5pt),
)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 8pt,
    align: left + horizon,
    icon(color.darken(40%)),
    [
      #text(fill: color.darken(40%), strong(title)) \
      #body
    ],
  )
]

#block(breakable: false, width: 100%)[
  #set text(size: 9pt)
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (1.35fr, auto, 1fr),
    column-gutter: 12pt,
    align: horizon,
    stack(
      spacing: 5pt,
      chip(purple, person, [Persona], [expert in LLM research]),
      chip(blue, target, [Instruction], [summarize the key findings]),
      chip(teal, book, [Background / Evidence], [prioritize method + main empirical result]),
      chip(green, list, [Format], [method bullets + concise results paragraph]),
      chip(orange, people, [Audience / Tone], [busy researchers, professional, clear]),
      chip(red, sliders, [Constraints / Examples], [length, evidence, allowed structure]),
      chip(gray, document, [Data], [`<paper> ... </paper>`]),
    ),
    text(size: 16pt, fill: luma(110))[$->$],
    block(width: 100%, fill: luma(245), stroke: 0.7pt + luma(200), radius: 5pt, inset: 12pt)[
      #set align(center)
      *Compiled model input*
      #v(8pt, weak: true)
      #set par(leading: 0.7em)
      [persona / instruction] \
      [task objective] \
      [constraints] \
      [examples, if any] \
      [input data] \
      [output contract]
      #v(9pt, weak: true)
      #text(fill: luma(110))[$arrow.b$ tokenizer $arrow.b$]
      #v(9pt, weak: true)
      *ordered token sequence*
    ],
  )
]
