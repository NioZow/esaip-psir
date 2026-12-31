// ============================================================
// PSIR 2026-2027: ARTICLE BODY (single file)
// "Scalability Limits of Post-Quantum Signatures in
//  WebPKI Certificate Authentication"
//
// Everything that belongs to the article (title block, abstract,
// sections 1–7, tables, figures and bibliography) lives in
// THIS file. The ESAIP template has no separate cover page; the visual
// identity is `style.typ`. Build through `main.typ` (or compile this file
// directly; it applies the style itself).
// ============================================================

#import "style.typ": *
#import "figures.typ": *
#show: psir-style.with(short-authors: [M. Boistault et al.])

// -----------------------------------------------------------
// FRONT MATTER: title, authors, ARTICLE INFO / ABSTRACT table
// (layout comes from `psir-front` in style.typ)
// -----------------------------------------------------------
#psir-front(
  title: [Scalability Limits of Post-Quantum Signatures in WebPKI Certificate Authentication],
  authors: [Mathis Boistault, Jules Baron, Tom Cartier, Noah Chaslin, Bastien Leviautre],
  contact: "tuteur@esaip.org",
  affiliation: [CERADE, ESAIP – 18 rue du 8 mai 1945, CS 80022 49180 St Barthélémy d’Anjou Cedex],
  history: ([Received 15 January 2027],),
  keywords: (
    [post-quantum cryptography],
    [WebPKI],
    [TLS 1.3],
    [ML-DSA],
    [Merkle Tree Certificates],
    [Certificate Transparency],
    [Handshake Scalability],
    [Composite Certificates],
  ),
  abstract: [
    The current Web Public-Key Infrastructure (WebPKI) authenticates servers through X.509
    certificate chains through Transport Layer Security (TLS) protocol in its 1.3 version @rfc9846. The
    signature schemes standardized for post-quantum use have large public keys and
    signatures: across its three parameter sets, Module-Lattice-Based Digital Signature Algorithm (ML-DSA) public keys range from 1,312 to 2,592 bytes and signatures range from 2,420 to 4,627
    bytes, while Stateless Hash-Based Digital Signature Algorithm (SLH-DSA) signatures range from 7,856 to 49,856 bytes @fips204; @fips205. In an
    analytical model of a TLS server flight that carries two certificates and one
    `CertificateVerify` message @rfc9846, ML-DSA-65 would contribute 13,831 bytes, or
    94.7% of a 14,600-byte sending allowance, while ML-DSA-87 would contribute 19,065
    bytes, or 130.6%, and every listed SLH-DSA parameter set would exceed the allowance
    @fips204; @fips205. The allowance is a scenario assumption, not a protocol limit
    or a measured cap. This article compares Merkle Tree Certificates (MTC)
    @mtc, composite X.509 signatures @composite and chain reduction @cabbr by wire
    cost, latency evidence, security and deployability. The article tests three hypotheses and
    finds that no cited option is shown to restore a one-round-trip handshake at
    Internet scale.
  ],
)

// Two-column body.
#show: article-body

= Introduction

Key agreement and certificate authentication face different migration problems
in the post-quantum transition of the WebPKI @rfc9846; @astrizi2024. In TLS
1.3, a server is authenticated by an X.509 certificate chain through the
`Certificate` message and by a `CertificateVerify` signature that proves
possession of the leaf private key @rfc9846. The certificates and signatures in
this path are repeated at several points @rfc9846, and the certificate ecosystem
that issues them is large and varied @vandersloot2016.

A cryptographically relevant quantum computer could break the Rivest-Shamir-Adleman
(RSA) and elliptic-curve signatures that current certificates use @astrizi2024;
@gidney2021. TLS uses digital signatures to authenticate the server, so a
quantum computer affects authentication as well as key exchange @astrizi2024. The move to
post-quantum authentication also requires coordinated changes in certification
authorities (CAs), Online Certificate Status Protocol (OCSP) responders and
Certificate Revocation List (CRLs) @astrizi2024. During key establishment, an
ephemeral public key is sent as part of the handshake @fips203;
@rfc9846, but certificate authentication repeats public keys and signatures
across several certificates and their signed evidence @rfc9846; @mtc.

Certificate Transparency (CT) logs sign a timestamp that promises to include a
submitted certificate in their log, and CT log data has grown as the
certificate ecosystem has grown @scheitle2018. A CA signs each certificate and
the links between certificates in a chain @rfc9846. Because the handshake
repeats these public keys and signatures across the chain and the other
authentication messages, the size of each signature affects the total bytes
that a server sends before the handshake is complete @fips204; @fips205.
This also increases the size of certificates globally and therefore their cost of storage for actors of the WebPKI.

#block(
  inset: (x: 12pt, y: 8pt),
  fill: white,
  stroke: (left: 2.5pt + black),
  text(style: "italic")[
    This article asks whether the size and performance of standardized
    post-quantum signatures limit the scalability of TLS 1.3 certificate
    authentication in the WebPKI, and which architectures (Merkle Tree
    Certificates, composite X.509 signatures, chain reduction) could keep that
    authentication within practical byte and round-trip budgets.
  ],
)

== Research Question and Hypotheses

The cited standards and measurements support three testable hypotheses.

+ *H1 (wire cost).* Repeated public keys and signatures make the post-quantum
  authentication payload large against a bounded initial sending allowance:
  the two-certificate model sends two public keys and three signatures
  @rfc9846, and ML-DSA-65 alone would contribute 13,831 bytes, or 94.7% of a
  14,600-byte allowance @fips204.
+ *H2 (architecture).* MTC and chain reduction can lower the transmitted
  authentication payload, while composite signatures add component material
  @mtc; @composite; @cabbr.
+ *H3 (evidence).* No cited option is shown to restore a one-round-trip
  handshake at Internet scale, because the evidence comes from a draft, a
  standard and one bounded classical-signature experiment
  @mtc; @composite; @cf-mtc-2026.

