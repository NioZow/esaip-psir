# PSIR 2026-2027 — Complete Article Plan (English)

> Source problem statement (from `plan_article_psir.md`):
> *"To what extent do the size and performance of standardized post-quantum signatures undermine the scalability of the TLS handshake, and which architectures (Merkle Tree Certificates, hybrid solutions, removal of intermediaries) can preserve performance at Internet scale?"*

---

## 1. Title

**Primary title**

> ## Too Big to Handshake: Post-Quantum Signatures and the Scalability Limits of the WebPKI

**Alternate titles (shortlist)**

1. *The Weight of Trust: Re-Architecting TLS Authentication for the Post-Quantum Internet*
2. *From Lattices to Latency: Taming Post-Quantum Certificate Bloat at Internet Scale*

---

## 2. Article Metadata

| Field | Value |
| --- | --- |
| Type | Scientific initiation article (PSIR), ESAIP INGÉNIEUR Promo 2027 |
| Length | 8–10 pages maximum (guide §2.3) |
| Language | English (as requested); template = `PSIR_Template_2025` |
| Authors | Group members (NOMa–NOMe) — to fill |
| Tutor | (to fill) |
| Referent | Mihaela BOUDEBS |
| Deliverable | `PSIR_<GROUP>2026_<NOMa>_<NOMb>_<NOMc>_<NOMd>_<NOMe>.pdf` |
| Mandatory elements | English abstract · introduction · exhaustive bibliographic synthesis + scientific analysis · exhaustive bibliography (§2.3) |

---

## 3. Final Abstract and Scope

The abstract in `article.typ` is authoritative. It states the two-certificate,
one-`CertificateVerify` analytical model, reports ML-DSA-65 at 13,831 payload bytes
and 94.7% of the assumed 14,600-byte sending budget, and reports ML-DSA-87 at
19,065 bytes and 130.6%. The budget is an explicit scenario assumption. The exact
sentence “The analytical model considers a TLS flight with two transmitted
certificates and one `CertificateVerify` message.” is followed by a separate
results sentence.

**Keywords:** post-quantum cryptography · WebPKI · TLS 1.3 · ML-DSA · Merkle Tree
Certificates · certificate transparency · handshake scalability · composite
certificates

---

## 4. Final Section Plan

### I. Introduction

Separates post-quantum key agreement from certificate authentication. Defines CA,
CT and SCT roles and preserves the distinction between CA chain signatures and
CT-log SCT signatures. States the research question without claiming general
post-quantum WebPKI deployment.

### II. Background and State of the Art

- **II.A:** TLS 1.3 `Certificate` and `CertificateVerify` messages, trust-anchor
  omission, root programs and the model's exclusions [@rfc9846].
- **II.B:** Shor's algorithm and the bounded RSA-2048 resource estimate
  [@gidney2021; @sikeridis2020]; authentication migration dependencies
  [@le-pq-2026].
- **II.C:** X25519 and ML-KEM sizes [@rfc7748; @fips203]; Ed25519, ML-DSA and
  SLH-DSA sizes [@rfc8032; @fips204; @fips205]. FN-DSA remains qualitative and has
  no final parameter table [@fndsa; @fips206]. No computational benchmark is
  presented as article measurements [@sigzoo].
- **II.D:** FIPS and IETF status, including RFC 9881 and the ML-DSA TLS draft in
  the RFC Editor queue [@fips203; @fips204; @fips205; @rfc9881; @tlsmldsa].

### III. Problem Quantification

- **III.A:** ML-DSA-65 signature ratio to Ed25519, calculated from cited sizes
  [@fips204; @rfc8032]. The MTC draft's directly-trusted-intermediate, leaf and
  two-SCT example remains separate [@mtc].
- **III.B:** Explicit payload-only model `P = 2 × public key + 3 × signature`,
  with leaf and intermediate transmitted and root omitted [@rfc9846].
