#import "@preview/cetz:0.4.2"

// Generate -> Evaluate -> Select with the three paths from the example above it
#let paths = (
  ([Path 1], raw("LEFT JOIN"), true, [simplest]),
  ([Path 2], raw("JOIN"), false, [users missing]),
  ([Path 3], [in code], true, [more code]),
)

#align(center, block(breakable: false)[
  #set text(size: 8.5pt)
  #set par(justify: false, leading: 0.45em)
  #cetz.canvas({
    import cetz.draw: *

    let (row, height) = (0.95, 0.72)
    // Column: x position and width
    let (prompt, generate, evaluate, select) = ((0, 1.5), (3, 2.9), (7.4, 3.1), (12.4, 2.4))

    let node((x, w), y, color, body, strong-edge: false, dashed: false) = {
      rect(
        (x, y - height / 2),
        (x + w, y + height / 2),
        radius: 0.12,
        fill: if dashed { white } else { color.lighten(80%) },
        stroke: (
          paint: if strong-edge { color } else { color.lighten(40%) },
          thickness: if strong-edge { 1.3pt } else { 0.7pt },
          dash: if dashed { "dashed" },
        ),
      )
      content((x + w / 2, y), text(fill: if dashed { luma(110) } else { color.darken(45%) }, body))
    }
    let edge(from, to, color, thick: false) = {
      let dx = (to.at(0) - from.at(0)) / 2
      bezier(
        from,
        to,
        (from.at(0) + dx, from.at(1)),
        (to.at(0) - dx, to.at(1)),
        stroke: (if thick { 1.4pt } else { 0.8pt }) + color,
        mark: (end: ">", fill: color, scale: 0.5),
      )
    }

    // Colored bands with the step names
    for ((x, w), color, title) in (
      (generate, orange, [Generate]),
      (evaluate, blue, [Evaluate]),
      (select, green, [Select]),
    ) {
      rect(
        (x - 0.25, -2 * row - 0.6),
        (x + w + 0.25, 1.15),
        radius: 0.2,
        fill: color.lighten(93%),
        stroke: none,
      )
      content((x + w / 2, 0.8), text(size: 10pt, fill: color.darken(35%), strong(title)))
    }

    node(prompt, -row, gray, strong[Prompt])
    node(select, -row, green, [*Answer* #h(3pt) path 1], strong-edge: true)

    for (i, (name, body, passed, reason)) in paths.enumerate() {
      let y = -i * row
      let best = i == 0
      edge((prompt.sum(), -row), (generate.at(0), y), orange)
      node(generate, y, orange, [*#name* #h(3pt) #body])
      edge((generate.sum(), y), (evaluate.at(0), y), blue)
      node(
        evaluate,
        y,
        if passed { blue } else { red },
        [#text(fill: if passed { green.darken(30%) } else { red }, strong(if passed { sym.checkmark } else { sym.crossmark })) #h(3pt) #reason],
        dashed: not passed,
      )
      if best { edge((evaluate.sum(), y), (select.at(0), -row), green, thick: true) }
    }
  })
])
