// Only the Plate? Slides for the 10-minute talk (16:9).
// Compile from the repository root: typst compile slides/main.typ slides/slides.pdf
// Every data number comes from numbers.json and both data figures from figures/. slides/export.R
// writes them from the report's own code, so the slides and the report never disagree.
//
// Design system
// - Statement slides have no title: the statement is the largest text on the slide
//   (44pt bold when it fits in two lines, 34pt regular when longer).
// - Exhibit slides have a one-line claim title (36pt); all text below it is smaller. Only exhibits
//   (figures, diagrams, large numbers, equations) may be larger: 96pt numbers in groups, 120pt alone.
// - A small label above each title names the part of the talk and, where one applies, the
//   course concept the slide uses.
// - Text that matters is ink; muted gray is for labels, sources, results that are not clear, and
//   the alternative not taken. Nothing is smaller than 17pt except labels and corner text.
// - Color carries meaning only: blue clearly higher or holding a star, coral clearly lower,
//   teal the choice this project makes. The award ladder reuses the fills of the report's Figure 1.
// - Corner text (page number, title-slide details) sits at one inset from the page edges;
//   content sits inside the wider margins.

#let n = json("numbers.json")
#let f = n.features.map(x => (x.key, x)).to-dict()
#let cap(s) = upper(s.first()) + s.slice(1)
#let frac(s) = float(s) / 100

// Features in the order of the report's Figure 2, used wherever features are listed.
#let fig-order = ("garden", "view", "terrace", "ac", "car_park", "wheelchair", "counter", "valet", "brunch", "wine", "sake")
#let ordered = fig-order.map(k => f.at(k))

// Palette, shared with the report.
#let ink = rgb("#1E293B")
#let muted = rgb("#64748B")
#let hairline = rgb("#CBD5E1")
#let track = rgb("#E2E8F0")
#let blue = rgb("#2B6CB0")
#let coral = rgb("#C24B38")
#let teal = rgb("#1D7A74")
// Award fills of the report's Figure 1: Selected, Bib Gourmand, one, two, and three stars.
#let award-fills = (rgb("#E2E8F0"), rgb("#D6F2EF"), rgb("#DCEBFB"), rgb("#B9D6F5"), rgb("#8DB8E8"))

// Grid: content margins, and the smaller inset for corner text.
#let margin-x = 1.9cm
#let margin-top = 1.45cm
#let margin-bottom = 1.5cm
#let corner-x = 1.1cm
#let corner-y = 0.85cm

// Type scale for the 29.7 cm wide slide.
#let size-title = 36pt
#let size-body = 24pt
#let size-label = 20pt
#let size-note = 18pt
#let size-kicker = 13pt
#let size-corner = 13pt

#set page(
  paper: "presentation-16-9",
  margin: (x: margin-x, top: margin-top, bottom: margin-bottom),
  // Page number in the bottom-right corner of every slide.
  foreground: context place(bottom + right, dx: -corner-x, dy: -corner-y,
    text(size: size-corner, fill: muted, str(counter(page).get().first()))),
)
#set text(font: "Lato", size: size-body, fill: ink, lang: "en")
#set par(leading: 0.45em, spacing: 0.8em)
#show math.equation: set text(font: "Lete Sans Math")

// Verdict colors for words in running text.
#let higher(body) = text(fill: blue, body)
#let lower(body) = text(fill: coral, body)
#let unclear(body) = text(fill: muted, body)

// Small uppercase label: the part of the talk, or a group inside an exhibit.
#let kicker(body, color: muted, size: size-kicker) = text(size: size, weight: "bold", fill: color,
  tracking: 0.14em, upper(body))

// Exhibit slide: label (with an optional key at its right), one-line claim title, then the exhibit.
#let slide(label, title, body, gap: 1.6cm, key: none) = {
  pagebreak(weak: true)
  // The key shares the label's baseline without changing the label's height.
  block(width: 100%, below: 12pt, {
    kicker(label)
    if key != none { place(bottom + right, key) }
  })
  block(width: 100%, below: 0pt, text(size: size-title, weight: "bold", title))
  // Content starts at the same distance below every title; free space collects at the bottom.
  v(gap)
  block(width: 100%, body)
  v(1fr)
}

// Statement slide: no title; the statement is the largest text on the slide.
#let statement(label, body) = {
  pagebreak(weak: true)
  block(below: 0pt, kicker(label))
  v(1fr)
  block(width: 100%, body)
  v(1.3fr)
}
#let headline(body, long: false) = block(below: 30pt,
  if long { text(size: 34pt, body) } else { text(size: 44pt, weight: "bold", body) })
#let support(body) = block(width: 100%, below: 24pt, text(size: size-body, body))
#let source(body) = text(size: size-note, fill: muted, body)

// A short note attached to an exhibit.
#let note(body) = block(above: 24pt, text(size: size-note, body))

// Large numbers with labels underneath. One row holds the numbers, trimmed to their digits, and
// any connector (an arrow) centered on them; the row below holds the labels. An optional row
// above holds a heading for each column.
#let big(value, color: ink, size: 96pt) = text(size: size, weight: "bold", fill: color,
  top-edge: "cap-height", bottom-edge: "baseline", value)
#let explain(body) = text(size: size-label, body)
#let numbers(columns, nums, labels, centers: (), gutter: 1.1cm, head: none) = {
  let offset = if head != none { 1 } else { 0 }
  grid(
    columns: columns,
    column-gutter: gutter,
    row-gutter: 18pt,
    align: (x, y) => if centers.contains(x) { center + horizon } else if y <= offset { left + bottom } else { left + top },
    ..(if head != none { head } else { () }),
    ..nums,
    ..labels,
  )
}
#let arrow-right = text(size: 44pt, fill: muted, $arrow.r$)

// A horizontal bar on a track, filled to a fraction of its width.
#let bar(value, width: 10cm, height: 28pt, color: blue, track-color: track) = box(width: width, height: height, {
  if track-color != none { place(rect(width: width, height: height, fill: track-color)) }
  place(rect(width: width * value, height: height, fill: color))
})

// Labelled bars on one fixed geometry and a 0 to 100 scale, so the two wine-list slides match.
#let bar-chart(..rows) = grid(
  columns: (9.4cm, 7.6cm, auto),
  column-gutter: 0.8cm,
  row-gutter: 26pt,
  align: (left + horizon, left + horizon, right + horizon),
  ..rows.pos().map(r => (
    explain(r.at(0)),
    bar(r.at(1), width: 7.6cm, color: r.at(2)),
    text(size: 44pt, weight: "bold", fill: r.at(2), number-width: "tabular", r.at(3)),
  )).flatten(),
)

// A named item with a one-line explanation, used for every list of limits and choices.
#let limit(name, body) = [
  #block(below: 10pt, text(size: size-body, weight: "bold", name))
  #explain(body)
]

// Label and text pairs, one pair per row.
#let rows(..pairs, size: size-body, gap: 24pt) = grid(
  columns: (auto, 1fr),
  column-gutter: 1.1cm,
  row-gutter: gap,
  ..pairs.pos().map(p => (text(size: size, weight: "bold", p.at(0)), text(size: size, p.at(1)))).flatten(),
)

// Table with horizontal rules: top, under the header, optional hairlines between rows, and bottom.
// The first column's text sits on the margin.
#let ruled(columns: auto, align: left, size: 22pt, pad: 0.42em, header: (), lines: false, ..cells) = {
  set text(size: size, number-width: "tabular")
  set par(leading: 0.35em)
  table(
    columns: columns,
    align: align,
    inset: (x, y) => (left: if x == 0 { 0pt } else { 0.6em }, right: 0.6em, y: pad),
    stroke: (x, y) => if y == 0 { (top: 1pt + ink, bottom: 0.6pt + muted) } else if lines { (top: 0.5pt + hairline) },
    table.header(..header.map(h => text(weight: "bold", h))),
    ..cells,
    table.hline(stroke: 1pt + ink),
  )
}

// Text placed at the corner inset, outside the content margins.
#let corner(pos, body) = {
  let dx = if pos.x == left { corner-x - margin-x } else { margin-x - corner-x }
  let dy = if pos.y == top { corner-y - margin-top } else { margin-bottom - corner-y }
  place(pos, dx: dx, dy: dy, text(size: size-corner, align(pos.x, body)))
}
#let course-details = {
  corner(top + left)[HS 523: Quantitative Research Methods in Social Sciences \ #text(fill: muted)[Professor Praharsh M. Patel]]
  corner(top + right)[Indian Institute of Technology Gandhinagar \ #text(fill: muted)[Fall 2026]]
  corner(bottom + left)[Devansh Lodha]
}

// A centered cover: title slide, close, and the appendix divider.
#let cover(title, subtitle, details: false, size: 64pt) = {
  pagebreak(weak: true)
  if details { course-details }
  v(1fr)
  align(center, {
    text(size: size, weight: "bold", title)
    if subtitle != none { block(above: 22pt, text(size: 26pt, fill: muted, subtitle)) }
  })
  v(1.15fr)
}