- **III.C:** Analytical assumptions only: 1,460-byte MSS, ten initial TCP
  segments, 14,600-byte window and 40-byte IPv4/TCP header allowance. Packets are
  `ceil(P / 1,460)` and wire lower bound is `P + 40 × packets`. QUIC path and
  anti-amplification rules are reported separately [@rfc9000]. No metadata,
  chain-depth, framing, packetization or latency value is presented as measured.
- **III.D:** CT storage and issuance-rate pressure [@mtc]; CA/Browser Forum
  validity schedule [@cabbr].
- **III.E:** Larger flights can require more packets and sending rounds, but do
  not automatically change the TLS message sequence [@rfc9846; @rfc9000;
  @sikeridis2020].

### IV. Candidate Architectures

- **IV.A MTC:** Draft `-09`, standalone and landmark-relative forms, conditional
  proof estimates, trust roles and revocation [@mtc]. Standalone certificates
  retain inclusion proofs and required subtree cosignatures. Landmark-relative
  certificates omit those cosignatures only with current predistributed landmark
  state. Existing CRL/OCSP revocation applies unchanged; index-based revoked
  ranges are complementary. Cloudflare's bounded classical-signature experiment
  and its “9% faster at the median” wording are not general post-quantum evidence
  [@cf-mtc-2026].
- **IV.B Composite:** RFC 10073 is standardized, requires all components to
  verify, states EUF-CMA conditions and the SUF-CMA limitation, and adds component
  material [@composite]. Deployment in the WebPKI is not shown. Hybrid TLS key
  exchange remains distinct from certificate authentication [@tlsmlkem;
  @cfpq2026].
- **IV.C Chain reduction:** Intermediate omission savings are calculations of
  public key plus CA signature [@fips204; @fips205]. Direct root-to-subscriber
  issuance is outside current CA/Browser Forum rules [@cabbr]. Intermediate
  elision through predistributed trust anchors is a separate draft mechanism
  [@trustanchor].
- **IV.D Complements:** RFC 8879 supplies no post-quantum compression ratio
  [@rfc8879]. PSK resumption and KEMTLS are not presented as generally deployed
  WebPKI solutions [@rfc9846; @kemtls2020].

### V. Comparative Analysis and Discussion

Compares wire cost, latency evidence, security, trust and deployability without
unsupported deployment scores. Maturity distinctions prevent a single ranked
migration path [@mtc; @composite; @trustanchor; @cabbr; @kemtls2020]. Threats to
validity include vantage-point limits, draft status, absent controlled benchmarks
and the lower-bound model's exclusions.

### VI. Toward a Scalable Post-Quantum WebPKI

Specifies measurements needed for full handshake bytes, latency percentiles,
failure rates, metadata, SCT and revocation delivery, compression, landmark state
and chain selection [@sikeridis2020; @saribas2022; @mtc; @composite;
@trustanchor]. No cited source guarantees one-flight restoration at Internet
scale.

### VII. Conclusion

Answers conditionally: large repeated keys and signatures can threaten handshake
scalability under the stated model, while MTC and intermediate elision can reduce
transmitted material under their state assumptions. Composite authentication
addresses transition at additional byte and security costs. Direct root issuance
is outside current rules [@fips204; @fips205; @mtc; @composite; @trustanchor;
@cabbr].

---

## 5. Final Figures and Tables

| Item | Content | Source status |
| --- | --- | --- |
| Table 1 | X25519 and ML-KEM public shares, encapsulation keys and ciphertexts | `@rfc7748; @fips203` |
| Table 2 | Ed25519, ML-DSA, SLH-DSA sizes; FN-DSA status only | `@rfc8032; @fips204; @fips205; @fndsa; @fips206` |
| Figure 1 | TLS 1.3 authentication-flight schematic | Redrawn from `@rfc9846` |
| Table 3 | Analytical payload, packet, wire and window lower bounds | Calculations from cited sizes and explicit assumptions |
| Figure 2 | Standalone MTC issuance and contents | Redrawn from `@mtc` |
| Figure 3 | Standalone versus landmark-relative state assumptions | `@mtc` |
| Table 4 | Architecture and evidence matrix | Synthesis of cited sources; no deployment scores |

