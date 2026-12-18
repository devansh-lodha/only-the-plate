// The README's images and the social preview, one per name. `make images` draws them all; to draw one:
//   typst compile --root . --ppi 144 --input name=banner assets/readme.typ assets/banner.png
// Every number comes from slides/numbers.json and every figure from slides/, so the README always
// matches the report.

#let name = sys.inputs.at("name", default: "banner")
#let n = json("../slides/numbers.json")

// Palette, shared with the report and the slides.
#let ink = rgb("#1E293B")
#let muted = rgb("#64748B")
#let hairline = rgb("#CBD5E1")
#let track = rgb("#E2E8F0")
#let blue = rgb("#2B6CB0")
#let coral = rgb("#C24B38")
#let teal = rgb("#1D7A74")

// A white card with rounded corners on a transparent page, so it reads on light and dark pages. The
// social preview fills its page instead, because link previews need a solid background.
#let social = name == "social-preview"
#set page(
  width: if social { 1280pt } else { auto },
  height: if social { 640pt } else { auto },
  margin: if social { 0pt } else { 1pt },
  fill: if social { white },
)
#set text(font: "Lato", fill: ink, lang: "en")
#let card(width: auto, height: auto, inset: 0pt, radius: 14pt, body) = block(
  width: width, height: height, inset: inset, radius: radius, clip: true,
  fill: white, stroke: 1.2pt + track, body,
)
#let kicker(body, size: 16pt) = text(size: size, weight: "bold", fill: muted, tracking: 0.12em, upper(body))

// The part of a slide between two corners, measured from the slide's top-left corner. The height is
// explicit because an image taller than its box is otherwise cropped to the middle.
#let slide-part(page, x0, y0, x1, y1) = card(inset: (x: 0.9cm, y: 0.75cm), box(
  width: x1 - x0, height: y1 - y0, clip: true,
  place(dx: -x0, dy: -y0, image("../slides/slides.pdf", page: page, width: 29.7cm, height: 29.7cm * 9 / 16)),
))

// A paragraph whose line spacing is measured in its own text size.
#let lines(body, leading: 0.5em, ..style) = { set text(..style); set par(leading: leading); body }

// A percentage-point change such as "−8.5" as a number.
#let value(s) = float(s.replace("−", "-").replace("+", ""))

// Bars to the right of zero for higher chances and to the left for lower ones, each labelled on
// the empty side of the zero line.
#let diverging(rows, width: 640pt, zero: 284pt, scale: 24.5pt, row: 58pt, bar: 32pt) = box(
  width: width, height: rows.len() * row, {
    place(dx: zero - 0.75pt, line(angle: 90deg, length: rows.len() * row, stroke: 1.5pt + hairline))
    for (i, x) in rows.enumerate() {
      let v = value(x.est)
      let w = calc.abs(v) * scale
      let color = if v > 0 { blue } else { coral }
      let cell(dx, width, side, body) = place(dx: dx, dy: i * row,
        box(width: width, height: row, align(side + horizon, body)))
      let label = text(size: 25pt, x.label)
      let number = text(size: 27pt, weight: "bold", fill: color, x.est)
      let y = i * row + (row - bar) / 2
      if v > 0 {
        cell(0pt, zero - 14pt, right, label)
        place(dx: zero, dy: y, rect(width: w, height: bar, fill: color, radius: (right: 4pt)))
        cell(zero + w + 12pt, 90pt, left, number)
      } else {
        cell(zero + 14pt, width - zero - 14pt, left, label)
        place(dx: zero - w, dy: y, rect(width: w, height: bar, fill: color, radius: (left: 4pt)))
        cell(zero - w - 102pt, 90pt, right, number)
      }
    }
  })

