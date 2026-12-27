// Cover page: 7D cube around a black hole, cut into the OST shape by the white overlay

#let space = rgb("#0b0b16")
#let colors = ("#94e2d5", "#f9e2af", "#a6e3a1", "#f38ba8", "#cba6f7", "#fab387", "#89b4fa").map(rgb)
#let dims = colors.len()

#let (width, height) = (595, 570) // size of the picture in pt
#let (cx, cy) = (268, 300) // black hole
#let scale = 44
#let einstein = 54 // Einstein radius: how strongly light is bent

#let directions = range(dims).map(k => (calc.cos(k * 180deg / dims), calc.sin(k * 180deg / dims)))
#let project(corner) = (
  corner.zip(directions).map(((s, d)) => s * d.at(0)).sum() * scale,
  corner.zip(directions).map(((s, d)) => s * d.at(1)).sum() * scale,
)
// Lens equation: a light ray at distance r appears at (r + sqrt(r^2 + 4 E^2)) / 2
#let lens((x, y)) = {
  let r = calc.max(calc.sqrt(x * x + y * y), 0.01)
  let f = (r + calc.sqrt(r * r + 4 * einstein * einstein)) / 2 / r
  (x * f, y * f)
}
#let to-page((x, y)) = ((cx + x) * 1pt, (cy - y) * 1pt)

// All edges of the cube along dimension k, as one path
#let edges(k) = {
  let steps = 16
  for i in range(calc.pow(2, dims)) {
    if calc.rem(calc.quo(i, calc.pow(2, k)), 2) == 1 { continue }
    let corner = range(dims).map(d => if calc.rem(calc.quo(i, calc.pow(2, d)), 2) == 1 { 1 } else { -1 })
    let (x, y) = project(corner)
    let (dx, dy) = directions.at(k).map(c => 2 * c * scale)
    for s in range(steps + 1) {
      let pos = to-page(lens((x + dx * s / steps, y + dy * s / steps)))
      (if s == 0 { curve.move(pos) } else { curve.line(pos) },)
    }
  }
}

// Spacetime grid, pulled towards the black hole
#let spacetime = {
  let pull((x, y)) = {
    let f = 1 - 0.6 * calc.exp(-(x * x + y * y) / 42000)
    to-page((x * f, y * f))
  }
  let path(points) = points.enumerate().map(((i, p)) => if i == 0 { curve.move(pull(p)) } else { curve.line(pull(p)) })
  for a in range(-385, 386, step: 35) {
    path(range(-385, 386, step: 11).map(b => (a, b)))
    path(range(-385, 386, step: 11).map(b => (b, a)))
  }
}

#let stars = {
  let n = 42
  for _ in range(260) {
    let values = ()
    for _ in range(3) {
      n = calc.rem(n * 16807, 2147483647)
      values.push(n / 2147483647)
    }
    (values,)
  }
}

#let disc(radius, ..style) = place(dx: (cx - radius) * 1pt, dy: (cy - radius) * 1pt, circle(radius: radius * 1pt, ..style))

#let art = box(width: width * 1pt, height: height * 1pt, clip: true, {
  let hot = rgb("#ffb454")
  place(rect(width: 100%, height: 100%, fill: gradient.radial(rgb("#4a3480"), rgb("#201f45"), space, center: (45%, 52%), radius: 62%)))
  for (x, y, s) in stars {
    place(dx: x * width * 1pt, dy: y * height * 1pt, circle(radius: (0.3 + s * 0.9) * 1pt, fill: white.transparentize((70 - 55 * s) * 1%)))
  }
  place(curve(stroke: 0.6pt + rgb("#89b4fa").transparentize(76%), ..spacetime))
  for (k, color) in colors.enumerate() {
    place(curve(stroke: 0.75pt + color.transparentize(30%), ..edges(k)))
  }
  disc(101, fill: gradient.radial(hot.transparentize(10%), hot.transparentize(55%), hot.transparentize(100%)))
  disc(52, fill: black, stroke: 3.6pt + gradient.linear(rgb("#fff3d6"), hot, rgb("#fff3d6"), angle: 90deg))
  let glow = gradient.linear(hot.transparentize(100%), hot, rgb("#fff8e7"), hot, hot.transparentize(100%))
  place(dx: (cx - 130) * 1pt, dy: (cy - 8) * 1pt, ellipse(width: 260pt, height: 16pt, fill: glow))
})

#let cover(title: none, subtitle: none, author: none) = page(margin: 0pt, numbering: none, {
  // Stops 1mm before the right page edge, where the overlay does not reach
  place(top + left, box(width: 209mm, clip: true, art))
  place(top + left, dy: -15mm, image("assets/title-overlay.png", width: 210mm, height: 300mm, fit: "cover"))
  place(top + left, dx: 109mm, dy: 190mm, block(width: 86mm)[
    #text(30pt, weight: 600, title) \
    #text(16pt, subtitle)
    #v(1em)
    #text(14pt, author)
  ])
})