---

## 6. Page Budget

The canonical `main.typ` build includes the cover and restarts article page
numbering. Acceptance requires an 8–10-page article PDF, no Typst or unresolved-
citation warnings, and `out/article.pdf` produced by
`nix develop /home/user/psir --command just compile`.

---

## 7. Source Set

The authoritative bibliography is `references.bib`. It contains only the 27
sources cited by the final article. Section 7.2 is the key registry and claim map.
Earlier candidate lists were removed because they contained unused sources,
superseded RFC numbers, draft revisions and unsupported performance claims.

Primary source categories:

- NIST FIPS 203, 204 and 205 for standardized sizes; NIST CSRC for FN-DSA naming
  and standardization status.
- Current IETF RFCs and dated Internet-Drafts for TLS, QUIC, X.509, CT, MTC,
  composite signatures, hybrid key agreement and trust-anchor identifiers.
- CA/Browser Forum Baseline Requirements for validity and root-key signing rules.
- Peer-reviewed NDSS, ACM CCS and UBMK papers for handshake and device
  performance evidence.
- Dated Cloudflare and Let's Encrypt reports for bounded deployment evidence and
  plans, not general availability.

---

## 7.2 Citation Keys, Source Mapping & Typst Wiring

**Convention.** Every factual or quantitative statement carries an inline Typst citation `@key` that resolves to `references.bib`, or is explicitly labelled as an analytical assumption, estimate or calculation. Derived values identify their cited inputs. The article uses no first-person voice and no unlabelled personal analysis.

**Final key registry.** These 27 keys are exactly the sources cited by the revised article:

| Key | Reference | Key | Reference |
| --- | --- | --- | --- |
| `@fips203` | NIST FIPS 203 (ML-KEM), 2024 | `@fips204` | NIST FIPS 204 (ML-DSA), 2024 |
| `@fips205` | NIST FIPS 205 (SLH-DSA), 2024 | `@fips206` | NIST PQC status: Falcon/FN-DSA ongoing; no final FIPS 206 table |
| `@fndsa` | NIST CSRC glossary: FN-DSA expansion, sourced to NIST IR 8528 | `@rfc9846` | RFC 9846, current TLS 1.3 specification, July 2026 |
| `@rfc9000` | RFC 9000, QUIC, 2021 | `@rfc9881` | RFC 9881, ML-DSA identifiers for X.509, 2025 |
| `@rfc8032` | RFC 8032, EdDSA, 2017 | `@rfc7748` | RFC 7748, X25519, 2016 |
| `@rfc6962` | RFC 6962, Certificate Transparency, 2013 | `@rfc8879` | RFC 8879, TLS certificate compression, 2020 |
| `@mtc` | MTC draft `-09`, 2 December 2026; Working Group Last Call | `@composite` | RFC 10073, composite ML-DSA for X.509, 2026 |
| `@composite` | RFC 10073, composite ML-DSA for X.509, 2026 | `@tlsmldsa` | ML-DSA for TLS draft `-06`; RFC Editor queue |
| `@tlsmlkem` | RFC 10024, hybrid TLS key agreement, 2026 | `@trustanchor` | Trust Anchor Identifiers draft `-08`, 2026 |
| `@pqhybridx509` | Expired multiple-public-key X.509 draft `-02`, 2023 | `@cabbr` | CA/Browser Forum Baseline Requirements 2.3.2 |
| `@cfpq2026` | Cloudflare post-quantum roadmap, 7 April 2026 | `@cf-mtc-2026` | Cloudflare MTC experiment report, 29 September 2026 |
| `@le-pq-2026` | Let's Encrypt post-quantum plans, 3 June 2026, updated 2 December 2026 | `@sigzoo` | PQShield Signature Zoo, continuously updated; 2026 data |
| `@sikeridis2020` | Sikeridis et al., NDSS 2020 | `@saribas2022` | Saribas and Tonyali, UBMK 2022 |
| `@kemtls2020` | Schwabe et al., ACM CCS 2020 | `@gidney2021` | Gidney and Ekerå, Quantum 2021 |

