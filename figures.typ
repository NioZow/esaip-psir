// Diagrams for article.typ, drawn with plain Typst shapes in the template's
// black-and-white style. Column-width figures are sized for one 209 pt column.
#import "style.typ": *

// Shared drawing helpers ---------------------------------------------------

#let shade = luma(225) // grey used to highlight the elements that matter
#let thin = 0.5pt + black

// Place `body` with its top-left corner at (x, y) inside a drawing block.
#let at(x, y, body) = place(top + left, dx: x, dy: y, body)

// A labelled node: a box of a fixed size with centred text.
#let node(x, y, w, h, body, fill: white, stroke: thin, size: 7pt) = at(x, y, box(
  width: w,
  height: h,
  fill: fill,
  stroke: stroke,
  align(center + horizon, text(size: size, body)),
))

// Axis-aligned arrows: a line ending in a filled triangle.
#let head = 4pt
#let arrow-right(x0, x1, y, stroke: 0.6pt + black) = {
  at(x0, y, line(length: x1 - x0 - head, stroke: stroke))
  at(x1 - head, y - head / 2, polygon(fill: black, (0pt, 0pt), (head, head / 2), (0pt, head)))
}
#let arrow-left(x0, x1, y, stroke: 0.6pt + black) = {
  at(x1 + head, y, line(length: x0 - x1 - head, stroke: stroke))
  at(x1, y - head / 2, polygon(fill: black, (head, 0pt), (0pt, head / 2), (head, head)))
}
#let arrow-down(x, y0, y1, stroke: 0.6pt + black) = {
  at(x, y0, line(angle: 90deg, length: y1 - y0 - head, stroke: stroke))
  at(x - head / 2, y1 - head, polygon(fill: black, (0pt, 0pt), (head, 0pt), (head / 2, head)))
}

// Small annotation text.
#let note(x, y, w, body, align-to: left) = at(x, y, box(
  width: w,
  align(align-to, text(size: 6.5pt, body)),
))

#let fig-text(body) = {
  set text(size: 7pt)
  set par(justify: false, first-line-indent: 0pt, leading: 0pt)
  show raw: set text(size: 6.5pt)
  body
}

// 1. TLS 1.3 handshake as a message-sequence diagram (two columns wide) ------
#let hs-diagram = {
  let row = 15pt // vertical distance between messages
  let top-y = 30pt // first message line
  let msgs = (
    (true, [`ClientHello`: key shares, `signature_algorithms`], false),
    (false, [`ServerHello`: key share], false),
    (false, [`EncryptedExtensions`], false),
    (false, [`Certificate`: leaf + intermediate certificate (root omitted)], true),
    (false, [`CertificateVerify`: signature with the leaf private key], true),
    (false, [`Finished`], false),
    (true, [`Finished`], false),
  )
  let xl = 12% // client lifeline
  let span = 76% // distance between the lifelines
  let last-y = top-y + (msgs.len() - 1) * row
  let height = last-y + 10pt // lifelines stop 4 pt below the last message
  show raw: set text(size: 7pt)
  set text(size: 7.5pt)
  set par(justify: false, first-line-indent: 0pt)
  block(width: 100%, height: height, {
    for (x, name) in ((xl, [Client]), (xl + span, [Server])) {
      at(x - 10%, 0pt, box(
        width: 20%,
        stroke: thin,
        inset: (y: 3pt),
        align(center, text(size: 8pt, weight: "bold", name)),
      ))
      at(x, 13pt, line(angle: 90deg, length: last-y + 4pt - 13pt, stroke: thin))
    }
    for (i, (to-server, label, hl)) in msgs.enumerate() {
      let y = top-y + i * row
      if hl { at(xl, y - row + 3pt, rect(width: span, height: row, fill: shade, stroke: none)) }
      let w = if hl { 1.2pt } else { 0.6pt }
      at(xl, y, line(length: span, stroke: w + black))
      if to-server {
        at(xl + span - 5pt, y - 2.5pt, polygon(fill: black, (0pt, 0pt), (5pt, 2.5pt), (0pt, 5pt)))
      } else {
        at(xl, y - 2.5pt, polygon(fill: black, (5pt, 0pt), (0pt, 2.5pt), (5pt, 5pt)))
      }
      at(xl, y - 10pt, box(width: span, align(center, if hl { strong(label) } else { label })))
    }
  })
}

