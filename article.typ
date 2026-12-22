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
//
// FIXME: generated with Mistral Flash 5, therefore text is watermarked
// Send to another AI that does not have watermark and tell it to remove watermark
#import "style.typ": *
#show: psir-style

// -----------------------------------------------------------
// Unnumbered section titles (Abstract, References)
// -----------------------------------------------------------
#let stitle(t) = block(
  above: 1.0em,
  below: 0.45em,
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
  #text(
    size: 9.5pt,
  )[Mathis Boistault, Jules Baron, Tom Cartier, Noah Chaslin, Bastien Leviautre]
]
#align(center)[
  #text(
    size: 8pt,
    fill: Muted,
  )[ESAIP, École d'ingénieurs · CERADE · Cycle INGÉNIEUR, Promotion IRA 2027]
]
#v(0.4em)

// -----------------------------------------------------------
// ABSTRACT (English, mandatory)
// -----------------------------------------------------------
#stitle[Abstract]

The Web Public-Key Infrastructure (WebPKI) authenticates Hypertext Transfer
Protocol Secure (HTTPS) servers through X.509 certificate chains in Transport
Layer Security (TLS) 1.3 @rfc9846. Compared with Ed25519's 32-byte public key and 64-byte signature, the
Module-Lattice-Based Digital Signature Algorithm (ML-DSA) has much larger
public keys and signatures @fips204; @rfc8032. The Stateless Hash-Based Digital
Signature Algorithm (SLH-DSA) also has much larger signatures, but its public
keys remain small at 32 to 64 bytes depending on the parameter set @fips205;
@rfc8032. The Falcon-based scheme (FN-DSA) remains under standardization,
with no final parameter table @fips206. The analytical model considers a TLS flight with two transmitted
certificates and one `CertificateVerify` message. In this estimate,
ML-DSA-65 contributes 13,831 bytes of key and signature material, or 94.7% of an
analytical initial sending budget of 14,600 bytes @fips204. ML-DSA-87 contributes
19,065 bytes, or 130.6% @fips204. These calculations exclude certificate metadata
and protocol framing @fips204; @rfc9846. The budget is an analytical scenario assumption, not
a protocol limit or a universal measurement. The article compares Merkle Tree
Certificates (MTC), composite X.509 signatures and chain reduction by wire cost,
latency evidence, security and deployability. MTC is an Internet-Draft with a
bounded experiment; Request for Comments (RFC) 10073 standardizes composite
signatures without demonstrating WebPKI deployment; current rules exclude direct
root-to-subscriber issuance @mtc; @cf-mtc-2026; @composite; @cabbr. No cited
option is treated as generally deployed or guaranteed to restore one round trip
@mtc; @cf-mtc-2026; @composite; @trustanchor; @cabbr.

#v(0.3em)
#text(size: 8.5pt)[
  #text(weight: "bold")[Keywords:] post-quantum cryptography · WebPKI · TLS 1.3 ·
  ML-DSA · Merkle Tree Certificates · certificate transparency · handshake
  scalability · composite certificates
]

= Introduction

The migration of the Web Public-Key Infrastructure (WebPKI) to post-quantum
cryptography (PQC) differs for key agreement and authentication @tlsmlkem;
@rfc9846. Cloudflare reports that more than 65% of human traffic reaching its
network uses post-quantum key agreement @cfpq2026. This result concerns key
exchange, not certificate authentication @tlsmlkem; @rfc9846. For authentication,
the checked sources contain standards, a bounded MTC experiment and deployment
plans, not general WebPKI availability @rfc9881; @composite; @cf-mtc-2026.

Let's Encrypt states that recorded traffic could be decrypted later by a
cryptographically relevant quantum computer, while authentication requires a
signature forgery while a connection is active @le-pq-2026. During one key establishment, an ephemeral public key share is
sent as part of the handshake @fips203; @rfc9846.
Authentication can instead carry public keys and signatures in several
certificate-chain certificates and in Certificate Transparency evidence
@fips203; @rfc9846; @mtc. An ML-DSA-65 signature is 3,309 bytes, compared with 64
bytes for Ed25519 @fips204; @rfc8032.

