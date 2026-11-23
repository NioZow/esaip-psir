// ============================================================
// PSIR 2026-2027: Main assembler
//   style.typ   → visual identity + helpers
//   cover.typ   → cover page ("page de garde")
//   article.typ → the WHOLE article body (single file)
//
// Build:  typst compile main.typ   (or `just compile`)
// ============================================================
#import "style.typ": *

// Cover page: styled explicitly here. The article applies the style itself
// (so it can also be compiled standalone); applying it twice would double the
// show-rules and inflate pagination.
#[
  #show: psir-style
  #include "cover.typ"
]

// Restart page numbering so the article's first page is "1".
#counter(page).update(0)

#include "article.typ"
