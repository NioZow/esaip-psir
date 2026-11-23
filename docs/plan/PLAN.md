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

## 3. Abstract (English, ~200 words)

> The migration of the Web Public-Key Infrastructure (WebPKI) to post-quantum cryptography is advancing rapidly for **key agreement** but remains a harder problem for **authentication**. The standardized post-quantum signature schemes — ML-DSA (FIPS 204), SLH-DSA (FIPS 205), and the forthcoming FN-DSA — trade compact keys and signatures for sizes one to two orders of magnitude larger than their elliptic-curve predecessors. Because the TLS 1.3 handshake must transport a full certificate chain, and often multiple Certificate Transparency signatures, within the limited byte budget of the first flight, this growth directly threatens scalability: larger handshakes risk exceeding the initial congestion window and the QUIC minimum datagram size, forcing additional round trips, fragmentation, and, in pathological cases, connection failures. This article surveys and analyzes the principal architectural responses — Merkle Tree Certificates (MTC), hybrid and composite certificates, and the removal of intermediate CAs — and evaluates them against criteria of wire efficiency, latency, security, deployability, and trust. We argue that no single mechanism suffices, and that a layered combination of signed-log amortization, hybrid fallback, and chain minimization offers the most credible path to a post-quantum WebPKI that remains performant at Internet scale.

**Keywords:** post-quantum cryptography · WebPKI · TLS 1.3 · ML-DSA · Merkle Tree Certificates · certificate transparency · handshake scalability · hybrid certificates

---

## 4. Detailed Section Plan

### I. Introduction (~0.8 page)

- **Hook:** the paradox of 2025–2026 — the majority of human-initiated HTTPS traffic already uses post-quantum *key agreement* (hybrid `X25519MLKEM768`), yet essentially no public post-quantum *certificate* is deployed.
- **Two migrations thesis:** key agreement is urgent and cheap; authentication is less urgent (only needed before Q-day) but far more costly and slower to deploy.
- **Formulation of the research question** (verbatim from the problem statement).
- **Scope and method:** literature-based study; no new protocol implemented; comparative/systems analysis of proposed architectures.
- **Contributions:**
  1. A consolidated **byte-budget model** of the post-quantum TLS handshake.
  2. An **evaluation framework** (wire size, RTT, security, deployability, trust, revocation, CT compliance).
  3. A **gap analysis** mapping each architecture to the regime where it helps.
- **Roadmap** sentence for the remaining sections.

### II. Background and State of the Art (~1.5 pages)

