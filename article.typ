// ============================================================
// PSIR 2026-2027: ARTICLE BODY (single file)
// "Too Big to Handshake: Post-Quantum Signatures and the
//  Scalability Limits of the WebPKI"
//
// Everything that belongs to the article (title block, abstract,
// sections I–VII, tables, figures and bibliography) lives in
// THIS file. The cover page is `cover.typ`; the visual identity
// is `style.typ`. Build through `main.typ` (or compile this file
// directly; it applies the style itself).
// ============================================================
#import "style.typ": *
#show: psir-style

// -----------------------------------------------------------
// Unnumbered section titles (Abstract, References)
// -----------------------------------------------------------
#let stitle(t) = block(
  above: 1.0em, below: 0.45em,
  text(size: 11.5pt, weight: "bold", fill: Accent)[#t],
)

// -----------------------------------------------------------
// TITLE BLOCK
// -----------------------------------------------------------
#align(center)[
  #text(size: 16.5pt, weight: "bold", fill: Ink)[
    Too Big to Handshake: Post-Quantum Signatures and the Scalability Limits of the WebPKI
  ]
]
#v(0.5em)
#align(center)[
  #text(size: 9.5pt)[Mathis Boistault, Jules Baron, Tom Cartier, Noah Chaslin, Bastien Leviautre]
]
#align(center)[
  #text(size: 8pt, fill: Muted)[ESAIP, École d'ingénieurs · CERADE · Cycle INGÉNIEUR, Promotion IRA 2027]
]
#v(0.4em)

// -----------------------------------------------------------
// ABSTRACT (English, mandatory)
// -----------------------------------------------------------
#stitle[Abstract]

The Web Public-Key Infrastructure (WebPKI) is the trust layer that lets
browsers check the identity of HTTPS servers @rfc8446. Its move to
post-quantum cryptography is fast for *key agreement* but slower for
*authentication*. The standard post-quantum signature schemes,
ML-DSA (FIPS 204), SLH-DSA (FIPS 205) and the coming FN-DSA, replace the
small elliptic-curve signatures with keys and signatures one to two orders of
magnitude larger @fips204; @fips205; @fips206; @rfc8032. A Transport Layer
Security (TLS) 1.3 handshake must carry a full certificate chain, and often
several Certificate Transparency signatures, in its first flight @rfc8446.
Larger handshakes can pass the initial congestion window and the QUIC minimum
datagram size, which forces extra round trips or connection failures @rfc9000;
@sikeridis2020. This article compares three architectural answers
to this growth: Merkle Tree Certificates (MTC), hybrid and composite
certificates, and the removal of intermediate CAs. The comparison covers wire
efficiency, latency, security, deployability and trust. The sources show that
no single mechanism is enough: a layered mix of signed-log amortisation, hybrid
fallback and chain reduction is the path that the cited work supports for a
post-quantum WebPKI that stays fast at Internet scale @mtc; @composite;
@trustanchor.

#v(0.3em)
#text(size: 8.5pt)[
  #text(weight: "bold")[Keywords:] post-quantum cryptography · WebPKI · TLS 1.3 ·
  ML-DSA · Merkle Tree Certificates · certificate transparency · handshake
  scalability · hybrid certificates
]

// ===========================================================
// I. INTRODUCTION
// ===========================================================
= Introduction

The move of the Web Public-Key Infrastructure (WebPKI) to post-quantum
cryptography (PQC) is happening in two very different ways. *Key agreement*
is already deployed at scale: among human-initiated traffic reaching
Cloudflare, the largest single vantage point on the web, more than 65% of
connections negotiate the hybrid `X25519MLKEM768` group, at essentially no
detectable client cost @cfpq2026. *Authentication*, by contrast, still
relies on today's pre-quantum algorithms, namely RSA and elliptic-curve
signatures, and no widely deployed public post-quantum certificate exists.
This gap has two causes: urgency and performance.

Urgency comes first. Key agreement must move now because of
harvest-now-decrypt-later: traffic captured today can be decrypted once a
cryptographically relevant quantum computer exists, so confidentiality is
already at risk. Authentication is exposed only in the future, since a
quantum computer can forge future signatures but cannot undo authentication
that was valid when it happened.

Performance then adds to the problem. Key agreement did grow, but its growth
is cheap to absorb: a post-quantum key share is a few kilobytes of *ephemeral,
public* material, sent once, bound to no identity, and never verified or
accumulated across a chain @fips203; @rfc8446. Signatures grew further, by one
to two orders of magnitude over ECDSA and Ed25519: an ML-DSA-65 signature is
3 309 bytes against 64 bytes for Ed25519 @fips204; @rfc8032. A connection
carries many of them, since a typical root → intermediate → leaf chain alone
contributes two to three signatures, to which Certificate Transparency (CT)
Signed Certificate Timestamps (SCTs) are added @mtc; @fips204; @rfc6962. The
growth therefore *multiplies* rather than adds, and the whole payload must fit
inside the first flight of the TLS 1.3 handshake @rfc8446. That protocol's
design relies, without stating it, on authentication fitting within
the initial congestion window. That mismatch is the scalability problem this
article studies through the following research question:

