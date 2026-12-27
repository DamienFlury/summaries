#import "@preview/cetz:0.4.2"

// Three rules about logits. The bars are computed from the example logits with softmax.

// Same palette as the context window diagram and the terminal boxes
#let base = rgb("#1e1e2e")
#let surface = rgb("#2a2b3d")
#let light = rgb("#cdd6f4")
#let muted = rgb("#9399b2")
#let blue = rgb("#89b4fa")
#let peach = rgb("#fab387")
#let green = rgb("#a6e3a1")

#let softmax(logits) = {
  let exps = logits.map(x => calc.exp(x))
  exps.map(e => e / exps.sum())
}

// 3D bars: height = probability, label below = logit
#let chart(color, logits, origin: 0) = {
  import cetz.draw: *
  let (width, step, height) = (0.62, 0.98, 2.3)
  let (dx, dy) = (0.2, 0.13) // depth of the bars
  let end = origin + (logits.len() - 1) * step + width

  // Glass floor
  line(
    (origin - 0.2, -0.07),
    (end + 0.12, -0.07),
    (end + 0.12 + 2 * dx, 2 * dy),
    (origin - 0.2 + 2 * dx, 2 * dy),
    close: true,
    fill: surface,
    stroke: 0.6pt + muted.transparentize(50%),
  )

  for (i, (x, p)) in logits.zip(softmax(logits)).enumerate() {
    let (l, r, h) = (origin + i * step, origin + i * step + width, p * height)
    let edge = 0.5pt + color.lighten(45%)
    line((r, 0), (r + dx, dy), (r + dx, h + dy), (r, h), close: true, stroke: edge, fill: color.darken(55%))
    line((l, h), (r, h), (r + dx, h + dy), (l + dx, h + dy), close: true, stroke: edge, fill: color.lighten(35%))
    rect((l, 0), (r, h), stroke: edge, fill: gradient.linear(color.lighten(10%), color.darken(35%), angle: 90deg))
    content(
      ((l + r + dx) / 2, h + dy + 0.12),
      anchor: "south",
      text(size: 8pt, fill: light, weight: "bold")[#calc.round(p * 100)%],
    )
    // Logit
    content(
      ((l + r) / 2, -0.45),
      box(fill: color.transparentize(82%), stroke: 0.5pt + color.transparentize(40%), radius: 3pt, inset: (
        x: 5pt,
        y: 3pt,
      ))[
        #text(size: 8pt, fill: color)[#str(x).replace("-", "−")]
      ],
    )
  }
}

#let rule(color, title, body, scene) = {
  text(size: 9.5pt, fill: color, strong(title))
  linebreak()
  text(size: 8pt, fill: light, body)
  v(1fr)
  align(center, cetz.canvas(scene))
}

#block(
  breakable: false,
  width: 100%,
  fill: gradient.radial(rgb("#34344f"), base, center: (28%, 45%), radius: 75%),
  radius: 8pt,
  inset: 14pt,
)[
  #set text(font: ("Adwaita Sans", "Noto Sans"))
  #set par(leading: 0.55em)
  #let divider = grid.vline(stroke: 0.6pt + muted.transparentize(65%))
  #grid(
    columns: (1.95fr, 1fr, 1fr),
    rows: 116pt,
    inset: (x, _) => (left: if x == 0 { 0pt } else { 11pt }, right: if x == 2 { 0pt } else { 11pt }),
    rule(blue, [Shift → no change], [Adding the same number to every logit cancels out.], {
      import cetz.draw: *
      chart(blue, (2, 0, -1))
      line((3.05, 0.85), (4.05, 0.85), stroke: 1pt + blue, mark: (end: ">", fill: blue, scale: 0.8))
      content((3.5, 1.12), text(size: 9pt, fill: blue, weight: "bold")[+10])
      chart(blue, (12, 10, 9), origin: 4.45)
    }),
    divider,
    rule(peach, [Negative is fine], [Probabilities still above 0%.], chart(peach, (-1, -2, -3))),

    divider, rule(green, [All equal → uniform], [All tokens equally likely.], chart(green, (0, 0, 0))),
  )
  #v(9pt, weak: true)
  #text(size: 7pt, fill: muted)[Label below = logit #h(6pt) · #h(6pt) Bar = probability after softmax]
]