Certification authority (CA) signatures authenticate certificates and links in
the chain @rfc9846. Separately, a
Certificate Transparency (CT) log signs a Signed Certificate Timestamp (SCT) to
promise that it will include the submitted certificate in its log @rfc6962. An
SCT can be embedded in a certificate or carried in a TLS extension @rfc6962;
@rfc9846. When either delivery mechanism places it in the handshake, its
signature adds bytes
@rfc6962; @rfc9846. These repeated items motivate the following research question
@fips204; @fips205; @rfc6962; @rfc9846:

#block(
  inset: (x: 12pt, y: 8pt),
  fill: BoxBg,
  stroke: (left: 2.5pt + Accent),
  text(style: "italic")[
    To what extent do the size and performance of standardized post-quantum
    signatures undermine the scalability of the TLS handshake, and which
    architectures (Merkle Tree Certificates, composite signatures, removal of
    intermediaries) could preserve performance at Internet scale, and what is
    the evidence for their maturity?
  ],
)

The study is a literature-based comparative analysis. It combines sizes from
standards with deployment reports and measurement studies. Byte totals and
packet counts derived for this article are estimates, not new measurements.

= Background and State of the Art

== The TLS 1.3 Handshake and the WebPKI

TLS 1.3 authenticates the server with an X.509 certificate chain in the
`Certificate` message and a `CertificateVerify` signature that proves possession
of the leaf private key @rfc9846. A trust-anchor certificate may be omitted when
the peer already possesses it @rfc9846. The analytical model therefore transmits
a leaf and an intermediate certificate, not the root @rfc9846. This is a scenario
choice, not a claim about every deployed chain. Browser root programs set the CT
and trust-store requirements that an authentication change must meet
@cf-mtc-2026. The size comparison isolates authentication and excludes key
shares, other handshake messages, SCTs and revocation responses as model
assumptions.

== The Quantum Threat

Shor's algorithm breaks the Rivest-Shamir-Adleman (RSA) and elliptic-curve
assumptions used by current public-key cryptography @gidney2021; @sikeridis2020.
Gidney and Ekerå estimated that factoring RSA-2048 in eight hours would require
about 20 million noisy qubits under their stated assumptions @gidney2021. This
estimate is not a prediction of when such a machine will exist @gidney2021.
Authentication still requires early work because trust stores, CA systems, CT
logs, root programs and client software must change together @le-pq-2026.

== The Primitives at a Glance

@tab-kem and @tab-dsa compare key-establishment and signature sizes. All values
are bytes. The National Institute of Standards and Technology (NIST) defines the
security levels @fips203; @fips204; @fips205. Federal Information Processing
Standards (FIPS) 203, 204 and 205 are the cited NIST standards @fips203;
@fips204; @fips205. ML-KEM means Module-Lattice-Based Key-Encapsulation
Mechanism. The sender uses the public encapsulation key to generate a
ciphertext and a shared secret. It sends the ciphertext, not the shared secret,
to the other party, which uses its private decapsulation key to recover the same
shared secret @fips203. The signature table separates final FIPS parameter sets from FN-DSA,
which has no final parameter table @fips206. Computational performance is not
benchmarked in this article; published benchmarks depend on implementation and
hardware @sigzoo.

#figure(
  text(size: 7.4pt, table(
    columns: (1.2fr, 1.3fr, auto, auto, auto),
    align: (left, left, center, right, right),
    inset: (x: 4pt, y: 2pt),
    stroke: 0.4pt + Rule,
    [Scheme],
    [Family],
    [NIST level],
    [Public key / share (B)],
    [Ciphertext / response (B)],

    [X25519], [Elliptic-curve Diffie-Hellman], [–], [32], [32],
    [ML-KEM-512], [Module lattice], [1], [800], [768],
    [ML-KEM-768], [Module lattice], [3], [1,184], [1,088],
    [ML-KEM-1024], [Module lattice], [5], [1,568], [1,568],
  )),
  caption: [
    Key-establishment sizes. X25519 values are public shares in both columns;
    ML-KEM values are encapsulation keys and ciphertexts from FIPS 203
    @fips203; @rfc7748.
  ],
)<tab-kem>