- **II.A — The TLS 1.3 handshake and the WebPKI.** TLS 1.3 [@rfc8446]; the `Certificate` + `CertificateVerify` flight; role of CAs, X.509 chains, trust stores; Certificate Transparency [@rfc6962; @rfc9162; @fiedler2014] and SCTs; AEAD/symmetric crypto already quantum-safe (no key-doubling needed) [@cfpq2025].
- **II.B — The quantum threat.** Shor vs. Grover; *harvest-now / decrypt-later*; Q-day uncertainty; regulatory deadlines (NSA CNSA 2.0, US 2035, EU 2030/2035, UK NCSC 2035, Australia 2030) [@cfpq2025; @rescorla]. Cite Gidney's qubit-count reduction (2021 → 2025) [@gidney2021; @gidney2025] as a risk accelerator, and expert timeline surveys [@gri2024].
- **II.C — The primitives at a glance (Tables 1–2).** Before analyzing the problem, orient the reader with a side-by-side comparison of the classical and post-quantum primitives used in TLS — sizes **and** indicative computational cost — so the rest of the paper is unambiguous about what "ECDSA", "ML-KEM", "ML-DSA", etc. mean. Sizes from [@fips203; @fips204; @fips205; @fips206; @rfc8032]; relative CPU benchmarks from [@sigzoo], as tabulated by Cloudflare [@cfsigs2026]; algorithm origins from [@kyber2018; @dilithium2018; @sphincs2019].

  **Tables 1–2 — Classical vs. post-quantum primitives (sizes in bytes; CPU relative, lower is better).**

  *Table 1 — Key establishment (KEM / Diffie–Hellman).*

  | Scheme | Family | NIST level | Public key / share (B) | Ciphertext / response (B) | Indicative cost |
  | --- | --- | --- | --- | --- | --- |
  | X25519 | Elliptic-curve DH | – | 32 | 32 | baseline (fast) |
  | ML-KEM-512 | MLWE (lattice) | 1 | 800 | 768 | ≈ X25519 or faster |
  | ML-KEM-768 | MLWE (lattice) | 3 | 1184 | 1088 | ≈ X25519 or faster |
  | ML-KEM-1024 | MLWE (lattice) | 5 | 1568 | 1568 | fast |
  | HQC-128 | Code-based | 1 | 2249 | 4497 | moderate (backup KEM) |

  *Table 2 — Digital signatures.*

  | Scheme | Family | NIST level | Public key (B) | Signature (B) | Sign (rel.) | Verify (rel.) |
  | --- | --- | --- | --- | --- | --- | --- |
  | Ed25519 | Elliptic curve | – | 32 | 64 | 0.15 | 1.3 |
  | ECDSA P-256 | Elliptic curve | – | 33 (comp.) / 65 (uncomp.) | 64 (raw) / ≈72 (DER) | ≈ Ed25519 | ≈ Ed25519 |
  | RSA-2048 | Integer factoring | – | 272 | 256 | 80 | 0.4 |
  | RSA-4096 | Integer factoring | – | 512 † | 512 † | ≈500 † | ≈1 † |
  | ML-DSA-44 | MLWE (lattice) | 2 | 1312 | 2420 | **1 (baseline)** | **1 (baseline)** |
  | ML-DSA-65 | MLWE (lattice) | 3 | 1952 | 3309 | ≈1.5 † | ≈1.3 † |
  | ML-DSA-87 | MLWE (lattice) | 5 | 2592 | 4627 | ≈2.5 † | ≈1.8 † |
  | Falcon-512 (FN-DSA) | NTRU (lattice) | 1 | 897 | 666 | 3 ⚠️ | 0.7 |
  | Falcon-1024 (FN-DSA) | NTRU (lattice) | 5 | 1793 | 1280 | ≈6 ⚠️ † | ≈1 † |
  | SLH-DSA-128s | Hash-based | 1 | 32 | 7856 | 14,000 | 40 |
  | SLH-DSA-128f | Hash-based | 1 | 32 | 17,088 | 720 | 110 |

  *Notes.* Sizes from FIPS 203/204/205, RFC 8032 and the FN-DSA/SLH-DSA specifications. Relative CPU times are normalised to **ML-DSA-44 sign/verify = 1.0**, as collected by the PQShield/Cloudflare "signatures zoo" at the AES-128 target level and tabulated by Cloudflare [@sigzoo; @cfsigs2026]; absolute times vary substantially with platform and implementation. † = indicative extension (not tabulated in the source), to be confirmed at writing time. ⚠️ = signing is hard to implement both fast and side-channel-safe (Falcon relies on floating-point arithmetic). **Take-away to state explicitly:** the PQ options are not a simple "bigger ⇒ slower" ordering — ML-KEM is huge in bytes yet computationally cheap; ML-DSA is the balanced default; Falcon is compact but delicate; SLH-DSA has minuscule keys but enormous signatures and signing cost.
- **II.D — NIST PQC standardization landscape.** FIPS 203 (ML-KEM) [@fips203], FIPS 204 (ML-DSA) [@fips204], FIPS 205 (SLH-DSA) [@fips205], draft FIPS 206 (FN-DSA) [@fips206], HQC as backup KEM (2025) [@cfpq2025], the "signatures onramp" (candidates not expected before ~2028) [@cfsigs2024]. Emphasize that public-key crypto does not scale as cheaply as symmetric crypto [@cfpq2025].
- **II.E — Why signatures are the bottleneck.** Key agreement = a few large *public* key shares (cheap, symmetric, one round); authentication = a chain of *signed* certificates plus CT signatures, all inside the first flight. *(Our synthesis, supported by [@mtc; @cfsigs2024].)*

### III. Problem Quantification — the Cost of Post-Quantum Authentication (~2.0 pages)