// A straight line against the logit S-curve, on the scale of a chance from 0 to 1.
#let logit-diagram = {
  let w = 410.0
  let left = 26.0
  let span = w - left - 128
  let top = 30.0
  let unit = 125.0
  let x(z) = left + (z + 6) / 12 * span
  let y(p) = top + 36 + (1 - p) * unit
  let bottom = y(-0.24)
  box(width: w * 1pt, height: (bottom + 36) * 1pt, {
    // Shaded bands where a chance is impossible: above 1 and below 0.
    place(dx: left * 1pt, dy: top * 1pt, rect(width: span * 1pt, height: (y(1) - top) * 1pt, fill: track))
    place(dx: left * 1pt, dy: y(0) * 1pt, rect(width: span * 1pt, height: (bottom - y(0)) * 1pt, fill: track))
    for p in (0, 1) {
      place(line(start: (left * 1pt, y(p) * 1pt), end: ((left + span) * 1pt, y(p) * 1pt), stroke: 0.8pt + muted))
      place(dx: 4pt, dy: (y(p) - 9) * 1pt, text(size: 17pt, fill: muted, str(p)))
    }
    place(line(start: (x(-6) * 1pt, y(-0.24) * 1pt), end: (x(6) * 1pt, y(1.24) * 1pt),
      stroke: (paint: muted, thickness: 3pt, dash: (9pt, 6pt))))
    let pts = range(0, 121).map(i => {
      let z = -6 + i * 0.1
      (x(z) * 1pt, y(1 / (1 + calc.exp(-z))) * 1pt)
    })
    place(curve(stroke: 3.6pt + teal, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
    // Direct labels at the right end of each line.
    place(dx: (x(6) + 10) * 1pt, dy: (y(1.24) - 10) * 1pt, text(size: 17pt, weight: "bold", fill: muted)[straight line])
    place(dx: (x(6) + 10) * 1pt, dy: (y(1) - 3) * 1pt, text(size: 17pt, weight: "bold", fill: teal)[logit S-curve])
    place(dx: left * 1pt, dy: 0pt, text(size: 17pt, fill: muted)[chance of a star])
    place(dx: x(-5.7) * 1pt, dy: (top + 8) * 1pt, text(size: 17pt, fill: muted)[above 1: impossible])
    place(dx: x(-1.1) * 1pt, dy: (y(0) + 8) * 1pt, text(size: 17pt, fill: muted)[below 0: impossible])
    place(dx: left * 1pt, dy: (bottom + 10) * 1pt, text(size: 17pt, fill: muted)[weighted sum of the variables, $z$])
  })
}

// A bracket over grid columns, with a label: groups the terms of the omitted variable bias.
#let over-brace(label) = stack(
  spacing: 8pt,
  align(center, text(size: 17pt, fill: muted, label)),
  box(width: 100%, height: 10pt, {
    place(top + left, line(length: 100%, stroke: 1.2pt + muted))
    place(top + left, line(angle: 90deg, length: 10pt, stroke: 1.2pt + muted))
    place(top + right, line(angle: 90deg, length: 10pt, stroke: 1.2pt + muted))
  }),
)

// Facility tags with their shares as bars, in labelled groups.
#let tag-rows(items) = items.map(x => (
  text(size: 19pt, x.label),
  bar(frac(x.share), width: 3.6cm, height: 16pt, color: teal),
  text(size: 19pt, weight: "bold", x.share + "%"),
)).flatten()
#let tag-column(..groups) = grid(
  columns: (auto, 3.6cm, auto),
  column-gutter: 0.45cm,
  row-gutter: 10pt,
  align: (left + horizon, left + horizon, right + horizon),
  ..groups.pos().map(g => (
    grid.cell(colspan: 3, inset: (top: 12pt, bottom: 2pt), kicker(g.at(0))),
    ..tag-rows(g.at(1)),
  )).flatten(),
)
#let group-of(name) = ordered.filter(x => x.group == name)

// A p-value as "= 0.003" or "< 0.001".
#let p-text(p) = if p.starts-with("<") { p } else { "= " + p }

// ------------------------------------------------------------------------------------------
// Title.
#cover([Only the Plate?], [Testing Michelin's claim with its own restaurant pages], details: true)

// Part 1: the topic, the claim, and the research question.
// What the Michelin Guide is, with Michelin's own image of what its stars mean.
#slide("The Michelin Guide")[A tire company's restaurant guide][
  #grid(
    columns: (1fr, 13.6cm),
    column-gutter: 1.1cm,
    [
      #limit[Why a tire company?][To get motorists on the road, it listed places to eat on the way.]
      #v(22pt)
      #limit[Who judges?][Anonymous inspectors, who pay their bill like any diner.]
      #v(22pt)
      #source[Michelin Guide (n.d.-a, 2025a) \ Image: Michelin Guide (n.d.-c)]
    ],
    image("figures/michelin-stars.png", width: 100%),
  )
]

#slide("The Michelin Guide", key: text(size: 15pt, fill: muted)[#n.n_rest restaurants with a price in #n.n_markets countries and territories, October 2026])[Michelin rates nearly 20,000 restaurants][
  #let most = n.ladder.first().value
  #grid(
    columns: (auto, 6.5cm, auto, auto),
    column-gutter: (0.6cm, 0.6cm, 0.8cm),
    row-gutter: 16pt,
    align: (right + horizon, left + horizon, right + horizon, left + horizon),
    ..n.ladder.enumerate().map(((i, x)) => (
      text(size: 22pt, weight: "bold", x.label),
      bar(x.value / most, width: 6.5cm, height: 30pt, color: award-fills.at(i), track-color: none),
      text(size: 24pt, weight: "bold", number-width: "tabular", x.count),
      text(size: 17pt, fill: muted, x.note),
    )).flatten(),
  )
  #note[When Michelin arrived in New York, the restaurants it reviewed improved their food and decor and invested in their wine lists (Gergaud et al., 2015).]
]

#statement("The claim")[
  #headline["We award MICHELIN Stars \ for the food on the plate"]
  #support[Style, comfort, and formality "have no bearing on the award", and neither do service style or the wine list.]
  #source[Michelin Guide (2025b), _What is a MICHELIN Star?_]
]

#slide("The puzzle")[Yet wine lists go with far more stars][
  #block(below: 16pt, kicker[Share holding a star])
  #bar-chart(
    ([With an interesting wine list], frac(f.wine.rate_with), blue, f.wine.rate_with + "%"),
    ([Without one], frac(f.wine.rate_without), muted, f.wine.rate_without + "%"),
  )
  #note[A gap of #f.wine.raw.slice(1) percentage points, among the #n.n_rest restaurants with a price.]
]

#statement("The puzzle")[
  #headline[Is it the wine list, or the price?]
  #support[Expensive restaurants differ in many ways, so we compare restaurants at the same price.]
]

#statement("The question")[
  #headline(long: true)[In the October 2026 Michelin Guide, is holding a star associated with the non-food features listed on a restaurant's page, when restaurants are compared within the same price tier and country?]
  #support[Null hypothesis: at the same price tier, country, and town size, a feature goes with no change in the chance of a star.]
]

#slide("The question")[The two views predict different results][
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.8cm,
    [
      #block(below: 16pt, kicker[If stars reward only the food])
      #text(size: size-body)[At the same price, no feature goes with stars, unless it comes with the kind of cooking that earns them.]
    ],
    [
      #block(below: 16pt, kicker[If stars reward luxury])
      #text(size: size-body)[At the same price, scenic settings and attentive service, such as a great view or valet parking, go with more stars.]
    ],
  )
]

// Part 2: why this topic.
#statement("Motivation")[
  #headline[A few years ago I discovered \ the Michelin Guide]
  #support[Its world of cooking has fascinated me ever since, and trying the world's best food is on my bucket list. So of all the topics I could study, I chose the guide itself.]
]