#figure(
  text(size: 7.2pt, table(
    columns: (1.35fr, 1.25fr, auto, auto, auto),
    align: (left, left, center, right, right),
    inset: (x: 4pt, y: 1.8pt),
    stroke: 0.4pt + Rule,
    [Scheme],
    [Family / status],
    [NIST level],
    [Public key (B)],
    [Signature (B)],

    [Ed25519], [Edwards curve, RFC 8032], [–], [32], [64],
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
  )),
  caption: [
    Standardized signature sizes and FN-DSA status. FIPS 205 gives the same
    sizes for SHA2 and SHAKE variants; `s` denotes relatively small signatures
    and `f` denotes relatively fast signature generation
    @fips204; @fips205; @rfc8032; @fndsa; @fips206.
  ],
)<tab-dsa>

ML-DSA combines moderate key and signature sizes among these standardized
options @fips204. SLH-DSA has small public keys but much larger signatures @fips204;
@fips205. These size differences do not establish relative signing or
verification speed @fips204; @fips205. That requires controlled measurements on
named implementations and hardware, which this literature comparison does not
provide @sigzoo.

== Standardization and the Bottleneck

NIST finalized FIPS 203, FIPS 204 and FIPS 205 in August 2024 @fips203;
@fips204; @fips205. Falcon was selected for ongoing standardization as FN-DSA,
but NIST has not published a final FIPS 206 parameter table @fips206. RFC 9881
specifies ML-DSA algorithm identifiers in X.509 certificates @rfc9881. The separate
ML-DSA authentication draft for TLS is active and in the RFC Editor queue, not
a published RFC @rfc9881; @tlsmldsa. The bottleneck studied here is the
repetition of keys and signatures, not a claim that every large primitive breaks
every handshake @mtc.

= Problem Quantification: the Cost of Post-Quantum Authentication

== Size Comparison and Chain Growth

The ML-DSA-65 signature is 3,309 bytes, or 51.7 times the 64-byte Ed25519
signature @fips204; @rfc8032. This ratio is calculated from FIPS 204 and RFC 8032
@fips204; @rfc8032.
The MTC draft gives a separate example: with a directly trusted intermediate,
a leaf signature and two SCTs add 7,260 bytes with ML-DSA-44 and 9,927 bytes
with ML-DSA-65 @mtc. That example uses a different chain and accounting model
@mtc; @rfc9846.

The analytical model considers a server flight with two transmitted certificates,
a leaf and an intermediate, and one `CertificateVerify` message @rfc9846. The
root is omitted as a scenario choice. Each certificate contributes one public key
and one CA signature, and `CertificateVerify` contributes one signature
@rfc9846. The key and signature payload is therefore
`P = 2 × public key + 3 × signature` @fips204;
@fips205; @rfc8032; @rfc9846.

== Handshake-Level Consequences

TLS 1.3 has a one-round-trip handshake mode, but this does not guarantee that
every certificate profile fits the network's initial sending allowance @rfc9846.
For packet estimates only, the model assumes a 1,460-byte maximum segment size
(MSS), ten initial Transmission Control Protocol (TCP) segments, and a 14,600-byte
initial congestion window. These are analytical assumptions, not protocol limits
or universal measurements. QUIC is a protocol name, not an acronym @rfc9000. It
cannot be used on a network path whose maximum User Datagram Protocol (UDP)
payload is below 1,200 bytes @rfc9000. This is a minimum supported datagram size,
not a handshake-size cap @rfc9000. A QUIC server must also expand the payload
of every UDP datagram carrying an ack-eliciting Initial packet to at least
1,200 bytes @rfc9000. Before address validation,
QUIC limits a server to three times the number of bytes received from the client
@rfc9000.

