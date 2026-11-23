---
name: psir-typst
description: Typst conventions for the PSIR 2026-2027 scientific article: document setup, IEEE-style bibliography with @key citations, tables, figures, math, page budget and the 8–10 page limit, the ESAIP guide constraints, and the compile/verify workflow. Use when creating or editing article.typ or any .typ file for the PSIR, setting up the bibliography, formatting tables/figures, or compiling and checking page count.
---

# PSIR Typst conventions

The article is authored in **Typst** (`.typ`), not LaTeX/Word. Keep the layout
sober and consistent with the ESAIP template.

## Files

```
article.typ        # main document
references.bib     # BibTeX bibliography (keys defined here)
plan_article_psir_full.md   # plan + §7.2 citation registry & claim→source map
```

## Minimal document skeleton

```typst
#set document(title: "Too Big to Handshake", author: ("Nom A", "Nom B"))
#set page(paper: "a4", margin: 2.2cm, numbering: "1")
#set text(font: "New Computer Modern", size: 10pt, lang: "en")
#set par(justify: true, leading: 0.65em)
#show heading.where(level: 1): it => [#it]#v(0.2em)

// IEEE-style numeric citations
#set cite(style: "ieee")

#align(center)[
  #text(size: 16pt, weight: "bold")[Too Big to Handshake: Post-Quantum Signatures and the Scalability Limits of the WebPKI]
]
// authors, affiliation, date …

= Abstract
…mandatory English abstract…

= Introduction
…cite inline: ML-DSA-65 signatures reach 3 309 bytes @fips204. …

#bibliography("references.bib")
```

## Citations

- Inline: `@fips204`, multiple `@mtc; @fips204`.
- Style: `#set cite(style: "ieee")` for numeric brackets.
- **Every** factual/quantitative statement cites per the `psir-source-citation`
  skill. Never emit a key that is not in `references.bib`.

## Tables

Use Typst tables with explicit column sizing; keep them to the page width:

```typst
#figure(
  table(
    columns: (auto, auto, auto, 1fr),
    stroke: 0.4pt,
    [Scheme], [Public key (B)], [Signature (B)], [Family],
    [Ed25519], [32], [64], [Elliptic curve],
    [ML-DSA-65], [1 952], [3 309], [MLWE lattice],
  ),
  caption: [Primitive comparison. Sizes from @fips204, @rfc8032.],
)<tab-primitives>
```

- Refer to figures/tables with `@tab-primitives`, `@fig-…`.
- Use thin spaces in large numbers (`3 309`), and a non-breaking unit style.

## Math & code

- Inline math `$...$`, display `$ ... $` on its own line.
- Monospace for algorithms/identifiers: `` `ML-DSA-65` ``.

## Punctuation: never use em dashes

Never use an em dash (Unicode `U+2014`) anywhere: body text, abstract, titles,
captions, table cells, figure labels, comments, or references. Em dashes are a
strong tell of machine-generated prose and must not appear in a human-written
deliverable. Rewrite with a comma, colon, semicolon, or parentheses (whichever
fits) instead. Keep the en dash (`–`) for numeric ranges only (e.g. `2030–2035`,
`8–10 pages`); never use a spaced hyphen (`-`) as an em-dash substitute.

Self-check (must return nothing):

```bash
rg -n '\x{2014}' *.typ
```

## Plain language

Write so a reader at **CEFR B2** can follow: a competent non-native reader, not
a specialist in English prose. The rule governs ordinary English vocabulary, not
domain jargon. Technical terms of the field (TLS, handshake, certificate chain,
key agreement, ML-KEM, MTC, SCT) are not simplified; define them at first use.

- Prefer the common word: *use* over *utilise*, *show* over *demonstrate*,
  *build* over *construct*, *mix* over *interweave*, *cut* over *curtail*,
  *main* over *principal*, *start* over *initiate*, *make worse* over
  *exacerbate*, *reduce* over *mitigate* where *reduce* is accurate.
- Banned tier: rare words that read as showing off. Illustrative, not
  exhaustive: interwoven/interweave, exacerbate, utilise, aforementioned,
  herein, thereof, henceforth, notwithstanding, commensurate, ubiquitous,
  proliferation, paradigm, leverage (as a verb), robustify, orthogonal,
  elucidate, obfuscate, salient, myriad, plethora, paucity, exigent, inchoate,
  recondite, esoteric, perspicuous, erstwhile, whilst.
- Permitted tier: slightly formal but common words are fine and encouraged for
  rhythm: merely, notably, plainly, largely, sharply, roughly, precisely,
  steadily. The aim is plain, not flat.
- One idea per sentence; keep sentences under ~30 words; prefer the active
  voice; avoid noun stacks (*certificate chain compression amortisation
  strategy*).
- Never trade precision for simplicity: a simpler word must not change the
  technical meaning or a figure. If the plain word is less accurate, keep the
  precise one and define it.
- Self-check: read each paragraph aloud; if a B2 reader would have to look up an
  ordinary (non-technical) word, replace it.

## Tone: literal, no figurative language

State facts and mechanisms directly. Do not use metaphor, simile, personification
or rhetorical flourish. A scientific sentence must survive being read literally.

- Banned: "Two clocks govern the migration, and they run at different speeds"
  (personified metaphor). Also: "the picture", "the landscape", "a race against
  time", "the story of", "the battle for", "tells us", "wants to", "governs",
  loose "compounds", and "the ecosystem of X" where "the X ecosystem" or a list
  would do.
- Fix by literal restatement that names the two things and the real relation:
  not "two clocks run at different speeds" but "the migration has two
  constraints with different timelines", then say which.
- "Landscape" in a heading only if no literal alternative reads well; prefer
  "The NIST standardization process" or similar.
- Dead idioms carrying no image ("in practice", "at scale", "in the long run")
  are fine; the ban is on live images the reader must decode.
- Established technical terms that began as metaphors (handshake, certificate
  chain, root, leaf, trust anchor, flight) are not affected.
- Self-check: would the sentence be true and complete to a reader who takes it
  literally? If not, rewrite it.

## Figures

Provide the diagram source or an `#image("fig-*.svg")`; always add a caption
that cites its source (e.g. redrawn from `@mtc`).

## Compile & verify

```bash
typst compile article.typ            # produces article.pdf
typst compile article.typ 2>&1 | rg -i 'citation|error|warning'
```

- **Zero** unresolved-citation warnings before submission.
- Check the page count: the ESAIP guide allows **8–10 pages maximum**.
- Confirm the mandatory elements are present: English abstract, introduction,
  bibliographic synthesis + analysis, exhaustive bibliography, template layout.

## Constraints from the ESAIP guide

- 8–10 pages max; follow `PSIR_Template_2025`; any other format is rejected.
- English abstract required.
- Bibliography must be credible scientific sources only; no plagiarism.
- Final PDF named `PSIR_<GROUP>2026_NOMa_NOMb_NOMc_NOMd_NOMe.pdf`.