#block(
  inset: (x: 12pt, y: 8pt),
  fill: BoxBg,
  stroke: (left: 2.5pt + Accent),
  text(style: "italic")[
    To what extent do the size and performance of standardized post-quantum
    signatures undermine the scalability of the TLS handshake, and which
    architectures (Merkle Tree Certificates, hybrid solutions, removal of
    intermediaries) can preserve performance at Internet scale?
  ],
)

// FIXME: ensure corectness of this paragraph

The study is a *literature-based comparative analysis*. No protocol is
implemented and no measurement is run here; the comparison brings together
sizes and timings published in standards, drafts and measurement studies and
sets out the resulting trade-offs.

// ===========================================================
// II. BACKGROUND AND STATE OF THE ART
// ===========================================================
= Background and State of the Art

== The TLS 1.3 Handshake and the WebPKI

TLS 1.3 authenticates the server by sending its X.509 certificate chain in the
`Certificate` message and proving possession of the leaf private key in
`CertificateVerify` @rfc8446. Chains are typically of the form
root~→~intermediate~→~leaf, so two to three signatures must
be verified and transported per connection @mtc; @fips204. Publicly trusted
certificates must also be recorded in Certificate Transparency (CT) logs, and
the resulting Signed Certificate Timestamps (SCTs) are stapled into the
handshake @rfc6962. Browser root programmes run CT policies that decide which
certificates and logs are trusted, so any change to authentication must also
meet these requirements. The *symmetric* parts of TLS are already
post-quantum-safe, since Grover's algorithm only halves the effective key
length, so the migration burden falls almost entirely on public-key algorithms;
the classical authentication flight stays well under a kilobyte @tab-budget.

== The Quantum Threat

Shor's algorithm breaks the RSA and elliptic-curve assumptions on which the
WebPKI rests @gidney2021. Resource estimates for factoring RSA-2048 stand at
about 20~million noisy qubits in the best open published analysis @gidney2021.
Key agreement therefore moved first. Authentication cannot wait for a quantum
computer either, because the certificate ecosystem changes far more slowly than
the algorithms: trust stores, hardware security modules (HSMs), CT logs,
browser root programmes and client update channels must all move together over
years @mtc.

== The Primitives at a Glance

@tab-kem and @tab-dsa compare the classical and post-quantum primitives
relevant to TLS, by *size* and by indicative *computational cost*. Sizes come
from the FIPS standards and RFC 8032 @fips203; @fips204; @fips205; @fips206;
@rfc8032, relative CPU timings from the PQShield signatures zoo @sigzoo, and
the algorithm families from the FIPS standards @fips203; @fips204; @fips205.

#figure(
  text(size: 7.2pt, table(
    columns: (1.05fr, 1.25fr, auto, auto, auto, 1.5fr),
    align: (left, left, center, right, right, left),
    inset: (x: 4pt, y: 1.8pt),
    stroke: 0.4pt + Rule,
    // header
    [Scheme], [Family], [NIST level], [Public key (B)], [Ciphertext (B)], [Indicative cost],
    [X25519], [Elliptic-curve DH], [–], [32], [32], [baseline (fast)],
    [ML-KEM-512], [MLWE (lattice)], [1], [800], [768], [≈ X25519 or faster],
    [ML-KEM-768], [MLWE (lattice)], [3], [1 184], [1 088], [≈ X25519 or faster],
    [ML-KEM-1024], [MLWE (lattice)], [5], [1 568], [1 568], [fast],
  )),
  caption: [
    Classical vs. post-quantum key-establishment primitives (KEM /
    Diffie–Hellman; sizes in bytes). Sizes from @fips203; @rfc8032. Relative
    cost is indicative.
  ],
)<tab-kem>

#v(-0.4em)