- **III.A — Size comparison (building on Table 2).** From the primitive-level gap in Table 2 [@fips204; @rfc8032], highlight ML-DSA-65 ≈ 3.3 kB/signature vs. Ed25519 64 B (≈50×), ECDSA ≈72 B, RSA-2048 256 B, and connect the primitive-level gap to the certificate-level cost.
- **III.B — Chain bloat.** Typical root → intermediate → leaf chain: 2–3 signatures [@cfsigs2024]. Quantify: an ML-DSA chain plus two SCTs adds ≈7.3 kB (ML-DSA-44) to ≈9.9 kB (ML-DSA-65) of authentication overhead [@mtc].
- **III.C — Handshake-level consequences.**
  - Initial congestion window (TCP ~10 packets / ≈14.6 kB) and the single-RTT design goal [@rfc8446].
  - QUIC/HTTP-3 minimum datagram (1200 B) — a large certificate flight cannot fit in one datagram [@rfc9000; @montenegro2026].
  - IP fragmentation / loss amplification and its interaction with middleboxes [@cfsigs2024].
  - HelloRetryRequest (HRR) from oversized ClientHello (key-share explosion) → extra RTT [@rfc8446; @cfpq2025].
  - Extra round-trips → measurable latency [@sikeridis2020; @doring2022; @saribas2022; @mcloughlin2023]; connection failures on constrained links (IoT, satellite, lossy mobile) [@cfsigs2024; @mcloughlin2023].
- **III.D — Second-order costs.** CT log storage/throughput growth (entries carry public keys + CA signatures) [@mtc]; pressure of shorter certificate lifetimes [@cabfsc081]; CA HSM support & signing throughput, and on-wire amplification as a DoS surface [@cfpq2025; @cfsigs2024].
- **III.E — The scalability limit.** Formalize: authentication payload grows from O(100 B) to O(10 kB) per connection [@fips204; @mtc], while the first-flight budget is fixed [@rfc8446; @rfc9000] → the protocol's "one round trip" invariant breaks. *(Our analysis; the gap the paper addresses.)*

### IV. Candidate Architectures (~2.5 pages)

