// ============================================================
// PSIR 2026-2027: Sobre scientific-article style
// "Too Big to Handshake: Post-Quantum Signatures and the
//  Scalability Limits of the WebPKI"
//
// This file holds ONLY the visual identity + helpers + the
// `psir-style` wrapper. The article body lives entirely in
// `article.typ`; the cover page lives in `cover.typ`.
// ============================================================

// -----------------------------------------------------------
// PALETTE
// -----------------------------------------------------------
#let Ink      = rgb("#1A1A1A")
#let Accent   = rgb("#1F3A5F") // deep blue
#let Accent2  = rgb("#41648C")
#let AccentBg = rgb("#EEF3FA")
#let Rule     = rgb("#C3CEDA")
#let Muted    = rgb("#5C6570")
#let BoxBg    = rgb("#F6F8FB")
#let WarnBg   = rgb("#FBF1EC")

// -----------------------------------------------------------
// FONT FAMILIES (bundled with Typst 0.14)
// -----------------------------------------------------------
#let body-font = "New Computer Modern"
#let mono-font = "DejaVu Sans Mono"

// -----------------------------------------------------------
// SMALL DIAGRAM HELPERS (used by the figures in article.typ)
// -----------------------------------------------------------

// A rounded node/box used in the schematic figures.
#let fbox(body, fill: AccentBg, stroke: Rule, size: 8pt, width: 100%) = block(
  width: width,
  fill: fill,
  stroke: 0.5pt + stroke,
  radius: 2pt,
  inset: (x: 6pt, y: 4pt),
  align(center, text(size: size, body)),
)

// A downward connector with an optional label.
#let vdown(lbl: none, size: 12pt) = block(width: 100%, {
  align(center, text(size: size, fill: Accent2)[↓])
  if lbl != none {
    align(center, text(size: 6.5pt, fill: Muted)[#lbl])
  }
})

// A criticality dot for the trade-off scatter (Fig. 5).
#let dot(x, y, lbl: none) = place(
  dx: x, dy: y,
  circle(radius: 2.6pt, fill: Accent)
)

// -----------------------------------------------------------
// THE STYLE WRAPPER
// Apply once with `#show: psir-style` (idempotent: safe if a
// child file also applies it).
// -----------------------------------------------------------
#let psir-style(body) = {
  // ----- page -----
  set page(
    paper: "a4",
    margin: (x: 2.1cm, top: 2.1cm, bottom: 2.3cm),
    numbering: "1",
    number-align: center,
    header: none,
    footer: none,
  )

  // ----- text & paragraphs -----
  set text(font: body-font, size: 9.5pt, fill: Ink, lang: "en")
  set par(
    justify: true,
    leading: 0.62em,
    spacing: 0.78em,
    first-line-indent: 0pt,
  )

  // ----- headings: IEEE-style numbering I / I.A / I.A.1 -----
  set heading(numbering: "I.A.1.")

  show heading.where(level: 1): it => block(
    above: 1.15em,
    below: 0.45em,
    text(size: 12pt, weight: "bold", fill: Accent)[
      #context counter(heading).display(it.numbering)
      #h(0.4em)
      #it.body
    ],
  )

  show heading.where(level: 2): it => block(
    above: 0.85em,
    below: 0.30em,
    text(size: 10.2pt, weight: "bold", fill: Accent2)[
      #context counter(heading).display(it.numbering)
      #h(0.35em)
      #it.body
    ],
  )

  show heading.where(level: 3): it => block(
    above: 0.65em,
    below: 0.22em,
    text(size: 9.5pt, weight: "bold", style: "italic", fill: Ink)[
      #context counter(heading).display(it.numbering)
      #h(0.3em)
      #it.body
    ],
  )

  // ----- lists -----
  set list(
    indent: 1.1em,
    spacing: 0.35em,
    marker: text(fill: Accent2, sym.bullet),
  )
  set enum(
    indent: 1.5em,
    spacing: 0.35em,
    numbering: n => text(fill: Accent2, weight: "bold")[#n.],
  )

  // ----- citations -----
  set cite(style: "ieee")

  // ----- figures & captions -----
  set figure(gap: 0.55em)
  show figure.caption: set text(size: 7.9pt, fill: Muted)
  show figure.where(kind: table): set figure.caption(position: top)

  // ----- tables: emphasise the header row -----
  show table.cell.where(y: 0): it => {
    set text(weight: "bold", size: 8pt, fill: Accent)
    table.cell(it, fill: AccentBg, inset: (x: 5pt, y: 4pt))
  }

  // ----- hyperlinks -----
  show link: it => underline(stroke: 0.4pt + Accent2, text(fill: Accent2, it))

  // ----- math -----
  show math.equation: set text(font: body-font)

  body
}