The analysis combines sizes from standards with deployment reports and
measurement studies; byte totals and packet counts derived from these inputs
are estimates rather than new measurements. Section 2 describes the handshake
and the primitives on which the model rests.

= Background and State of the Art

== The TLS 1.3 Handshake and the WebPKI

TLS 1.3 was published in August 2018 and removed one round trip from the full
handshake compared with TLS 1.2 @sikeridis2020. A trust-anchor certificate may be
omitted when the peer already holds it @rfc9846, so the analytical model
transmits a leaf and an intermediate certificate but not the root @rfc9846. This
serves as the model's scenario for one chain; it is not a description of every
deployed chain. Certificate validation also depends on CAs, revocation
responders and trust stores, which any authentication change has to update
@astrizi2024. X.509 certificates in current WebPKI deployments usually range
from 0.5 kB to 1.5 kB, chains usually contain two to four certificates, and 77%
of the chains in one measurement used one or two intermediate CAs
@sikeridis2020. Common certificates carry extensions such as Signed Certificate
Timestamps, Online Certificate Status Protocol responses and Subject
Alternative Names; the cited measurement excluded these fields, which can push
a conventional certificate above 1.5 kB @sikeridis2020.

The certificate ecosystem is wider than any single measurement source.
VanderSloot et al. compared passive monitoring, active scans and Certificate
Transparency (CT) logs; they found that aggregated CT logs and Censys snapshots
complement each other and together cover over 99% of the certificates found by
the compared techniques, and that they still missed 1.5% of the certificates
observed in a crawl of .com, .net and .org domains @vandersloot2016. Scheitle et
al. report that certificates in CT logs grew exponentially, that 33% of
established connections supported CT, and that data from CT logs was used to
identify scanning targets within minutes of certificate issuance
@scheitle2018. The transition also has an administrative scale: Astrizi and
Custódio note that CAs must support classical and post-quantum algorithms during
the transition, and that generating new keys and certificates for millions of
TLS servers is complex and slow, with smaller organisations and IoT devices
facing larger delays @astrizi2024.

== The Quantum Threat

Shor's algorithm breaks the RSA and elliptic-curve assumptions on which current
public-key cryptography depends @astrizi2024; @gidney2021. Gidney and Ekerå
estimated that factoring RSA-2048 in eight hours would require about 20 million
noisy qubits under their stated assumptions, a resource estimate that makes no
prediction about when such a machine will exist @gidney2021. Their stated
platform assumptions include a physical gate error rate of $10^{-3}$, a
surface-code cycle time of 1 microsecond and a reaction time of 10 microseconds,
and they report a spacetime volume about one hundred times smaller than
comparable earlier estimates @gidney2021. In their abstract circuit model,
factoring an $n$-bit RSA integer uses about $3n$ logical qubits, which gives
roughly 6,200 logical qubits for a 2048-bit modulus before the error-correction
overhead represented by the 20 million physical qubits @gidney2021.
The symmetric case differs: Grassl et al. analyze Grover's algorithm as an
exhaustive key search and estimate the qubits and Clifford+T gates needed to
attack AES, the Advanced Encryption Standard, assuming knowledge of a few
known plaintext and ciphertext pairs @grassl2016. Their iteration count scales
as $2^{n/2}$ for an $n$-bit key, so AES-128 needs about $2^{64}$ Grover
iterations and AES-256 about $2^{128}$ @grassl2016. The reported cost stays
high, from 2,953 to 6,681 logical qubits and from about
$9 times 10^{25}$ to $4 times 10^{45}$ T gates, and the authors state that
running the circuit on an actual device seems challenging even without error
correction @grassl2016.
.hese estimates use the same basis: logical qubit counts for the circuits, before error correction @gidney2021; @grassl2016.
Factoring RSA-2048 needs about 6,200 logical qubits before error-correction overhead @gidney2021, while AES key search needs 2,953 to 6,681 logical qubits without error correction and
very large gate counts at current key sizes @grassl2016. The quantum threat therefore affects public-key authentication and symmetric encryption differently, as asymmetric encryption is essentially broken
while asymmetric encryption is only weakened @gidney2021; @grassl2016. Changing authentication is also an organisational problem, because trust stores, certificate authorities, online certificate status
checking services and certificate revocation lists must change together @astrizi2024. The next section, Overview of the Primitives, starts with tables
comparing key and signature sizes.

== Overview of the Primitives

@tab-kem and @tab-dsa compare key-establishment and signature sizes in bytes,
using the security levels of the National Institute of Standards and Technology
(NIST), published as Federal Information Processing Standards (FIPS) 203, 204
and 205 @fips203; @fips204; @fips205. ML-KEM denotes the Module-Lattice-Based
Key-Encapsulation Mechanism: the sender uses the public encapsulation key to
generate a ciphertext and a shared secret, transmits the ciphertext rather than
the secret, and the receiver recovers the same secret with its private
decapsulation key @fips203. The signature table separates final FIPS parameter
sets from FN-DSA, the Fast Fourier Transform (FFT)-over-NTRU lattice-based digital signature algorithm,
for which no final parameter table exists @fndsa; @fips206. Computational
performance is not benchmarked in this article, because published benchmarks
depend on implementation and hardware @sikeridis2020; @tasopoulos2022;
@zheng2024.

#figure(
  scope: "parent",
  placement: auto,
  table(
    columns: (1.2fr, 1.3fr, auto, auto, auto),
    align: table-align(left, left, center, right, right),
    [Scheme],
    [Family],
    [NIST level],
    [Public key / share (B)],
    [Ciphertext / response (B)],

    [ML-KEM-512], [Module lattice], [1], [800], [768],
    [ML-KEM-768], [Module lattice], [3], [1,184], [1,088],
    [ML-KEM-1024], [Module lattice], [5], [1,568], [1,568],
  ),
  caption: [
    Key-establishment sizes. ML-KEM values are encapsulation keys and
    ciphertexts from FIPS 203 @fips203.
  ],
)<tab-kem>

