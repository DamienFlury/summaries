#import "@preview/fletcher:0.5.8": diagram, node, edge

#align(center)[
  #set text(size: 9pt)
  #let n(pos, color, content, ..args) = node(
    pos,
    content,
    fill: color.lighten(80%),
    stroke: color.lighten(40%),
    corner-radius: 4pt,
    inset: 8pt,
    ..args,
  )
  // Bar length is proportional to the logit
  #let bar(logit) = box(width: logit * 18pt, height: 7pt, radius: 1.5pt, fill: green.lighten(30%))
  #let scores = table(
    columns: 3,
    stroke: none,
    inset: (x: 4pt, y: 3pt),
    align: (left + horizon, right + horizon, left + horizon),
    table.header([*Next token*], [*Logit*], []),
    table.hline(stroke: 0.5pt + green),
    [`mat`], [3.0], bar(3.0),
    [`floor`], [2.0], bar(2.0),
    [`chair`], [1.0], bar(1.0),
    [`table`], [0.5], bar(0.5),
    [#sym.dots.v], [#sym.dots.v], [],
  )
  #diagram(
    spacing: (28pt, 14pt),
    n((0, 0), gray, [*Context* \ The cat sat on the ...]),
    n((1, 0), purple, [Transformer]),
    n((2, 0), green, scores),
    edge((0, 0), (1, 0), "->"),
    edge((1, 0), (2, 0), "->"),
  )
]
