#import "@preview/cetz:0.4.2"

#align(center, cetz.canvas({
  import cetz.draw: *
  set-style(mark: (fill: black))
  let small(body) = text(size: 9pt, body)

  // Axes
  line((0, 0), (14, 0), mark: (end: ">"))
  line((0, 0), (0, 6), mark: (end: ">"))
  content((7, -0.4), small[Dimension 1])
  content((-0.4, 3), angle: 90deg, small[Dimension 2])

  // One cluster: center, color, sense, related words with offsets
  let cluster((x, y), color, sense, words) = {
    circle((x, y), radius: (2.4, 1.3), stroke: (paint: color, dash: "dashed"), fill: color.lighten(92%))
    for (word, (dx, dy)) in words {
      circle((x + dx, y + dy), radius: 0.08, fill: color.lighten(40%), stroke: color)
      content((x + dx + 0.18, y + dy), anchor: "west", small(word))
    }
    circle((x, y), radius: 0.14, fill: color, stroke: color.darken(30%))
    content((x, y - 0.4), small[*bank* (#sense)])
  }
  let offsets = ((-1.5, 0.5), (0.5, 0.7), (-1.3, -0.75), (0.05, -0.85))
  cluster((3, 4.3), orange, "river", ("river", "water", "shore", "stream").zip(offsets))
  cluster((11, 1.7), green, "finance", ("money", "deposit", "loan", "account").zip(offsets))

  // Sentences pointing to their vector
  let sentence(pos, name, color, body) = content(
    pos,
    small(body),
    name: name,
    frame: "rect",
    padding: 0.2,
    fill: color.lighten(80%),
    stroke: color.lighten(40%),
  )
  sentence((9.5, 4.7), "s-river", orange, [We sat by the river *bank*.])
  sentence((3.6, 1.3), "s-finance", green, [I deposited money at the *bank*.])
  line("s-river.west", (3.2, 4.32), stroke: orange, mark: (end: ">", fill: orange))
  line("s-finance.east", (10.8, 1.68), stroke: green, mark: (end: ">", fill: green))
}))