#figure(
  text(size: 7.2pt, table(
    columns: (0.95fr, 1.15fr, auto, auto, auto, auto, auto),
    align: (left, left, center, right, right, right, right),
    inset: (x: 4pt, y: 1.8pt),
    stroke: 0.4pt + Rule,
    // header
    [Scheme], [Family], [NIST level], [Public key (B)], [Signature (B)], [Sign], [Verify],
    [Ed25519], [Elliptic curve], [–], [32], [64], [≈ 0.15], [≈ 1.3],
    [ECDSA P-256], [Elliptic curve], [–], [33 / 65], [64 / ≈ 72 DER], [≈ Ed25519], [≈ Ed25519],
    [RSA-2048], [Integer factoring], [–], [272], [256], [80], [0.4],
    [RSA-4096], [Integer factoring], [–], [512 †], [512 †], [≈ 500 †], [≈ 1 †],
    [ML-DSA-44], [MLWE (lattice)], [2], [1 312], [2 420], [1 (baseline)], [1 (baseline)],
    [ML-DSA-65], [MLWE (lattice)], [3], [1 952], [3 309], [≈ 1.5 †], [≈ 1.3 †],
    [ML-DSA-87], [MLWE (lattice)], [5], [2 592], [4 627], [≈ 2.5 †], [≈ 1.8 †],
    [Falcon-512 (FN-DSA)], [NTRU (lattice)], [1], [897], [666], [3 ⚠️], [0.7],
    [Falcon-1024 (FN-DSA)], [NTRU (lattice)], [5], [1 793], [1 280], [≈ 6 ⚠️ †], [≈ 1 †],
    [SLH-DSA-128s], [Hash-based], [1], [32], [7 856], [14 000], [40],
    [SLH-DSA-128f], [Hash-based], [1], [32], [17 088], [720], [110],
  )),
  caption: [
    Classical vs. post-quantum digital-signature primitives (sizes in bytes).
    Sizes from @fips204; @fips205; @fips206; @rfc8032; relative CPU normalised
    to ML-DSA-44 sign/verify = 1.0 at the AES-128 target level @sigzoo.
    † = indicative extension. ⚠️ = signing hard to implement both fast and
    side-channel-safe.
  ],
)<tab-dsa>

No scheme in these tables is best on every property: ML-KEM is large in bytes
yet computationally cheap; ML-DSA is a balanced choice, good on size, speed and
maturity at once but best on none of them; Falcon is compact but delicate to
implement safely; and SLH-DSA has tiny keys but enormous signatures and a very
high signing cost @fips203; @fips204; @fips205; @sigzoo. The choice therefore
depends on which property the deployment constrains, and implementation
security is a first-order concern, since Falcon's floating-point signing is
difficult to harden.

The cost structure also depends on who signs and who verifies. In TLS the
server signs once per handshake while each client verifies it, so at a busy
origin server the signing cost dominates, whereas on the client side
verification cost scales with the number of connections @sigzoo. SLH-DSA
verification is one to two orders of magnitude slower than ML-DSA @sigzoo,
which penalises high-traffic verifiers and, with its enormous signatures, the
wire as well @fips205, while Falcon verifies cheaply but is expensive and
delicate to sign @sigzoo. Choosing a signature family is therefore a joint
choice over wire bytes, signing throughput and verification throughput
@sigzoo; @fips204; @fips205.

== Standardization and the Bottleneck

NIST has finalised FIPS 203 (ML-KEM), FIPS 204 (ML-DSA) and FIPS 205
(SLH-DSA), with draft FIPS 206 (FN-DSA) still in development
@fips203; @fips204; @fips205; @fips206. Integration of the new primitives into
TLS is moving forward through dedicated drafts for the hybrid key exchange and
for ML-DSA authentication @tlsmlkem; @tlsmldsa.

Key agreement consists of a small number of large but public key shares, is
independent of any identity, and completes in a single round. The bottleneck is
therefore structural rather than algorithmic: it is the build-up of several
large signatures, not any single primitive, that breaks the handshake budget
@mtc; @fips204. Section III quantifies this build-up.

// ===========================================================
// III. PROBLEM QUANTIFICATION
// ===========================================================
= Problem Quantification: the Cost of Post-Quantum Authentication

== Size Comparison

Building on @tab-dsa, the gap at the primitive level is large. An ML-DSA-65
signature is 3 309 bytes @fips204, roughly fifty times an Ed25519 signature
(64 bytes) @rfc8032, about an order of magnitude above RSA-2048 (256 bytes) and
roughly 45 times an ECDSA P-256 signature (≈ 72 bytes in DER), a ratio that
follows directly from these sizes @fips204; @rfc8032. Because
a certificate embeds both a public key and a CA signature,
these primitives pass directly into certificate-level cost: a single
post-quantum chain element can weigh more than an entire classical chain.

== Chain Bloat

A typical root → intermediate → leaf chain carries two to three signatures
@mtc; @fips204. Adding CT coverage increases the overhead further: an ML-DSA certificate
chain together with two SCTs adds approximately 7.4 kB (with ML-DSA-44)
to 10.0 kB (with ML-DSA-65) of authentication overhead per connection @mtc.
@tab-overhead summarises the resulting budget against a classical baseline.