// Part 3: how the plan changed.
#slide("How the plan changed · Scope")[Professor Patel's feedback narrowed the plan][
  #numbers(
    (1fr, 1fr),
    head: (kicker[Proposal], kicker(color: teal)[Final project]),
    (big([24], color: muted), big([#n.n_features], color: teal)),
    (explain[predictors of five award levels and the Green Star], explain[non-food features and one outcome: holding a star]),
    gutter: 1.8cm,
  )
]

#slide("How the plan changed")[What we left out, and why][
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.8cm,
    row-gutter: (16pt, 26pt, 26pt),
    kicker[Data quality], kicker[Scope],
    limit[Green Star][the sustainability award: recorded in only #n.green_markets of #n.n_markets markets],
    limit[Inspectors' written reviews][Michelin's own editorial text],
    limit[Cuisine][label conventions differ by country],
    limit[Phone, website, payment rules][practical details, not dining features],
    limit[Pet policy][blank for #n.pet_blank% of restaurants],
    limit[Addresses and coordinates][we use country and town size instead],
  )
]

// Part 4: gaps and biases.
#slide("Limits · Sources of bias")[Four limits shape what we can conclude][
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.8cm,
    row-gutter: 34pt,
    limit[Selection bias][Only restaurants that inspectors recommend are listed.],
    limit[Non-response][#n.no_feature_pct% of pages (#n.no_feature_n) list no facilities.],
    limit[Observer bias][Michelin writes the pages: #n.listed_star facilities on starred pages, #n.listed_other on others.],
    limit[Measurement][The cooking is not recorded, so results are associations.],
  )
]

// Part 5: the dataset.
#slide("The data · A census", key: text(size: 15pt, fill: muted)[Michelin My Maps (Ng, 2026), 3 October 2026])[Each of #n.n_rest pages gives five variables][
  #ruled(
    columns: (auto, auto, 1fr),
    header: ([On the page], [Becomes], [Values]),
    [Award], [Outcome], [holds a star (one to three) or not: #n.star_share% do],
    [Facilities], [#n.n_features features], [yes-or-no tags, such as a terrace],
    [Price symbols], [Price tier], [1 "On a budget" to 4 "Spare no expense"],
    [Country], [Country], [#n.n_markets countries and territories],
    [City], [Town size], [restaurants listed in the same city: 1 to #n.town_max],
  )
  #note[Unit of analysis: a restaurant. Price tiers are relative to each market.]
]

#slide("The data · Features", key: text(size: 15pt, fill: muted)[Share of the #n.n_rest restaurants whose page lists each tag])[We test 11 of the 14 facility tags][
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.4cm,
    align: top,
    tag-column(("Setting", group-of("Setting")), ("Comfort and access", group-of("Comfort and access"))),
    tag-column(("Service", group-of("Service")), ("Drinks", group-of("Drinks"))),
  )
  #v(14pt)
  #kicker[Left out: listed by under 1%]
  #v(4pt)
  #text(size: 18pt, fill: muted, n.rare.map(x => box[#x.label #h(3pt) #x.share%]).join(h(0.8cm)))
]

// Part 6: exploratory results.
#slide("Exploration", gap: 28pt)[Stars rise steeply with price tier][
  #align(center, image("figures/award-mix.pdf", height: 10.4cm))
]

#slide("Exploration")[Valet parking looks like an advantage][
  #numbers(
    (1fr, 1fr),
    head: (kicker[Raw gap], kicker[Share in tier 4]),
    (big("+" + n.ovb_raw), big(n.t4_valet + "%")),
    (explain[percentage points more likely to hold a star than restaurants without it], explain[of valet restaurants are in tier 4, against #n.t4_other% of the rest]),
    gutter: 1.8cm,
  )
]

#let ovb-sym(s, color: muted) = text(size: 30pt, fill: color, s)
#let ovb-num(s, color: ink) = text(size: 44pt, weight: "bold", fill: color, top-edge: "cap-height", bottom-edge: "baseline", s)
#let ovb-word(s, color: muted) = text(size: 18pt, fill: color, s)
#slide("Exploration · Omitted variable bias")[The raw gap comes from price][
  // Fixed column widths: a bracket spanning flexible columns would stretch them unevenly.
  #align(center, grid(
    columns: (4.9cm, 1cm, 4.9cm, 1cm, 4.9cm, 1cm, 4.9cm),
    column-gutter: 0.25cm,
    row-gutter: (14pt, 22pt, 14pt),
    align: (x, y) => if y == 3 { center + top } else { center + bottom },
    [], [], [], [], grid.cell(colspan: 3, over-brace[omitted variable bias: #n.ovb_bias points]),
    // Symbols only above their numbers; the operators appear once, in the number row.
    ovb-sym($b$), [], ovb-sym($beta_"valet"$, color: teal), [], ovb-sym($beta_"tier 4"$), [], ovb-sym($delta$),
    ovb-num(n.ovb_raw), ovb-num[=], ovb-num(n.ovb_beta1, color: teal), ovb-num[+], ovb-num(n.ovb_beta2), ovb-num[×], ovb-num(n.ovb_delta),
    ovb-word[raw gap, \ in points], [], ovb-word(color: teal)[gap at \ the same tier], [], ovb-word[tier 4 gap, \ in points], [], ovb-word[tier 4 share gap: \ #n.t4_valet_prop − #n.t4_other_prop],
  ))
  #v(30pt)
  #align(center, text(size: size-note)[A straight-line comparison that holds only tier 4 fixed.])
]

#let rate(value, what) = stack(spacing: 12pt, big(value + "%", color: blue, size: 60pt), explain(what))
#slide("Exploration")[Stars also differ by country and town size][
  #grid(
    columns: (1fr, 5.6cm, 5.6cm),
    column-gutter: 1.2cm,
    row-gutter: 40pt,
    align: (left + horizon, left + top, left + top),
    text(size: size-body, weight: "bold")[Tier 4 restaurants \ holding a star], rate(n.tier4_usa, [in the USA]), rate(n.tier4_japan, [in Japan]),
    text(size: size-body, weight: "bold")[Restaurants \ holding a star], rate(n.star_village, [in towns with one listed restaurant]), rate(n.star_big_city, [in cities with 100 or more]),
  )
  #note[Features differ too: air conditioning is on #n.ac_japan% of pages in Japan, #n.ac_germany% in Germany.]
]

// Part 7: the model and the tests.
#slide("Method · Linear probability model")[Chances must stay between 0 and 1][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.2cm,
    align: horizon,
    logit-diagram,
    numbers((1fr,), (big(n.lpm_outside + "%", size: 120pt),), (explain[of restaurants get a chance below 0 or above 1],),
      head: (kicker[With a straight line],)),
  )
]

#let defs(..pairs) = grid(
  columns: (auto, 1fr, auto, 1fr),
  column-gutter: (0.5cm, 1.2cm, 0.5cm),
  row-gutter: 14pt,
  ..pairs.pos().map(p => (text(size: size-label, p.at(0)), text(size: size-label, p.at(1)))).flatten(),
)
#slide("Method · Logit model", gap: 24pt)[One model holds three variables fixed][
  #align(center, text(size: 27pt)[
    $ P(Y_i = 1) = Lambda(z_i) = e^(z_i) / (1 + e^(z_i)) $
    $ z_i = beta_0 + sum_(k=1)^11 beta_k X_(k i) + #text(fill: teal, $gamma T_i + lambda log_10 S_i + sum_c alpha_c D_(c i)$) $
  ])
  #v(20pt)
  // Pairs fill rows left to right: the outcome, feature, and curve on the left, the teal fixed terms on the right.
  #defs(
    ($Y_i$, [holds a star (1) or not (0)]),
    ($T_i$, text(fill: teal)[price tier, 1 to 4; weight $gamma$]),
    ($X_(k i)$, [lists feature $k$; weight $beta_k$]),
    ($S_i$, text(fill: teal)[town size, $log_10$; weight $lambda$]),
    ($Lambda$, [the S-curve, between 0 and 1]),
    ($D_(c i)$, text(fill: teal)[in country $c$; baseline $alpha_c$]),
  )
  #note[$i$: one restaurant. $beta_0$: the intercept, the baseline of the reference country.]
]

#slide("Method · Average change")[We report each feature's average change][
  #align(center, text(size: 28pt, $ A_k = 1/N sum_(i=1)^N [Lambda(z_i thin "with" thin X_(k i) = 1) - Lambda(z_i thin "with" thin X_(k i) = 0)] $))
  #v(22pt)
  #text(size: size-body)[Weights are not percentage points, so we predict each restaurant's chance of a star with the feature on and off, and average the gaps.]
]

#statement("Method · Standard errors")[
  #headline[Why test a census?]
  #support[We have every restaurant in the guide, so there is no sampling error. But each award involves luck, such as which nights the inspectors visited. A standard error measures how much our estimates would move if the awards were made again.]
]

// Restaurants (dots) grouped by country (circles): restaurants in one country share star meetings, listing habits, and food culture.
// An illustration only: the dot counts are not the real counts.
#let cluster-diagram = box(width: 372pt, height: 262pt, {
  let groups = (
    ("France", 70, 72, 58, 10), ("Japan", 200, 60, 46, 7), ("USA", 314, 94, 50, 8),
    ("Italy", 132, 192, 48, 8), ("Spain", 264, 202, 40, 5),
  )
  for (name, cx, cy, r, k) in groups {
    place(dx: (cx - r) * 1pt, dy: (cy - r) * 1pt, circle(radius: r * 1pt, fill: none, stroke: 1.4pt + muted))
    // Dots packed in a sunflower pattern: each turns by the golden angle and steps outward.
    for j in range(k) {
      let a = j * 2.39996
      let rr = (r - 14) * calc.sqrt((j + 0.5) / k)
      place(dx: (cx + rr * calc.cos(a) - 5) * 1pt, dy: (cy + rr * calc.sin(a) - 5) * 1pt,
        circle(radius: 5pt, fill: ink, stroke: none))
    }
    place(dx: (cx - 40) * 1pt, dy: (cy + r + 4) * 1pt, box(width: 80pt, align(center, text(size: 15pt, fill: muted, name))))
  }
})

