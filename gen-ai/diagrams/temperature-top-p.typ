// Typical use cases for combinations of temperature (rows) and top-p (columns)
#let icon(paths) = color => image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
      + color.to-hex()
      + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'>"
      + paths
      + "</svg>",
  ),
  format: "svg",
  width: 20pt,
)
#let pen = icon("<path d='M12 20h9'/><path d='M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4z'/>")
#let bulb = icon("<path d='M9 18h6M10 21h4'/><path d='M9 15c0-1.500-1-2.300-1.800-3.300a6 6 0 1 1 9.600 0C16 12.700 15 13.500 15 15z'/>")
#let mail = icon("<rect x='2' y='4' width='20' height='16' rx='2'/><path d='M22 7l-10 7L2 7'/>")
#let globe = icon("<circle cx='12' cy='12' r='10'/><path d='M2 12h20'/><path d='M12 2a15 15 0 0 1 0 20a15 15 0 0 1 0-20z'/>")

#let card(color, icon, title, body) = block(
  width: 100%,
  height: 100%,
  fill: color.lighten(80%),
  stroke: color.lighten(40%),
  radius: 5pt,
  inset: 8pt,
)[
  #grid(
    columns: (auto, 1fr),
    rows: 100%,
    column-gutter: 9pt,
    align: left + horizon,
    icon(color.darken(40%)),
    [
      #text(size: 10pt, fill: color.darken(40%), strong(title)) \
      #body
    ],
  )
]
#let side(content) = rotate(-90deg, reflow: true, strong(content))

#block(breakable: false)[
  #set text(size: 9pt)
  #grid(
    columns: (auto, 1fr, 1fr),
    rows: (auto, 44pt, 44pt),
    gutter: 6pt,
    align: (x, y) => if x == 0 or y == 0 { center + horizon } else { left + top },
    [], [*Low top-p* \ narrow candidate pool], [*High top-p* \ broad candidate pool],
    side[High $T$],
    card(blue, pen, [Creative writing], [More variation, but only among plausible tokens]),
    card(orange, bulb, [Brainstorming], [Many candidates, highest diversity]),
    side[Low $T$],
    card(green, mail, [Emails, factual drafting], [Stable and focused on the most likely tokens]),
    card(purple, globe, [Translation], [Stable, but more words to choose from]),
  )
]