#figure(
  text(size: 7.8pt, table(
    columns: (1.4fr, auto, auto, auto, auto),
    align: (left, right, right, right, right),
    inset: (x: 5pt, y: 3pt),
    stroke: 0.4pt + Rule,
    [Configuration], [Leaf sig. (B)], [Chain sigs. ×2 (B)], [2 × SCT (B)], [Total ≈ (B)],
    [Ed25519 / ECDSA (classical)], [64], [≈ 128], [≈ 120], [≈ 312],
    [ML-DSA-44], [2 420], [4 840], [≈ 120], [≈ 7 400],
    [ML-DSA-65], [3 309], [6 618], [≈ 120], [≈ 10 000],
    [SLH-DSA-128s (worst case)], [7 856], [15 712], [≈ 120], [≈ 23 700],
  )),
  caption: [
    Estimated per-connection authentication overhead: classical vs. post-quantum
    certificate chains (± two SCTs). PQ figures follow the MTC draft's worked
    example @mtc; classical and SCT magnitudes are indicative. SCT size is
    indicative and held constant at ≈ 120 B across all rows.
  ],
)<tab-overhead>

As a worked example, a chain with one leaf and one intermediate under
ML-DSA-65 adds two signatures of 3 309 bytes each (6 618 bytes before
any public key or SCT is counted), so the authentication flight alone approaches
10 kB, roughly two-thirds of a typical ten-segment initial congestion window
before any transport overhead @fips204; @mtc.

== Handshake-Level Consequences

These bytes collide with fixed protocol budgets. The single-round-trip design
goal of TLS 1.3 @rfc8446 assumes the server flight (including authentication)
fits within a typical TCP initial congestion window of about ten
segments, i.e. roughly 14.6 kB on a standard 1460-byte-MSS path @rfc8446; the
resulting oversized handshakes are a central concern in measurement studies
@sikeridis2020. In QUIC, the minimum
datagram size that must be supported is 1200 bytes, so a large certificate
flight cannot fit in a single datagram and must be spread over several
@rfc9000; @montenegro2026.

The raw certificate bytes understate the wire cost. The `Certificate` message is a
length-prefixed vector of length-prefixed certificates, each entry carrying a
three-byte length. These entries are carried inside one or more TLS records (a 5-byte
record header, with a 16 kB maximum payload), which are themselves split into
TCP segments (20-byte header) over IP (20-byte header) on a standard 1460-byte-MSS
path; the on-wire footprint exceeds the encoded certificates @rfc8446.
The client's own flight grows too: with the hybrid
`X25519MLKEM768` key share the `ClientHello` expands by more than a kilobyte, so
an oversized `ClientHello` can force IP fragmentation or a HelloRetryRequest and
thus an additional round trip @tlsmlkem; @rfc8446. @tab-budget adds up
the whole first flight.

#figure(
  text(size: 7.8pt, table(
    columns: (1.7fr, auto, auto),
    align: (left, right, right),
    inset: (x: 5pt, y: 3pt),
    stroke: 0.4pt + Rule,
    [Component], [Classical (B)], [PQ ML-DSA-65 (B)],
    [`ClientHello` key share], [32], [1 216],
    [`ServerHello` key share], [32], [1 120],
    [`Certificate` message (chain + 2 SCTs)], [≈ 312], [≈ 10 000],
    [`CertificateVerify` + `Finished`], [≈ 108], [≈ 3 345],
    [Total first flight], [≈ 484 (≈ 3 %)], [≈ 15 680 (≈ 107 %)],
  )),
  caption: [
    Byte-budget of the TLS 1.3 first flight: classical vs. post-quantum
    authentication, measured against 10 × 1 460 B segments = 14 600 B.
    Primitive sizes from @fips203; @fips204;
    @rfc8032; chain and SCT magnitude from @mtc; congestion-window baseline per
    @rfc8446.
  ],
)<tab-budget>

Three ML-DSA-65 signatures are counted in the PQ column: the intermediate CA's
signature inside the chain, the leaf certificate's signature by the intermediate,
and the server's `CertificateVerify` @fips204.

Read against the ten-segment initial congestion window of about 14.6 kB, the
classical first flight uses only a few percent of the budget, whereas the
post-quantum flight alone exceeds it @tab-budget.

The consequences add up:

- *IP fragmentation and loss amplification.* Oversized flights are more
  likely to be fragmented, and the loss of any fragment stalls the whole
  handshake, which interacts badly with middleboxes @sikeridis2020.
- *Extra round trips.* An oversized `ClientHello` (a "key-share explosion")
  can trigger a HelloRetryRequest (HRR), adding a full round trip @rfc8446.
- *Measurable latency.* Empirical studies consistently report added
  handshake latency from post-quantum cryptography @sikeridis2020, and a
  disproportionate effect on resource-constrained devices @saribas2022.
- *Connection failures.* On lossy or constrained links the enlarged
  handshake can fail rather than merely slow down @sikeridis2020.

@fig-handshake shows which message carries the cost: the server's authentication
flight is the part whose size increases.