@tab-budget reports lower bounds, not complete handshake sizes. The payload
excludes X.509 metadata and extensions, TLS framing, SCTs, Online Certificate
Status Protocol (OCSP) responses, key shares, other handshake messages and
retransmissions @rfc9846. Minimum packet count is the analytical calculation
`ceil(P / 1,460)`. The wire lower bound adds an analytical allowance of 40 bytes
per packet for Internet Protocol version 4 (IPv4) and TCP headers without options.
Actual metadata, TLS records and packetization can increase these values
@rfc9846.

#figure(
  text(size: 7.2pt, table(
    columns: (1.35fr, auto, auto, auto, auto),
    align: (left, right, right, right, right),
    inset: (x: 4pt, y: 2pt),
    stroke: 0.4pt + Rule,
    [Scheme],
    [Payload P (B)],
    [Min. packets],
    [Wire lower bound (B)],
    [P / window],

    [Ed25519], [256], [1], [296], [1.8%],
    [ML-DSA-44], [9,884], [7], [10,164], [67.7%],
    [ML-DSA-65], [13,831], [10], [14,231], [94.7%],
    [ML-DSA-87], [19,065], [14], [19,625], [130.6%],
    [SLH-DSA-128s], [23,632], [17], [24,312], [161.9%],
    [SLH-DSA-128f], [51,328], [36], [52,768], [351.6%],
    [SLH-DSA-192s], [48,768], [34], [50,128], [334.0%],
    [SLH-DSA-192f], [107,088], [74], [110,048], [733.5%],
    [SLH-DSA-256s], [89,504], [62], [91,984], [613.0%],
    [SLH-DSA-256f], [149,696], [103], [153,816], [1,025.3%],
  )),
  caption: [
    Analytical lower bounds for the stated two-certificate model, not measured
    handshakes. Each row applies one scheme uniformly to two public keys and
    three signatures. Packet and wire estimates use the stated MSS and header
    assumptions. Window use is `P / 14,600`. Primitive inputs: @fips204;
    @fips205; @rfc8032. Message structure: @rfc9846.
  ],
)<tab-budget>

ML-DSA-65 leaves 769 bytes of the assumed window for all excluded material
@fips204. ML-DSA-87 and every listed SLH-DSA row exceed the window on payload
alone @fips204; @fips205. Crossing this scenario boundary does not by itself prove
an extra application round trip @rfc9846; @rfc9000. Latency also depends on
congestion control, loss, packetization and implementation behavior @rfc9000;
@sikeridis2020.

The transport consequences must be separated from protocol mechanisms
@rfc9000; @rfc9846; @sikeridis2020:

- *Packetization and loss.* Larger flights need more packets under the stated
  packet-size assumption. Measurement studies examine latency and failure risks
  on real networks @sikeridis2020.
- *Extra round trips.* TLS can send a HelloRetryRequest (HRR) to request a new
  key share after the first `ClientHello`. A large certificate chain does not
  automatically trigger HRR @rfc9846.
- *Measured latency.* Post-quantum handshake studies report costs that depend
  on the algorithm, device and network @sikeridis2020; @saribas2022. The packet
  counts above are analytical calculations, not latency measurements.

@fig-handshake locates the increasing cost in the server's authentication
messages @rfc9846; @fips204; @fips205. It is a schematic, not a byte-complete
message layout.

#figure(
  block(
    width: 100%,
    inset: 8pt,
    radius: 3pt,
    fill: BoxBg,
    grid(
      columns: (1fr, 2.6fr, 1fr),
      column-gutter: 0.5em,
      row-gutter: 0.5em,
      align: horizon,
      fbox(fill: Accent, stroke: Accent)[#text(fill: white)[Client]],
      fbox[#text(size: 7.5pt, fill: Muted)[TLS 1.3 full handshake]],
      fbox(fill: Accent, stroke: Accent)[#text(fill: white)[Server]],

      fbox[ ],
      block(width: 100%, text(
        size: 7.5pt,
      )[→ `ClientHello`: key shares, `signature_algorithms`]),
      fbox[ ],

      fbox[ ],
      fbox(width: 100%, fill: WarnBg, stroke: Accent2)[
        #text(
          size: 7.5pt,
        )[← `ServerHello`, `EncryptedExtensions`, `Certificate`, `CertificateVerify`, `Finished`]
        #linebreak()
        #text(
          size: 6.8pt,
          fill: Muted,
        )[model: leaf + intermediate; root omitted; SCTs excluded]
      ],
      fbox[ ],

      fbox[ ], block(width: 100%, text(size: 7.5pt)[→ `Finished`]), fbox[ ],
    ),
  ),
  caption: [
    TLS 1.3 full handshake, highlighting the `Certificate` and
    `CertificateVerify` messages. Redrawn from @rfc9846.
  ],
)<fig-handshake>