#figure(
  scope: "parent",
  placement: auto,
  table(
    columns: (1.35fr, 1.25fr, auto, auto, auto),
    align: table-align(left, left, center, right, right),
    [Scheme],
    [Family / status],
    [NIST level],
    [Public key (B)],
    [Signature (B)],

    [ML-DSA-44], [Module lattice, FIPS 204], [2], [1,312], [2,420],
    [ML-DSA-65], [Module lattice, FIPS 204], [3], [1,952], [3,309],
    [ML-DSA-87], [Module lattice, FIPS 204], [5], [2,592], [4,627],
    [SLH-DSA-128s], [Hash-based, FIPS 205], [1], [32], [7,856],
    [SLH-DSA-128f], [Hash-based, FIPS 205], [1], [32], [17,088],
    [SLH-DSA-192s], [Hash-based, FIPS 205], [3], [48], [16,224],
    [SLH-DSA-192f], [Hash-based, FIPS 205], [3], [48], [35,664],
    [SLH-DSA-256s], [Hash-based, FIPS 205], [5], [64], [29,792],
    [SLH-DSA-256f], [Hash-based, FIPS 205], [5], [64], [49,856],
    [FN-DSA],
    [Falcon; NTRU lattice; ongoing],
    [not final],
    [not final],
    [not final],
  ),
  caption: [
    Standardized signature sizes and FN-DSA status. FIPS 205 gives the same
    sizes for SHA2 and SHAKE variants; in the SLH-DSA parameter-set names, the
    suffix `s` denotes relatively small signatures and the suffix `f` denotes
    relatively fast signature generation @fips204; @fips205; @fndsa; @fips206.
  ],
)<tab-dsa>

Among the standardized options ML-DSA offers moderate key and signature sizes
@fips204, while SLH-DSA has small public keys and much larger signatures
@fips205; these size differences alone do not establish relative signing or
verification speed @fips204; @fips205. The tables show two different cost
profiles. ML-DSA-65 has a 1,952-byte public key and a 3,309-byte signature, so
one signature is about 1.7 times its public key; SLH-DSA-128s has a 32-byte
public key and a 7,856-byte signature, so its signature is about 245 times its public
key @fips204; @fips205. A 2020 performance study measured the hash-based
candidate SPHINCS+ and the lattice candidates Dilithium II and Falcon 512: on a
cloud instance, signing took 62.7 ms, 0.41 ms and 6.50 ms respectively
@sikeridis2020. Those measurements used round-2 candidates and unoptimised code,
so they show that sizes and computation costs differ by family rather than
establishing final FIPS 204 or FIPS 205 performance @sikeridis2020.

The NIST level column in @tab-dsa maps to the security categories used by the
standards: level 1 corresponds to exhaustive key search on AES-128, level 3 to
AES-192 and level 5 to AES-256, while ML-DSA-44 sits at level 2 @fips204;
@fips205; @grassl2016. The key encapsulation mechanism (KEM) table also shows the scale difference between
key establishment and authentication: ML-KEM-768 uses a 1,184-byte encapsulation
key and a 1,088-byte ciphertext @fips203, and Schwabe et al. note that signature
schemes generally have larger public keys and signatures than KEM public keys
and ciphertexts @kemtls2020. Classical certificate material is much smaller:
Sikeridis et al. list ECDSA-384 public keys and signatures at 48 bytes each and
RSA-3072 signatures at 384 bytes, which is far below the 0.5 to 1.5 kB
certificate size they report, so most bytes of a classical certificate are
metadata and framing @sikeridis2020.

== Standardization and the Bottleneck

NIST began a public post-quantum standardization process in 2016 @astrizi2024
and finalized FIPS 203, FIPS 204 and FIPS 205 in August 2024 @fips203; @fips204;
@fips205. It selected Falcon for ongoing standardization as FN-DSA without a
final FIPS 206 parameter table @fips206. The bottleneck examined in this
article is the repetition of keys and signatures across authentication messages,
not a claim that every large primitive breaks every handshake @mtc. With these
sizes and the handshake structure, Section 3 quantifies the authentication
payload for the stated model.

= Problem Quantification: the Cost of Post-Quantum Authentication

== Size Comparison and Chain Growth

The analytical model follows a server flight with a leaf and an intermediate
certificate and one `CertificateVerify` message, and it omits the root
@rfc9846, as drawn in @fig-chain. Each certificate carries one public key and
the signature of the CA above it, and `CertificateVerify` carries one signature
by the leaf key @rfc9846, so the key and signature payload is
`P = 2 × public key + 3 × signature` @fips204; @fips205. Signatures would dominate
it: they would be 71.8% of the 13,831-byte ML-DSA-65 payload and 99.7% of the
23,632-byte SLH-DSA-128s payload @fips204; @fips205. The MTC draft gives a
separate example with a directly trusted intermediate, in which a leaf
signature and two CT Signed Certificate Timestamps add 3 × 2,420 = 7,260 bytes
under ML-DSA-44 and 3 × 3,309 = 9,927 bytes under ML-DSA-65 @mtc; @fips204; its
chain and accounting differ from this model, so the totals are not directly
comparable.

#figure(
  kind: image,
  placement: auto,
  chain-diagram,
  caption: [
    Certificate chain of the analytical model, with ML-DSA-65 sizes. Each
    certificate carries one public key and the signature of the CA above it;
    `CertificateVerify` carries a signature by the leaf key. The root is not
    sent, so the server sends two public keys and three signatures. Omitting
    the intermediate (Section 4.3) would remove one key and one signature, 5,261 B.
    Based on @rfc9846; @fips204.
  ],
)<fig-chain>

== Handshake-Level Consequences

TLS 1.3 has a one-round-trip handshake mode, but a certificate profile still
has to fit within the initial sending allowance of the network carrying it
@rfc9846. For the packet estimates below the model assumes a 1,460-byte maximum
segment size (MSS), ten initial Transmission Control Protocol (TCP) segments
and a 14,600-byte initial congestion window; these are analytical assumptions
for one scenario rather than protocol limits or universal measurements.

