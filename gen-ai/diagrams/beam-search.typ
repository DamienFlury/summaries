#import "@preview/cetz:0.4.2"

// Beam search with beam width 2. Score = product of the conditional probabilities
#let first = (("An", 0.45), ("Al", 0.30), ("Ar", 0.15), ("Am", 0.10))
#let second = (
  An: (("Ana", 0.40), ("And", 0.35), ("Ann", 0.15), ("Ani", 0.10)),
  Al: (("Ali", 0.50), ("Ale", 0.25), ("Ala", 0.15), ("Alo", 0.10)),
)
#let kept = ("An", "Al", "Ana", "And")
// 0.4 -> 0.40
#let fixed(x, digits) = {
  let parts = str(calc.round(x, digits: digits)).split(".")
  parts.first() + "." + parts.at(1, default: "") + "0" * (digits - parts.at(1, default: "").len())
}

#align(center, block(breakable: false)[
  #set text(size: 8.5pt)
  #cetz.canvas({
    import cetz.draw: *

    let height = 0.46
    let node(x, y, w, name, label) = {
      let keep = name in kept
      let color = if name == "A" { gray } else if name.len() == 3 { green } else { blue }
      rect(
        (x, y - height / 2),
        (x + w, y + height / 2),
        radius: height / 2,
        fill: if keep or name == "A" { color.lighten(80%) } else { white },
        stroke: if keep or name == "A" { 1pt + color } else { (paint: luma(170), thickness: 0.6pt, dash: "dashed") },
      )
      content((x + w / 2, y), text(fill: if keep { color.darken(45%) } else if name == "A" { black } else { luma(120) })[
        *#name*#if label != none [#h(5pt)#label]
      ])
    }
    let edge(from, to, keep) = {
      let dx = (to.at(0) - from.at(0)) / 2
      let color = if keep { blue } else { luma(170) }
      bezier(
        from,
        to,
        (from.at(0) + dx, from.at(1)),
        (to.at(0) - dx, to.at(1)),
        stroke: (paint: color, thickness: if keep { 1.1pt } else { 0.6pt }, dash: if not keep { "dashed" }),
        mark: (end: ">", fill: color, scale: 0.5, stroke: (dash: "solid")),
      )
    }

    let (x0, x1, x2) = (0, 3.2, 8)
    let (w0, w1, w2) = (0.9, 2, 4.3)
    let ys = (An: -0.87, Al: -3.27, Ar: -4.15, Am: -4.75)
    let root = -2.4

    for (x, w, title) in ((x0, w0, [Prefix]), (x1, w1, [1st expansion]), (x2, w2, [2nd expansion])) {
      content((x + w / 2, 0.6), strong(title))
    }
    for (name, p) in first.rev() {
      edge((x0 + w0, root), (x1, ys.at(name)), name in kept)
    }
    for (g, (parent, children)) in second.pairs().enumerate() {
      let score = first.find(f => f.first() == parent).last()
      for (i, (name, p)) in children.enumerate().rev() {
        let y = -(g * 4 + i) * 0.58 - g * 0.08
        edge((x1 + w1, ys.at(parent)), (x2, y), name in kept)
        node(x2, y, w2, name, [#fixed(score, 2) #sym.times #fixed(p, 2) = #fixed(score * p, 4)])
      }
    }
    node(x0, root, w0, "A", none)
    for (name, p) in first { node(x1, ys.at(name), w1, name, fixed(p, 2)) }
  })
  #v(6pt, weak: true)
  #text(size: 8pt, fill: luma(90))[
    beam width $B = 2$: only the best two sequences survive each expansion, the dashed ones are dropped
  ]
])
