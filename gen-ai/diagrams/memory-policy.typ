// The four steps of memory management
#let icon(paths) = color => image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
      + color.to-hex()
      + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>"
      + paths
      + "</svg>",
  ),
  format: "svg",
  width: 13pt,
)
#let pencil = icon("<path d='M17 3a2.800 2.800 0 0 1 4 4L7.500 20.500 2 22l1.500-5.500z'/>")
#let clock = icon("<circle cx='12' cy='12' r='9'/><path d='M12 7v5l3 2'/>")
#let search = icon("<circle cx='11' cy='11' r='7'/><path d='M21 21l-5-5'/>")
#let refresh = icon("<path d='M21 4v6h-6M3 20v-6h6'/><path d='M20 10a8.500 8.500 0 0 0-15-3M4 14a8.500 8.500 0 0 0 15 3'/>")

#let steps = (
  (blue, pencil, [Write], [What deserves memory?]),
  (purple, clock, [Retain], [For how long do we save it?]),
  (green, search, [Retrieve], [Which information is important right now?]),
  (orange, refresh, [Update / Forget], [Which data is stale and can be removed?]),
)

#block(breakable: false, width: 100%)[
  #set par(justify: false, leading: 0.5em)
  #grid(
    columns: (1fr,) * 4,
    rows: 52pt,
    column-gutter: 6pt,
    ..steps.map(((color, icon, title, body)) => block(
      width: 100%,
      height: 100%,
      radius: 4pt,
      fill: color.lighten(80%),
      stroke: 0.6pt + color.lighten(40%),
      inset: 7pt,
    )[
      #grid(
        columns: 2,
        column-gutter: 5pt,
        align: horizon,
        icon(color.darken(40%)), text(size: 9.5pt, fill: color.darken(40%), strong(title)),
      )
      #v(6pt, weak: true)
      #text(size: 8.5pt, body)
    ])
  )
]