@tab-budget reports lower bounds for the full handshake, because the payload
excludes X.509 metadata and extensions, TLS framing, Signed Certificate
Timestamps, OCSP responses, key shares, other handshake messages and
retransmissions @rfc9846. Minimum packet count is the analytical calculation
`ceil(P / 1,460)`, and the wire lower bound adds an allowance of 40 bytes per
packet for Internet Protocol version 4 (IPv4) and TCP headers without options.
Actual metadata, TLS records and packetization can increase these values
@rfc9846.

#figure(
  scope: "parent",
  placement: auto,
  table(
    columns: (1.35fr, auto, auto, auto, auto),
    align: table-align(left, right, right, right, right),
    [Scheme],
    [Payload P (B)],
    [Min. packets],
    [Wire lower bound (B)],
    [P / window],

    [ML-DSA-44], [9,884], [7], [10,164], [67.7%],
    [ML-DSA-65], [13,831], [10], [14,231], [94.7%],
    [ML-DSA-87], [19,065], [14], [19,625], [130.6%],
    [SLH-DSA-128s], [23,632], [17], [24,312], [161.9%],
    [SLH-DSA-128f], [51,328], [36], [52,768], [351.6%],
    [SLH-DSA-192s], [48,768], [34], [50,128], [334.0%],
    [SLH-DSA-192f], [107,088], [74], [110,048], [733.5%],
    [SLH-DSA-256s], [89,504], [62], [91,984], [613.0%],
    [SLH-DSA-256f], [149,696], [103], [153,816], [1,025.3%],
  ),
  caption: [
    Analytical lower bounds for the stated two-certificate model, not measured
    handshakes. Each row applies one scheme uniformly to two public keys and
    three signatures. Packet and wire estimates use the stated MSS and header
    assumptions. Window use is `P / 14,600`. Primitive inputs: @fips204;
    @fips205. Message structure: @rfc9846.
  ],
)<tab-budget>

ML-DSA-65 would leave 769 bytes of the assumed window for all the excluded material
@fips204, while ML-DSA-87 and every listed SLH-DSA row would exceed the window on
payload alone @fips204; @fips205. Crossing this scenario boundary does not by
itself prove an extra application round trip @rfc9846. Latency also depends on
congestion control, loss, packetization and implementation behavior, which
measurement studies report for specific devices and networks @sikeridis2020;
@tasopoulos2022; @zheng2024.

Measured baselines give a comparison point for the model. Sikeridis et al. report an
ECDSA-384 chain with one intermediate as 1.34 kB and its `CertificateVerify` as
0.05 kB, a total of 1.39 kB, so the 13,831-byte ML-DSA-65 model payload would be about
ten times that measured classical total @sikeridis2020; @fips204. In the same
measurements, a Dilithium II chain grew from 6.90 kB with one intermediate to
10.42 kB with two intermediates, a 3.52 kB increase, while an ECDSA-384 chain
grew from 1.34 kB to 2.15 kB, a 0.81 kB increase @sikeridis2020. These values
use a round-2 parameter set and a different test setup from the FIPS tables, but
they show the same per-certificate growth mechanism @sikeridis2020; @fips204.
Sikeridis et al. also report median handshake times over global paths of 131.54
ms for RSA-3072, 140.20 ms for Dilithium II, 276.55 ms for Dilithium IV (the Round-2 parameter set at NIST security level 3, the predecessor of ML-DSA-65 @fips204) and
553.15 ms for SPHINCS+, increases of 6.58%, 110.22% and 320.49% respectively over
RSA-3072, and associate the larger increases with certificate data size crossing
the TCP congestion window @sikeridis2020.

@fig-budget plots the lattice schemes and the smallest SLH-DSA set against the
assumed window: only ML-DSA-44 (7 packets) and ML-DSA-65 (10 packets) would fit in
the ten-segment window, while the remaining rows of @tab-budget would need 14 to 103
packets, up to 10.3 times the allowance for SLH-DSA-256f @fips204; @fips205.
The ordering follows signature size, so the switch from lattice to hash-based
signatures changes the packet count substantially @fips204; @fips205.

#figure(
  kind: image,
  placement: auto,
  budget-chart,
  caption: [
    Key and signature payload of the two-certificate model against the assumed
    14,600-byte initial window. Signatures (grey) dominate every bar; the
    SLH-DSA-128s keys are 64 B. Larger SLH-DSA sets are in @tab-budget.
    Analytical values from @fips204; @fips205.
  ],
)<fig-budget>

TLS can send a HelloRetryRequest (HRR) to request a new key share after the
first `ClientHello`, but a large certificate chain does not automatically
trigger an HRR @rfc9846. Post-quantum handshake studies report costs that
depend on the algorithm, device and network @sikeridis2020; @tasopoulos2022;
@zheng2024, whereas the packet counts above are analytical calculations rather
than latency measurements.

@fig-handshake shows where this cost sits in the handshake @rfc9846.

#figure(
  kind: image,
  scope: "parent",
  placement: auto,
  hs-diagram,
  caption: [
    TLS 1.3 full handshake. The shaded messages carry the server's certificate
    chain and its `CertificateVerify` signature, where post-quantum keys and
    signatures add bytes; model: leaf + intermediate, root omitted, Signed
    Certificate Timestamps excluded. Based on @rfc9846.
  ],
)<fig-handshake>

== Second-Order Costs

@fig-ct summarizes how Certificate Transparency touches the handshake. A CT log
returns a Signed Certificate Timestamp (SCT), a signed promise to include the
certificate @scheitle2018, and SCT and OCSP signatures add significant data to
the handshake; the chains measured by Sikeridis et al. excluded them
@sikeridis2020. In the MTC example two SCTs account for two of the three
signatures in the 9,927-byte figure @mtc; @fips204. Log entries contain a public
key and a CA signature, so larger values increase log storage @mtc. The
CA/Browser Forum schedule lowers maximum subscriber-certificate validity from
200 days on 15 March 2026 to 100 days in 2027 and 47 days in 2029, so a
certificate can be renewed about 4.3 times as often (200/47) @cabbr, and
shorter lifetimes raise the rate of new log entries @mtc.