== Second-Order Costs

The MTC draft states that CT log entries contain a public key and a CA signature,
so larger values increase log storage @mtc. It also links shorter certificate
lifetimes to a higher rate of new log entries @mtc. The CA/Browser Forum schedule
sets maximum subscriber-certificate validity at 200 days from 15 March 2026,
100 days from 15 March 2027, and 47 days from 15 March 2029 @cabbr. These changes
affect issuance and logging infrastructure as well as the handshake @mtc; @cabbr.

== The Scalability Limit

In the stated model, the key and signature payload rises from 256 bytes for
Ed25519 to 13,831 bytes for ML-DSA-65 and 23,632 bytes for SLH-DSA-128s
@fips204; @fips205; @rfc8032. These values are calculated from the cited
primitive sizes @fips204; @fips205; @rfc8032. The model's TCP sending
allowance is an analytical assumption, while QUIC congestion and anti-
amplification limits constrain how much data a sender can transmit before
further feedback @rfc9000. Larger flights can therefore require more packets
and additional sending rounds, but they do not automatically change the TLS
message sequence or make a one-round-trip handshake impossible @rfc9846;
@sikeridis2020.

Three responses address different parts of this gap @mtc; @composite;
@trustanchor. MTC shares signed log state
across certificates, composite signatures add a classical component, and chain
reduction would omit a transmitted chain element @mtc; @composite; @trustanchor.
Section IV states each mechanism and its evidence before Section V compares them.

= Candidate Architectures

== Merkle Tree Certificates

MTC remains an Internet-Draft @mtc. Revision 09 is dated 2 December 2026 and
entered Working Group Last Call on 11 December @mtc. Cloudflare reports a
bounded 2026 Chrome Beta experiment with a bootstrap certification authority on
selected free-plan domains @cf-mtc-2026. It served billions of MTCs to 50% of
Chrome Beta 146 and began winding
down in August @cf-mtc-2026. The experiment used classical signatures and fell
back to traditional chains when landmark-relative certificates could not be
negotiated @cf-mtc-2026. Cloudflare described landmark MTCs as 9% faster at the
median than its classical signature chain and attributed most of that benefit to
intermediate elision @cf-mtc-2026. The report does not define the timing metric
in that statement @cf-mtc-2026. This is evidence from one experiment, not a
general post-quantum latency result @cf-mtc-2026. Cloudflare targets early
2027 for a CA supporting MTC, subject to admission to Chrome's Quantum-resistant
Root Store @cf-mtc-2026. Let's Encrypt describes planned staging and production
work rather than completed deployment @le-pq-2026. General browser, root-program
and CA support is not established by these sources @cf-mtc-2026; @le-pq-2026.

In a conventional X.509 chain, a CA signs each certificate and a client checks
the resulting certification path @rfc9846. Merkle Tree Certificates (MTC) invert
the order used with CT: the CA first adds certificate information to an
append-only issuance log, then obtains signatures over log state @mtc. A
checkpoint describes the log state at a tree size @mtc. A subtree covers a
smaller interval @mtc. An inclusion proof contains the hashes needed to connect
one log entry to a subtree root @mtc.

A *standalone* MTC certificate contains the certificate information, an
inclusion proof and the CA and external cosignatures required for that subtree
@mtc. The client checks the inclusion proof and verifies the required
cosignatures against its configured trust policy @mtc. These signatures cover
many entries, but they still travel with each standalone certificate @mtc.