**Final claim → source map.** Calculations are impersonal arithmetic from the cited inputs; scenario values are assumptions, not measurements.

| # | Claim / statement | Source key(s) or status | Section |
| --- | --- | --- | --- |
| C1 | Key agreement and certificate authentication have different threat timing and repeated wire material | `@le-pq-2026; @fips203; @rfc9846; @mtc` | I |
| C2 | CA chain signatures and CT-log SCT signatures have different roles; SCT bytes depend on delivery | `@rfc6962; @rfc9846` | I, II.A |
| C3 | Cloudflare reports over 65% post-quantum key agreement, not general PQ authentication | `@cfpq2026; @rfc9881; @composite; @cf-mtc-2026` | I |
| C4 | TLS certificate chain, `CertificateVerify`, trust-anchor omission and HRR behavior | `@rfc9846` | II.A, III.C |
| C5 | RSA-2048 estimate of 20 million noisy qubits under stated assumptions | `@gidney2021` | II.B |
| C6 | ML-KEM, X25519, ML-DSA, SLH-DSA and Ed25519 sizes | `@fips203; @fips204; @fips205; @rfc7748; @rfc8032` | II.C |
| C7 | FN-DSA expansion, ongoing status and absence of a final parameter table | `@fndsa; @fips206` | Abstract, II.C–D |
| C8 | Computational performance is not benchmarked by this comparison | limitation; benchmark context `@sigzoo` | II.C, V.D |
| C9 | ML-DSA-65 signature is 3,309 B and 51.7 times Ed25519's 64 B | calculation from `@fips204; @rfc8032` | III.A |
| C10 | MTC draft's directly-trusted-intermediate, two-SCT example gives 7,260/9,927 B | `@mtc` | III.A |
| C11 | Two-certificate model: `P = 2 × public key + 3 × signature` | model assumption; structure `@rfc9846`; sizes `@fips204; @fips205; @rfc8032` | III.A |
| C12 | MSS 1,460 B, ten segments and 14,600 B window are analytical assumptions | explicit scenario assumptions, not protocol limits | III.C |
| C13 | QUIC requires a path maximum UDP payload of at least 1,200 B, pads Initial datagrams to 1,200 B, and limits pre-validation sending to three times bytes received | `@rfc9000` §§8.1, 14, 14.1 | III.C |
| C14 | Payload, minimum packets, wire lower bounds and window percentages in budget table | arithmetic from C11–C13 and cited primitive sizes | III.C |
| C15 | ML-DSA-65 uses 13,831 B, 94.7% of the assumed window and leaves 769 B | calculation from `@fips204` and C12 | Abstract, III.C, VII |
| C16 | ML-DSA-87 uses 19,065 B, 130.6%; all listed SLH-DSA rows exceed the assumed window | calculation from `@fips204; @fips205` and C12 | Abstract, III.C, VII |
| C17 | Larger flights can require more sending rounds but do not automatically add a TLS round trip | `@rfc9000; @rfc9846; @sikeridis2020` | III.C |
| C18 | CT storage and issuance-rate pressure; CABF validity schedule | `@mtc; @cabbr` | III.D |
| C19 | MTC draft `-09` status and bounded classical-signature Chrome Beta experiment | `@mtc; @cf-mtc-2026; @le-pq-2026` | IV.A |
| C20 | Standalone MTC includes proof plus required subtree cosignatures | `@mtc` | IV.A |
| C21 | Landmark-relative MTC omits subtree cosignatures and needs current predistributed state | `@mtc` | IV.A |
| C22 | Conditional SHA-256 proof examples: 384 B, 736 B and 1,024 B | `@mtc` §6.5 estimates | IV.A |
| C23 | MTC trust roles and revocation: CRL/OCSP unchanged; index revocation complementary | `@mtc` §§3, 7, 12.7 | IV.A, V.C |
| C24 | Composite RFC status, all-component verification, EUF-CMA/SUF-CMA conditions and added material | `@composite; @rfc9881` | IV.B |
| C25 | Hybrid TLS key agreement is distinct from certificate authentication | `@tlsmlkem; @cfpq2026` | IV.B |
| C26 | Intermediate omission saves public key plus signature: 3,732/5,261/7,219/7,888 B | calculation from `@fips204; @fips205` | IV.C |
| C27 | Direct root issuance is outside current CABF rules; intermediate elision is a separate draft mechanism | `@cabbr; @trustanchor` | IV.C |
| C28 | Compression standard exists, but no PQ compression ratio is claimed | `@rfc8879` | IV.D |
| C29 | PSK resumption and KEMTLS are complementary or research mechanisms, not shown as general WebPKI deployment | `@rfc9846; @kemtls2020` | IV.D |
| C30 | Four-criterion architecture matrix and maturity distinctions | synthesis of `@mtc; @cf-mtc-2026; @composite; @cabbr; @trustanchor; @kemtls2020` | V |
| C31 | Cloudflare's reported 9% median result has no metric defined in the cited statement and is not a general PQ latency result | `@cf-mtc-2026` | IV.A, V |
| C32 | Evaluation must control metadata, SCT/revocation delivery, compression, landmarks and chain selection | methodological consequence of C11–C14 and `@mtc; @composite; @trustanchor` | VI |
| C33 | No cited source guarantees one-flight restoration at Internet scale | absence claim bounded to checked sources in C19–C29 | VI–VII |