#figure(
  kind: image,
  placement: auto,
  ct-diagram,
  caption: [
    Certificate Transparency in the WebPKI. Each SCT returned by a log travels
    with the certificate and adds a signature to the handshake; the public log
    is read by monitors, which spot unauthorized certificates. Based on
    @scheitle2018; @mtc; @sikeridis2020.
  ],
)<fig-ct>

== The Scalability Limit

In the stated model the key and signature payload would rise from 9,884 bytes for
ML-DSA-44 to 19,065 bytes for ML-DSA-87 and 23,632 bytes for SLH-DSA-128s
@fips204; @fips205. Larger flights can therefore need more packets and
additional sending rounds, but they do not automatically change the TLS message
sequence or make a one-round-trip handshake impossible @rfc9846;
@sikeridis2020.

For ML-DSA-65 the cited figures support a three-case comparison. The full
two-certificate model payload would be 13,831 bytes, or 94.7% of the 14,600-byte
allowance; omitting the intermediate would remove one public key and one signature,
or 5,261 bytes, and would leave 8,570 bytes, or 58.7%; and the MTC draft example is
9,927 bytes, or 68.0%, under different accounting @fips204; @mtc. The draft's
hourly landmark-relative proof is 736 bytes, or 5.0% of the allowance, and the
draft presents that value as a proof component rather than a complete handshake
cost @mtc. The three cases remove bytes at different points and assume different
client state and issuance arrangements, so they are not directly comparable
@mtc; @cabbr.

Three mechanisms address different parts of this gap: MTC shares signed log
state across certificates, composite signatures add a classical component, and
chain reduction omits a transmitted chain element @mtc; @composite; @cabbr.
They differ in where they remove bytes and in the maturity of the evidence
available for each. Section 4 examines them in turn.

= Candidate Architectures

== Merkle Tree Certificates

MTC remains an Internet-Draft: revision 09 is dated 2 December 2026 and entered
Working Group Last Call on 11 December @mtc. Cloudflare reports a bounded 2026
Chrome Beta experiment with a bootstrap certification authority on selected
free-plan domains, which served billions of MTCs to 50% of Chrome Beta 146 and
began winding down in August @cf-mtc-2026. The experiment used classical
signatures and fell back to traditional chains when landmark-relative
certificates could not be negotiated; Cloudflare described landmark MTCs as 9%
faster at the median than its classical signature chain, attributed most of
that benefit to intermediate elision, and did not define the timing metric in
that statement @cf-mtc-2026. That figure comes from one experiment with
classical signatures and is not a general post-quantum latency result.
Cloudflare targets early 2027 for a CA supporting MTC, subject to admission to
Chrome's Quantum-resistant Root Store @cf-mtc-2026, and general browser,
root-program and CA support is not established by this source @cf-mtc-2026.

In a conventional X.509 chain a CA signs each certificate @rfc9846. MTC inverts
the order used with CT: the CA first adds the certificate information to an
append-only issuance log and then obtains signatures over log state @mtc. In
@fig-merkle a subtree covers an interval of log entries, and an inclusion proof
is the list of sibling hashes that connects one entry to the subtree root @mtc.
A *standalone* certificate carries the entry, the inclusion proof and the CA and
external cosignatures on that subtree, which the client verifies against its
trust policy; these signatures cover many entries but still travel with each
certificate @mtc. A *landmark-relative* certificate omits them, because the
client already holds and trusts the subtree root as a landmark @mtc. This needs
processing delay and up-to-date client state, so the draft recommends deploying
a standalone certificate alongside and does not define landmark distribution as
one universal protocol @mtc.

#figure(
  kind: image,
  placement: auto,
  merkle-diagram,
  caption: [
    Merkle tree of an MTC issuance log and the inclusion proof for one entry.
    The thick path is what the client recomputes from the entry and the grey
    proof hashes. Based on @mtc.
  ],
)<fig-merkle>

Proof size grows with the logarithm of the subtree size: each doubling adds one
32-byte SHA-256 hash, and 32 hashes, or 1,024 bytes, suffice for up to $2^32$
entries @mtc. Under the draft's stated issuance rate and checkpoint interval, a
standalone proof has 12 hashes (384 bytes) plus the required signatures, while
an hourly landmark-relative proof has 23 hashes (736 bytes) and no subtree
signatures @mtc. Even 1,024 bytes is 30.9% of one 3,309-byte ML-DSA-65 signature
@fips204, so the two forms trade signature bytes for client state rather than
proof bytes @mtc.

MTC changes the trust model: clients must trust the CA and an accepted
combination of cosigners, cosigners check append-only operation and may mirror
the log, and monitors observe issuance @mtc. The design therefore moves some
authority from repeated per-certificate signatures to signed log state and its
governance, a security property that the draft proposes rather than one
measured in deployment @mtc.

Under draft section 12.7 no new certificate-level revocation mechanism is
defined, and existing CRL and OCSP mechanisms apply unchanged @mtc. Section 7.5
separately lets relying parties revoke ranges of serial numbers; that index-based
mechanism can exclude old, unknown or distrusted log entries and is
complementary to CRLs and OCSP rather than a replacement for them @mtc.

== Composite Certificates and Hybrid Approaches

RFC 10073, a Proposed Standard dated November 2026, defines composite ML-DSA
signatures that combine ML-DSA with a traditional algorithm in one X.509
public key and signature @composite. RFC 10073 requires verification of all
component signatures and provides existential unforgeability under
chosen-message attack (EUF-CMA) security when at least one component has that
property and the prehash is collision resistant, but none of its combinations
provides strong unforgeability under chosen-message attack (SUF-CMA) security
against a quantum adversary, so replacing ML-DSA can reduce security where that
distinction matters @composite. Because the composite form carries both
component keys and signatures, it does not reduce the large ML-DSA material
either @fips204. Bindel et al. define X.509-compliant hybrid certificates that
combine classical and post-quantum algorithms for the transition period
@bindel2019. Because both components travel in the certificate and in each
signature, the composite form cannot remove the post-quantum key or signature;
it adds the traditional component on top of them @composite; @bindel2019. The
EUF-CMA property in RFC 10073 means that a verifier accepts the combination only
if all component signatures verify, which matches the composite encoding
@composite. The cited standardization and software sources give no evidence of
widespread implementation or WebPKI deployment for either form @composite;
@bindel2019.

