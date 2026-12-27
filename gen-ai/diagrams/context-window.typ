#import "@preview/cetz:0.4.2"

// Everything that shares the context window, one card per part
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
#let document = icon("<path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'/><path d='M14 2v6h6M8 13h8M8 17h5'/>")
#let person = icon("<circle cx='12' cy='7' r='4'/><path d='M4 21c0-4.5 3.5-7 8-7s8 2.500 8 7'/>")
#let bubble = icon("<path d='M21 15a2 2 0 0 1-2 2H8l-5 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z'/>")
#let database = icon("<ellipse cx='12' cy='5' rx='8' ry='3'/><path d='M4 5v14c0 1.700 3.600 3 8 3s8-1.300 8-3V5M4 12c0 1.700 3.600 3 8 3s8-1.300 8-3'/>")
#let picture = icon("<rect x='3' y='3' width='18' height='18' rx='2'/><circle cx='8.500' cy='8.500' r='1.500'/><path d='M21 15l-5-5L5 21'/>")
#let wrench = icon("<path d='M14.700 6.300a1 1 0 0 0 0 1.400l1.600 1.600a1 1 0 0 0 1.400 0l3.770-3.770a6 6 0 0 1-7.940 7.940l-6.910 6.910a2.120 2.120 0 0 1-3-3l6.910-6.910a6 6 0 0 1 7.940-7.940z'/>")

// Same palette as the terminal boxes
#let base = rgb("#1e1e2e")
#let surface = rgb("#2a2b3d")
#let light = rgb("#cdd6f4")
#let muted = rgb("#9399b2")

// Color, icon, title, description, slab thickness (illustrative share of tokens)
#let parts = (
  (rgb("#89b4fa"), document, [System instructions], ["You are a helpful assistant..."], 0.2),
  (rgb("#cba6f7"), person, [User prompt], ["How high is the Eiffel Tower?"], 0.14),
  (rgb("#a6e3a1"), bubble, [Conversation history], [Previous user and assistant messages], 0.42),
  (rgb("#f9e2af"), database, [Retrieved / RAG context], [Relevant document chunks], 0.36),
  (rgb("#94e2d5"), picture, [Multimodal input], [Images, audio, files (converted to tokens)], 0.28),
  (rgb("#f38ba8"), wrench, [Tool definitions], [Descriptions and schemas so that the model knows which to call], 0.22),
  (rgb("#fab387"), document, [Tool results], [e.g. `get_weather` result: 12 °C, cloudy...], 0.18),
)

#let scene = cetz.canvas({
  import cetz.draw: *

  let (kx, ky) = (0.866, 0.24) // isometric projection, flattened
  let iso(x, y, z) = ((x - y) * kx, (x + y) * ky + z)
  let side = 2.5 // slab edge length
  let gap = 1.25 // vertical distance between slabs
  let count = parts.len()

  // Horizontal square of the given margin around the slabs, at height z
  let square(z, m: 0) = (
    iso(-m, -m, z),
    iso(side + m, -m, z),
    iso(side + m, side + m, z),
    iso(-m, side + m, z),
  )

  // Glass box = token limit. The front edges are left out so they don't cross the slabs
  let (bottom, top) = (square(-1.45, m: 0.25), square((count - 1) * gap + 0.45, m: 0.25))
  let glass = 0.7pt + muted.transparentize(35%)
  line(..bottom, close: true, stroke: glass, fill: surface.transparentize(30%))
  for k in (1, 2, 3) { line(bottom.at(k), top.at(k), stroke: glass) }
  line(..top.slice(1), stroke: glass)

  // Free space at the bottom
  let free = square(-1.1)
  line(..free, close: true, stroke: (paint: muted, thickness: 0.7pt, dash: "dashed"))
  let (x, y) = free.at(1)
  line((x + 0.06, y), (x + 0.6, y), stroke: (paint: muted, thickness: 0.7pt, dash: "dashed"))
  content((x + 0.82, y), anchor: "west", text(size: 8pt, fill: muted)[Free space, also needed for the answer])

  // Slabs from bottom to top, so that upper ones cover lower ones
  for (k, (color, icon, title, body, h)) in parts.rev().enumerate() {
    let z = k * gap
    let (front, right, _, left) = square(z)
    let (front-low, right-low, _, left-low) = square(z - h)
    let edge = 0.5pt + color.lighten(45%)

    // Soft shadow on whatever is below
    line(..square(z - h - 0.12, m: 0.08), close: true, stroke: none, fill: black.transparentize(70%))
    line(left, front, front-low, left-low, close: true, stroke: edge, fill: color.darken(35%))
    line(front, right, right-low, front-low, close: true, stroke: edge, fill: color.darken(55%))
    line(..square(z), close: true, stroke: edge, fill: gradient.linear(color.lighten(25%), color.darken(12%), angle: 20deg))
    content(iso(side / 2, side / 2, z), icon(base))

    // Leader line and label
    let y = right.at(1) - h / 2
    let x = right.at(0)
    line((x + 0.06, y), (x + 0.6, y), stroke: 0.8pt + color)
    circle((x + 0.6, y), radius: 0.06, fill: color, stroke: none)
    content((x + 0.82, y), anchor: "west", {
      set align(std.left)
      set par(leading: 0.55em)
      text(size: 9.5pt, fill: color, strong(title))
      linebreak()
      text(size: 8pt, fill: light, body)
    })
  }


  // Height of the box = token limit
  let x = top.at(3).at(0) - 0.35
  line((x, bottom.at(3).at(1)), (x, top.at(3).at(1)), stroke: 0.7pt + muted, mark: (start: ">", end: ">", fill: muted, scale: 0.7))
  content((x - 0.3, (bottom.at(3).at(1) + top.at(3).at(1)) / 2), angle: 90deg, text(size: 8pt, fill: muted)[token limit])
})

#block(
  breakable: false,
  width: 100%,
  fill: gradient.radial(rgb("#34344f"), base, center: (28%, 45%), radius: 75%),
  radius: 8pt,
  inset: 14pt,
)[
  #set text(font: ("Adwaita Sans", "Noto Sans"))
  #show raw: set text(font: "JetBrains Mono", size: 1.15em)
  #text(fill: light, size: 11pt)[*Everything the model sees*]
  #v(12pt, weak: true)
  #scene
]
