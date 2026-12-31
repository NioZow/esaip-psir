// ESAIP PSIR article layout: a measured reproduction of docs/PSIR_Template_2026.docx.
// Build with: typst compile --font-path assets main.typ out.pdf
//
// All dimensions come straight from the Word file. Word stores lengths in
// twips (1/20 pt), so a value such as `7.1pt` below is "142 twips" in the docx.
//
//   page        A4, margins 1417 tw (25 mm) on every side, header at 708 tw
//   columns     2 columns, 708 tw (12.5 mm) gutter
//   body        Calibri 9 pt, justified, first-line indent 142 tw,
//               line spacing 1.05 ("Text" style: line=252), no paragraph gaps
//   headings    H1 bold small caps 9 pt, 12 pt before / 4 pt after
//               H2 italic 9 pt, 6 pt before / 3 pt after
//               H3 italic 9 pt
//   captions    8 pt; "Fig. 1." bold under figures; "Table 1" bold above tables
//   references  8 pt, "[n]" labels with a 360 tw hanging indent
//
// Word sizes a single-spaced line from the font's Windows metrics
// (Calibri: ascent 1950/2048 em, descent 550/2048 em = 1.2207 em). The text
// edges below reproduce that line box exactly, so line pitch, paragraph
// placement and table row heights match the template rather than overlap.

// Carlito (assets/) is metric-compatible with Calibri, the template font.
#let body-font = "Carlito"
#let math-font = "New Computer Modern Math"
#let mono-font = "DejaVu Sans Mono"
#let Rule = black

// ---------------------------------------------------------------------------
// Template metrics
// ---------------------------------------------------------------------------
#let margin = 70.85pt // 1417 tw
#let header-top = 35.4pt // 708 tw, distance from the page edge to the header
#let col-gap = 35.4pt // 708 tw
#let indent = 7.1pt // 142 tw, first-line indent of body paragraphs
#let cell-pad = 5.4pt // 108 tw, default left/right cell margin
#let asc = 1950 / 2048 // Calibri winAscent (em)
#let desc = 550 / 2048 // Calibri winDescent (em)
#let line-em = asc + desc // single line height (em)
#let text-leading = 0.05 * line-em * 1em // "multiple 1.05" extra leading

// Height of one empty single-spaced line at `size` (an empty Word paragraph).
#let blank(size) = v(line-em * size, weak: false)

// Word fakes small caps: capitals stay, lower-case letters become capitals
// at 80 % of the size.
#let fake-smallcaps(body) = {
  show regex("\p{Ll}+"): it => text(size: 0.8em, upper(it.text))
  body
}

// Template table rules: 0.5 pt single lines, and "double" lines (two 0.5 pt
// strokes with a 0.5 pt gap).
#let single-rule = line(length: 100%, stroke: 0.5pt + black)
#let double-rule = block(width: 100%, height: 1.5pt, spacing: 0pt, {
  place(top, line(length: 100%, stroke: 0.5pt + black))
  place(bottom, line(length: 100%, stroke: 0.5pt + black))
})

// Cell alignment for template tables: every cell, header included, uses its
// column's horizontal alignment (left by default), so each column name lines
// up with the values under it; all cells are centred vertically.
#let table-align(..cols) = (x, y) => cols.pos().at(x, default: left) + horizon

// ---------------------------------------------------------------------------
// Schematic-figure helpers used by article.typ
// ---------------------------------------------------------------------------

// Rectangular node used by the schematic figures.
#let fbox(body, fill: white, stroke: black, size: 8pt, width: 100%) = block(
  width: width,
  fill: fill,
  stroke: 0.5pt + stroke,
  inset: (x: 6pt, y: 4pt),
  align(center, text(size: size, fill: black, body)),
)

// Downward connector with an optional label.
#let vdown(lbl: none, size: 12pt) = block(width: 100%, {
  align(center, text(size: size, fill: black)[↓])
  if lbl != none {
    align(center, text(size: 6.5pt, fill: black)[#lbl])
  }
})