Hybrid key agreement and hybrid KEMTLS variants target the transition path
around certificates @astrizi2024. Astrizi and Custódio note that a complete
post-quantum TLS transition requires updates across CAs, OCSP responders and
CRLs; their hybrid KEMTLS variant keeps existing ECDSA certificates and defers
post-quantum authentication while adding an identity-based post-quantum
component to key exchange @astrizi2024. They estimate that reusing existing
certificates saves 672 to 800 bytes in the ServerHello at NIST security level 1
and 930 to 1,134 bytes at level 3, but their post-quantum Identity-Based Encryption (IBE) ciphertext is
3,488 to 4,144 bytes while the cited NIST KEM candidates produce 699 to 768
bytes at level 1, so the larger ClientKeyExchange outweighs the certificate
saving; sending the Private Key Generator master public key would add another
2,944 to 3,584 bytes @astrizi2024. They also report that KEMTLS needs two round
trips for a full handshake, although a client that already holds the server key
can include its encapsulation in the ClientHello and reach one round trip
@astrizi2024. Key escrow and revocation also arise because a Private Key
Generator issues identity-based secret keys, and the hybrid combiner limits but
does not remove the escrow concern @astrizi2024. Recent work also implements and
assesses ML-KEM-based TLS 1.3 handshakes @zheng2024.

== Removing Intermediaries and Reducing Chains

Omitting an intermediate certificate would avoid transporting its public key
and CA signature (@fig-chain) @rfc9846. Under the uniform-scheme model the calculated saving
is 3,732 bytes for ML-DSA-44, 5,261 bytes for ML-DSA-65, 7,219 bytes for
ML-DSA-87 and 7,888 bytes for SLH-DSA-128s, before metadata; this is an
architectural calculation rather than a measured handshake saving @fips204;
@fips205.

Direct root-to-subscriber issuance would remove the intermediate from the
certification path @rfc9846, but CA/Browser Forum Baseline Requirements section
6.1.7 limits root-key signing to named cases, including subordinate CA
certificates, and do not include subscriber certificates, so that option is
outside current public-WebPKI rules @cabbr. Sikeridis et al. describe root CA
certificates as normally kept offline for security purposes @sikeridis2020, so
direct issuance would also change how often the root key is used. Sikeridis et
al. measured a 3.52 kB
increase when a second intermediate was added to a Dilithium II chain and a 0.81
kB increase for ECDSA-384, consistent with one extra key and one extra signature
per link @sikeridis2020; @rfc9846. The model's 5,261-byte saving for ML-DSA-65 is
larger because ML-DSA-65 uses larger keys and signatures than the round-2
Dilithium II parameter set @fips204; @sikeridis2020.

== Combining Schemes within a Chain

Sikeridis et al. also evaluated a chain that mixes signature algorithms: a chain
using Falcon 1024 and Dilithium IV across its certificates was 6.52 kB, smaller
than the 6.56 kB pure Falcon 1024 chain and the 10.70 kB pure Dilithium IV chain,
and gave a mean handshake time of 18.11 ms against 24.20 ms for pure Dilithium IV
and 27.14 ms for pure Falcon 1024 in their single-intermediate test
@sikeridis2020. The
drawback they state is that the verifier must support both signature algorithms
@sikeridis2020. This combination addresses the different signing and verification
costs across a chain rather than the size of a single post-quantum signature, and
it predates the final FIPS 204 parameter sets @sikeridis2020; @fips204.

== Implementation and Constrained-Device Evidence

Performance evidence depends on the device and the implementation. Tasopoulos et
al. evaluated a post-quantum TLS 1.3 variant on an ARM Cortex-M4 board with a 180
MHz clock, 2 MB of flash and 256 KB of SRAM, and reported execution time, memory
use and network traffic for nearly all algorithms selected by NIST
@tasopoulos2022. The authors describe their work as the first systematic
evaluation of timing, memory and network traffic for nearly all NIST selections
and Round 4 candidates on such embedded devices @tasopoulos2022. Sikeridis et al. also measured sign and verify times on server and
client machines @sikeridis2020.
Zheng et al. implemented ML-KEM with AVX-512 instructions, reported up to 1.64
times the speed of their AVX2 implementation and a 3.5 to 4.9 times faster batch
key generation, and observed more TLS 1.3 handshakes per second in both
post-quantum-only and hybrid modes @zheng2024. Zheng et al.'s result concerns
key establishment rather than certificate signatures @zheng2024. These results
concern different primitives, devices and implementations; they support the
general point that handshake cost has both a byte component and a computation
component @sikeridis2020; @tasopoulos2022; @zheng2024.

== Complementary Protocol-Level Levers

TLS pre-shared-key (PSK) resumption can avoid a new full certificate
authentication when resumption is used @rfc9846. KEM
authentication forms a separate research direction, in which KEMTLS
replaces handshake signatures with KEM operations and changes the handshake flow
@kemtls2020. Schwabe et al. report that a size-optimized post-quantum
instantiation needs less than half the bandwidth of a size-optimized
post-quantum TLS 1.3, while a speed-optimized instantiation reduces server CPU
cycles by almost 90%, reduces communication size, allows the client to send
encrypted application data earlier, and removes signature code from the server
trusted code base @kemtls2020. It is a research proposal rather than a deployed
WebPKI mechanism or a drop-in replacement with identical round trips @kemtls2020;
@astrizi2024. Section 5 compares these options on common criteria and separates
their evidence levels.

= Comparative Analysis and Discussion

== Evaluation Criteria