#slide("Method · Independence assumption", gap: 1.2cm, key: text(size: 15pt, fill: muted)[Illustration: each dot a restaurant, each circle a country])[Restaurants in a country can move together][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.2cm,
    align: horizon,
    cluster-diagram,
    grid(
      row-gutter: 20pt,
      limit[Judged together][One meeting with the local editor sets each destination's stars #box[(Michelin Guide, 2025a)].],
      limit[Shared habits][Each country lists facilities in its own way and has its own food culture.],
      limit[No autocorrelation fails][Regression assumes unrelated errors; here they can be linked.],
    ),
  )
]

#slide("Method · Clustered standard errors")[So we count evidence by country][
  #numbers(
    (1fr, 1fr),
    head: (kicker[As #n.n_rest independent restaurants], kicker(color: teal)[As #n.n_clusters independent countries]),
    (big(n.wine_se_default, color: muted), big(n.wine_se, color: teal)),
    (explain[the wine list's standard error if every restaurant were independent], explain[the same standard error, allowing for links within each country]),
    gutter: 1.8cm,
  )
  #note[Restaurants in a country lean together, so they hold less separate evidence than their number suggests. Clustering widens #n.n_se_wider of the #n.n_features standard errors.]
]

#let teal-fill = rgb("#D6F2EF")
// The standard normal curve: where z lands by chance alone when a feature makes no difference.
// shade: both tails beyond this value; band: the region between two values, on both sides;
// cutoffs: (value, color, label) lines at plus and minus the value; marks: (z, color) dots on the
// axis, stacked when several; label: text at the upper left, with a leader line to the marks;
// off-right: a label for a value beyond the right edge.
#let bell(shade: none, shade-fill: hairline, band: none, cutoffs: (), marks: (), label: none,
  off-right: none, w: 400.0, h: 222.0) = {
  let lo = -4.2
  let hi = 4.2
  let pad = 4.0
  let base = h - 32.0
  let peak = 140.0
  let x(z) = pad + (z - lo) / (hi - lo) * (w - 2 * pad)
  let y(z) = base - peak * calc.exp(-z * z / 2)
  let pt(z) = (x(z) * 1pt, y(z) * 1pt)
  // The area under the curve between a and b.
  let area(a, b, fill) = {
    let zs = range(0, 41).map(i => a + i * (b - a) / 40)
    place(polygon(fill: fill, stroke: none, (x(a) * 1pt, base * 1pt), ..zs.map(pt), (x(b) * 1pt, base * 1pt)))
  }
  let tick(z, body, color, row: 0) = place(dx: (x(z) - 30) * 1pt, dy: (base + 7 + 18 * row) * 1pt,
    box(width: 60pt, align(center, text(size: 15pt, fill: color, body))))
  box(width: w * 1pt, height: h * 1pt, {
    if band != none {
      area(band.at(0), band.at(1), track)
      area(-band.at(1), -band.at(0), track)
    }
    if shade != none {
      area(shade, hi, shade-fill)
      area(lo, -shade, shade-fill)
    }
    let pts = range(0, 161).map(i => pt(lo + i * (hi - lo) / 160))
    place(curve(stroke: 2.4pt + ink, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
    place(line(start: (pad * 1pt, base * 1pt), end: ((w - pad) * 1pt, base * 1pt), stroke: 1pt + muted))
    tick(0, [0], muted)
    for (row, c) in cutoffs.enumerate() {
      let (value, color, name) = c
      for side in (-1, 1) {
        let xv = x(side * value)
        place(line(start: (xv * 1pt, (base - 64) * 1pt), end: (xv * 1pt, base * 1pt),
          stroke: (paint: color, thickness: 1.6pt, dash: (5pt, 4pt))))
        tick(side * value, if side < 0 [−#name] else [#name], color, row: row)
      }
    }
    for (i, m) in marks.enumerate() {
      let (z, color) = m
      place(dx: (x(z) - 6) * 1pt, dy: (base - 6 - 12 * i) * 1pt, circle(radius: 6pt, fill: color, stroke: 1.2pt + white))
    }
    if label != none {
      let lead = x(marks.first().at(0))
      place(line(start: (lead * 1pt, (base - 14 - 12 * (marks.len() - 1)) * 1pt), end: (lead * 1pt, (base - 72) * 1pt),
        stroke: 0.8pt + muted))
      place(dx: pad * 1pt, dy: (base - 130) * 1pt, box(width: 150pt, text(size: 15pt, label)))
    }
    if off-right != none {
      place(dx: (w - 104) * 1pt, dy: (base - 78) * 1pt, box(width: 100pt, align(right, text(size: 15pt, off-right))))
    }
  })
}

// One step of the test: a small heading and a short plain-words line.
#let test-step(head, body) = [#block(below: 8pt, kicker(head)) #text(size: 19pt, body)]

#slide("Method · Hypothesis test", gap: 24pt)[Would chance alone produce our result?][
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.0cm,
    align: horizon,
    bell(
      shade: n.z_five_value,
      cutoffs: ((n.z_five_value, muted, n.z_five),),
      marks: ((f.valet.z, muted),),
      label: [valet parking \ $z$ = #f.valet.z_text \ $p$ = #f.valet.p],
      off-right: [wine list \ $z$ = #f.wine.z_text #sym.arrow.r],
    ),
    grid(
      row-gutter: 24pt,
      test-step[Assume][$H_0$: the feature makes no difference, as a court assumes innocence.],
      test-step[Measure][$z$ = our estimate ÷ its standard error.],
      test-step[Ask][$p$: how often chance alone puts $z$ at least this far from 0.],
    ),
  )
  #note[If $H_0$ holds, $z$ roughly follows this bell curve, the standard normal: it lands beyond ±#n.z_five only 5% of the time.]
]

#slide("Method · Multiple testing")[Eleven tests risk a Type I error][
  #numbers(
    (1fr, 1fr, 1fr),
    head: (kicker[One test], kicker[All 11 tests], kicker[At least one error]),
    (big("95%", color: muted), big(n.none_type1 + "%", color: muted), big(n.any_type1 + "%")),
    (explain[chance one test avoids a Type I error, if the feature makes no difference],
      explain[$0.95^11$: the multiplication rule],
      explain[$1 - 0.57$: the complement rule]),
    gutter: 1.2cm,
  )
  #note[Type I error: calling a feature clear when it makes no difference. The tests are treated as independent.]
]

#slide("Method · Bonferroni correction")[A stricter bar keeps that risk at 5%][
  #grid(
    columns: (1fr, auto),
    column-gutter: 1.2cm,
    align: (left + horizon, right + horizon),
    [
      #block(below: 10pt, kicker(color: teal)[The bar for each test])
      #block(below: 14pt, text(size: 26pt, fill: teal, $0.05 \/ 11 =$))
      #block(below: 24pt, big(n.bonferroni, color: teal, size: 72pt))
      #block(below: 14pt, explain[Clear only if $p$ < #n.bonferroni, #box[that is $|z|$ > #n.z_bonferroni].])
      #explain[All 11 together: at most #box[$11 times 0.05 \/ 11 = 0.05$] #text(fill: muted)[(addition rule)].]
    ],
    bell(
      shade: n.z_bonferroni_value,
      shade-fill: teal-fill,
      band: (n.z_five_value, n.z_bonferroni_value),
      cutoffs: ((n.z_five_value, muted, n.z_five), (n.z_bonferroni_value, teal, n.z_bonferroni)),
      marks: ((f.view.z, muted), (f.valet.z, muted)),
      label: [view #h(3pt) $z$ = #f.view.z_text \ valet #h(3pt) $z$ = #f.valet.z_text],
      w: 360.0,
      h: 240.0,
    ),
  )
  #note[A great view and valet parking land between the bars: clear at the usual 5%, but not at ours.]
]

// Part 8: results.
#let key = text(size: 15pt, fill: muted)[
  #box(baseline: -1pt, circle(radius: 5pt, fill: blue, stroke: none)) clearly higher #h(14pt)
  #box(baseline: -1pt, circle(radius: 5pt, fill: coral, stroke: none)) clearly lower #h(14pt)
  #box(baseline: -1pt, circle(radius: 5pt, fill: muted, stroke: none)) not clear #h(14pt) bars: Bonferroni intervals]
#slide("Results", gap: 22pt, key: key)[At the same price, six differ clearly][
  #align(center, image("figures/differences.pdf", height: 10.6cm))
]

#slide("Results")[The wine-list gap shrinks but survives][
  #block(below: 16pt, kicker[Difference in the chance of a star, in percentage points])
  #bar-chart(
    ([Raw difference], frac(f.wine.raw.slice(1)), muted, f.wine.raw),
    ([At the same price #text(size: 17pt, fill: muted)[($p$ #p-text(f.wine.p))]], frac(f.wine.est.slice(1)), blue, f.wine.est),
  )
  #note[Michelin says restaurants serious about their food usually keep one (Michelin Guide, 2025b).]
]

#let change-kicker = block(below: 22pt, kicker[Average change in the chance of a star, in percentage points])
#slide("Results")[Comfort and access go with more stars][
  #change-kicker
  #numbers(
    (1fr, 1fr, 1fr),
    ("ac", "car_park", "wheelchair").map(k => big(f.at(k).est, color: blue)),
    ("ac", "car_park", "wheelchair").map(k => explain[#f.at(k).label \ #text(size: size-note, fill: muted)[$p$ #p-text(f.at(k).p)]]),
  )
  #note[In Paris, better surroundings also raised the chance of a star (Gergaud et al., 2007).]
]

#slide("Results")[A terrace and brunch go with fewer stars][
  #change-kicker
  #numbers(
    (1fr, 1fr),
    ("terrace", "brunch").map(k => big(f.at(k).est, color: coral)),
    ("terrace", "brunch").map(k => explain[#f.at(k).label \ #text(size: size-note, fill: muted)[raw difference #f.at(k).raw, $p$ #p-text(f.at(k).p)]]),
    gutter: 1.8cm,
  )
]

#slide("Results")[#cap(n.n_unclear_word) features show no clear difference][
  #ruled(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, right),
    header: ([Feature], [Raw difference], [At the same price], [$p$-value]),
    ..ordered.filter(x => not x.clear).map(x => (x.label, unclear(x.raw), text(weight: "bold", fill: muted, x.est), unclear(x.p))).flatten(),
  )
  #note[None clears our bar at the same price; their raw advantages came from comparing unlike restaurants.]
]

