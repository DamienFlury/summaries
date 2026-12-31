// Vector database / top-k search: indexing the chunks and querying them
#import "semantic-retrieval.typ": card, panel, small

// Chunk id with one colour per chunk
#let colors = (C1: purple, C2: blue, C3: green, C4: orange)
#let id(name) = box(
  radius: 2pt,
  fill: colors.at(name).lighten(70%),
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

// Embedding as a strip of shaded cells
#let vector(color, width: 9pt, height: 8pt) = box(baseline: 1pt, stack(
  dir: ltr,
  ..(55%, 20%, 40%, 5%, 65%).map(shade => rect(width: width, height: height, fill: color.lighten(shade))),
))

#let database = {
  let (w, h, cap) = (26pt, 30pt, 8pt)
  let paint = orange.darken(5%)
  let edge = 0.7pt + white
  box(width: w, height: h, {
    place(dy: cap / 2, rect(width: w, height: h - cap, fill: paint))
    place(dy: h - cap, ellipse(width: w, height: cap, fill: paint))
    for i in (2, 1) {
      place(dy: i * (h - cap) / 3, ellipse(width: w, height: cap, fill: paint, stroke: edge))
      place(dy: i * (h - cap) / 3 - 1.5pt, rect(width: w, height: cap / 2 + 1pt, fill: paint))
    }
    place(ellipse(width: w, height: cap, fill: orange.lighten(45%), stroke: edge))
  })
}

#let arrow(symbol) = align(center + horizon, text(size: 11pt, fill: luma(110), symbol))
#let lane(title, note) = align(left + horizon, text(size: 8.5pt)[*#title* #text(fill: luma(100), note)])
#let dots = align(center, text(size: 7pt, fill: luma(110), sym.dots.v))

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.45em)
  #grid(
    columns: (1.1fr, 12pt, 1fr, 12pt, 1.05fr, 12pt, 1.15fr),
    rows: (14pt, 88pt, 20pt, 62pt),
    grid.cell(colspan: 5, lane[Indexing][when documents arrive or change]), [], [],

    panel(blue, 1, [Document chunks])[
      #card(gray, entry("C1")[Books may be borrowed ...])
      #card(gray, entry("C2")[A loan can be renewed ...])
      #card(gray, entry("C3")[Borrowed laptops must ...])
      #dots
    ],
    arrow(sym.arrow.r),
    panel(green, 2, [Embeddings])[
      #small[One vector per chunk]
      #v(6pt, weak: true)
      #align(center, grid(
        columns: 2,
        column-gutter: 5pt,
        row-gutter: 6pt,
        align: horizon,
        ..("C1", "C2", "C3").map(name => (id(name), vector(colors.at(name)))).flatten(),
      ))
      #v(3pt, weak: true)
      #dots
    ],
    arrow(sym.arrow.r),
    panel(orange, 3, [Vector database])[
      #align(center, database)
      #v(5pt, weak: true)
      #small[Stores embeddings and optional metadata (chunk text, document ID)]
    ],
    [],
    grid.cell(rowspan: 3, panel(yellow.darken(10%), 7, [Top-$k$ results])[
      #for (rank, (name, body)) in (
        ("C4", [The library opens Monday to Friday, 09:00--17:00.]),
        ("C1", [Books may be borrowed for 28 days.]),
        ("C2", [A loan can be renewed once ...]),
      ).enumerate(start: 1) {
        card(colors.at(name))[
          #grid(
            columns: (1fr, auto),
            align: horizon,
            strong[Rank #rank], id(name),
          )
          #v(4pt, weak: true)
          #body
        ]
      }
      #dots
    ]),

    grid.cell(colspan: 4, lane[Querying][for every user question]),
    arrow(sym.arrow.t.b),
    [],

    panel(purple, 4, [Query])[
      #card(purple)["When are the library doors open?"]
    ],
    arrow(sym.arrow.r),
    panel(blue, 5, [Query embedding])[
      #small[Same embedding model as for the chunks]
      #v(7pt, weak: true)
      #align(center, vector(blue, width: 13pt, height: 10pt))
    ],
    arrow(sym.arrow.r),
    panel(red, 6, [Nearest neighbours])[
      #small[Find the $k$ most similar chunk embeddings, e.g. by cosine similarity]
    ],
    arrow(sym.arrow.r),
  )
]