A *landmark-relative* certificate omits those subtree cosignatures @mtc. It
instead relies on active landmark subtrees that the relying party obtained and
trusts before the handshake @mtc. This option requires processing delay and
sufficiently up-to-date client state @mtc. The draft therefore recommends
deploying a corresponding standalone certificate and selecting between the forms
@mtc. Landmark distribution is not specified as one universal protocol @mtc.

#figure(
  block(
    width: 100%,
    inset: 8pt,
    radius: 3pt,
    fill: BoxBg,
    grid(
      columns: (1fr, auto, 1fr, auto, 1.3fr),
      column-gutter: 0.4em,
      align: horizon,
      fbox[CA adds entry#linebreak() to issuance log],
      [#text(fill: Accent2)[→]],
      fbox[CA and cosigners#linebreak() sign subtree],
      [#text(fill: Accent2)[→]],
      fbox(
        fill: WarnBg,
        stroke: Accent2,
      )[Certificate information#linebreak() + inclusion proof#linebreak() + required cosignatures],
    ),
  ),
  caption: [
    Standalone MTC issuance and certificate contents. External cosigners check
    log operation; monitors observe issuance. Redrawn from @mtc.
  ],
)<fig-mtc>

#figure(
  block(width: 100%, grid(
    columns: (1fr, 1fr),
    column-gutter: 0.6em,
    fbox[
      *Standalone*#linebreak()
      #text(
        size: 7.5pt,
      )[inclusion proof + required subtree cosignatures; no landmark state needed]
    ],
    fbox[
      *Landmark-relative*#linebreak()
      #text(
        size: 7.5pt,
      )[inclusion proof; omits subtree cosignatures; needs current predistributed landmarks]
    ],
  )),
  caption: [The two MTC certificate forms and their client-state assumptions @mtc.],
)<fig-landmark>

The MTC draft's Secure Hash Algorithm 256-bit (SHA-256) examples are conditional
estimates, not measurements of all deployments @mtc. With its stated issuance
rate and checkpoint interval, a standalone proof has 12 hashes, or 384 bytes,
plus the required signatures @mtc. With an hourly landmark, a landmark-relative
proof has 23 hashes, or 736 bytes, and no subtree signatures @mtc. The draft also
calculates that 32 hashes, or 1,024 bytes, suffice for a subtree of up to $2^32$
entries @mtc. Proof size grows with the logarithm of subtree size, while signature
size depends on the chosen algorithm @mtc.

MTC changes the trust model @mtc. Clients must trust the CA and an accepted
combination of cosigners @mtc. Cosigners check append-only operation and may
mirror the log, while monitors observe issuance @mtc. The design therefore moves
some authority from repeated per-certificate signatures to signed log state and
its governance @mtc. This is a proposed security property of the draft, not a
measured deployment outcome @mtc.

Draft section 12.7 states that it defines no new certificate-level revocation
mechanism: existing Certificate Revocation List (CRL) and OCSP mechanisms apply
unchanged @mtc. Section 7.5 separately lets relying parties revoke ranges of
serial numbers @mtc. That index-based mechanism can exclude old, unknown or
distrusted log entries and is complementary to CRLs and OCSP, not a replacement
for them @mtc.

== Composite Certificates and Authentication Status

Deployed hybrid TLS key exchange must be distinguished from certificate
authentication @tlsmlkem; @cfpq2026. RFC 9881 specifies ML-DSA algorithm
identifiers for X.509 certificates, while RFC 10073, a Proposed Standard dated
November 2026, defines composite ML-DSA signatures that combine ML-DSA with a
traditional algorithm in one X.509 public key and signature @rfc9881; @composite.
RFC 10073 requires verification of all component signatures @composite. It
provides existential unforgeability under chosen-message attack (EUF-CMA)
security when at least one component has that property and the prehash is
collision resistant @composite. None of its combinations provides strong
unforgeability under chosen-message attack (SUF-CMA) security against a quantum
adversary @composite. Replacing ML-DSA can therefore reduce security where that
distinction matters @composite. The composite form also carries both component
keys and signatures, so it does not reduce the large ML-DSA material @composite;
@fips204. These are standardization results, not evidence of widespread
implementation or WebPKI deployment @composite; @rfc9881. The earlier
non-composite hybrid X.509 proposal is expired and explicitly no longer pursued
at the Internet Engineering Task Force (IETF) @pqhybridx509.

== Removing Intermediaries and Reducing Chains

Omitting an intermediate certificate would avoid transporting its public key
and CA signature @rfc9846; @trustanchor. Under the uniform-scheme model, the
calculated saving is 3,732 bytes for ML-DSA-44, 5,261 bytes for ML-DSA-65, 7,219
bytes for ML-DSA-87, or 7,888 bytes for SLH-DSA-128s, before metadata @fips204;
@fips205. This is an architectural calculation, not a measured handshake saving
@fips204; @fips205.

Two different mechanisms must be separated @cabbr; @trustanchor. Direct
root-to-subscriber issuance would remove the intermediate from the certification
path @rfc9846. CA/Browser Forum Baseline Requirements section 6.1.7 limit
root-key signing to named cases, including subordinate CA certificates, and do
not include subscriber certificates @cabbr. That option is therefore outside
current public-WebPKI rules @cabbr. By contrast, the Trust Anchor Identifiers
draft describes *intermediate elision*: relying parties predistribute a
short-lived intermediate as a trust anchor, and servers send a shorter path to
those clients @trustanchor. This draft mechanism changes client trust state and
remains a draft, not evidence of general deployment @trustanchor.

== Complementary Protocol-Level Levers

RFC 8879 standardizes negotiation and encoding for compressed TLS `Certificate`
messages using zlib, Brotli or Zstandard @rfc8879. The standard does not provide
a compression ratio for post-quantum signatures, so no byte saving is claimed
here @rfc8879. TLS pre-shared-key (PSK) resumption can avoid a new full certificate
authentication when resumption is used @rfc9846. These mechanisms can complement
an architecture, but their effect depends on negotiation, certificate contents
and connection reuse @rfc8879; @rfc9846.

Key-encapsulation-mechanism (KEM) authentication is a separate research
direction @kemtls2020. KEMTLS replaces handshake signatures with KEM operations
and changes the handshake flow @kemtls2020. It is not presented here as a
deployed WebPKI mechanism or as a drop-in replacement with identical round trips
@kemtls2020.

= Comparative Analysis and Discussion

== Evaluation Criteria

The comparison covers wire cost, latency evidence, security and trust changes,
and deployability. Standardization, implementation and deployment are separate
evidence levels @mtc; @composite; @cabbr; @kemtls2020.

== Architecture and Evidence Matrix

@tab-matrix separates architectural properties from maturity evidence. It does
not assign deployment scores where the checked sources provide none.

#figure(
  text(size: 7.1pt, table(
    columns: (1.05fr, 1.25fr, 1.35fr, 1.45fr, 1.35fr),
    inset: (x: 3pt, y: 2.5pt),
    stroke: 0.4pt + Rule,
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

    [Intermediate elision],
    [Omits intermediate key and signature],
    [No isolated latency measurement cited],
    [Moves intermediate into predistributed trust state],
    [Trust-anchor draft; deployment not shown],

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
  )),
  caption: [
    Architecture and evidence comparison. Status and experiment claims from
    @mtc; @cf-mtc-2026; @composite; @cabbr; @trustanchor; @kemtls2020. Wire
    effects are architectural calculations, not deployment scores.
  ],
)<tab-matrix>

