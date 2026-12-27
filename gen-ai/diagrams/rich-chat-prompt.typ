// Typical content of the messages in a rich chat prompt
#let icon(paths) = color => image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
      + color.to-hex()
      + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>"
      + paths
      + "</svg>",
  ),
  format: "svg",
  width: 13pt,
)
#let person = icon("<circle cx='12' cy='7' r='4'/><path d='M4 21c0-4.500 3.500-7 8-7s8 2.500 8 7'/>")
#let target = icon("<circle cx='12' cy='12' r='10'/><circle cx='12' cy='12' r='6'/><circle cx='12' cy='12' r='2'/>")
#let book = icon("<path d='M2 4h6a4 4 0 0 1 4 4v13a3 3 0 0 0-3-3H2z'/><path d='M22 4h-6a4 4 0 0 0-4 4v13a3 3 0 0 1 3-3h7z'/>")
#let list = icon("<path d='M9 6h12M9 12h12M9 18h12M4 6h.01M4 12h.01M4 18h.01'/>")
#let sliders = icon("<path d='M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6'/>")
#let document = icon("<path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'/><path d='M14 2v6h6M8 13h8M8 17h5'/>")

#let globe = icon("<circle cx='12' cy='12' r='10'/><path d='M2 12h20'/><path d='M12 2a15 15 0 0 1 0 20a15 15 0 0 1 0-20z'/>")
#let shield = icon("<path d='M12 2l8 3v6c0 5-3.500 9-8 11c-4.500-2-8-6-8-11V5z'/><path d='M9 12l2 2l4-4'/>")
#let bubble = icon("<path d='M21 15a2 2 0 0 1-2 2H8l-5 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z'/>")
#let wrench = icon("<path d='M14.700 6.300a1 1 0 0 0 0 1.400l1.600 1.600a1 1 0 0 0 1.400 0l3.770-3.770a6 6 0 0 1-7.940 7.940l-6.910 6.910a2.120 2.120 0 0 1-3-3l6.910-6.910a6 6 0 0 1 7.940-7.940z'/>")

#let chip(color, icon, title, body) = block(
  width: 100%,
  fill: color.lighten(85%),
  stroke: (left: 3pt + color),
  radius: (right: 3pt),
  inset: (x: 6pt, y: 5pt),
)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 6pt,
    align: left + horizon,
    icon(color.darken(40%)),
    [
      #text(fill: color.darken(40%), strong(title)) \
      #body
    ],
  )
]

#let message(color, title, subtitle, ..chips) = block(
  width: 100%,
  height: 100%,
  stroke: 0.7pt + color.lighten(40%),
  radius: 5pt,
  inset: 8pt,
)[
  #text(size: 10.5pt, fill: color.darken(40%), strong(title)) \
  #subtitle
  #v(8pt, weak: true)
  #stack(spacing: 5pt, ..chips.pos().map(((icon, title, body)) => chip(color, icon, title, body)))
]

#block(breakable: false, width: 100%)[
  #set text(size: 8.5pt)
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    rows: 186pt,
    column-gutter: 8pt,
    message(purple, [System message], [Stable behaviour of the application],
      (person, [Persona], [You are an expert research assistant.]),
      (globe, [Global rules], [Be concise. Do not invent citations.]),
      (shield, [Behaviour / Policy], [Prefer evidence from the supplied paper.]),
      (sliders, [Output constraint], [Use professional language.]),
    ),
    message(blue, [User message], [Current task and its information],
      (target, [Task], [Summarize the key findings.]),
      (book, [Background / Goal], [Focus on method + main empirical result.]),
      (list, [Format], [3 method bullets + concise results paragraph.]),
      (document, [Data], [`<paper> ... </paper>`]),
    ),
    message(orange, [Other context], [Everything else in the input],
      (bubble, [Assistant history], [Earlier responses]),
      (list, [Few-shot examples], [Previous user / assistant turns]),
      (wrench, [Tool / Retrieval data], [If the runtime supports them]),
    ),
  )
]