Because standardization, implementation and deployment are separate evidence
levels @mtc; @composite; @cabbr; @kemtls2020, the comparison weighs wire cost,
latency evidence, security and trust changes, and deployability without ranking
across those levels.

The criteria do not vary in the same direction. Bytes and packet count control whether a
server flight crosses the TCP congestion window and adds a round trip, while
signing and verification costs affect server CPU time and client wait time.
Sikeridis et al. measured smaller chain and signature sizes for Falcon 512 than
for Dilithium II but a longer signing time, 6.50 ms against 0.41 ms on a cloud
instance, and their handshake times depend on both @sikeridis2020. Zheng et al.
show a similar dependence on implementation for ML-KEM: AVX-512 code reached up
to 1.64 times the speed of AVX2 code and raised handshake rates @zheng2024. A
comparison that reports only signature size therefore leaves part of the latency
evidence unresolved @sikeridis2020; @zheng2024.

== Architecture and Evidence Matrix

@tab-matrix places architectural properties next to maturity evidence and leaves
deployment unrated where the checked sources provide no score.

#figure(
  scope: "parent",
  placement: auto,
  table(
    columns: (1.05fr, 1.25fr, 1.35fr, 1.45fr, 1.35fr),
    [Architecture],
    [Wire cost],
    [Latency evidence],
    [Security and trust],
    [Deployability],

    [MTC standalone],
    [Proof plus required cosignatures],
    [No general post-quantum latency measurement],
    [Signed log state; trusted cosigner policy],
    [Draft in Working Group Last Call; bounded experiment],

    [MTC landmark-relative],
    [Proof; omits subtree cosignatures],
    [Reported 9% faster at median; metric undefined in one classical-signature experiment],
    [Requires current trusted landmark state],
    [Same experiment; no general deployment shown],

    [Composite X.509],
    [Adds traditional component material],
    [No comparative deployment measurement cited],
    [All components must verify; SUF-CMA limitation],
    [RFC 10073; WebPKI deployment not shown],

    [Direct root issuance],
    [Would omit intermediate key and signature],
    [No measurement],
    [Concentrates issuance at root],
    [Excluded by current CA/Browser Forum rules],

    [KEMTLS],
    [Replaces handshake signatures with KEM operations],
    [Research results; not WebPKI deployment evidence],
    [Changes authentication and handshake flow],
    [Research proposal],
  ),
  caption: [
    Architecture and evidence comparison. Status claims come from @mtc,
    @composite, @cabbr and @kemtls2020; the experiment figure is reported by
    @cf-mtc-2026. Wire effects are architectural calculations, not deployment
    scores.
  ],
)<tab-matrix>

@tab-matrix also separates the architectures by what their cost depends on. For
MTC, the added cost is split between the proof, whose size grows with the
logarithm of subtree size, and the required cosignatures or landmark state
@mtc. Composite X.509 keeps the existing chain and revocation model but adds a
second key and signature to each certificate and limits strong unforgeability
@composite. Chain reduction saves one key and signature per removed intermediate
but is blocked by issuance rules @cabbr; mixed-signature chains save time in one
measurement but require verifier support for both algorithms @sikeridis2020.
KEMTLS replaces signatures with KEM operations and can remove signature code from
the server trusted code base, at the cost of a changed handshake and, in one
hybrid variant, larger IBE ciphertexts @kemtls2020; @astrizi2024.

The security column also combines different kinds of claim. Composite RFC 10073
provides EUF-CMA when at least one component is secure and the prehash is
collision resistant, but no listed combination provides SUF-CMA against a
quantum adversary @composite. MTC moves authority to signed log state and
requires a trust policy for cosigners @mtc. KEMTLS changes the authentication
mechanism from signatures to KEM decapsulation and, in the identity-based
variant, adds a Private Key Generator that can escrow keys @kemtls2020;
@astrizi2024. These properties are not measured on one scale, so a comparison
should state which security claim it uses @mtc; @composite; @kemtls2020;
@astrizi2024.

Deployability involves different actors as well. Composite X.509 needs CA
issuance and verifier support for both components but keeps existing revocation
paths @composite; @bindel2019. MTC needs log operators, external cosigners,
monitors and, for the landmark form, current client landmark state @mtc. Direct
root issuance requires a change to CA/Browser Forum rules @cabbr. KEMTLS requires
protocol and software changes, and the identity-based hybrid variant also needs
a Private Key Generator and distribution of its master public key @kemtls2020;
@astrizi2024. The cited sources give no comparable effort estimates for these
actors, so deployability remains a qualitative criterion @mtc; @composite;
@cabbr.

The four architectures also remain at different evidence levels. MTC has an
Internet-Draft in Working Group Last Call and one bounded experiment with
classical signatures @mtc; @cf-mtc-2026. Composite ML-DSA has RFC 10073 and a
software implementation but no WebPKI deployment measurement @composite;
@bindel2019. Direct root issuance has no permitted deployment because current
rules exclude it @cabbr. KEMTLS has research designs and performance studies
rather than a WebPKI deployment @kemtls2020; @astrizi2024. Treating these as
equally mature would put a protocol specification at the same level as an
operating deployment @mtc; @composite; @cabbr; @kemtls2020.

== Synthesis: Different Evidence, Different Regimes

MTC can reduce repeated signature material, but its two forms carry different
client-state costs and its evidence is experimental @mtc; @cf-mtc-2026.
Composite X.509 signatures are standardized and add material, and they carry the
limitation on strong unforgeability stated above @composite. Direct root
issuance is excluded by current public-WebPKI requirements @cabbr. KEMTLS is a
research proposal with a different handshake @kemtls2020. With these different
maturity levels, no single ranked migration path follows.

== The Trust Dimension

