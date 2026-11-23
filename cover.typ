// ============================================================
// PSIR 2026-2027: Cover page ("page de garde")
// Kept separate from the article body (article.typ).
// Usage: included by main.typ after `#show: psir-style`.
// ============================================================
#import "style.typ": *

#page(
  margin: (x: 2.4cm, top: 2.2cm, bottom: 2.2cm),
  header: none,
  footer: none,
  fill: white,
)[
  // ----- top banner: ESAIP on the left, cycle on the right -----
  #grid(
    columns: (1fr, auto),
    align: (left + horizon, right + bottom),
    image("assets/esaip.webp", width: 3.2cm),
    text(size: 8.5pt, fill: Muted)[
      ESAIP, École d'ingénieurs\
      Cycle INGÉNIEUR, Promotion 2027\
      Année 5, Semestre 9
    ],
  )

  #v(0.6em)
  #line(length: 100%, stroke: 1.4pt + Accent)
  #v(5.5cm)

  // ----- project type -----
  #text(size: 10pt, weight: "bold", fill: Accent2, tracking: 1pt)[
    PROJET SCIENTIFIQUE D'INITIATION À LA RECHERCHE (PSIR)
  ]
  #v(1.2em)
  #text(size: 8.5pt, fill: Muted)[Scientific initiation article]

  #v(1.4em)

  // ----- title -----
  #text(size: 24pt, weight: "bold", fill: Ink)[
    Too Big to Handshake: Post-Quantum Signatures and the Scalability Limits of the WebPKI
  ]

  #v(1.0em)
  #line(length: 60%, stroke: 0.8pt + Rule)
  #v(1.0em)

  #text(size: 11pt, fill: Muted)[
    To what extent do the size and performance of standardized post-quantum
    signatures undermine the scalability of the TLS handshake, and which
    architectures can preserve performance at Internet scale?
  ]

  #v(1fr)

  // ----- authors & supervision -----
  #grid(
    columns: (1fr, 1fr),
    gutter: 1.2cm,
    align: (left + top, left + top),
    [
      #text(size: 9pt, weight: "bold", fill: Accent)[Authors (group members)]
      #v(0.4em)
      #text(size: 9.5pt)[
        Mathis Boistault \
        Jules Baron \
        Tom Cartier \
        Noah Chaslin \
        Bastien Leviautre
      ]
    ],
    [
      #text(size: 9pt, weight: "bold", fill: Accent)[Supervision]
      #v(0.4em)
      #text(size: 9.5pt)[
        Referent: Mihaela BOUDEBS\
        Tutor: CHABI ADJOBO Esther\
      ]
    ],
  )

  #v(1.2em)
  #line(length: 100%, stroke: 0.6pt + Rule)
  #v(0.6em)
]
