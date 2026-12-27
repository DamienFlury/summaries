#import "@preview/fletcher:0.5.8": diagram, node, edge

#[
  #set text(size: 9pt)
  #let n(pos, color, content, ..args) = node(
    pos,
    content,
    fill: color.lighten(80%),
    stroke: color.lighten(40%),
    corner-radius: 4pt,
    inset: 6pt,
    ..args,
  )
  #grid(
    columns: (2fr, 3fr),
    row-gutter: 10pt,
    align: center + horizon,
    [*Embedding lookup: same vector*], [*After the Transformer: different vectors*],
    diagram(
      spacing: (22pt, 14pt),
      n((0, 0), gray, [money at the *bank*]),
      n((0, 1), gray, [on the river *bank*]),
      n((1, 0.5), blue, `[0.2, 0.7]`),
      edge((0, 0), (1, 0.5), "->"),
      edge((0, 1), (1, 0.5), "->"),
    ),
    diagram(
      spacing: (22pt, 14pt),
      n((0, 0), gray, [money at the *bank*]),
      n((0, 1), gray, [on the river *bank*]),
      n((1, 0), purple, [Transformer]),
      n((1, 1), purple, [Transformer]),
      n((2, 0), green, `[0.9, 0.1]`),
      n((2, 1), orange, `[0.1, 0.8]`),
      edge((0, 0), (1, 0), "->"),
      edge((0, 1), (1, 1), "->"),
      edge((1, 0), (2, 0), "->"),
      edge((1, 1), (2, 1), "->"),
    ),
  )
]
