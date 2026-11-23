---
name: psir-source-verification
description: Protocol for independently verifying the PSIR article's sources and citation fidelity: resolving every DOI/URL via Crossref, checking the cited claim is actually supported, detecting uncited statements and hallucinated or mismatched references, and emitting a severity-ranked verification report. Use when auditing, proofreading, or QA-ing the PSIR article or its bibliography, or whenever checking that statements match their sources.
---

# PSIR source-verification protocol

Goal: prove, adversarially, that **each statement that claims a source is
faithful to that source**, and that **no source is invented, mismatched, or
over-claimed**.

## Step 1: Enumerate citations and sources

```bash
rg -o '@[a-zA-Z0-9_-]+' article.typ | sort -u        # keys used
rg -n '^@[a-zA-Z]+\{[^,]+,' references.bib           # keys defined
```

Flag any key used but not defined, and any defined but never used.

## Step 2: Resolve each source (existence check)

For DOI-backed entries:

```bash
curl -s "https://api.crossref.org/works/10.1109/eurosp.2018.00032" \
  | jq '.message | {title, author: .author[0], container: .["container-title"], year: .issued["date-parts"][0][0]}'
```

For URLs without a DOI, fetch the page and confirm it exists and matches.

Classify each source:

- **VERIFIED**: resolves and metadata matches the bibliography entry.
- **MISMATCH**: resolves but title/author/venue/year differ.
- **UNVERIFIABLE**: no resolvable DOI/URL (blocker unless it is clearly a
  draft/report with a stable datatracker/URL).

## Step 3: Claim-to-source fidelity (content check)

For every factual sentence:

1. Identify the exact claim (number, date, size, comparison, causal link).
2. Open the cited source and locate the supporting statement.
3. Verdict:
   - **SUPPORTED**: source states it.
   - **WEAK**: source is related but does not state this specifically.
   - **UNSUPPORTED**: source does not contain it (blocker).
   - **UNCITED**: factual claim with no `@key` (blocker).

Record the trace as `claim → @key → verdict`.

## Step 4: Number and unit audit

- Recompute every derived number (e.g. chain overhead, ratios).
- Check units and magnitude (bytes vs kB; 3 309 ≠ 3 293).
- Flag roundings presented as exact.

## Step 5: Build & format

```bash
typst compile article.typ 2>&1 | rg -i 'citation|error|warning'
typst query article.typ '<pdf.offset>' 2>/dev/null  # if available
```

- Must have **zero** unresolved citations.
- Page count within **8–10**.
- Mandatory ESAIP elements present (English abstract, introduction, synthesis,
  bibliography).

## Step 6: Report

Markdown report:

```
Verdict: PASS | PASS-WITH-ISSUES | FAIL
| id | severity | location | finding | evidence | fix |
```

Severities: **blocker** (wrong/invented source, unsupported or uncited fact),
**major** (weak support, mismatch, wrong number), **minor** (style, clarity).

## Rules

- No em dashes anywhere: flag every em dash (Unicode `U+2014`) in the article,
  cover, abstract, captions, table cells, figure labels and comments as a
  **major** style defect (machine-generated tell). Check with
  `rg -n '\x{2014}' *.typ`; the en dash (`–`) for numeric ranges is fine. Report
  and let the writer rewrite it.
- Figurative language is a reported defect: flag each metaphor, simile or
  personification (canonical case: "Two clocks govern the migration, and they
  run at different speeds") with `file:line` and a suggested literal rewrite, at
  **minor** for a single flourish, **major** if it distorts or obscures a
  technical claim. Never fix it yourself.
- Read-only: never fix the article; report and let the writer fix it.
- Do not trust summaries or the writer's own claims; re-derive from files.
- If you cannot verify a source, say "unverifiable", never "probably fine".
- Prefer primary sources; a secondary blog that reports a primary number should
  be followed to the primary source when feasible.