- **IV.A — Merkle Tree Certificates (MTC).** Based on `draft-ietf-plants-merkle-tree-certs-07` [@mtc] (IETF PLANTS WG; Benjamin/Google, O'Brien/Apple, Westerbaan & Valenta/Cloudflare, Valsorda/Geomys, Oct. 2026).
  - Core idea: invert CT — the CA certifies by *logging*; one CA signature (checkpoint/subtree) is amortized over many certificates; the server sends a **Merkle inclusion proof** (O(log n) hashes ≈ 32 B each) instead of per-certificate CA signatures [@mtc].
  - **Standalone certificates** (inclusion proof + cosignatures) vs. **landmark-relative certificates** (signature-free, for up-to-date clients via predistributed landmarks) [@mtc].
  - Interaction with CT; cosigners; revocation as bulk range removal; non-repudiation preserved [@mtc; @berbecaru2023; @zhang2024].
  - Size analysis: proof ≈ hundreds of bytes vs. ≈3.3 kB per ML-DSA signature; scales with log size, not signature size [@mtc; @fips204].
  - Trade-offs: landmark predistribution/update channel, staleness, reliance on up-to-date clients, new trust roles [@mtc]. Related log/transparency redesigns exist [@certledger2019], building on earlier Merkle-tree revocation designs [@munoz2004].
- **IV.B — Hybrid and composite certificates.** Compose PQ + classical signatures.
  - Composite signatures (IETF LAMPS `draft-ietf-lamps-pq-composite-sigs`; 18 variants, likely winner `MLDSA44-ECDSA-P256-SHA256`) [@composite; @cfpq2025].
  - Parallel/dual-certificate serving, selected via the TLS `signature_algorithms` extension [@rfc8446; @cfpq2025].
  - "Chameleon/catalyst"-style single-certificate designs serving classical or PQ to matching clients (treat as emerging/uncertain; flag as research) [@cfpq2025].
  - Trade-off: security conservatism & interoperability vs. *doubled* certificate size — worsens the very problem it addresses; discussion of when hybrids are a transitional crutch. *(Our analysis, grounded in [@composite; @cfpq2025].)*
- **IV.C — Removing intermediaries / chain flattening.**
  - Fewer intermediates = fewer signatures. Trust Anchor Identifiers (`draft-ietf-tls-trust-anchor-ids`) [@trustanchor], directly-trusted intermediates, root flattening [@cfsigs2024].
  - Cross-signing vs. pinning; impact on revocation and operational agility [@zhang2024; @berbecaru2023].
  - Quantify the gain (one signature ≈ 2.5–4.6 kB saved [@fips204; @fips205]) and its limits (leaf signature still required). *(Our analysis.)*
- **IV.D — Complementary protocol-level levers.**
  - TLS Certificate Compression (RFC 8879) — Brotli/zlib; effective on structured, redundant chains; modest on high-entropy PQ signatures [@rfc8879; @cfsigs2024].
  - Session resumption / PSK (RFC 8446 §2.2) — amortizes authentication across connections [@rfc8446; @cfpq2025].
  - Delegated credentials [@rfc9345] and signature-less **AuthKEM** (KEM-based) [@kemtls2020] as longer-term options.
  - Caching, OCSP stapling alternatives, and short-lived-certificate implications [@cabfsc081; @berbecaru2023].

### V. Comparative Analysis and Discussion (~1.2 pages)

- **V.A — Evaluation criteria:** wire size, round trips/latency, security (PQC soundness + fault tolerance), deployability/ecosystem cost, trust-model changes, revocation, CT/compliance, and update-channel assumptions [@mtc; @composite; @cfsigs2024; @berbecaru2023].
- **V.B — Table 3:** architecture × criteria matrix (strong/medium/weak). *(Our synthesis.)*
- **V.C — Synthesis.** Map each architecture to its "regime": MTC for large logs/up-to-date clients [@mtc]; hybrids for transitional interoperability [@composite; @cfpq2025]; flattening as a cheap immediate win [@trustanchor; @cfsigs2024]; compression/resumption as complements [@rfc8879; @rfc8446]. Argue against a single silver bullet. *(Our analysis.)*
- **V.D — Threats to validity & open questions.** Measurement portability (Cloudflare/Chrome traffic ≠ all traffic) [@cfpq2025; @cfsigs2024]; MTC deployment maturity [@mtc]; FN-DSA/onramp timelines [@fips206; @cfsigs2024]; long-tail/constrained-device impact [@saribas2022; @mcloughlin2023].

### VI. Toward a Scalable Post-Quantum WebPKI (~0.6 page)

- **Synthesis/proposal (guide Phase 2 "proposition/ouverture").** A staged architecture *(our proposal, synthesizing [@cfsigs2024; @mtc; @composite; @trustanchor; @kemtls2020])*: (1) immediate chain-flattening + compression [@trustanchor; @rfc8879]; (2) hybrid signing for interoperability while roots/HSMs mature [@composite]; (3) signed-log (MTC) amortization to restore the one-flight invariant at scale [@mtc]; (4) signature-less/AuthKEM as an eventual target [@kemtls2020].
- **Proposed metrics to evaluate** in follow-up work: handshake bytes, p50/p95 handshake RTT, failure rate on constrained networks, CT log growth rate (metric definitions consistent with [@doring2022; @sikeridis2020; @mtc]).
- Explicit statement that this is an argued direction, not an implemented result.

### VII. Conclusion (~0.3 page)

- Restate the answer to the research question: yes, PQ signatures meaningfully threaten handshake scalability at Internet scale [@cfsigs2024; @sikeridis2020], but the threat is architectural rather than fundamental; MTC + hybrid fallback + chain minimization can restore performance [@mtc; @composite; @trustanchor].
- Call to action: standardize/log, measure, and stage migration [@cfpq2025].

---

## 5. Figures and Tables

| # | Item | Purpose | Source idea |
| --- | --- | --- | --- |
| Fig. 1 | TLS 1.3 full handshake, highlighting `Certificate` + `CertificateVerify` and the first-flight byte budget | Situate where the cost lands | Self-drawn from RFC 8446 |
| Fig. 2 | Certificate chain (root → intermediate → leaf) annotated with per-signature PQ sizes | Show inflation points | Self-drawn |
| Fig. 3 | MTC issuance architecture (CA log → cosigners → certificate with inclusion proof) | Explain MTC | Redraw from `draft-ietf-plants-merkle-tree-certs-07`, §3 |
| Fig. 4 | Standalone vs. landmark-relative certificate + background update channel | Explain MTC optimization | Redraw from draft, §3 |
| Fig. 5 | Trade-off sketch: wire efficiency vs. deployability for each architecture | Visualize the matrix | Self-drawn |
| Table 1 | Key establishment at a glance: sizes + indicative CPU for X25519, ML-KEM-512/768/1024, HQC-128 | Orientation + quantitative core (§II.C) | FIPS 203, RFC 8032, signatures zoo |
| Table 2 | Digital signatures at a glance: sizes + relative sign/verify CPU for Ed25519, ECDSA P-256, RSA-2048/4096, ML-DSA-44/65/87, Falcon-512/1024, SLH-DSA-128s/128f | Orientation + quantitative core (§II.C) | FIPS 204/205/206, RFC 8032, signatures zoo + Cloudflare |
| Table 3 | Estimated per-connection authentication overhead: classical vs. ML-DSA-65 (± SCTs) | Quantify the problem | MTC draft §1 |
| Table 4 | Architecture × criteria evaluation matrix | Comparative analysis | Self-derived |

---

## 6. Proposed Page Budget (8–10 pages)

| Section | Pages |
| --- | --- |
| Title + abstract + keywords | 0.2 |
| I. Introduction | 0.8 |
| II. Background & state of the art | 1.5 |
| III. Problem quantification | 2.0 |
| IV. Candidate architectures | 2.5 |
| V. Comparative analysis & discussion | 1.2 |
| VI. Toward a scalable post-quantum WebPKI | 0.6 |
| VII. Conclusion | 0.3 |
| References | 0.9 |
| **Total** | **≈10.0** |

---

## 7. Seed Bibliography (to be expanded and verified)

**Standards & specifications**
1. NIST, *Module-Lattice-Based Key-Encapsulation Mechanism Standard*, FIPS 203, Aug. 2024.
2. NIST, *Module-Lattice-Based Digital Signature Standard*, FIPS 204, Aug. 2024.
3. NIST, *Stateless Hash-Based Digital Signature Standard*, FIPS 205, Aug. 2024.
4. NIST, *FN-DSA (FFT over NTRU-Lattice-Based Digital Signature Algorithm)*, draft FIPS 206 (in development).
5. E. Rescorla, *The Transport Layer Security (TLS) Protocol Version 1.3*, RFC 8446, IETF, 2018.
6. J. Iyengar & M. Thomson, *QUIC: A UDP-Based Multiplexed and Secure Transport*, RFC 9000, IETF, 2021.
7. D. Benjamin, D. O'Brien, B. E. Westerbaan, L. Valenta, F. Valsorda, *Merkle Tree Certificates*, draft-ietf-plants-merkle-tree-certs-07, IETF PLANTS WG, Oct. 2026. https://datatracker.ietf.org/doc/draft-ietf-plants-merkle-tree-certs/
8. *Certificate Transparency Version 2.0*, RFC 9162, IETF, 2021 (and RFC 6962, 2013).
9. S. Josefsson & I. Liusvaara, *Edwards-Curve Digital Signature Algorithm (EdDSA)*, RFC 8032, IETF, 2017.
10. A. Ghedini & V. Vasiliev, *TLS Certificate Compression*, RFC 8879, IETF, 2020.
11. IETF LAMPS WG, *Composite Signatures*, draft-ietf-lamps-pq-composite-sigs (in progress).
12. IETF TLS WG, *ML-DSA for TLS*, draft-ietf-tls-mldsa (in progress).
13. IETF TLS WG, *X25519MLKEM768 for TLS*, draft-ietf-tls-ecdhe-mlkem (in progress).
14. IETF TLS WG, *Trust Anchor Identifiers*, draft-ietf-tls-trust-anchor-ids (in progress).
15. K. Bhargavan et al., *Delegated Credentials for TLS and DTLS*, RFC 9345, IETF, 2022.

**Research & measurement**
16. B. Westerbaan et al., *State of the Post-Quantum Internet in 2025*, Cloudflare Blog, Oct. 2025. https://blog.cloudflare.com/pq-2025/
17. B. Westerbaan et al., *Another Look at Post-Quantum Signatures*, Cloudflare Blog, 2024.
18. E. Rescorla, *Post-Quantum Cryptography: The Emergency*, educatedguesswork.org, 2024.
19. C. Gidney, *How to Factor 2048-Bit RSA Integers with Less Than a Million Noisy Qubits*, arXiv:2505.15917, 2025.
20. C. Gidney & M. Ekerå, *How to Factor 2048-Bit RSA Integers in 8 Hours Using 20 Million Noisy Qubits*, Quantum, 2021.
21. Global Risk Institute, *Quantum Threat Timeline Report 2024*.
22. D. J. Bernstein et al., *KyberSlash: Division Timings as a Function of Kyber Parameters*, 2023.
23. Apple, *Certificate Transparency Policy* (APPLE-CT); Google Chrome, *Certificate Transparency Policy* (CHROME-CT).
24. CA/Browser Forum, *Ballot SC-081: Introduce Schedule of Reducing Validity and Data Reuse Periods*, 2024–2025.
25. PQShield & Cloudflare, *Post-Quantum Signatures Zoo* (sizes and CPU benchmarks; source of the relative timings in Table 1). https://pqshield.github.io/nist-sigs-zoo/
26. D. Benjamin, *The impact of data-heavy post-quantum TLS 1.3 on the time to last byte of real-world connections*, 2024 (cited in Cloudflare's 2024 signature survey).

> ⚠️ Items marked *(in progress)* and non-FIPS drafts must be re-checked for the latest revision number and date at writing time. The MTC draft number (`-07`, Oct. 2026) was verified from the IETF datatracker.

---

## 7.1 Peer-Reviewed Scientific Articles (verified)

The following **15 peer-reviewed scientific articles** were located and their DOIs verified against the Crossref metadata API (2026-10-16). They form the academic evidence base for sections II–V and complement the standards/primary sources above.

| # | Reference | Venue / Year | DOI | Used in |
| --- | --- | --- | --- | --- |
| A1 | D. Sikeridis, P. Kampanakis, M. Devetsikiotis — *Post-Quantum Authentication in TLS 1.3: A Performance Study* | NDSS 2020 | `10.14722/ndss.2020.24203` | §III (quantifies handshake overhead) |
| A2 | P. Schwabe, D. Stebila, T. Wiggers — *Post-Quantum TLS Without Handshake Signatures* (KEMTLS) | ACM CCS 2020 | `10.1145/3372297.3423350` | §IV.D (signature-less / AuthKEM) |
| A3 | R. Doring, M. Geitz — *Post-Quantum Cryptography in Use: Empirical Analysis of the TLS Handshake Performance* | IEEE/IFIP NOMS 2022 | `10.1109/noms54207.2022.9789913` | §III (empirical latency) |
| A4 | S. Saribas, S. Tonyali — *Performance Evaluation of TLS 1.3 Handshake on Resource-Constrained Devices Using NIST's Third Round PQC KEM and Digital Signatures* | UBMK 2022 | `10.1109/ubmk55850.2022.9919545` | §III.C (constrained devices) |
| A5 | C. McLoughlin, C. Gritti, J. Samandari — *Full Post-Quantum Datagram TLS Handshake in the Internet of Things* | LNCS, C2SI 2023 | `10.1007/978-3-031-33017-9_4` | §III.C (DTLS/IoT, fragmentation) |
| A6 | J. A. Montenegro, R. Rios, J. Bonilla — *Comparative analysis of post-quantum handshake performance in QUIC and TLS protocols* | Computer Networks, 2026 | `10.1016/j.comnet.2025.111957` | §III.C (QUIC 1200 B datagram) |
| A7 | L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, P. Schwabe, G. Seiler, D. Stehlé — *CRYSTALS-Dilithium: A Lattice-Based Digital Signature Scheme* | IACR TCHES 2018 | `10.46586/tches.v2018.i1.238-268` | §II.C, Table 1 (ML-DSA basis) |
| A8 | D. J. Bernstein, A. Hülsing, S. Kölbl, R. Niederhagen, J. Rijneveld, P. Schwabe — *The SPHINCS+ Signature Framework* | ACM CCS 2019 | `10.1145/3319535.3363229` | §II.C, Table 1 (SLH-DSA basis) |
| A9 | J. Bos, L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, J. M. Schanck, P. Schwabe, G. Seiler, D. Stehlé — *CRYSTALS-Kyber: A CCA-Secure Module-Lattice-Based KEM* | IEEE EuroS&P 2018 | `10.1109/eurosp.2018.00032` | §II.C (ML-KEM basis) |
| A10 | M. Y. Kubilay, M. S. Kiraz, H. A. Mantar — *CertLedger: A New PKI Model with Certificate Transparency Based on Blockchain* | Computers & Security, 2019 | `10.1016/j.cose.2019.05.013` | §IV.A (log/transparency redesign) |
| A11 | P. F. Tehrani, R. Hiesgen, T. Lübeck, T. C. Schmidt, M. Wählisch — *Do CAA, CT, and DANE Interlink in Certificate Deployments? A Web PKI Measurement Study* | TMA 2024 | `10.23919/tma62044.2024.10559089` | §II.A, §III.D (WebPKI reality) |
| A12 | D. G. Berbecaru, A. Lioy — *An Evaluation of X.509 Certificate Revocation and Related Privacy Issues in the Web PKI Ecosystem* | IEEE Access, 2023 | `10.1109/access.2023.3299357` | §IV.A (revocation trade-offs) |
| A13 | C. Zhang, C. An, T. Yu, Z. Zheng, J. Wang — *Investigate and Improve the Certificate Revocation in Web PKI* | IEEE/IFIP NOMS 2024 | `10.1109/noms59830.2024.10575605` | §IV.C (chain / revocation) |
| A14 | J. L. Muñoz, J. Forné, O. Esparza, M. Soriano — *Certificate Revocation System Implementation Based on the Merkle Hash Tree* | Int. J. Information Security, 2004 | `10.1007/s10207-003-0026-4` | §IV.A (Merkle tree foundations) |
| A15 | A. Fiedler, C. Thiel — *Certificate Transparency* | Datenschutz und Datensicherheit (DuD), 2014 | `10.1007/s11623-014-0270-y` | §II.A (CT background) |

> All DOIs resolve to the publisher record and were confirmed via `api.crossref.org` during the literature search. Full-text access may require institutional credentials.

---

## 7.2 Citation Keys, Source Mapping & Typst Wiring

**Convention.** Every factual or quantitative statement in the article carries an inline Typst citation `@key` that resolves to an entry in `references.bib`. Statements that are *our own* analysis are marked *(our analysis)* and must **not** be attributed to a source. Any sentence without a citation must be demonstrably non-factual (transition, definition, or the paper's own reasoning).

**Key registry** (keys are chosen to match the intended `references.bib`):

| Key | Reference | Key | Reference |
| --- | --- | --- | --- |
| `@fips203` | NIST FIPS 203 (ML-KEM) | `@cfpq2025` | Cloudflare, *State of the PQ Internet 2025* |
| `@fips204` | NIST FIPS 204 (ML-DSA) | `@cfsigs2024` | Cloudflare, *Another Look at PQ Signatures* |
| `@fips205` | NIST FIPS 205 (SLH-DSA) | `@cfsigs2026` | Cloudflare, *Why We Cannot Wait for Better PQ Signatures* |
| `@rescorla` | Rescorla, *PQC: The Emergency* |  |  |
| `@fips206` | NIST draft FIPS 206 (FN-DSA) | `@gidney2025` | Gidney (2025), < 1M qubits |
| `@rfc8446` | RFC 8446 (TLS 1.3) | `@gidney2021` | Gidney & Ekerå (2021), 20M qubits |
| `@rfc9000` | RFC 9000 (QUIC) | `@gri2024` | Global Risk Institute timeline 2024 |
| `@rfc9162` | RFC 9162 (CT v2) | `@kyberslash` | Bernstein et al., KyberSlash |
| `@rfc6962` | RFC 6962 (CT) | `@applect` / `@chromect` | Apple / Chrome CT policies |
| `@rfc8032` | RFC 8032 (EdDSA) | `@cabfsc081` | CA/Browser Forum Ballot SC-081 |
| `@rfc8879` | RFC 8879 (cert compression) | `@sigzoo` | PQShield/Cloudflare signatures zoo |
| `@rfc9345` | RFC 9345 (delegated credentials) | `@amazonpqtls` | Benjamin, Amazon data-heavy PQ TLS (2024) |
| `@mtc` | draft-ietf-plants-merkle-tree-certs-07 | `@sikeridis2020` | Sikeridis et al., NDSS 2020 (A1) |
| `@composite` | draft-ietf-lamps-pq-composite-sigs | `@kemtls2020` | Schwabe et al., CCS 2020 (A2) |
| `@tlsmldsa` | draft-ietf-tls-mldsa | `@doring2022` | Doring & Geitz, NOMS 2022 (A3) |
| `@tlsmlkem` | draft-ietf-tls-ecdhe-mlkem | `@saribas2022` | Saribas & Tonyali, UBMK 2022 (A4) |
| `@trustanchor` | draft-ietf-tls-trust-anchor-ids | `@mcloughlin2023` | McLoughlin et al., C2SI 2023 (A5) |
| `@dilithium2018` | Ducas et al., TCHES 2018 (A7) | `@montenegro2026` | Montenegro et al., Comp. Netw. 2026 (A6) |
| `@sphincs2019` | Bernstein et al., CCS 2019 (A8) | `@certledger2019` | Kubilay et al., C&S 2019 (A10) |
| `@kyber2018` | Bos et al., EuroS&P 2018 (A9) | `@tehrani2024` | Tehrani et al., TMA 2024 (A11) |
| `@munoz2004` | Muñoz et al., IJIS 2004 (A14) | `@berbecaru2023` | Berbecaru & Lioy, IEEE Access 2023 (A12) |
| `@fiedler2014` | Fiedler & Thiel, DuD 2014 (A15) | `@zhang2024` | Zhang et al., NOMS 2024 (A13) |

**Claim → source map** (the load-bearing assertions of the article):

| # | Claim / statement | Source key(s) | Section |
| --- | --- | --- | --- |
| C1 | Symmetric crypto is already post-quantum safe | `@cfpq2025` | II.A |
| C2 | Harvest-now/decrypt-later motivates urgent key-agreement migration | `@cfpq2025; @rescorla` | II.B |
| C3 | Regulatory PQ deadlines cluster around 2030–2035 | `@cfpq2025` | II.B |
| C4 | Gidney reduced RSA-2048 qubit estimate from ~20M to <1M | `@gidney2021; @gidney2025` | II.B |
| C5 | ML-KEM/ML-DSA/SLH-DSA are standardized; FN-DSA pending | `@fips203; @fips204; @fips205; @fips206` | II.C–D |
| C6 | Primitive sizes in Tables 1–2 | `@fips203; @fips204; @fips205; @fips206; @rfc8032` | II.C |
| C7 | Relative CPU timings (sign/verify) in Tables 1–2 | `@sigzoo; @cfsigs2026` | II.C |
| C8 | ML-DSA-65 signature ≈ 3.3 kB | `@fips204` | III.A |
| C9 | PQ chain + 2 SCTs adds ≈7.3–9.9 kB | `@mtc` | III.B |
| C10 | QUIC minimum datagram = 1200 B | `@rfc9000` | III.C |
| C11 | Added bytes raise handshake latency / failures | `@sikeridis2020; @doring2022; @saribas2022; @mcloughlin2023; @cfsigs2024` | III.C |
| C12 | CT logs grow with key/signature sizes | `@mtc` | III.D |
| C13 | Certificate lifetimes are shrinking | `@cabfsc081` | III.D |
| C14 | MTC amortizes one CA signature across many certs via inclusion proofs | `@mtc` | IV.A |
| C15 | Composite signatures are being standardized (18 variants) | `@composite; @cfpq2025` | IV.B |
| C16 | Removing intermediates saves one signature | `@trustanchor; @cfsigs2024` | IV.C |
| C17 | Certificate compression (RFC 8879) exists and helps modestly on PQ data | `@rfc8879; @cfsigs2024` | IV.D |
| C18 | AuthKEM removes handshake signatures | `@kemtls2020` | IV.D |
| C19 | X.509 revocation/intermediary trade-offs | `@berbecaru2023; @zhang2024` | IV.A–D |
| C20 | Staged hybrid+MTC migration path | *(our analysis)* | VI |
| C21 | Confidentiality is exposed to harvest-now/decrypt-later (urgent KEM migration) | `@cfpq2025; @rescorla` | II.B |
| C22 | Authenticity is exposed only prospectively; ecosystem migration is multi-year | `@mtc; @cfsigs2024` | II.B |
| C23 | SLH-DSA verification is far slower than ML-DSA; Falcon signing is expensive/delicate | `@sigzoo; @cfsigs2026; @fips205` | II.C |
| C24 | Classical authentication flight is ~1 kB; PQ first flight exceeds the ~14.6 kB congestion window | `@cfsigs2024; @rfc8032; @fips204; @mtc; @rfc8446` | II.A, III.C |
| C25 | Byte-budget breakdown of the TLS 1.3 first flight (Table) | *(our arithmetic)*, values from `@fips203; @fips204; @rfc8032; @mtc` | III.C |
| C26 | Merkle inclusion proof grows as log₂(n)·32 B, ~1 kB for 10⁹ certs | `@mtc; @fips204` | IV.A |
| C27 | Composite MLDSA44-ECDSA-P256 signature ≈ 2.5 kB (plus public keys) | `@composite; @fips204; @rfc8032` | IV.B |
| C28 | Delegated credentials amortise the long-term signature; AuthKEM removes handshake signatures | `@rfc9345; @kemtls2020` | IV.D |
| C29 | MTC shifts trust to log+cosigners, adding split-view/freshness/capture failure modes | `@mtc; @rfc9162; @fiedler2014` | V |
| C30 | Revocation must be re-expressed under MTC and chain flattening | `@mtc; @berbecaru2023; @zhang2024` | V |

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

**Threat** (PQ signatures 50× larger) → **Mechanism** (certificate chain + SCTs exceed first-flight budget) → **Consequence** (extra RTTs, fragmentation, failures) → **Responses** (MTC amortization · hybrids · chain removal · compression/resumption) → **Verdict** (layered, staged migration; MTC is the structural fix).
