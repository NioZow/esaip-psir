---
name: psir-source-citation
description: Enforces that every factual or quantitative statement in the PSIR Typst article carries an inline @citation resolving to references.bib, distinguishes our own analysis from cited facts, and keeps the claim→source map in plan_article_psir_full.md up to date. Use when writing, editing, or reviewing the PSIR article, its tables, captions, or abstract, whenever deciding whether a sentence needs a source.
---

# PSIR source-citation rules

The article *"Too Big to Handshake"* must be **evidence-traceable**: a reader
can follow every factual claim back to a bibliography entry.

## The cardinal rule

> **No uncited facts.** Every factual or quantitative statement carries an
> inline Typst citation `@key` that resolves to an entry in `references.bib`.

A sentence needs **no** citation only if it is one of:

- a transition / roadmap sentence ("This section analyses…"),
- a definition of a term the paper itself introduces,
- the paper's **own** reasoning or synthesis → attribute it to the source it
  draws on, or present it impersonally as a consequence of cited figures
  ("Adding the two gives…", "This follows from the sizes in `@fips204`"). The
  paper has **no first-person voice** and no `*(our analysis)*` markers; a
  sentence that is pure opinion with no support is cut.

## How to cite

- Typst syntax: `ML-DSA-65 signatures reach 3 309 bytes @fips204.`
- Multiple sources: `@mtc; @fips204` (Typst renders them as `[n, m]`).
- Cite the **specific** source that carries the number/fact; do not cite a
  survey for a figure it merely reports from another paper if you can cite the
  primary source.
- Never cite a source you have not seen support the claim. Never invent a key.

## Attribution honesty

- Distinguish clearly:
  - **Cited fact** → `@key`.
  - **Synthesis** → attribute it to the sources it draws on (`@mtc; @fips204`),
    stated impersonally. The article must not use a first-person voice.
- Do not present the authors' opinion as a finding: any evaluative statement
  ("X is the best approach") must be attributed to a source, or stated as what
  the cited work supports, not asserted.
- Do not launder a source's opinion as a neutral fact; attribute it
  ("Cloudflare reports that … `@cfsigs2024`").
- Do not pad the bibliography with unused or tangential entries.

## Keeping the map current

`plan_article_psir_full.md` §7.2 holds:

- the **key registry** (key ↔ reference),
- the **claim→source map** (claim id → `@key`(s) → section).

When you add or change a claim, update the map. When you add a source, add it
to `references.bib` **and** the registry, with a real DOI or URL.

## Self-check before finishing

- [ ] Grep the draft for sentences containing numbers, dates, or sizes and
      confirm each has a `@key`.
- [ ] Grep for `@` and confirm every key exists in `references.bib`.
- [ ] Confirm the article has no first-person voice and no `*(our …)*` marker:
      `rg -n '\b[Ww]e\b|\(our ' article.typ` must return nothing (the check is
      for the word "we" and the literal "(our "; a "four " substring is a false
      positive to dismiss).
- [ ] Confirm every factual sentence has at least one key.
- [ ] Confirm no em dash (Unicode `U+2014`) appears anywhere: `rg -n '\x{2014}' *.typ`.

Quick audit commands (from this directory):

```bash
rg -n '@[a-z]' article.typ                 # list citations
rg -n '[0-9]' article.typ                   # candidate numeric claims to check
rg -o '@[a-zA-Z0-9_-]+' article.typ | sort -u   # keys used
rg -o '^@[a-zA-Z]+{[a-zA-Z0-9_-]+' references.bib | sed 's/.*{//' | sort -u  # keys defined
```
