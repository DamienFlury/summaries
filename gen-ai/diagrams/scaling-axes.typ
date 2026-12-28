// Training-time and test-time compute side by side, each with its own cost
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
#let database = icon("<ellipse cx='12' cy='5' rx='8' ry='3'/><path d='M4 5v14c0 1.700 3.600 3 8 3s8-1.300 8-3V5M4 12c0 1.700 3.600 3 8 3s8-1.300 8-3'/>")
#let network = icon("<circle cx='5' cy='6' r='2.500'/><circle cx='5' cy='18' r='2.500'/><circle cx='19' cy='12' r='2.500'/><path d='M7.300 7l9.400 4M7.300 17l9.400-4'/>")
#let chip = icon("<rect x='6' y='6' width='12' height='12' rx='1.500'/><path d='M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4'/>")
#let sliders = icon("<path d='M4 7h9M19 7h1M4 17h1M11 17h9'/><circle cx='16' cy='7' r='2.500'/><circle cx='8' cy='17' r='2.500'/>")
#let clock = icon("<circle cx='12' cy='12' r='9'/><path d='M12 7v5l3 2'/>")
#let copies = icon("<rect x='8' y='8' width='13' height='13' rx='2'/><path d='M16 4V3.500A1.500 1.500 0 0 0 14.500 2h-11A1.500 1.500 0 0 0 2 3.500v11A1.500 1.500 0 0 0 3.500 16H4'/>")
#let branches = icon("<circle cx='12' cy='4' r='2'/><circle cx='5' cy='20' r='2'/><circle cx='19' cy='20' r='2'/><path d='M12 6v5M12 11l-6 7M12 11l6 7'/>")
#let shield = icon("<path d='M12 2l8 3v6c0 5-3.400 9-8 11-4.600-2-8-6-8-11V5z'/><path d='M8.500 12l2.500 2.500 4.500-5'/>")

#let panel(color, title, subtitle, items, result, cost) = block(
  width: 100%,
  radius: 5pt,
  fill: color.lighten(93%),
  stroke: 0.8pt + color.lighten(40%),
  inset: 8pt,
  align(center)[
    #text(size: 10.5pt, fill: color.darken(40%), strong(title)) \
    #text(size: 8.5pt, fill: luma(80), subtitle)
    #v(7pt, weak: true)
    #grid(
      columns: (1fr,) * items.len(),
      rows: 44pt,
      column-gutter: 4pt,
      ..items.map(((icon, name)) => block(
        width: 100%,
        height: 100%,
        radius: 3pt,
        fill: color.lighten(80%),
        inset: 3pt,
        align(center + horizon)[
          #icon(color.darken(40%))
          #v(4pt, weak: true)
          #text(size: 7.5pt, name)
        ],
      ))
    )
    #v(3pt, weak: true)
    #text(size: 11pt, fill: color.darken(10%), sym.arrow.b)
    #v(3pt, weak: true)
    #block(width: 100%, radius: 3pt, fill: color.lighten(65%), inset: 6pt, text(size: 9pt, result))
    #v(6pt, weak: true)
    #text(size: 8.5pt)[*Cost:* #cost]
  ],
)

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    panel(
      blue,
      [Training-time compute],
      [invest up front, weights change],
      ((database, [more data]), (network, [larger model]), (chip, [longer training]), (sliders, [post-training])),
      [*Stronger model* for all tasks],
      [mostly once, before the release],
    ),
    panel(
      green,
      [Test-time compute],
      [invest per question, weights stay fixed],
      ((clock, [longer reasoning]), (copies, [multiple candidates]), (branches, [search]), (shield, [verify, revise])),
      [*Better answer* to this question],
      [again with every call, often higher latency],
    ),
  )
]