Wire cost is one criterion among several, and the architectures leave different
trust operations in place. Composite signatures keep certification paths but
require every component to verify @composite, and hybrid certificates add a
transition mechanism within X.509 @bindel2019. MTC places authority in signed
log state, cosigners and monitors, with explicit client trust policies @mtc.
Monitoring already exists in CT as a way to expose divergent or unauthorized
logged certificates, and MTC adds new log and cosigner roles to that arrangement
@scheitle2018; @mtc. Because CT logs make issued names public (@fig-ct), any increase in log entry
size or issuance rate affects storage and public exposure together @mtc;
@scheitle2018. Reduction of maximum certificate lifetimes from 200 days in 2026
to 47 days in 2029 increases issuance events per domain @cabbr. Under the
current MTC draft, CRL and OCSP revocation remains necessary and index-based
revocation is complementary to it @mtc. The wider transition also touches CAs,
OCSP responders and CRLs @astrizi2024. These operational costs therefore have to
be weighed together with byte savings.

== Threats to Validity and Open Questions

These conclusions rest on limited evidence. Cloudflare's experiment reflects a
particular vantage point, used classical signatures and does not represent all
networks @cf-mtc-2026. MTC remains a draft, and FN-DSA has no final parameter
table @mtc; @fips206. The cited post-quantum performance studies depend on
specific devices, implementations and hardware @sikeridis2020; @tasopoulos2022;
@zheng2024. In addition, @tab-budget uses uniform primitive sizes and fixed
packet assumptions, so actual totals vary with certificate profiles, metadata,
chain length, framing and network conditions @rfc9846. Two further limits apply
to the latency evidence: Sikeridis et al. used NIST round-2 candidates rather
than the final FIPS 204 and FIPS 205 parameter sets and excluded SCT, OCSP and
CRL fields from their chains @sikeridis2020, while Tasopoulos et al. measured
one ARM Cortex-M4 board and Zheng et al. measured one x86 instruction-set
extension @tasopoulos2022; @zheng2024. These limits lead to the consequences and
open questions stated in Section 6.

= Toward a Scalable Post-Quantum WebPKI

The figures in Section 3 imply several consequences. Only ML-DSA-44 would fit
inside the stated 14,600-byte allowance with a clear margin (9,884 bytes,
67.7%), and ML-DSA-65 would leave 769 bytes before certificate metadata, SCTs and
revocation responses @fips204; @rfc9846. A deployment study should therefore
report full handshake bytes, packet counts, connection latency percentiles and
failure rates, and it should separate certificate metadata, SCT and revocation
delivery and chain selection, since the lower-bound model excludes them
@sikeridis2020; @tasopoulos2022; @zheng2024; @mtc.

For MTC, standalone and landmark-relative certificates would have to be measured
separately, together with landmark distribution, cosigner verification,
monitoring and revocation rather than the TLS flight alone @mtc. The reported 9%
median benefit also needs repetition with post-quantum signatures and a defined
timing metric, because the experiment used classical signatures and did not
define its metric @cf-mtc-2026. For composite
X.509, measurements would cover both components and establish whether EUF-CMA
is sufficient for the application @composite; hybrid X.509 certificates offer a
transition path but still require certificate and Public Key Infrastructure (PKI) updates @bindel2019;
@astrizi2024. The arithmetic saving from omitting an intermediate is 5,261 bytes
for ML-DSA-65 @fips204, but current CA/Browser Forum rules exclude the direct
root-to-subscriber issuance that would realize this saving @cabbr; measuring the
result would require a change in those rules.

For KEMTLS and identity-based hybrid variants, the cited work reports a
different handshake flow and additional round-trip cost, so any gain has to be
shown against TLS 1.3 on the same network and device @kemtls2020; @astrizi2024.
No cited source establishes that one architecture guarantees one-flight
restoration at Internet scale @mtc; @composite; @cf-mtc-2026. The conclusion is
therefore conditional: MTC and chain reduction can reduce transmitted
authentication material under stated state assumptions, while composite
authentication addresses algorithm transition at additional byte and security
costs @mtc; @composite; @bindel2019. The open questions are the measured cost of
certificate metadata and revocation delivery, the deployment of landmark state,
the acceptance of new rules for root issuance, and the controlled performance of
complete implementations @mtc; @cabbr; @astrizi2024; @zheng2024. Three further
measurements follow from the cited work: CT log growth and SCT verification
cost should be reported separately from the handshake flight, because CT data is
already used for scanning soon after issuance @scheitle2018; @mtc; mixed-signature
chains should be measured against single-algorithm chains under the final FIPS
parameter sets and with clients that support both algorithms @sikeridis2020;
@fips204; and constrained-device results from one ARM Cortex-M4 board remain a
single data point @tasopoulos2022. The identity-based KEMTLS variant also adds a
Private Key Generator whose master public key and escrow model would need
evaluation alongside existing CA and revocation roles @astrizi2024. Section 7
summarizes these findings.

= Conclusion

Because certificate authentication repeats large keys and signatures, the
standardized post-quantum signatures create a scalability problem for TLS
handshakes @fips204; @fips205; @sikeridis2020. In the stated lower-bound model
ML-DSA-65 would use 94.7% of the assumed 14,600-byte sending budget before metadata
and framing, while ML-DSA-87 and all listed SLH-DSA rows would exceed it; this is an
analytical result and not a universal latency or failure measurement @fips204;
@fips205. The evidence therefore supports H1, places conditions on H2, and is
consistent with H3 in the sources checked @rfc9846; @mtc; @composite;
@cf-mtc-2026.

The architectures offer different answers at different levels of maturity. MTC
can amortize signed log state, but standalone certificates retain required
cosignatures and landmark-relative certificates require current client state
@mtc. Composite signatures add component material and carry the same SUF-CMA
limitation @composite. Direct root-to-subscriber issuance is outside current
CA/Browser Forum rules @cabbr. Performance at Internet scale therefore depends
on measured end-to-end deployments, including trust updates, revocation and
client coverage, more than on signature size alone @mtc; @sikeridis2020;
@tasopoulos2022. A controlled deployment across those components remains the
open step before Internet-scale claims can be supported @zheng2024; @astrizi2024.

#colbreak()

#ref-head[References]
#bibliography("references.bib", style: "ieee", title: none)