#slide("Results · Sanity check")[Holding price fixed shrinks all #n.n_shrunk gaps][
  #ruled(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, left),
    header: ([Feature], [Raw difference], [At the same price], [Verdict]),
    [Brunch], f.brunch.raw, lower(text(weight: "bold", f.brunch.est)), lower[clearly lower],
    [Terrace], f.terrace.raw, lower(text(weight: "bold", f.terrace.est)), lower[clearly lower],
    [Valet parking], f.valet.raw, unclear(text(weight: "bold", f.valet.est)), unclear[not clear],
    [Great view], f.view.raw, unclear(text(weight: "bold", f.view.est)), unclear[not clear],
  )
  #note[Brunch and terraces go with fewer stars before any model. The #n.n_flipped features that change sign are not clear, and starred pages list more facilities overall (#n.listed_star vs #n.listed_other).]
]

#slide("Results · Robustness", gap: 22pt)[Other choices keep all six directions][
  #ruled(
    columns: (1fr, auto, auto),
    align: (left, left, right),
    size: 21pt,
    pad: 0.27em,
    header: ([Alternative choice], [Largest change, in points], [Same direction]),
    ..n.checks.map(c => {
      let name = if c.name == "Probit instead of logit" { [Probit: a normal S-curve] } else { c.name }
      (name, [#text(weight: "bold", c.shift) #h(6pt) #text(fill: muted, cap(c.feature))], c.kept)
    }).flatten(),
  )
  #note[The wine list and brunch also stay clear under every choice. The other #n.n_sometimes_word miss the strict bar at least once.]
]

// Part 9: what the results can and cannot show, and the answer.
// One story per row: its name in bold and the wine-list version of it in plain words.
#let story(name, body) = (text(size: 21pt, weight: "bold", name), text(size: 21pt, body))
#slide("What it means · Correlation is not causation", gap: 30pt)[Only one story breaks Michelin's claim][
  #block(below: 22pt, kicker[Four stories for why wine lists go with stars at the same price])
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.1cm,
    row-gutter: 16pt,
    grid.cell(colspan: 2, kicker(color: ink)[Would break the claim]),
    ..story[Inspectors' taste][Inspectors like good wine lists and reward them.],
    grid.cell(colspan: 2, inset: (top: 14pt), kicker(color: ink)[Would fit the claim]),
    ..story[Ambitious kitchens][Serious kitchens keep good wine lists, Michelin says.],
    ..story[The star came first][After winning a star, a restaurant can expand its wine list.],
    ..story[Fuller pages][Michelin may describe starred restaurants more fully.],
  )
  #note[One snapshot of the guide cannot tell these stories apart.]
]

#statement("The answer")[
  #headline[Six of 11 features differ clearly, \ but not as luxury predicts]
  #support[At the same price, #box(higher[comfort, access, and wine lists]) go with more stars, #box(lower[terraces and brunch]) with fewer, and #box(unclear[a great view and valet parking]) lose their raw advantage.]
]

#slide("What it means · Limitations")[What it cannot show, and what comes next][
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.8cm,
    row-gutter: (16pt, 40pt, 16pt),
    kicker[Cannot show], [],
    limit[Whether features earn stars][One snapshot cannot order them, and the cooking is unrecorded.],
    limit[Price differences within a tier][The four price tiers are coarse.],
    kicker[Next steps], [],
    limit[Follow restaurants over time][Yearly guides would show whether features change before or after a star.],
    limit[Use menu prices][Actual prices would compare restaurants more finely than four tiers.],
  )
]

// Part 10: the lesson.
#statement("Reflection")[
  #headline[New tools for reading \ and doing research]
  #support[This course gave me, a computer science undergraduate, hypothesis tests, $p$-values, and a careful way of reasoning about evidence. With them I can read empirical papers more rationally, ask the right questions, and improve my own research.]
]

// Close.
#cover([Thank you], [Questions are welcome], details: true)

// Appendix: every step in detail, so any question can be answered from a slide.
// Each technical slide pairs the idea and the math (left) with the exact R code from report.Rmd
// and our numbers (right). R code is set in Lato: the deck uses no monospace.
#show raw: set text(font: "Lato")
#show raw.where(block: true): set text(size: 16pt)
#show raw.where(block: true): set par(leading: 0.34em)

// A small heading with its body under it.
#let part(head, body) = block(below: 18pt, {
  block(below: 8pt, kicker(head))
  body
})
#let words(body) = text(size: 18pt, body)
#let r-code(body) = part("In R", body)
// The idea and the math on the left, the R code and our numbers on the right.
#let tech(left-side, right-side) = grid(
  columns: (1.2fr, 1fr),
  column-gutter: 1.2cm,
  left-side, right-side,
)

// Contents: a page number (found from each slide's label) and a short name.
#let toc-item(lbl, name) = box(context [#text(weight: "bold", str(counter(page).at(lbl).first())) #h(3pt) #name])
#let toc-sep = h(26pt)
#let toc-row(section, ..items) = (
  text(size: 17pt, weight: "bold", fill: muted, section),
  items.pos().join(toc-sep),
)

#cover([Appendix], [Every step in detail: the idea, the math, and the R code], size: 44pt)

#slide("Appendix")[Contents][
  #set text(size: 19pt)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.0cm,
    row-gutter: 18pt,
    ..toc-row("A · Data", toc-item(<app-a1>)[Variables], toc-item(<app-a2>)[Summary statistics]),
    ..toc-row("B · Comparisons", toc-item(<app-b1>)[Omitted variable bias]),
    ..toc-row("C · The model", toc-item(<app-c1>)[Straight line], toc-item(<app-c2>)[Logit and likelihood],
      toc-item(<app-c3>)[Country baselines], toc-item(<app-c4>)[Price tier steps],
      toc-item(<app-c5>)[Average change], toc-item(<app-c6>)[Coefficients], toc-item(<app-c7>)[Assumptions]),
    ..toc-row("D · Tests", toc-item(<app-d1>)[Default errors], toc-item(<app-d2>)[Clustering: how],
      toc-item(<app-d3>)[Clustering: results], toc-item(<app-d4>)[The z test], toc-item(<app-d5>)[Bonferroni],
      toc-item(<app-d6>)[Intervals]),
    ..toc-row("E · Robustness", toc-item(<app-e1>)[Eight other choices], toc-item(<app-e2>)[Probit],
      toc-item(<app-e3>)[Ordered logit], toc-item(<app-e4>)[Results: model forms], toc-item(<app-e5>)[Results: data choices]),
    ..toc-row("F · Background", toc-item(<app-f1>)[Biases], toc-item(<app-f2>)[Software], toc-item(<app-f3>)[References]),
  )
]