**Typst wiring.** The article will be a Typst document with:

```typst
#set cite(style: "ieee")
#bibliography("references.bib")
```

- Cite inline with `@key` (e.g. `ML-DSA-65 signatures reach 3.3 kB @fips204.`).
- A starter `references.bib` with all keys above is provided next to this plan.
- Build with `typst compile article.typ`; verify every `@key` resolves (no unresolved-citation warnings) before submission.
- Skills `.opencode/skills/psir-source-citation`, `psir-typst`, and `psir-source-verification` encode these rules; agents `.opencode/agent/psir-writer` and `.opencode/agent/psir-verifier` enforce them.

---

## 8. Compliance Checklist (Guide §2.3)

- [ ] English **abstract** ("résumé en anglais") — mandatory.
- [ ] Introduction on the theme.
- [ ] Exhaustive bibliographic synthesis + critical scientific analysis.
- [ ] Exhaustive bibliography, scientifically credible sources only (no plagiarism).
- [ ] Strictly follow the `PSIR_Template_2025` format and structure — any other format is rejected.
- [ ] 8–10 pages maximum.
- [ ] PDF named `PSIR_<GROUP>2026_NOMa_NOMb_NOMc_NOMd_NOMe.pdf`.
- [ ] Also deposit the tracking sheet `PSIR - FI.006` on Moodle.

---

## 9. One-Line Argument Map

**Threat** (standardized signatures repeat larger keys and signatures) →
**Model** (two certificates plus `CertificateVerify` approach or exceed an
explicit analytical sending budget) → **Consequence** (more packets and possible
sending rounds, not an automatic extra TLS round trip) → **Responses** (MTC,
composite signatures, intermediate elision, compression and resumption) →
**Verdict** (conditional byte and trust-state trade-offs; maturity and measured
end-to-end evidence differ; no guaranteed one-flight restoration).
