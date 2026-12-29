// Semantic retrieval from the user query to the generated answer
// Scores and positions are illustrative
#let documents = (
  C1: [Books may be borrowed for 28 days.],
  C2: [A book loan can be renewed once unless reserved.],
  C3: [Borrowed laptops must be returned on the same day.],
  C4: [The library opens Monday to Friday, 09:00--17:00.],
  C5: [Renew books through your online library account.],
)
#let top = ("C4", "C1", "C2")

#let small(content) = text(size: 7pt, content)

#let panel(color, number, title, height: 100%, body) = block(
  width: 100%,
  height: height,
  radius: 4pt,
  fill: color.lighten(88%),
  stroke: 0.6pt + color.lighten(40%),
  inset: 6pt,
)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 4pt,
    align: horizon,
    circle(radius: 5.5pt, fill: color.darken(10%), inset: 0pt, align(center + horizon, text(
      size: 7.5pt,
      fill: white,
      strong[#number],
    ))),
    text(size: 8.5pt, fill: color.darken(45%), strong(title)),
  )
  #v(6pt, weak: true)
  #body
]

#let card(color, content) = block(
  width: 100%,
  radius: 3pt,
  fill: white,
  stroke: 0.5pt + color.lighten(50%),
  inset: 4pt,
  spacing: 3pt,
  small(content),
)

#let id(name) = box(
  radius: 2pt,
  fill: if name == "C4" { green.lighten(50%) } else if name in top { blue.lighten(75%) } else { luma(230) },
  inset: (x: 2.5pt),
  outset: (y: 2pt),
  text(size: 6.5pt, strong(name)),
)

#let entry(name, body) = grid(
  columns: (auto, 1fr),
  column-gutter: 4pt,
  align: horizon,
  id(name), body,
)

// Query in the middle, the three closest documents connected to it
#let space = {
  let query = (42pt, 58pt)
  let points = (
    C4: (56pt, 36pt),
    C1: (74pt, 66pt),
    C2: (50pt, 96pt),
    C3: (12pt, 108pt),
    C5: (76pt, 110pt),
  )
  let dot(position, color, radius: 3.5pt) = place(
    dx: position.at(0) - radius,
    dy: position.at(1) - radius,
    circle(radius: radius, fill: color.lighten(20%), stroke: 0.6pt + color.darken(20%)),
  )
  block(width: 100%, height: 128pt, radius: 3pt, fill: white, stroke: 0.5pt + purple.lighten(60%), {
    place(dx: 5pt, dy: 5pt, line(start: (0pt, 0pt), end: (0pt, 118pt), stroke: 0.6pt + luma(150)))
    place(dx: 5pt, dy: 123pt, line(length: 83pt, stroke: 0.6pt + luma(150)))
    for name in top {
      let hit = name == "C4"
      place(line(
        start: query,
        end: points.at(name),
        stroke: if hit { 1.2pt + green.darken(10%) } else {
          (paint: luma(150), thickness: 0.6pt, dash: "dashed")
        },
      ))
    }
    for (name, position) in points {
      dot(position, if name == "C4" { green } else if name in top { blue } else { gray })
      place(dx: position.at(0) + 5pt, dy: position.at(1) - 7pt, text(size: 6.5pt, name))
    }
    dot(query, purple, radius: 4pt)
    place(dx: query.at(0) - 31pt, dy: query.at(1) - 3pt, text(size: 6.5pt, fill: purple.darken(20%), strong[Query]))
  })
}

#let arrow = align(center + horizon, text(size: 11pt, fill: luma(110), sym.arrow.r))

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.45em)
  #grid(
    columns: (1.1fr, 11pt, 1fr, 11pt, 1.05fr, 11pt, 1.1fr),
    rows: 180pt,
    panel(blue, 1, [Query + documents])[
      #block(width: 100%, radius: 3pt, fill: blue.lighten(70%), inset: 5pt, spacing: 5pt, text(
        size: 7.5pt,
        strong["When are the library doors open?"],
      ))
      #for (name, body) in documents { card(gray, entry(name, body)) }
    ],
    arrow,
    panel(purple, 2, [Vector search])[
      #small[Embed query and documents, compare by cosine similarity.]
      #v(5pt, weak: true)
      #space
    ],
    arrow,
    panel(green, 3, [Top-$k$ (here $k = 3$)])[
      #for (name, score) in top.zip(("0.78", "0.42", "0.36")) {
        let color = if name == "C4" { green } else { blue }
        card(color)[
          #grid(
            columns: (1fr, auto),
            align: horizon,
            id(name), strong(score),
          )
          #v(4pt, weak: true)
          #documents.at(name)
        ]
      }
    ],
    arrow,
    grid(
      rows: (1fr, 12pt, auto),
      panel(orange, 4, [LLM])[
        #card(orange)[
          *Query:* "When are the library doors open?"
          #v(4pt, weak: true)
          *Context:*
          #v(3pt, weak: true)
          #id("C4") The library opens ...
          #v(4pt, weak: true)
          #id("C1") Books may be ...
          #v(4pt, weak: true)
          #id("C2") A book loan ...
        ]
      ],
      align(center + horizon, text(size: 10pt, fill: luma(110), sym.arrow.b)),
      panel(red, 5, [Answer], height: auto)[
        #card(red)["The library is open Monday to Friday, 09:00--17:00."]
      ],
    ),
  )
]