// A. Data.
#slide("Appendix A · Data", gap: 22pt)[From web pages to variables][
  #metadata(none) <app-a1>
  #tech(
    [
      #part("Source")[#words[Every restaurant page on 3 October 2026 (Ng, 2026): #n.n_raw restaurants in #n.n_markets countries and territories, a census, pinned to version eb73b9b and checked with SHA-256.]]
      #part("Five steps")[#words[
        + Award to star: 1 for one to three stars, else 0.
        + Price symbols to tier 1 to 4; one restaurant without a price is dropped.
        + 14 facility tags to yes-or-no features; 11 are tested.
        + Town size: restaurants in the same city and country.
        + Small markets share one country baseline.
      ]]
    ],
    r-code[```
guide <- guide %>%
  group_by(country, city) %>%
  mutate(town_size = n()) %>% ungroup()
rest <- guide %>%
  filter(!is.na(price_tier)) %>%
  mutate(
    star = as.integer(award %in%
      c("1 Star", "2 Stars", "3 Stars")),
    log_town = log10(town_size))
rare_terms <- features[feature_share < 0.01]
```],
  )
]

#slide("Appendix A · Data", gap: 24pt)[Price tiers and town size (Table 1)][
  #metadata(none) <app-a2>
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.6cm,
    ruled(
      columns: (1fr, auto),
      align: (left, right),
      size: 18pt,
      header: ([Price tier], [Restaurants]),
      ..n.tiers.enumerate().map(((i, t)) => ([Tier #(i + 1)], t)).flatten(),
    ),
    ruled(
      columns: (1fr, auto),
      align: (left, right),
      size: 18pt,
      pad: 0.34em,
      header: ([Town size], [Value]),
      [Mean $mu$], n.town_mean,
      [Standard deviation $sigma$], n.town_sd,
      [Median], n.town_median,
      [Range], [#n.town_min to #n.town_max],
      [Skewness $g$], n.town_skew,
      [Skewness of $log_10$], n.log_town_skew,
    ),
  )
  #note[Population formulas, dividing by $N$ because the restaurants are the whole guide: $mu = 1/N sum x_i$, $sigma = sqrt(1/N sum (x_i - mu)^2)$, $g = 1/N sum (x_i - mu)^3 \/ sigma^3$. Town size is #box[right-skewed], so the model uses its $log_10$.]
]

// B. Comparisons.
#slide("Appendix B · Comparisons", gap: 22pt)[Omitted variable bias, step by step][
  #metadata(none) <app-b1>
  #tech(
    [
      #part("Idea")[#words[Valet parking is common in tier 4, and tier 4 holds most stars, so a raw comparison credits valet parking with part of tier 4’s advantage.]]
      #part("Math")[
        #set text(size: 18pt)
        With $Y$: star, $X$: valet parking, $Z$: tier 4,
        $ Y = beta_0 + beta_1 X + beta_2 Z + epsilon $
        The raw slope, using $"Cov"(X, epsilon) = 0$:
        $ b = "Cov"(X, Y) / "Var"(X) = beta_1 + beta_2 "Cov"(X, Z) / "Var"(X) = beta_1 + beta_2 delta $
      ]
    ],
    [
      #r-code[```
lm(star ~ facility_valet_parking,
   data = rest)
lm(star ~ facility_valet_parking + tier4,
   data = rest)
```]
      #part("Our numbers")[#words[$delta$, the tier 4 share with valet parking minus without: \ $#n.t4_valet_prop - #n.t4_other_prop = #n.ovb_delta$ \ $#n.ovb_raw = #n.ovb_beta1 + #n.ovb_beta2 times #n.ovb_delta$ points]]
    ],
  )
]

// C. The model.
#slide("Appendix C · The model", gap: 22pt)[A straight line fails for our chances][
  #metadata(none) <app-c1>
  #tech(
    [
      #part("Idea")[#words[A straight line, the linear probability model, suits a yes-or-no outcome only when chances are moderate. Ours run from #n.tier_rate.at(0)% in tier 1 to #n.tier_rate.at(3)% in tier 4.]]
      #part("Math")[
        #set text(size: 18pt)
        $ P(Y_i = 1) = beta_0 + sum_k beta_k X_(k i) + gamma T_i + dots.c $
        Fitted by least squares, nothing keeps its predictions between 0 and 1.
      ]
    ],
    [
      #r-code[```
# features: the 11 facility_* columns
lpm <- lm(star ~ features + price_tier +
  log_town + baseline, data = rest)
mean(fitted(lpm) < 0 | fitted(lpm) > 1)
```]
      #part("Our numbers")[#words[Predicted chances run from #n.lpm_min to #n.lpm_max, so #n.lpm_outside% are impossible.]]
    ],
  )
]

#slide("Appendix C · The model", gap: 22pt)[The logit, fitted by maximum likelihood][
  #metadata(none) <app-c2>
  #tech(
    [
      #part("Idea")[#words[The S-curve turns any weighted sum $z_i$ into a chance between 0 and 1. R chooses the weights that make the stars we observe most probable.]]
      #part("Math")[
        #set text(size: 18pt)
        $ p_i = P(Y_i = 1) = Lambda(z_i) = e^(z_i) / (1 + e^(z_i)) $
        $ log L = sum_(i=1)^N [Y_i log p_i + (1 - Y_i) log(1 - p_i)] $
        Starred restaurants add $log p_i$, the others #box($log(1 - p_i)$), and R maximizes the sum.
      ]
    ],
    [
      #r-code[```
main <- glm(star ~ features + price_tier +
  log_town + baseline, data = rest,
  family = binomial("logit"))
```]
      #part("Our numbers")[#words[#n.n_rest restaurants and #n.n_coef weights: an intercept, #n.n_features features, price tier, town size, and #n.n_dummies country baselines.]]
    ],
  )
]

#slide("Appendix C · The model", gap: 22pt)[Each country gets its own baseline][
  #metadata(none) <app-c3>
  #tech(
    [
      #part("Idea")[#words[Star rates differ by country (tier 4: #n.tier4_usa% in the USA, #n.tier4_japan% in Japan), so each country shifts the S-curve up or down, and features are compared within countries.]]
      #part("Math")[
        #set text(size: 18pt)
        $ z_i = beta_0 + dots.c + sum_(c=1)^(#n.n_dummies) alpha_c D_(c i) $
        $D_(c i) = 1$ if restaurant $i$ is in country $c$. #n.reference_baseline is the reference inside $beta_0$: all #n.n_groups dummies would sum to 1, copying the constant (perfect multicollinearity).
      ]
    ],
    [
      #r-code[```
market <- rest %>% group_by(country) %>%
  summarise(n = n(), stars = sum(star))
pooled <- market$country[market$n < 30 |
  market$stars == 0]
rest <- rest %>% mutate(baseline =
  factor(ifelse(country %in% pooled,
                "Other", country)))
```]
      #part("Pooled as Other")[#text(size: 17pt, n.pooled_markets.join(", "))]
    ],
  )
]

#slide("Appendix C · The model", gap: 22pt)[Nearly equal steps between price tiers][
  #metadata(none) <app-c4>
  #ruled(
    columns: (auto, auto),
    align: (left, right),
    header: ([Step, in Michelin's labels], [Step in $z_i$]),
    ["On a budget" to "A moderate spend"], n.tier_steps.at(0),
    ["A moderate spend" to "Special occasion"], n.tier_steps.at(1),
    ["Special occasion" to "Spare no expense"], n.tier_steps.at(2),
    table.hline(stroke: 0.5pt + hairline),
    [One number for every step (main model)], n.tier_coef.trim("+"),
  )
  #note[The steps come from a model with factor(price_tier) in place of price_tier. One number per step changes no average change by more than #n.tier_baseline_shift points.]
]

#slide("Appendix C · The model", gap: 22pt)[From weights to percentage points][
  #metadata(none) <app-c5>
  #tech(
    [
      #part("Idea")[#words[A weight shifts $z_i$, not the chance: the same shift moves the chance a lot mid-curve and hardly at all near 0 or 1. So we switch the feature on and off for every restaurant and average the change.]]
      #part("Math")[
        #set text(size: 18pt)
        $ A_k = 1/N sum_(i=1)^N [Lambda(z_i thin "with" thin X_(k i) = 1) - Lambda(z_i thin "with" thin X_(k i) = 0)] $
        $Lambda$ always rises, so each term has the sign of $beta_k$: testing $beta_k = 0$ tests $A_k = 0$.
      ]
    ],
    [
      #r-code[```
x <- model.matrix(main)
x1 <- x; x1[, f] <- 1    # feature on
x0 <- x; x0[, f] <- 0    # feature off
mean(plogis(x1 %*% beta) -
     plogis(x0 %*% beta))
```]
      #part("Our numbers")[#words[Wine list: $A_k$ = #f.wine.est points, the largest of the #n.n_features.]]
    ],
  )
]

#slide("Appendix C · The model", gap: 28pt)[Logit coefficients and tests][
  #metadata(none) <app-c6>
  #ruled(
    columns: (1fr, auto, auto, auto, auto),
    align: (left, right, right, right, center),
    size: 17pt,
    pad: 0.24em,
    header: ([Feature], [Coefficient], [Standard error], [$p$-value], [Clear]),
    ..ordered.map(x => (x.label, x.coef, x.se, x.p, if x.clear [Yes] else [No])).flatten(),
  )
  #note[Clustered standard errors. Also in the model: price tier #n.tier_coef per step ($p$ #p-text(n.tier_p)), town size #n.town_coef per tenfold rise ($p$ #p-text(n.town_p)), and #n.n_groups country baselines. Clear: $p$ < #n.bonferroni.]
]

#slide("Appendix C · The model", gap: 22pt)[Assumptions behind the logit model][
  #metadata(none) <app-c7>
  #ruled(
    columns: (1.1fr, 1fr, 1fr),
    size: 17pt,
    pad: 0.5em,
    lines: true,
    header: ([Assumption], [In our model], [What we do]),
    [Correct shape: the S-curve fits], [Not tested directly], [A probit curve gives the same results],
    [Independence (no autocorrelation)], [Fails within countries], [Clustered standard errors],
    [No perfect multicollinearity], [Holds once one country is left out], [Nothing needed],
    [Exogeneity: nothing left out moves with a feature and stars], [Fails: the cooking is unmeasured, and a star may change a restaurant], [Read every estimate as an association],
  )
  #note[Equal error variances and normal errors are linear-regression assumptions; a logit models the chance directly, and its tests rest on the central limit theorem.]
]

// D. Uncertainty and tests.
#slide("Appendix D · Tests", gap: 22pt)[Default errors assume independence][
  #metadata(none) <app-d1>
  #tech(
    [
      #part("Idea")[#words[A standard error asks how much an estimate would move if the awards were made again. R's default treats every restaurant as independent and reads the answer from how sharply the log-likelihood peaks: a sharp peak means a precise estimate.]]
      #part("Math")[
        #set text(size: 18pt)
        $ hat(V)_"default" = (X^T W X)^(-1), quad W = "diag"(hat(p)_i (1 - hat(p)_i)) $
        $X$ holds one row of variables per restaurant. Standard errors are the square roots of the diagonal of $hat(V)$.
      ]
    ],
    [
      #r-code[```
vcov(main)            # (X'WX)^-1
default_se <- sqrt(diag(vcov(main)))
```]
      #part("Our numbers")[#words[Wine list: default standard error #n.wine_se_default.]]
    ],
  )
]

#slide("Appendix D · Tests", gap: 22pt)[How we cluster standard errors][
  #metadata(none) <app-d2>
  #tech(
    [
      #part("Idea")[#words[Each restaurant leaves a surprise: its features times its residual. Clustering adds them within each country first; if a country's restaurants lean the same way, the surprises pile up instead of cancelling.]]
      #part("Math")[
        #set text(size: 18pt)
        $ g_c = sum_(i in c) x_i (Y_i - hat(p)_i) $
        $ hat(V)_"cluster" = a (X^T W X)^(-1) [sum_(c=1)^G g_c g_c^T] (X^T W X)^(-1) $
        with the small-sample factor $a = G\/(G - 1) dot (N - 1)\/(N - K)$.
      ]
    ],
    [
      #r-code[```
library(sandwich)
main_vcov <- vcovCL(main,
  cluster = rest$country, type = "HC1")
coef_se <- sqrt(diag(main_vcov))
```]
      #part("Our numbers")[#words[$G$ = #n.n_clusters countries, $N$ = #n.n_rest restaurants, $K$ = #n.n_coef weights, so #box[$a$ = #n.n_clusters\/#n.cluster_g1 × #n.cluster_n1\/#n.cluster_nk = #n.cluster_adj]. Rebuilt by hand, this reproduces R's standard errors to four decimals.]]
    ],
  )
]

#slide("Appendix D · Tests", gap: 24pt)[Clustering widens #n.n_se_wider of #n.n_features standard errors][
  #metadata(none) <app-d3>
  #ruled(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, right),
    size: 17pt,
    pad: 0.22em,
    header: ([Feature], [Default], [Clustered], [Ratio]),
    ..ordered.map(x => (x.label, x.se_default3, text(weight: "bold", x.se3), x.se_ratio)).flatten(),
  )
  #note[A ratio above 1 means restaurants in a country lean together. Our dataset has no field for Michelin's destinations, so country is the closest grouping.]
]

#slide("Appendix D · Tests", gap: 22pt)[The z test, worked through][
  #metadata(none) <app-d4>
  #tech(
    [
      #part("Idea")[#words[If a feature makes no difference ($H_0$: $beta_k = 0$), its estimate is 0 plus noise. Dividing by the standard error measures it in units of noise, and by the central limit theorem this $z$ roughly follows the standard normal.]]
      #part("Math")[
        #set text(size: 18pt)
        $ z = hat(beta)_k / "SE"(hat(beta)_k), quad p = P(|Z| >= |z|) = 2(1 - Phi(|z|)) $
      ]
    ],
    [
      #r-code[```
coef_p <- 2 * pnorm(
  -abs(coef(main) / coef_se))
```]
      #part("Valet parking")[#words[$z = #f.valet.coef4 div #f.valet.se4 = #f.valet.z2$ \ $p = 2(1 - Phi(#f.valet.z2.trim("−"))) = #f.valet.p3$ \ Below 0.05, but not below #n.bonferroni.]]
    ],
  )
]

#slide("Appendix D · Tests", gap: 22pt)[Bonferroni keeps all 11 tests at 5%][
  #metadata(none) <app-d5>
  #tech(
    [
      #part("Idea")[#words[A 5% test wrongly calls a feature clear 5% of the time when it makes no difference; across 11 tests, these risks add up.]]
      #part("Math")[
        #set text(size: 18pt)
        Independent tests (multiplication, complement):
        $ P("at least one Type I error") = 1 - 0.95^11 $
        Any tests (addition rule):
        $ P(A_1 "or" dots "or" A_11) <= sum_(k=1)^11 P(A_k) = 11 alpha $
      ]
    ],
    [
      #r-code[```
bonferroni <- 0.05 / length(main_terms)
z_bonferroni <- qnorm(1 - bonferroni / 2)
clear <- main_terms[
  coef_p[main_terms] < bonferroni]
```]
      #part("Our numbers")[#words[$1 - 0.95^11$ = #n.any_type1%. Setting $11 alpha = 0.05$ gives $alpha$ = #n.bonferroni and the cutoff $z^*$ = #n.z_bonferroni. #cap(n.n_clear_word) features are clear.]]
    ],
  )
]

#slide("Appendix D · Tests", gap: 22pt)[Intervals for the average changes][
  #metadata(none) <app-d6>
  #tech(
    [
      #part("Idea")[#words[A weight's Bonferroni interval is $hat(beta)_k plus.minus #n.z_bonferroni "SE"$. Recomputing the average change at its two ends gives the bars of the main result. Since $A_k$ rises with $beta_k$, a bar misses 0 exactly when $p$ < #n.bonferroni.]]
      #part("Math")[
        #set text(size: 18pt)
        $ [thin A_k (hat(beta)_k - #n.z_bonferroni "SE"), thick A_k (hat(beta)_k + #n.z_bonferroni "SE") thin] $
      ]
    ],
    [
      #r-code[```
change_at <- function(f, side) {
  b <- coef(main)
  b[f] <- b[f] + side * z_bonferroni *
    coef_se[f]
  average_change(main, f, beta = b)
}
```]
      #part("Our numbers")[#words[Wine list: #f.wine.lo to #f.wine.hi points. Counter dining: #f.counter.lo to #f.counter.hi, which includes 0.]]
    ],
  )
]

// E. Robustness: each other reasonable choice, why it is worth trying, how it is run, and its results.
#slide("Appendix E · Robustness", gap: 24pt)[Eight other choices, and how each is run][
  #metadata(none) <app-e1>
  #let why = (
    "Probit instead of logit": [another S-curve],
    "A baseline for each price tier": [steps may differ],
    "Without town size": [its $p$ is #n.town_p],
    "Without country baselines": [do baselines matter?],
    "With the three rare features": [all 14 tags],
    "Without empty facility lists": [non-response],
    "Tiers 3 and 4 only": [expensive restaurants],
    "Stars counted from 0 to 3": [the full ladder],
  )
  #let how = (
    "Probit instead of logit": text("family = binomial(\"probit\")"),
    "A baseline for each price tier": [#text("factor(price_tier)") for #text("price_tier")],
    "Without town size": [drop #text("log_town")],
    "Without country baselines": [drop #text("baseline")],
    "With the three rare features": [all 14 #text("facility_*") columns],
    "Without empty facility lists": text("data = rest[!no_feature_rows, ]"),
    "Tiers 3 and 4 only": text("data = filter(rest, price_tier >= 3)"),
    "Stars counted from 0 to 3": text("polr(stars ~ ..., method = \"logistic\")"),
  )
  #ruled(
    columns: (auto, auto, 1fr),
    align: (left, left, left),
    size: 17pt,
    pad: 0.32em,
    header: ([Alternative choice], [Why try it], [What changes in R]),
    ..n.checks.map(c => (c.name, text(fill: muted, why.at(c.name)), how.at(c.name))).flatten(),
  )
  #note[Each changes one choice and keeps the rest. Two change the model's form (probit, 0 to 3 stars); the others change a variable or the restaurants used.]
]

#slide("Appendix E · Robustness", gap: 22pt)[Probit: the normal curve's S-shape][
  #metadata(none) <app-e2>
  #tech(
    [
      #part("Idea")[#words[The probit replaces the logistic S-curve $Lambda$ with the normal one, $Phi$: the standard normal's cumulative probability. Same variables, same $z_i$; only the curve changes. Its weights sit on another scale, so we compare average changes.]]
      #part("Math")[
        #set text(size: 18pt)
        $ P(Y_i = 1) = Phi(z_i) = integral_(-infinity)^(z_i) 1/sqrt(2 pi) e^(-t^2 \/ 2) dif t $
        The average change uses $Phi$ in place of $Lambda$.
      ]
    ],
    [
      #r-code[```
probit <- glm(star ~ features + price_tier +
  log_town + baseline, data = rest,
  family = binomial("probit"))
average_change(probit)  # uses pnorm
```]
      #part("Our numbers")[#words[Largest change: #n.checks.at(0).shift points (#n.checks.at(0).feature). All #n.n_clear_word clear results keep their direction.]]
    ],
  )
]

#slide("Appendix E · Robustness", gap: 22pt)[Ordered logit: counting stars 0 to 3][
  #metadata(none) <app-e3>
  #tech(
    [
      #part("Idea")[#words[Instead of star or not, model the number of stars. One weighted sum pushes a restaurant up the ladder, and three cutpoints mark the steps. The same weights serve every step (proportional odds).]]
      #part("Math")[
        #set text(size: 18pt)
        $ P("stars"_i >= j) = Lambda(eta_i - zeta_j), quad j = 1, 2, 3, quad zeta_1 < zeta_2 < zeta_3 $
        $ eta_i = sum_k beta_k X_(k i) + gamma T_i + lambda log_10 S_i + sum_c alpha_c D_(c i) $
        No intercept: the cutpoints take its place. We compare the average change in $P("stars"_i >= 1)$.
      ]
    ],
    [
      #r-code[```
library(MASS)
ordered_fit <- polr(stars ~ features +
  price_tier + log_town + baseline,
  data = rest, method = "logistic")
# chance of at least one star
plogis(eta - ordered_fit$zeta[1])
```]
      #part("Our numbers")[#words[Largest change: valet parking, #f.valet.est to #f.valet.alt.ordered points. It is common at two- and three-star restaurants, and one weight must serve every step.]]
    ],
  )
]

// Results tables: each feature's average change under each choice, in percentage points.
#let alt-table(columns, header, cells) = ruled(
  columns: columns,
  align: (left,) + (right,) * (columns.len() - 1),
  size: 16pt,
  pad: 0.22em,
  header: header,
  ..cells,
)
#let main-cell(x) = {
  let c = if not x.clear { muted } else if x.est.starts-with("−") { coral } else { blue }
  text(weight: "bold", fill: c, x.est)
}
#let feature-cell(x) = if x.clear { text(weight: "bold", x.label) } else { x.label }

#slide("Appendix E · Robustness", gap: 22pt)[Results under other model forms][
  #metadata(none) <app-e4>
  #alt-table(
    (1fr, auto, auto, auto, auto),
    ([Feature], [Main logit], [Probit], [Baseline per tier], [0 to 3 stars]),
    ordered.map(x => (feature-cell(x), main-cell(x), x.alt.probit, x.alt.tier_dummies, x.alt.ordered)).flatten(),
  )
  #note[Average change in percentage points. Bold features are the #n.n_clear_word clear ones. Largest changes are computed before rounding.]
]

#slide("Appendix E · Robustness", gap: 22pt)[Results under other data choices][
  #metadata(none) <app-e5>
  #alt-table(
    (1fr, auto, auto, auto, auto, auto, auto, auto),
    ([Feature], [Main], [No town], [No country], [Rare tags], [No empty], [Main 3, 4], [Fit 3, 4]),
    ordered.map(x => (feature-cell(x), main-cell(x), x.alt.no_town, x.alt.no_country, x.alt.rare, x.alt.listed, x.top_main, x.alt.top)).flatten(),
  )
  #note[Main 3, 4: the main model averaged over tiers 3 and 4. Fit 3, 4: the model fit on those tiers alone. Without country baselines, brunch moves most: most brunch restaurants are in the USA, with fewer stars at every tier.]
]

// F. Background.
#slide("Appendix F · Background", gap: 22pt)[How each bias could move the results][
  #metadata(none) <app-f1>
  #ruled(
    columns: (auto, 1.3fr, 1fr),
    size: 17pt,
    pad: 0.5em,
    lines: true,
    header: ([Bias], [How it could move the results], [What limits it]),
    [Selection], [Recommending unstarred restaurants for a view would link views to fewer stars], [Michelin says it uses the same criteria (Koh, 2017); our data cannot check this],
    [Non-response], [Empty facility lists count as no features], [Dropping them moves no estimate over #n.no_feature_shift points],
    [Observer], [Fuller starred pages would inflate features that go with more stars], [It cannot produce features that go with fewer],
    [Confirmation and reporting], [Reading results to fit expectations], [Every feature, result, and alternative is shown],
  )
]

#slide("Appendix F · Background", gap: 22pt)[Every number reruns from the data][
  #metadata(none) <app-f2>
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.8cm,
    row-gutter: 30pt,
    limit[Data][Michelin My Maps, version eb73b9b, checked with SHA-256 and read with nanoparquet.],
    limit[Analysis][report.Rmd in R #n.r_version with #n.packages.filter(p => p.name in ("dplyr", "sandwich", "MASS", "ggplot2")).map(p => [#p.name #p.version]).join(", ").],
    limit[Checks][Every number is computed in the report, which stops rendering if a sentence stops being true.],
    limit[This deck][export.R reruns the report's code and writes every number and figure, compiled with Typst #sys.version.],
  )
]

// A web address that may break only after a slash in its path: "https://host" stays whole.
#let url(s) = {
  let parts = s.split("/")
  (box(parts.slice(0, 3).join("/")), ..parts.slice(3).map(p => box(p))).join([/#sym.zws])
}
#slide("Appendix F · Background", gap: 24pt)[References][
  #metadata(none) <app-f3>
  #set text(size: 15pt)
  #set par(hanging-indent: 1.2em, spacing: 0.55em)
  Gergaud, O., Montano Guzman, L., & Verardi, V. (2007). Stardust over Paris gastronomic restaurants. _Journal of Wine Economics_, _2_(1), 24--39. #url("https://doi.org/10.1017/S1931436100000274")

  Gergaud, O., Storchmann, K., & Verardi, V. (2015). Expert opinion and product quality: Evidence from New York City restaurants. _Economic Inquiry_, _53_(2), 812--835. #url("https://doi.org/10.1111/ecin.12178")

  Koh, M. (2017, September 19). _What it means to be a Michelin-recommended restaurant_. Michelin Guide. #url("https://guide.michelin.com/en/article/features/what-it-means-to-be-a-michelin-recommended-restaurant")

  Michelin Guide. (n.d.-a). _About the MICHELIN Guide_. #url("https://guide.michelin.com/en/about-us")

  Michelin Guide. (n.d.-b). _MICHELIN restaurants_. Retrieved November 17, 2026, from #url("https://guide.michelin.com/en/restaurants")

  Michelin Guide. (n.d.-c). _To the stars and beyond_. #url("https://guide.michelin.com/is/en/to-the-stars-and-beyond")

  Michelin Guide. (2025a, June 25). _Everything you want to know about the MICHELIN Guide inspectors_. #url("https://guide.michelin.com/us/en/article/features/everything-you-want-to-know-about-the-michelin-guide-inspectors")

  Michelin Guide. (2025b, November 12). _What is a MICHELIN Star?_ #url("https://guide.michelin.com/en/article/features/what-is-a-michelin-star")

  Ng, J. (2026). _Michelin My Maps_ (Version eb73b9b) \[Data set\]. GitHub. #url("https://github.com/ngshiheng/michelin-my-maps")
]