// Criticality marker retained for compatibility with the article helpers.
#let dot(x, y, lbl: none) = place(
  dx: x,
  dy: y,
  circle(radius: 2.6pt, fill: black),
)

// ---------------------------------------------------------------------------
// Running headers (docx header1/2/3)
// ---------------------------------------------------------------------------

// Page 1 (header2.xml): a borderless table, bottom rule only, indented 38 tw,
// with cell widths 2125 / 5651 / 1474 tw and every cell centred vertically.
// The row is as tall as the middle cell: 6 pt space + two 14 pt lines.
#let banner() = {
  let w = (106.25pt, 282.55pt, 73.7pt)
  let x0 = 1.9pt - cell-pad // table edge relative to the left margin
  let row-h = 6pt + 2 * line-em * 14pt
  // Logo paragraph: the 34.15 pt picture sits on the baseline of an 11 pt
  // line, so the line box is the picture plus the Calibri descent.
  let logo-line = 34.15pt + desc * 11pt
  place(top + left, dx: x0, dy: header-top, block(
    width: w.sum(),
    height: row-h,
    stroke: (bottom: 0.5pt + black),
    {
      place(
        top + left,
        dx: cell-pad,
        dy: (row-h - logo-line) / 2,
        image("assets/esaip-logo.png", width: 95.55pt, height: 34.15pt),
      )
      place(top + left, dx: w.at(0) + cell-pad, dy: 6pt, box(
        width: w.at(1) - 2 * cell-pad,
        align(center, text(size: 14pt, weight: "bold")[
          Projet Scientifique d’Initiation à la Recherche\ (PSIR)
        ]),
      ))
      place(
        top + left,
        dx: w.at(0) + w.at(1) + cell-pad,
        dy: (row-h - line-em * 11pt) / 2,
        box(width: w.at(2) - 2 * cell-pad, align(center, text(size: 11pt)[CERADE])),
      )
    },
  ))
}

// Pages 2+ (header1.xml on even pages, header3.xml on odd pages): one 9 pt
// line in the "header" paragraph style, which keeps the 142 tw first-line
// indent; the author name is italic.
#let small-header(short-authors, odd: false) = context {
  let num = text(size: 9pt, counter(page).display("1"))
  let who = text(size: 9pt, style: "italic", short-authors)
  place(top + left, dy: header-top, block(width: 100%, {
    h(indent)
    if odd { num } else { who }
    h(1fr)
    if odd { who } else { num }
  }))
}