// 2. The certificate chain of the analytical model (one column) -------------
// Keys sit in the left column and signatures in the right one, so the
// "2 keys + 3 signatures" payload can be read off the figure.
#let chain-diagram = fig-text({
  let slot(what, size, fill: white) = box(
    width: 100%,
    fill: fill,
    stroke: thin,
    inset: (x: 3pt, y: 2.5pt),
    [#what #h(1fr) *#size*],
  )
  let key = slot[public key][1,952 B]
  let sig(by) = slot(fill: shade)[signature by #by][3,309 B]
  let cert(title, left-slot, right-slot, stroke: thin) = block(
    width: 100%,
    stroke: stroke,
    inset: 3pt,
    spacing: 0pt,
    {
      text(weight: "bold", title)
      v(2.5pt)
      grid(columns: (1fr, 1.45fr), column-gutter: 3pt, left-slot, right-slot)
    },
  )
  // Down arrow between two boxes, with a label beside it.
  let link(label) = block(width: 100%, height: 13pt, spacing: 0pt, {
    arrow-down(20pt, 0pt, 13pt)
    note(26pt, 3pt, 180pt)[#label]
  })
  stack(
    dir: ttb,
    block(width: 100%, stroke: (paint: black, thickness: 0.5pt, dash: "dashed"), inset: 3pt)[
      *Root CA certificate* #h(1fr) held in the client's trust store, *not sent*
    ],
    link[root private key signs],
    cert[Intermediate certificate][#key][#sig[root]],
    link[intermediate private key signs],
    cert[Leaf (server) certificate][#key][#sig[intermediate]],
    link[leaf private key signs the handshake transcript],
    cert[`CertificateVerify` message][][#sig[leaf key]],
    v(3pt),
    align(right)[Sent: 2 × 1,952 + 3 × 3,309 = *13,831 B*],
  )
})

// 3. Payload against the assumed initial window (one column) ----------------
// Horizontal stacked bars: public keys (white) + signatures (grey).
#let budget-chart = fig-text({
  let data = (
    // name, two public keys (B), three signatures (B)
    ([ML-DSA-44], 2624, 7260),
    ([ML-DSA-65], 3904, 9927),
    ([ML-DSA-87], 5184, 13881),
    ([SLH-DSA-128s], 64, 23568),
  )
  let label-w = 46pt
  let plot-w = 135pt
  let max-b = 25000
  let px(b) = plot-w * b / max-b
  let bar-h = 10pt
  let pitch = 17pt
  let top-y = 14pt
  let plot-h = data.len() * pitch
  let window = 14600
  block(width: 100%, height: top-y + plot-h + 30pt, {
    // Recessive grid and axis labels (kB)
    for k in range(0, 6) {
      let x = label-w + px(k * 5000)
      at(x, top-y - 3pt, line(angle: 90deg, length: plot-h + 3pt, stroke: 0.3pt + luma(170)))
      note(x - 10pt, top-y + plot-h + 2pt, 20pt, align-to: center)[#(k * 5)]
    }
    note(label-w, top-y + plot-h + 10pt, plot-w, align-to: center)[payload P (kB): 2 public keys + 3 signatures]
    // Bars
    for (i, (name, keys, sigs)) in data.enumerate() {
      let y = top-y + i * pitch + (pitch - bar-h) / 2
      note(0pt, y + 1.5pt, label-w - 4pt, align-to: right)[#name]
      at(label-w, y, rect(width: px(keys), height: bar-h, fill: white, stroke: thin))
      at(label-w + px(keys) + 1pt, y, rect(width: px(sigs) - 1pt, height: bar-h, fill: shade, stroke: thin))
      let total = keys + sigs
      let digits = str(total)
      let pretty = digits.slice(0, digits.len() - 3) + "," + digits.slice(digits.len() - 3)
      // Total inside the bar end, clear of the window line
      at(label-w + px(total) - 32pt, y + 1.5pt, box(width: 30pt, align(right, text(size: 6.5pt, weight: "bold", pretty))))
    }
    // Assumed initial window
    let wx = label-w + px(window)
    at(wx, top-y - 6pt, line(angle: 90deg, length: plot-h + 6pt, stroke: (paint: black, thickness: 0.8pt, dash: "dashed")))
    note(wx - 60pt, 0pt, 120pt, align-to: center)[assumed initial window: 14,600 B]
    // Legend
    let ly = top-y + plot-h + 21pt
    at(label-w, ly, rect(width: 8pt, height: 6pt, fill: white, stroke: thin))
    note(label-w + 11pt, ly - 0.5pt, 50pt)[public keys]
    at(label-w + 60pt, ly, rect(width: 8pt, height: 6pt, fill: shade, stroke: thin))
    note(label-w + 71pt, ly - 0.5pt, 50pt)[signatures]
  })
})

// 4. Certificate Transparency: issuance, SCTs and public log readers -------
#let ct-diagram = fig-text({
  let lw = 72pt // left column: issuance path
  let rx = 137pt // right column: the log and its readers
  let rw = 72pt
  block(width: 100%, height: 124pt, {
    node(0pt, 0pt, lw, 26pt)[*Certification authority (CA)*]
    node(rx, 0pt, rw, 26pt)[*CT log*\ append-only, public]
    note(lw, 0pt, rx - lw, align-to: center)[certificate]
    arrow-right(lw, rx, 9pt)
    arrow-left(rx, lw, 18pt)
    note(lw, 19.5pt, rx - lw, align-to: center)[SCT (signed promise)]

    arrow-down(lw / 2, 26pt, 52pt)
    note(lw / 2 + 5pt, 34pt, 90pt)[certificate + SCTs]
    node(0pt, 52pt, lw, 18pt)[*Server*]
    arrow-down(lw / 2, 70pt, 96pt)
    note(lw / 2 + 5pt, 75pt, 95pt)[TLS handshake: chain + SCTs, each SCT one more signature]
    node(0pt, 96pt, lw, 18pt)[*Client*]

    arrow-down(rx + rw / 2, 26pt, 52pt)
    note(rx + rw / 2 + 4pt, 34pt, 34pt)[read by]
    node(rx, 52pt, rw, 26pt)[*Monitors*\ spot unauthorized certificates]
  })
})

// 5. Merkle tree with one inclusion proof (one column) ----------------------
// Eight log entries (2^3), so the proof for entry e5 is three sibling hashes.
#let merkle-diagram = fig-text({
  let w = 209pt
  let pitch = w / 8
  let nw = 20pt
  let nh = 12pt
  let levels = (0pt, 28pt, 56pt, 84pt) // root, two subtrees, four pairs, leaves
  let cx(level, i) = pitch * calc.pow(2, 3 - level) * (i + 0.5)
  // Nodes on the path from e5 to the root are drawn thick; proof hashes grey.
  let path = ((3, 5), (2, 2), (1, 1), (0, 0))
  let proof = ((3, 4), (2, 3), (1, 0))
  block(width: 100%, height: 146pt, {
    // Edges first, so the boxes sit on top of them
    for level in range(1, 4) {
      for i in range(calc.pow(2, level)) {
        let x0 = cx(level, i)
        let x1 = cx(level - 1, calc.quo(i, 2))
        at(0pt, 0pt, line(
          start: (x0, levels.at(level)),
          end: (x1, levels.at(level - 1) + nh),
          stroke: if (level, i) in path { 1.1pt + black } else { thin },
        ))
      }
    }
    for level in range(0, 4) {
      for i in range(calc.pow(2, level)) {
        let on-path = (level, i) in path
        let in-proof = (level, i) in proof
        let label = if level == 3 { [e#i] } else if level == 0 { [subtree root] } else { [hash] }
        let bw = if level == 0 { 52pt } else { nw }
        node(
          cx(level, i) - bw / 2,
          levels.at(level),
          bw,
          nh,
          if on-path and level == 3 { strong(label) } else { label },
          fill: if in-proof { shade } else { white },
          stroke: if on-path { 1.1pt + black } else { thin },
          size: 6.5pt,
        )
      }
    }
    note(0pt, 100pt, w)[
      *e5*: the certificate's log entry. Grey: the inclusion proof, 3 hashes for
      $2^3$ entries; each doubling of the subtree adds one 32-byte hash.\
      *Standalone*: the CA and cosigners' signatures on the subtree root travel
      with the certificate. *Landmark-relative*: the client already holds the
      root, so only the hashes travel.
    ]
  })
})