#figure(
  block(
    width: 100%, inset: 8pt, radius: 3pt, fill: BoxBg,
    grid(
      columns: (1fr, 2.6fr, 1fr),
      column-gutter: 0.5em,
      row-gutter: 0.5em,
      align: horizon,
      fbox(fill: Accent, stroke: Accent)[#text(fill: white)[Client]],
      fbox[#text(size: 7.5pt, fill: Muted)[TLS 1.3 full handshake]],
      fbox(fill: Accent, stroke: Accent)[#text(fill: white)[Server]],
      fbox[ ], block(width: 100%, text(size: 7.5pt)[→ `ClientHello`: key shares, `signature_algorithms`]), fbox[ ],
      fbox[ ], fbox(width: 100%, fill: WarnBg, stroke: Accent2)[
        #text(size: 7.5pt)[← `ServerHello`, `{EncryptedExtensions,` `Certificate,` `CertificateVerify,` `Finished}`]
        #linebreak()
        #text(size: 6.8pt, fill: Muted)[the authentication flight: root→intermediate→leaf + SCTs]
      ], fbox[ ],
      fbox[ ], block(width: 100%, text(size: 7.5pt)[→ `Finished`]), fbox[ ],
    ),
  ),
  caption: [
    TLS 1.3 full handshake, highlighting the `Certificate` + `CertificateVerify`
    flight within the first-flight byte budget. Redrawn from @rfc8446.
  ],
  kind: "figure",
  supplement: [Fig.],
)<fig-handshake>

== Second-Order Costs

The pressure does not stop at the wire. CT logs must store and serve an entry
for every certificate, so larger keys and signatures increase log storage and
throughput @mtc. Shorter certificate lifetimes increase how often certificates
are re-issued and re-logged, which multiplies the logging load. On the CA side,
HSMs must support new algorithms and sustain higher
signing throughput, while the enlarged handshake itself becomes a
denial-of-service amplification surface @sikeridis2020. Revocation
already strains the WebPKI, and these changes interact with OCSP and CRL
designs.

== The Scalability Limit

Formally, the authentication payload grows from the order of 10² bytes to the
order of 10⁴ bytes per connection @fips204; @mtc, while the first-flight budget
stays fixed by the congestion window and the QUIC minimum datagram
@rfc8446; @rfc9000. The protocol's "one round trip" invariant therefore breaks
once certificates become post-quantum, and this gap is the subject
of the rest of the paper.

// TODO: resume here
Three levers act on that gap. The first compresses the signature material by
sharing one signed statement across many certificates; the second keeps a
classical component beside the post-quantum one; the third removes or flattens
the chain itself. Section IV examines each in turn and states its mechanism
before its costs, so that the comparison in Section V rests on a known
architecture rather than on its effects alone.

// ===========================================================
// IV. CANDIDATE ARCHITECTURES
// ===========================================================
= Candidate Architectures

== Merkle Tree Certificates

// FIXME: checkpoint what? Make how is it verified by the client clearer.
// Rather than shipping a per-certificate CA signature, what is this approach, is it then current one ?
// Really feel like you've got to explain a bit more the topics, don't need to go into the details but I feel like you expect the reader to know too much

The certificate currently shipped in TLS is a *standalone X.509 certificate*:
the CA signs each certificate on its own, and the chain of those signatures is
what the client checks @rfc8446. Merkle Tree Certificates (MTC) invert this
relationship: instead of a CA signing each certificate individually and logging
it, the CA keeps a log and certifies by *logging*, so that one CA signature over
a checkpoint is amortised across very many certificates @mtc. A checkpoint is a
signed statement from the log operator that gives the size of the tree and its
root hash at that size @mtc. A client verifies it in two steps: it checks the
log operator's signature on the checkpoint, then checks its own inclusion proof
against the root hash in that checkpoint @mtc. A server then proves inclusion of
its certificate with a Merkle inclusion proof of O(log n) hashes (roughly
32 bytes each) rather than shipping a per-certificate CA signature @mtc. The draft defines two certificate forms: *standalone* certificates
(inclusion proof plus cosignatures) and *landmark-relative* certificates,
which carry no signature and rely on clients having fetched
predistributed *landmarks* beforehand @mtc. @fig-chain shows where classical chains spend
their bytes, and @fig-mtc sketches the MTC issuance architecture.

#figure(
  block(width: 100%, {
    fbox[Root CA (self-signed)]
    vdown(lbl: [signature ≈ 3.3 kB])
    fbox[Intermediate CA (signed by root)]
    vdown(lbl: [signature ≈ 3.3 kB])
    fbox[Leaf (signed by intermediate)]
    vdown(lbl: [lifetime short; SCTs stapled])
    fbox(fill: WarnBg, stroke: Accent2)[Two PQ signatures ≈ 6.6 kB before any SCT]
  }),
  caption: [
    Certificate chain (root → intermediate → leaf) with per-signature PQ sizes.
    Self-drawn; sizes from @fips204.
  ],
  kind: "figure",
  supplement: [Fig.],
)<fig-chain>

// FIXME: add text between the 2 figures to describe the first / have some spacing otherwise does not look good.

@fig-chain shows why the per-certificate form is expensive. Each arrow in it is
one signature: the root signs the intermediate, and the intermediate signs the
leaf, so a post-quantum chain carries two signatures of about 3.3 kB each under
ML-DSA-65 before any SCT is counted @fips204; @mtc.

#v(0.6em)

#figure(
  block(
    width: 100%, inset: 8pt, radius: 3pt, fill: BoxBg,
    grid(
      columns: (1fr, auto, 1fr, auto, 1.4fr),
      column-gutter: 0.45em,
      align: horizon,
      fbox[CA log#linebreak() (append-only Merkle tree)],
      [#text(fill: Accent2)[→]],
      fbox[Cosigners#linebreak() (independent witnesses)],
      [#text(fill: Accent2)[→]],
      fbox(fill: WarnBg, stroke: Accent2)[Checkpoint + inclusion proof#linebreak() (≈ hundreds of bytes)],
    ),
  ),
  caption: [
    MTC issuance architecture: one signed checkpoint is amortised across many
    certificates; each certificate carries only an inclusion proof. Redrawn from
    @mtc.
  ],
  kind: "figure",
  supplement: [Fig.],
)<fig-mtc>

// FIXME: explain actually how the things work, not just their consequences
// explain how the revocation actually work
// The post really does not dive deep enough how on the things work It only explains their impact
// However for the impact to be well understood the reader must first understand the architecture why is not explained enough
// but maybe this is always like this in scientific articles and it should remain that way for this one?

Revocation in MTC works as follows. The CA log is an append-only Merkle tree, so
a client can be told which leaf holds its certificate and then prove it with the
inclusion proof against a checkpoint @mtc. When a certificate must be withdrawn,
an entry is added that states the range of logged indices it covers, and clients
use the checkpoint's tree size together with the removal policy to decide
whether a certificate is still valid @mtc. Software that accepted the
certificate cannot deny later having done so, because the log entry stays
readable through the transparency guarantees @mtc. The costs are architectural:
landmark predistribution and update channels, staleness risks, dependence on
up-to-date clients, and new trust roles (cosigners) @mtc. The landmark-relative
form trades wire bytes for a background update channel and a freshness
assumption, so clients that fall behind fall back to the larger standalone form
@mtc. The size win, however, is decisive: the proof scales with the *log size*,
not the signature size @mtc, as @fig-landmark contrasts the two certificate
forms.

#figure(
  block(width: 100%, grid(
    columns: (1fr, 1fr),
    column-gutter: 0.6em,
    fbox[
      *Standalone*#linebreak()
      #text(size: 7.5pt)[inclusion proof + cosignature set; self-contained, no prior state]
    ],
    fbox[
      *Landmark-relative*#linebreak()
      #text(size: 7.5pt)[signature-free; requires an up-to-date predistributed landmark (background update channel)]
    ],
  )),
  caption: [
    Standalone vs. landmark-relative MTC certificates. Redrawn from @mtc.
  ],
  kind: "figure",
  supplement: [Fig.],
)<fig-landmark>

The proof's cost is structural rather than incidental. A Merkle inclusion proof
contains one 32-byte hash per tree level, so its size scales with the base-2
logarithm of the number of logged certificates @mtc; for a billion-certificate
log this is on the order of 1 kB, an order of magnitude below a single ML-DSA-65
signature of 3 309 B @fips204, and it grows with the log size rather than
with the signature size @mtc. The trust model
changes in the same move: authority shifts from per-certificate CA signatures to a
signed log checkpoint together with an independent cosigner set, so a proof is
meaningful only relative to a checkpoint the client accepts, and cosigners limit
the log operator's ability to present divergent views to different clients @mtc.
This is a genuine reallocation of trust rather than a compression trick, which
is why MTC must be judged on governance and monitoring as well as on bytes
@mtc.

// FIXME: Hybrid does not really fix the problem at all and does not re-architecture anything
// That's just for transition so that kind of sucks for this article. Perhaps just remove that section and instead
// take more time to explain MTC and how components work within 
// As such this work could dig more on removing intermediate and flattening chains sections
// I really feel like sections are not detailed enough at all and just give facts but not the inner workings
// This is frustrating

== Hybrid and Composite Certificates

The second family combines post-quantum and classical signatures so that a
connection stays secure if either component holds. Hybrid key exchange in TLS
1.3 is already specified by the TLS working group @composite, and the same
hybrid principle extends to authentication: a certificate can carry both a
post-quantum and a classical public key, and a connection can be served by two
parallel certificates from which the client selects one via the TLS
`signature_algorithms` extension @rfc8446; @tlsmldsa. The benefit is
interoperability during the transition and a conservative security margin, not
performance: the certificate carries both signatures, so hybrids *add* a
classical signature beside the post-quantum one, increase the payload, and leave
the architecture unchanged @composite; @fips204. Concretely, a hybrid signature that concatenates an ML-DSA-44 signature with an
ECDSA P-256 signature is larger than either alone (roughly 2.4 kB plus
72 B, about 2.5 kB, before public keys) @fips204; @rfc8032; because
the certificate must also carry both public keys, a hybrid chain grows more
than the signature figures alone suggest @fips204. Hybrids are therefore a
transitional measure, not a destination.

== Removing Intermediaries and Flattening Chains

Because each chain element is one signature, reducing the number of
intermediates directly reduces bytes. Trust Anchor Identifiers
(`draft-ietf-tls-trust-anchor-ids`) let a server name its trust anchor
compactly instead of shipping a lengthy chain @trustanchor, and directly
trusted intermediates or flattened roots remove hops entirely @trustanchor.
Removing one
intermediate signature saves the signature that hop carried, from 2.4 kB
(ML-DSA-44) to 4.6 kB (ML-DSA-87) @fips204, or up to ≈ 7.9 kB with SLH-DSA-128s
@fips205. The
gain is real but limited: the leaf signature and its SCTs remain.

== Complementary Protocol-Level Levers

Several existing mechanisms reduce the overhead without changing the trust model.
TLS Certificate Compression shrinks structured, redundant chains
well with Brotli or zlib, but is only modestly effective on high-entropy
post-quantum signatures. Session resumption and PSK modes
amortise authentication across many connections @rfc8446. One further
mechanism reduces the problem at the protocol level rather than the certificate
level @kemtls2020. KEM-based authentication removes
handshake signatures outright: the server proves possession of its KEM key by
decapsulating a client-sent ciphertext, which removes the large
`CertificateVerify` signature from the critical path at the cost of an extra
round trip in the plain variant @kemtls2020. Separately, caching, alternatives
to OCSP stapling, and short-lived certificates interact with the same byte
budget. Neither protocol-level mechanism is deployed
at WebPKI scale today, but together they show that the signature flight is not
a protocol invariant @kemtls2020.

// ===========================================================
// V. COMPARATIVE ANALYSIS AND DISCUSSION
// ===========================================================
= Comparative Analysis and Discussion

== Evaluation Criteria

The comparison covers the candidate architectures along eight axes: wire size, round
trips/latency, cryptographic security (post-quantum soundness and fault
tolerance), deployability and ecosystem cost, changes to the trust model,
revocation behaviour, CT/compliance, and the assumptions each makes about
client update channels @mtc; @composite; @kemtls2020.

== Architecture × Criteria Matrix

@tab-matrix scores each architecture qualitatively (strong / medium / weak).

#figure(
  text(size: 7.6pt, table(
    columns: (1.15fr, auto, auto, auto, auto, auto),
    inset: (x: 4pt, y: 3pt),
    stroke: 0.4pt + Rule,
    [Architecture], [Wire size], [Latency], [Deploy-ability], [Trust change], [Client update],
    [MTC (standalone)], [medium], [strong], [medium], [high], [none],
    [MTC (landmark-relative)], [strong], [strong], [medium], [high], [required],
    [Composite / hybrid], [weak], [medium], [medium], [none], [none],
    [Chain flattening], [medium], [medium], [medium], [low], [none],
    [Compression], [medium], [medium], [strong], [none], [none],
    [Resumption / PSK], [strong], [strong], [strong], [none], [none],
    [AuthKEM / KEMTLS], [strong], [strong], [weak], [high], [none],
  )),
  caption: [
    Architecture × criteria evaluation (qualitative), scored from @mtc;
    @composite; @kemtls2020.
  ],
)<tab-matrix>

== Synthesis: Each Architecture Fits a Regime

The comparison suggests that each mechanism has a range where it works, rather
than a universal claim. MTC is the structural fix for large logs and
up-to-date clients @mtc; hybrids buy transitional interoperability at the cost
of size @composite; chain flattening is a cheap, immediately
deployable win @trustanchor; compression and resumption are
complements rather than substitutes @rfc8446. @fig-tradeoff sketches
the trade-off between wire efficiency and deployability.

#figure(
  block(width: 100%, height: 5.2cm, {
    place(bottom + left, line(length: 100%, stroke: 0.6pt + Rule))
    place(left, line(angle: 90deg, length: 5.2cm, stroke: 0.6pt + Rule))
    place(bottom + right, dx: -2pt, dy: -3pt, text(size: 7pt, fill: Muted)[Deployability →])
    place(top + left, dx: 3pt, dy: 2pt, text(size: 7pt, fill: Muted)[Wire efficiency ↑])
    let d(x, y, lbl) = {
      place(bottom + left, dx: x, dy: y, circle(radius: 2.8pt, fill: Accent))
      place(bottom + left, dx: x + 6pt, dy: y - 3pt, text(size: 7pt, fill: Ink)[#lbl])
    }
    d(1.4cm, -1.0cm, [Flatten])
    d(3.0cm, -1.8cm, [Compression])
    d(2.2cm, -2.6cm, [Hybrid])
    d(4.6cm, -3.4cm, [Resumption])
    d(5.6cm, -4.4cm, [MTC])
    d(1.0cm, -4.6cm, [AuthKEM])
  }),
  caption: [
    Qualitative trade-off: wire efficiency vs. deployability for each
    architecture, drawn from the scores in @tab-matrix.
  ],
  kind: "figure",
  supplement: [Fig.],
)<fig-tradeoff>

== The Trust Dimension

Wire efficiency is only one of the two criteria; the other is where authority
is placed. Composite and parallel certificates keep the existing
trust anchors and merely add material, which is why they are conservative, while
chain flattening concentrates authority in fewer entities @trustanchor. MTC is
the most consequential of the three because it takes authority away from
per-certificate signatures and places it in a log and its cosigners @mtc: this can
reduce the power of a single compromised CA, but it brings new failure
modes, including split-view attacks, checkpoint freshness, and capture of the log
operator or its cosigners @mtc. These are precisely
the concerns that Certificate Transparency monitoring was built to expose, and
they do not disappear when the log also becomes authoritative @rfc6962.
Revocation, already fragile in the WebPKI, must likewise be
re-expressed: MTC turns revocation into a range removal in the log, whereas chain
flattening removes the intermediate whose CRL or OCSP channel carried revocation
today @mtc. A complete evaluation must therefore weigh
byte savings against these governance costs rather than treat them as
implementation details.

== Threats to Validity and Open Questions

Several caveats limit these conclusions. First, measurement portability: the
largest datasets reflect a single large vantage point and may not represent the
long tail @cfpq2026. Second, maturity: MTC depends on deployment
machinery that does not yet exist at scale @mtc. Third, timeline uncertainty:
FN-DSA and the signature migration path are not yet finalised @fips206,
and constrained-device impact is the least measured @saribas2022.
Fourth, model assumptions: the byte budget of @tab-budget uses
indicative per-primitive sizes and a fixed congestion-window baseline, so the
absolute totals shift with the network, the certificate profile, and the number
of chain elements.

// ===========================================================
// VI. TOWARD A SCALABLE POST-QUANTUM WebPKI
// ===========================================================
= Toward a Scalable Post-Quantum WebPKI

The cited work points to a *staged* migration sequence @mtc;
@composite; @trustanchor; @kemtls2020:

+ *Now: flatten and compress.* Remove unnecessary intermediates and enable
  certificate compression to get bytes back cheaply @trustanchor.
+ *Transition: hybrid signing.* Use composite or parallel certificates for
  interoperability while roots and HSMs mature @composite.
+ *Scale: signed-log amortisation.* Adopt MTC so that one CA checkpoint
  amortises across many certificates, restoring the one-flight invariant
  @mtc.
+ *Target: signature-less authentication.* Move toward KEM-based
  authentication (AuthKEM/KEMTLS) to remove handshake signatures entirely
  @kemtls2020.

Each phase carries a concrete deliverable: the first removes one intermediate
signature, with the saving quantified in Section IV.C @fips204; @trustanchor; the
second keeps a classical fallback for clients that cannot yet validate a
post-quantum chain @composite; the third restores the one-flight invariant
through signed-log amortisation @mtc; and the fourth removes online signatures
from the critical path altogether @kemtls2020.

The comparison can be made on four metrics: handshake bytes, p50/p95
handshake round-trip time, connection-failure rate on constrained networks,
and CT log growth rate, with definitions consistent with existing measurement
methods @sikeridis2020; @mtc. These metrics are observable with
existing tooling: handshake bytes capture the wire budget
directly, the RTT percentiles capture the latency tail, the constrained-network
failure rate captures fragmentation and loss amplification, and CT log growth
captures the second-order infrastructure pressure @sikeridis2020;
@mtc. The sources suggest that MTC addresses the first two most directly, that
hybrid fallback influences the third, and that the fourth moves only slowly
@mtc; @composite. These are expected directions, not implemented results.

// ===========================================================
// VII. CONCLUSION
// ===========================================================
= Conclusion

The size of standard post-quantum signatures does meaningfully threaten the
scalability of the TLS handshake at Internet scale @sikeridis2020.
But the threat is architectural rather than fundamental: the first-flight byte
budget is fixed while the authentication payload grows by one to two orders of
magnitude @fips204; @rfc8446. The concrete verdict is that MTC restores the
one-flight invariant for up-to-date clients, whereas chain flattening alone
recovers only about 2.4–4.6 kB, or up to ≈ 7.9 kB with SLH-DSA-128s, of a
flight that has grown to roughly 15 kB @mtc; @fips204; @fips205. The cited work
gives three directions: standardise and log (MTC), measure on the long tail, and
stage the migration before Q-day @mtc; @sikeridis2020.

#pagebreak()

// ===========================================================
// REFERENCES
// ===========================================================
#stitle[References]
#bibliography("references.bib", style: "ieee", title: none)
