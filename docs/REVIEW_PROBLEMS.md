# PSIR article: what is not met (31 December 2026)

Line numbers refer to `/home/user/psir/article.typ`. The 14 impactful defects and the bibliography link problems recorded in the previous version of this file have been fixed (compile OK, 0 unresolved citations, 10 pages). Only the items below remain open.

## Requirements not met (from `docs/`)

- Bibliography type (guide §3): requires scientific articles recognized by the scientific community; 10 of 20 entries are peer-reviewed (7 conference, 3 journal), the others are standards (6), one Internet-Draft, one vendor blog (`@cf-mtc-2026`), and two NIST items. The FIPS/RFC entries are normative sources for the sizes cited; confirm with the tutor that standards count as acceptable references. The weakest entry is `@cf-mtc-2026`, the sole source for the 9% Cloudflare figure.
- Barriers (guide Phase 2): asks for technological, scientific, human and financial barriers; no financial or cost barrier is discussed in the article.
- FN-DSA sizes (FI.005 axis 1): asked for; `tab-dsa` only says "not final" because no FIPS 206 parameter table exists. Justified, but FI.005 asks for it.
- Front-page date: "Received 15 January 2027" (article.typ:26) is in the future relative to 31 December 2026; confirm the intended submission date.