== Synthesis: Different Evidence, Different Regimes

MTC can reduce repeated signature material, but its two forms have different
client-state costs and its evidence is experimental @mtc; @cf-mtc-2026. Composite
X.509 signatures are standardized but add material and have a stated SUF-CMA
limitation @composite. Intermediate elision can reduce transmitted bytes but
moves trust state to clients and remains a draft @trustanchor. Direct root
issuance is excluded by current public-WebPKI requirements @cabbr. These
differing maturity levels prevent a single ranked migration path.

== The Trust Dimension

Wire efficiency is only one criterion. Composite signatures keep certification
paths but require every component to verify @composite. Intermediate elision
shortens the transmitted path by treating an intermediate as a predistributed
trust anchor @trustanchor. MTC places authority in signed log state, cosigners
and monitors, with explicit client trust policies @mtc. CT monitoring provides
a related way to expose divergent or unauthorized logged certificates, but MTC
adds new log and cosigner roles @rfc6962; @mtc. CRL and OCSP revocation remains
necessary under the current MTC draft; index-based revocation is complementary
@mtc. These trust and operational costs must be evaluated with byte savings.

== Threats to Validity and Open Questions

Four caveats limit the conclusions. First, Cloudflare's traffic and Chrome Beta
experiment reflect particular vantage points and do not represent all networks
@cfpq2026; @cf-mtc-2026. Second, MTC and trust-anchor mechanisms are drafts, and
FN-DSA has no final parameter table @mtc; @trustanchor; @fips206. Third, the
cited post-quantum performance studies do not provide a controlled computational
benchmark for every primitive and device in this article @sikeridis2020;
@saribas2022; @sigzoo. Fourth, @tab-budget uses uniform primitive sizes and fixed
packet assumptions. Actual totals change with certificate profiles, metadata,
chain length, framing and network conditions @rfc9846; @rfc9000.

