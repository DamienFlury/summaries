// Helpers shared by all chapters

#let info-icon = box(
  circle(radius: 0.45em, fill: teal.darken(30%), inset: 0pt)[
    #set align(center + horizon)
    #text(fill: white, size: 0.7em, weight: "bold")[i]
  ],
)
#let bulb-icon = box(image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
      + purple.darken(30%).to-hex()
      + "' stroke-width='2.200' stroke-linecap='round' stroke-linejoin='round'><path d='M9 17.500c0-2-3.500-4-3.500-8a6.500 6.500 0 0 1 13 0c0 4-3.500 6-3.500 8zM9.500 21.500h5'/></svg>",
  ),
  format: "svg",
  height: 1.1em,
))

// Coloured box with an icon and a title
#let callout(color, icon, title, content) = block(fill: color, inset: 8pt, width: 100%)[
  // The grid centers the icon on the cap height of the title
  #grid(
    columns: 2,
    column-gutter: 0.35em,
    align: horizon,
    icon, strong(title),
  )
  #v(0.65em, weak: true)
  #content
]
#let merke(content) = callout(teal.lighten(70%), info-icon, [Remember], content)
#let takeaway(content) = callout(purple.lighten(85%), bulb-icon, [Key takeaway], content)

// Vector in math: $vc(e)$
#let vc(x) = $upright(bold(#x))$

// Short description directly below a heading
#let subtitle(content) = block(above: 0.7em, below: 1.4em, text(fill: luma(100), style: "italic", content))

// Light box for short examples
#let example(content) = block(
  width: 100%,
  breakable: false,
  fill: luma(245),
  stroke: (left: 2pt + luma(170)),
  inset: 8pt,
  content,
)

// Dark terminal window for code blocks
#let terminal(title, height: auto, content) = block(
  width: 100%,
  height: height,
  fill: rgb("#1e1e2e"),
  radius: 5pt,
  inset: 8pt,
)[
  #set text(size: 7.5pt, fill: rgb("#cdd6f4"))
  #set raw(theme: none)
  #show raw: set text(size: 7.5pt)
  // JSON keys blue, other strings green
  #show regex("\"[^\"]*\":?"): it => text(
    fill: if it.text.ends-with(":") { rgb("#89b4fa") } else { rgb("#a6e3a1") },
    it,
  )
  #show regex("<\|\w+\|>"): set text(fill: rgb("#cba6f7")) // special tokens
  #let dot(color) = circle(radius: 2.5pt, fill: rgb(color))
  #grid(
    columns: 4,
    column-gutter: 3pt,
    align: horizon,
    dot("#f38ba8"),
    dot("#f9e2af"),
    dot("#a6e3a1"),
    [#h(4pt)#text(font: ("Adwaita Sans", "Noto Sans"), fill: rgb("#9399b2"), title)],
  )
  #v(8pt, weak: true)
  #content
]

#let Pr = math.op("P")

// Coloured pill, e.g. for the steps of a process
#let badge(color, content) = box(
  fill: color.lighten(80%),
  stroke: color.lighten(40%),
  radius: 100%,
  inset: 8pt,
)[#content]
// Red badge; redefine `b` inside a #[ ... ] block for another colour.
#let b(content) = badge(red, content)