// ---------------------------------------------------------------------------
// Document style
// ---------------------------------------------------------------------------
#let psir-style(body, short-authors: [A. Author et al.]) = {
  set page(
    paper: "a4",
    margin: margin,
    // The header area spans the whole top margin; the header content is
    // positioned absolutely from the page edge, like Word's header distance.
    header-ascent: 0pt,
    header: context {
      let p = here().page()
      block(height: margin, width: 100%, {
        if p == 1 { banner() } else { small-header(short-authors, odd: calc.odd(p)) }
      })
    },
    footer: none,
  )
  set text(
    font: body-font,
    size: 9pt,
    fill: black,
    lang: "en",
    ligatures: false, // Word does not apply ligatures by default
    hyphenate: false, // Word does not hyphenate by default
    overhang: false, // nor hang punctuation into the margin
    top-edge: asc * 1em,
    bottom-edge: -desc * 1em,
  )
  set par(
    justify: true,
    leading: text-leading,
    spacing: text-leading,
    first-line-indent: (amount: indent, all: true),
  )

  // Headings ("Titre 1/2/3"). The numbers are typed as "1. ", "2.1. " and
  // "2.4.1. " in the template.
  set heading(numbering: "1.1.1.")
  let heading-text(it) = {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      [ ]
    }
    it.body
  }
  show heading: it => {
    set par(first-line-indent: 0pt, justify: false)
    set text(size: 9pt, weight: "regular")
    it
  }
  show heading.where(level: 1): it => block(
    above: 12pt,
    below: 4pt,
    sticky: true,
    text(size: 9pt, weight: "bold", style: "normal", fake-smallcaps(heading-text(it))),
  )
  show heading.where(level: 2): it => block(
    above: 6pt,
    below: 3pt,
    sticky: true,
    text(size: 9pt, style: "italic", weight: "regular", heading-text(it)),
  )
  // "Titre 3" has no spacing of its own; the template always precedes it
  // with one empty "Text" paragraph.
  show heading.where(level: 3): it => block(
    above: line-em * 1.05 * 9pt,
    below: text-leading,
    sticky: true,
    text(size: 9pt, style: "italic", weight: "regular", heading-text(it)),
  )

  // Lists: the template types "- " at the start of an ordinary indented
  // paragraph, with no hanging indent. Numbered lists follow the same form.
  show list: it => {
    parbreak()
    for item in it.children {
      [#"-" #item.body]
      parbreak()
    }
  }
  show enum: it => {
    parbreak()
    let n = if it.start == auto { 1 } else { it.start }
    for item in it.children {
      if item.number not in (none, auto) { n = item.number }
      [#n. #item.body]
      parbreak()
      n += 1
    }
  }

  // Footnotes ("footnote text" style: 8 pt, 202 tw first-line indent).
  // The body section numbers footnotes with lower-case letters.
  set footnote(numbering: "a")
  set footnote.entry(
    separator: line(length: 144pt, stroke: 0.5pt + black),
    clearance: 8pt,
    gap: 0pt,
    indent: 0pt,
  )
  show footnote.entry: it => {
    set text(size: 8pt)
    set par(first-line-indent: 0pt, leading: 0pt, justify: true)
    let note = it.note
    if note.numbering == "*" {
      // The contact note: its mark is a blank, the text itself starts "*".
      [#h(10.1pt)#h(0.525em) #note.body]
    } else {
      let n = numbering(note.numbering, ..counter(footnote).at(note.location()))
      [#h(10.1pt)#super(n) #note.body]
    }
  }

  // Citations and bibliography ("References" style: 8 pt, [n] labels).
  set cite(style: "ieee")
  show bibliography: it => {
    set text(size: 8pt)
    set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt, justify: true)
    it
  }

  // Figures. Image captions go below ("Fig. 1." in bold, two spaces, 8 pt
  // justified text); table titles go above on two lines ("Table 1" in bold,
  // then the title).
  set figure(gap: 0pt)
  // Floating figures keep one empty "Text" line from the body text.
  set place(clearance: line-em * 1.05 * 9pt)
  show figure: set block(above: line-em * 1.05 * 9pt, below: line-em * 1.05 * 9pt)
  set figure.caption(separator: none)
  show figure.where(kind: image): set figure(supplement: "Fig.", numbering: "1.")
  // Text drawn inside figures (schematics, tables) is not body text.
  show figure: set par(justify: false, first-line-indent: 0pt)
  show figure.where(kind: table): set figure(supplement: "Table", numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => context {
    set text(size: 8pt)
    set par(first-line-indent: 0pt, leading: 0pt, justify: true)
    let number = it.counter.display(it.numbering)
    if it.kind == table {
      align(left)[*#it.supplement #number*\ #it.body]
    } else {
      block(width: 100%, align(left)[*#it.supplement #number*#h(2 * 0.226em)#it.body])
    }
  }
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure {
      let number = el.counter.at(el.location()).first()
      link(el.location())[#el.supplement #number]
    } else {
      it
    }
  }

  // Tables (inside table figures only; the ARTICLE INFO table is separate):
  // 7 pt, no vertical lines, a double rule above the header row, a single
  // rule under it and a double rule under the last row. Column names follow
  // their column's alignment; every cell is centred vertically.
  show figure.where(kind: table): set table(
    stroke: (x, y) => if y == 0 { (bottom: 0.5pt + black) } else { none },
    inset: (x: cell-pad, y: 0.5pt),
    align: table-align(),
  )
  show figure.where(kind: table): it => {
    show table: t => {
      set text(size: 7pt)
      set par(first-line-indent: 0pt, leading: 0pt, justify: false)
      stack(dir: ttb, double-rule, block(spacing: 0pt, t), double-rule)
    }
    it
  }

  // Hyperlinks ("Hyperlink" style: blue, underlined). Internal references
  // and citations keep the text colour.
  show link: it => {
    if type(it.dest) == str {
      underline(stroke: 0.5pt + rgb("#0000FF"), offset: 1.5pt, text(fill: rgb("#0000FF"), it))
    } else {
      it
    }
  }

  show math.equation: set text(font: math-font)
  show raw: set text(font: mono-font, size: 8pt)

  body
}

// ---------------------------------------------------------------------------
// Front matter (page 1, single column), as laid out in the template
// ---------------------------------------------------------------------------
#let psir-front(
  title: [],
  authors: [],
  contact: "",
  affiliation: [],
  history: (),
  keywords: (),
  abstract: [],
) = {
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)

  // The page-1 banner is taller than the 25 mm top margin, so in Word the
  // body starts below it: header top + row + 0.5 pt rule + one empty 12 pt
  // line.
  v(header-top + 6pt + 2 * line-em * 14pt + 0.5pt + line-em * 12pt - margin, weak: false)

  par(justify: true, text(size: 20pt, title))
  blank(12pt)
  par(text(size: 12pt)[#authors#footnote(numbering: "*")[#"*"Contact : #contact]])
  blank(8pt)
  par(text(size: 8pt, style: "italic", affiliation))
  blank(8pt)
  blank(9pt)

  // ARTICLE INFO / ABSTRACT table: cell widths 2518 / 284 / 6486 tw, text
  // flush with the margin (the cells' 108 tw padding hangs outside it).
  let rule = 0.5pt + black
  move(dx: -cell-pad, table(
    columns: (125.9pt, 14.2pt, 324.3pt),
    // Word adds each 0.5 pt horizontal border to the row height.
    inset: (x: cell-pad, top: 0pt, bottom: 0.5pt),
    stroke: none,
    align: left + top,
    table.cell(stroke: (bottom: rule), text(size: 9pt)[ARTICLE INFO]),
    [],
    table.cell(stroke: (bottom: rule), pad(left: 1.65pt, text(size: 9pt)[ABSTRACT (200 words)])),

    table.cell(stroke: (top: rule, bottom: rule), {
      set text(size: 8pt)
      emph[Article history:]
      for h in history { linebreak(); h }
      blank(8pt)
    }),
    [],
    table.cell(rowspan: 2, stroke: (top: rule, bottom: rule), {
      set text(size: 8pt)
      set par(justify: true, first-line-indent: (amount: 8.75pt, all: true))
      abstract
      blank(8pt)
    }),

    table.cell(stroke: (top: rule, bottom: rule), {
      set text(size: 8pt)
      emph[Keywords:]
      for k in keywords { linebreak(); k }
    }),
    [],
  ))

  // The table is followed by an empty "No Spacing" paragraph and by the
  // empty "Titre 1" paragraph that carries the continuous section break
  // (12 pt before, 4 pt after); the first heading then adds its own 12 pt.
  blank(9pt)
  v(12pt + line-em * 9pt + 4pt + 12pt, weak: false)

  // Only the contact note uses "*"; the body numbers footnotes from "a".
  counter(footnote).update(0)
}

// The article body: two columns with a 708 tw gutter.
#let article-body(body) = {
  show: columns.with(2, gutter: col-gap)
  body
}

// Unnumbered section head ("Reference Head" style: "Titre 1" without number).
#let ref-head(t) = heading(level: 1, numbering: none, outlined: false, t)