= Toward a Scalable Post-Quantum WebPKI

The sources support evaluation criteria rather than a fixed deployment sequence
@mtc; @composite; @trustanchor. A deployment study can compare full handshake
bytes, packet counts, connection latency percentiles and failure rates on
constrained networks @sikeridis2020; @saribas2022. It should report certificate
metadata, SCT and revocation delivery, compression negotiation, client landmark
state and chain selection separately @rfc6962; @rfc8879; @mtc; @trustanchor. These
controls are necessary because the lower-bound model excludes them.

For MTC, an evaluation can measure standalone and landmark-relative forms
separately @mtc. It can also measure landmark distribution, cosigner
verification, monitoring and revocation, not only the TLS flight @mtc. For
composite signatures, measurements can include both components and applications
can establish whether EUF-CMA is sufficient @composite. For intermediate elision,
measurements can include trust-anchor distribution, stale-client behavior and
root-program acceptance @trustanchor.

No cited source establishes that one architecture guarantees one-flight
restoration at Internet scale. The defensible conclusion is therefore conditional:
MTC and intermediate elision can reduce transmitted authentication material under
stated state assumptions, while composite authentication addresses algorithm
transition at additional byte and security costs @mtc; @trustanchor; @composite.

= Conclusion

Standardized post-quantum signatures can threaten TLS handshake scalability
because certificate authentication repeats large keys and signatures
@fips204; @fips205; @sikeridis2020. In the stated lower-bound model, ML-DSA-65
uses 94.7% of the assumed 14,600-byte sending budget before metadata and framing,
while ML-DSA-87 and all listed SLH-DSA rows exceed it @fips204; @fips205. This is
an analytical result, not a universal latency or failure measurement.

The architectures do not offer equivalent or equally mature answers @mtc;
@composite; @trustanchor; @cabbr. MTC can amortize signed log state, but
standalone certificates retain required cosignatures and landmark-relative
certificates require current client state @mtc. Composite signatures are
standardized but add component material and have a stated SUF-CMA limitation
@composite. Intermediate elision can save a public key and signature but depends
on predistributed trust state and remains a draft @trustanchor. Direct
root-to-subscriber issuance is outside current CA/Browser Forum rules @cabbr.
Performance at Internet scale therefore depends on measured end-to-end
deployments, including trust updates, revocation and client coverage, rather than
on signature size alone @mtc; @trustanchor; @sikeridis2020.

#pagebreak()

#stitle[References]
#bibliography("references.bib", style: "ieee", title: none)