#let banner = {
  let clear = n.features.filter(x => x.clear).sorted(key: x => -value(x.est))
  let unclear = n.features.filter(x => not x.clear).map(x => lower(x.label))
  let frame = if social { block.with(width: 100%, height: 100%) } else { card.with(width: 1280pt, height: 640pt, radius: 28pt) }
  frame(inset: (x: 72pt), align(horizon, grid(
    columns: (1fr, 640pt),
    column-gutter: 48pt,
    align: horizon,
    {
      kicker[Michelin Guide, October 2026]
      v(26pt, weak: true)
      lines(size: 68pt, weight: "bold", leading: 0.34em)[Do stars \ reward only \ the food?]
      v(34pt, weak: true)
      lines(size: 24pt, fill: muted)[#n.n_rest restaurants in #n.n_markets countries and territories, compared at the same price, country, and town size]
    },
    {
      kicker(size: 15pt)[Difference in the chance of a star, in percentage points]
      v(20pt, weak: true)
      diverging(clear)
      v(24pt, weak: true)
      lines(size: 19pt, fill: muted)[No clear difference: #unclear.join(", ", last: ", and ").]
    },
  )))
}

// How the files are built, left to right: gray for the data, blue for code, teal for the results.
#let pipeline = {
  let (w, h, gap, drop) = (170pt, 80pt, 38pt, 116pt)
  let x(col) = col * (w + gap)
  let y(row) = row * drop
  let file(col, row, title, note, fill: white, edge: hairline) = place(dx: x(col), dy: y(row), box(
    width: w, height: h, radius: 10pt, fill: fill, stroke: 1.5pt + edge,
    align(center + horizon, stack(spacing: 9pt,
      text(size: 22pt, weight: "bold", title), text(size: 17pt, fill: muted, note)))))
  let data = file.with(fill: rgb("#F1F5F9"), edge: hairline)
  let code = file.with(fill: rgb("#DCEBFB"), edge: blue)
  let result = file.with(fill: rgb("#D6F2EF"), edge: teal)
  let head(px, py) = place(polygon(fill: muted, (px, py), (px - 11pt, py - 6.5pt), (px - 11pt, py + 6.5pt)))
  let next(col, row) = {
    place(line(start: (x(col) + w + 3pt, y(row) + h / 2), end: (x(col + 1) - 10pt, y(row) + h / 2), stroke: 2pt + muted))
    head(x(col + 1) - 3pt, y(row) + h / 2)
  }
  card(inset: 34pt, box(width: x(5) + w, height: drop + h, {
    data(0, 0, "Pinned CSV", "commit eb73b9b")
    next(0, 0)
    code(1, 0, "src/data", "check and clean")
    next(1, 0)
    code(2, 0, "report.Rmd", "model and text")
    next(2, 0)
    result(3, 0, "report.pdf", "the report")
    // The report's code also feeds the slides.
    let start = x(2) + w / 2
    place(curve(stroke: 2pt + muted, curve.move((start, h + 3pt)), curve.line((start, drop + h / 2)),
      curve.line((x(3) - 10pt, drop + h / 2))))
    head(x(3) - 3pt, drop + h / 2)
    code(3, 1, "export.R", "numbers, figures")
    next(3, 1)
    code(4, 1, "main.typ", "the slide source")
    next(4, 1)
    result(5, 1, "slides.pdf", "the slides")
  }))
}

#if name in ("banner", "social-preview") { banner }
#if name == "pipeline" { pipeline }
#if name == "differences" {
  card(inset: 1cm, image("../slides/figures/differences.pdf", width: 27.7cm))
}
#if name == "puzzle" { slide-part(5, 1.9cm, 4.55cm, 25cm, 10.35cm) }
#if name == "price-bias" { slide-part(17, 2.6cm, 4.5cm, 27.4cm, 13cm) }
#if name == "model" { slide-part(20, 1.9cm, 3.75cm, 27.8cm, 15cm) }
#if name == "clustering" { slide-part(24, 1.9cm, 4.55cm, 27.3cm, 12.4cm) }
