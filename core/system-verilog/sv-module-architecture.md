<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog Module Architecture

[SystemVerilog development guides](README.md)

A reusable block combines a small interface, clearly owned state, a temporal contract,
and evidence for supported configurations. Modularity includes time: equal port widths
do not establish compatibility in latency, backpressure, reset, ordering, or authorization.

The governance and profiles in [sv-code-standard.md](sv-code-standard.md) apply.
Detailed recurring-failure analyses belong to
[sv-common-pitfalls.md](sv-common-pitfalls.md); acceptance gates to
[sv-compliance.md](sv-compliance.md); proofs to
[sv-tests-formal.md](test/sv-tests-formal.md); and documentation contracts to
[sv-documentation.md](sv-documentation.md). Examples below are explicitly scoped
fragments unless identified as complete files; they are not new execution results.
Each rule includes an incorrect/correct code comparison. Incorrect fragments
deliberately violate the stated contract and are teaching examples excluded from
the executable fixtures. The correct pattern states its context and dependencies.

For source revisions and adoption decisions, see the
[technical sources](sv-code-standard.md#sources-and-adaptation-decisions).

Adapt the inline examples to the design under review. The [language index](README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

- [Boundaries and responsibilities](#boundaries-and-responsibilities)
- [Design-pattern selection map](#design-pattern-selection-map)
  - [Delay and buffering](#delay-and-buffering)
  - [Selection and fan-out](#selection-and-fan-out)
  - [Resource and state ownership](#resource-and-state-ownership)
  - [Verification structure](#verification-structure)
  - [Identity, absence, and independent observation](#identity-absence-and-independent-observation)
  - [Numerical state, operation footprints, and security boundaries](#numerical-state-operation-footprints-and-security-boundaries)
  - [Recovery, temporal meaning, and representation boundaries](#recovery-temporal-meaning-and-representation-boundaries)
  - [Academic composition, progress, and numerical contracts](#academic-composition-progress-and-numerical-contracts)
- [Contracts and types](#contracts-and-types)
- [Ready/valid and pipelines](#readyvalid-and-pipelines)
- [Memories, primitives, and configuration](#memories-primitives-and-configuration)
- [Evolution and integration](#evolution-and-integration)
- [Observability, diagnostics, and debug control](#observability-diagnostics-and-debug-control)
- [Arbitration and credit-based capacity](#arbitration-and-credit-based-capacity)
- [Advanced ownership, power, and memory integrity](#advanced-ownership-power-and-memory-integrity)
- [Transaction adaptation and shared-memory publication](#transaction-adaptation-and-shared-memory-publication)
- [Reference implementations for pipeline and memory](#accompanied-implementations-pipeline-and-memory)
  - [Timing example for a one-stage pipeline](#timing-example-for-a-one-stage-pipeline)
  - [Review latency parameters against the complete timing budget](#review-latency-parameters-against-the-complete-timing-budget)
- [Recommended architecture decision record](#recommended-architecture-decision-record)

<details>
<summary>Contracts and types</summary>

- [SV-ARC-001: Give each block one defined responsibility](#sv-arc-001)
- [SV-ARC-002: Specify the complete interface contract](#sv-arc-002)
- [SV-ARC-003: Type payloads by transfer unit](#sv-arc-003)
- [SV-ARC-004: Separate payload from flow control](#sv-arc-004)
- [SV-ARC-005: Qualify interfaces and declare their roles](#sv-arc-005)
- [SV-ARC-006: Declare interface direction and domain explicitly](#sv-arc-006)
- [SV-ARC-007: Give interface parameters one source of truth](#sv-arc-007)
- [SV-ARC-008: Keep contract types independent of implementation cycles](#sv-arc-008)

</details>

<details>
<summary>Ready/valid and pipelines</summary>

- [SV-ARC-009: Update consumption state only on a transfer event](#sv-arc-009)
- [SV-ARC-010: Retain an offer until it is accepted](#sv-arc-010)
- [SV-ARC-011: Publish combinational handshake paths](#sv-arc-011)
- [SV-ARC-012: Publish the effects of pipeline parameters](#sv-arc-012)
- [SV-ARC-013: Distinguish fixed delay, enabled advancement, and elasticity](#sv-arc-013)
- [SV-ARC-014: Conserve and order transactions](#sv-arc-014)
- [SV-ARC-015: Treat reset, flush, and cancellation as protocol events](#sv-arc-015)
- [SV-ARC-016: Budget throughput and backpressure](#sv-arc-016)
- [SV-ARC-017: Review every change to external protocol timing](#sv-arc-017)

</details>

<details>
<summary>Memories, primitives, and configuration</summary>

- [SV-ARC-018: Put target memory implementations behind a common contract](#sv-arc-018)
- [SV-ARC-019: Define memory geometry and address semantics together](#sv-arc-019)
- [SV-ARC-020: Separate retention, initialization, and zeroization](#sv-arc-020)
- [SV-ARC-021: Centralize qualified clock and reset primitives](#sv-arc-021)
- [SV-ARC-022: Give arithmetic blocks a bit-accurate contract](#sv-arc-022)
- [SV-ARC-023: Specify every algorithm parameter and state role](#sv-arc-023)
- [SV-ARC-024: Bound parameterization by useful, testable configurations](#sv-arc-024)
- [SV-ARC-025: Let composition select configuration and dependencies](#sv-arc-025)

</details>

<details>
<summary>Evolution and integration</summary>

- [SV-ARC-026: Define the contract preserved by a refactoring](#sv-arc-026)
- [SV-ARC-027: Version integration contracts as they evolve](#sv-arc-027)
- [SV-ARC-028: Build and verify reusable blocks in isolation](#sv-arc-028)
- [SV-ARC-029: Measure and verify optimizations across boundaries](#sv-arc-029)
- [SV-ARC-030: Deliver a reproducible integration package](#sv-arc-030)

</details>

<details>
<summary>Observability, diagnostics, and debug control</summary>

- [SV-ARC-031: Distinguish passive observation from invasive control](#sv-arc-031)
- [SV-ARC-032: Give snapshots an identity, sampling event, and coherent lifetime](#sv-arc-032)
- [SV-ARC-033: Specify trace events, capacity, and loss policy](#sv-arc-033)
- [SV-ARC-034: Define sticky-event capture and clear priority](#sv-arc-034)
- [SV-ARC-035: Define halt, step, and breakpoint at architectural boundaries](#sv-arc-035)
- [SV-ARC-036: Track protocol completion independently of requester timeouts](#sv-arc-036)

</details>

<details>
<summary>Arbitration and credit-based capacity</summary>

- [SV-ARC-037: Preserve arbitration ownership and define fair service](#sv-arc-037)
- [SV-ARC-038: Conserve credits across launch, release, and restart](#sv-arc-038)

</details>

<details>
<summary>Advanced ownership, power, and memory integrity</summary>

- [SV-ARC-039: Acknowledge quiescence before removing a clock or supply](#sv-arc-039)
- [SV-ARC-040: Specify isolation values and ordered release at every power boundary](#sv-arc-040)
- [SV-ARC-041: Track transaction ownership across forks and joins](#sv-arc-041)
- [SV-ARC-042: Review system dependencies before admitting outstanding work](#sv-arc-042)
- [SV-ARC-043: Preserve memory integrity across partial writes and repair](#sv-arc-043)
- [SV-ARC-044: Activate configuration as a coherent version](#sv-arc-044)

</details>

<details>
<summary>Transaction adaptation and shared-memory publication</summary>

- [SV-ARC-045: Preserve access semantics through transaction transformations](#sv-arc-045)
- [SV-ARC-046: Preserve atomic-operation support and completion end to end](#sv-arc-046)
- [SV-ARC-047: Publish shared-memory ownership only after the required visibility](#sv-arc-047)

</details>

</details>

---

## Boundaries and responsibilities

| Element | Responsibility | Required boundary |
| --- | --- | --- |
| Contract package | Shared types, encodings, protocol constants, and pure functions. | Independent of consumer implementations; state ownership remains explicit. |
| Computation/control module | Local state and functional guarantees for a transformation. | Functional communication crosses public ports. |
| Interface | Group channels and declare roles through modports. | Clock/reset domains and direction are explicit. |
| Adapter | Translate protocol, type, width, domain, or technology. | Preserve metadata and document each semantic conversion. |
| Composition top | Choose parameters, connect blocks, and publish constraints. | Functional policies remain visible and reviewable. |
| Checker/monitor | Observe the contract without driving functional RTL. | Stimulus, observation, and DUT responsibilities remain separate. |

A block library may contain FIFOs, pipelines, arbiters, bridges, CDC primitives, RAM
wrappers, CRC engines, and fixed-point arithmetic. The reusable unit is an implementation
with a maintained contract and tests/properties, not merely a similar-looking code region.

---

## Design-pattern selection map

This is an **informative navigation map**, not an additional set of numbered
requirements. Each linked control or scenario contains its own Incorrect/Correct
example. The choice starts from the unit of work, the event that transfers
ownership, the permitted loss/cancellation policy, and the required throughput.
Equal port shapes do not make these patterns interchangeable.

### Delay and buffering

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| A result appears after a fixed number of clock edges. | Fixed-cycle pipeline. | Validity and metadata follow the same clock-based latency; downstream stalls need a separate contract. | [SV-ARC-012](#sv-arc-012), [SV-ARC-013](#sv-arc-013) |
| State advances only on selected enable events. | Enabled pipeline. | Delay is measured in enabled clock edges, not elapsed clocks; reset and enable relationships are explicit. | [SV-ARC-013](#sv-arc-013) |
| A held transaction may stop between stages. | Elastic stage. | Payload, metadata and occupancy move together; an offered item remains stable until accepted. | [SV-ARC-009](#sv-arc-009), [SV-ARC-010](#sv-arc-010), [SV-ARC-013](#sv-arc-013) |
| An iterative producer needs to hand off a completed result while preparing its next operation. | Half-buffer with a declared initiation interval. | The referenced normal half-buffer serializes fill and drain; another one-entry implementation may have different paths and throughput. | [SV-ARC-013](#sv-arc-013), [SV-ARC-016](#sv-arc-016) |
| Register a backpressure path while retaining arrivals already in flight. | Skid buffer. | Capacity covers the reaction delay, including the item already offered; a skid buffer does not absorb an arbitrary sustained rate difference. | [SV-ARC-011](#sv-arc-011), [SV-ARC-016](#sv-arc-016) |
| Absorb a bounded burst or a bounded producer/consumer scheduling difference. | FIFO. | Depth follows arrival/service and burst contracts; overflow, underflow, read latency and reset determine ownership. | [SV-ARC-014](#sv-arc-014), [SV-ARC-016](#sv-arc-016), [SV-PIT-122](sv-common-pitfalls.md#sv-pit-122) |
| Move work across a long registered path with delayed capacity feedback. | Credit-controlled pipeline with a receiving queue. | Count in-flight reservations and delayed returned capacity; separate overflow safety from the capacity needed for the throughput target. | [SV-ARC-038](#sv-arc-038), [SV-PIT-069](sv-common-pitfalls.md#sv-pit-069) |
| Observe the latest sample while allowing intermediate samples to be discarded. | Overwrite mailbox or explicitly lossy circular buffer. | The sampling/loss contract differs from an exactly-once transaction queue; publication and stalled-offer rules identify which value is observed. | [SV-ARC-013](#sv-arc-013), [SV-ARC-032](#sv-arc-032), [SV-ARC-033](#sv-arc-033) |

The terminology and tradeoffs above are informed by LaForest's
[half-buffer](https://fpgacpu.ca/fpga/Pipeline_Half_Buffer.html),
[skid-buffer](https://fpgacpu.ca/fpga/Pipeline_Skid_Buffer.html),
[credit-buffer](https://fpgacpu.ca/fpga/Pipeline_Credit_Buffer.html), and
[handshake discussion](https://fpgacpu.ca/fpga/handshake.html).
Their particular implementations do not establish target-independent area,
frequency, reset, or minimum-depth results for another topology.

### Selection and fan-out

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| One computation needs every associated operand. | Rendezvous join. | Each operand is consumed once and paired with its intended peers; independently stalled inputs retain their unmatched work. | [SV-ARC-041](#sv-arc-041) |
| One command selects an alternative operand stream. | Selected merge. | Only the selected stream participates. Requiring every alternative to be valid creates a false dependency. | [SV-PIT-137](sv-common-pitfalls.md#sv-pit-137) |
| One transaction must reach several independently stalled consumers. | Fork with per-branch delivery state or buffering. | A fast branch cannot receive the same item twice while another branch waits. Simultaneous-delivery forks have different readiness requirements. | [SV-ARC-041](#sv-arc-041), [SV-PIT-085](sv-common-pitfalls.md#sv-pit-085) |
| Several producers share an output or a packet resource. | Arbiter with retained ownership. | Selection stays attached to a stalled item; packet release, request eligibility and service opportunities define fairness. | [SV-ARC-037](#sv-arc-037), [SV-PIT-068](sv-common-pitfalls.md#sv-pit-068) |

The join/merge distinction is also developed by Possignolo et al. in
[Fluid Pipelines][fluid-pipelines-paper], sections III–IV.
This guide applies the dependency distinction without importing the paper's
benchmark results or treating a custom channel as an AXI implementation.

### Resource and state ownership

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| An issued operation will return data that cannot be stalled. | Reserve response capacity before issue. | Capacity belongs to outstanding obligations as well as occupied queue entries; timeout alone does not erase an accepted request. | [SV-ARC-036](#sv-arc-036), [SV-ARC-038](#sv-arc-038), [SV-PIT-087](sv-common-pitfalls.md#sv-pit-087) |
| Batch variable-length work without withholding the token needed for progress. | Counted microbatch with a retained partial-publication request. | The receiver permits short batches; publishing and cancellation have defined boundaries. Fixed-length protocol bursts cannot be silently shortened. | [SV-PIT-140](sv-common-pitfalls.md#sv-pit-140), [SV-ARC-042](#sv-arc-042) |
| Several configuration fields change coherently while work is active. | Staged configuration plus a commit/version boundary. | Transactions retain the configuration version that governs them; the storage and lifetime of old versions are defined. | [SV-ARC-044](#sv-arc-044), [SV-PIT-092](sv-common-pitfalls.md#sv-pit-092) |
| Replicated writer banks support masked updates. | Live-value ownership at the update granularity, or a complete merge before coarse publication. | Selecting a whole bank after a partial write can reveal stale untouched lanes; same-lane collision policy is separate. | [SV-PIT-141](sv-common-pitfalls.md#sv-pit-141), [SV-ARC-018](#sv-arc-018) |
| A specified register read both returns state and consumes it. | Atomic snapshot/effect followed by a retained response. | The read's commit event, concurrent hardware events, retry/cancellation rules and response retention agree. New interfaces can instead choose non-destructive observation plus explicit acknowledgement. | [SV-PIT-142](sv-common-pitfalls.md#sv-pit-142), [SV-ARC-034](#sv-arc-034), [SV-SEC-007](sv-compliance.md#sv-sec-007) |
| A numeric result changes scale and representable range. | Explicit quantizer boundary. | Rounding occurs in sufficient width; destination-range comparison precedes narrowing; inexactness, overflow and clipping have distinct meanings. | [SV-RTL-019](sv-code-standard.md#sv-rtl-019), [SV-ARC-022](#sv-arc-022), [SV-PIT-136](sv-common-pitfalls.md#sv-pit-136) |

### Verification structure

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| Reuse a demonstrated child contract in a parent proof. | Explicit abstraction cut or separately discharged composition obligations. | An assumed child output must not constrain illegal parent inputs through retained child logic; the legal-input obligation stays visible. | [SV-FV-007](test/sv-tests-formal.md#sv-fv-007), [SV-FV-012](test/sv-tests-formal.md#sv-fv-012), [SV-PIT-138](sv-common-pitfalls.md#sv-pit-138) |
| Every launch requires an intermediate event followed by completion. | One implication with a mandatory consequent sequence. | A nested implication can make the intermediate event optional. Sampling, reset abort, overlap and completion horizon remain part of the property. | [SV-VER-015](sv-compliance.md#sv-ver-015), [SV-PIT-139](sv-common-pitfalls.md#sv-pit-139) |

### Identity, absence, and independent observation

These seven rows cover identity, absence, and independent observation. Their contracts and original
Incorrect/Correct examples live in the
linked entries.

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| Several live operations share an ordered protocol ID. | Per-ID ordered contexts or unique internal operation slots. | An ordering-stream label is not necessarily a unique live-operation identity; capacity and release follow the selected protocol. | [SV-PIT-143](sv-common-pitfalls.md#sv-pit-143), [SV-ARC-014](#sv-arc-014) |
| A legal response may accompany acceptance of its request. | Current-acceptance bypass into pending/retirement logic. | Compute the actual accepted events in the protocol's permitted order; retain completion data under downstream stall. | [SV-PIT-144](sv-common-pitfalls.md#sv-pit-144) |
| Detect that a functional clock has stopped. | Independent observation clock and a bounded heartbeat timeout. | The reference, reset, heartbeat rate, sampling/alias margin and reporting path remain available under the diagnosed fault. | [SV-PIT-145](sv-common-pitfalls.md#sv-pit-145) |
| Check several outstanding request/completion obligations. | A checker-owned queue or uniquely matched operation ledger. | One accepted completion retires one matching obligation; deadlines belong to individual requests. | [SV-PIT-146](sv-common-pitfalls.md#sv-pit-146) |
| Search for a resource that may not exist. | Packed success/index result with qualified effects. | An ordinary index cannot also mean empty without an independently checked contract. | [SV-PIT-147](sv-common-pitfalls.md#sv-pit-147) |
| Decode a symbol formed by several asynchronous wires. | Protocol-constrained qualification of synchronized observations. | Independent synchronizers can reorder nearby observations; admitted skew and the protocol timing budget determine whether qualification is valid. | [SV-PIT-148](sv-common-pitfalls.md#sv-pit-148) |
| Cancel a timed verification operation while preserving a shared resource. | Resource ownership in a surviving controller or cooperative unwinding. | Stop/rejoin the worker before exactly-once cleanup; cancellation of simulation work does not withdraw accepted hardware effects. | [SV-PIT-149](sv-common-pitfalls.md#sv-pit-149) |

### Numerical state, operation footprints, and security boundaries

These ten rows cover numerical dynamics, ownership, and evidence boundaries.
Their examples declare the arithmetic domain, ownership lifetime, event model, or
security observation that makes the selected pattern applicable.

| Design need | Candidate pattern | Decision that matters | Paired guidance |
| --- | --- | --- | --- |
| A quantized feedback state must eventually reach zero. | A specified quantizer with a decreasing state rank or another demonstrated settling mechanism. | Real-valued stability and one-step error bounds do not exclude finite-state cycles; the enable and reload events bound the claim. | [SV-PIT-150](sv-common-pitfalls.md#sv-pit-150), [SV-ARC-022](#sv-arc-022) |
| A decimator cancels cumulative sums through a comb difference. | Consistent modular integrator/comb arithmetic with a representable true output. | Clipping a feedback state loses information that modular wraparound preserves. | [SV-PIT-151](sv-common-pitfalls.md#sv-pit-151) |
| Generate a rational average event rate from a synchronous domain. | Retained fractional phase and a registered enable. | Prefix event count, reset origin, interval variation and downstream sampling latency are separate from physical clock generation. | [SV-PIT-152](sv-common-pitfalls.md#sv-pit-152), [SV-RTL-051](sv-code-standard.md#sv-rtl-051) |
| A failed writeback still owns the only current copy of dirty data. | Retained or quarantined recovery ownership. | A terminal transport response is not necessarily successful propagation; error policy must preserve or explicitly account for authoritative data. | [SV-PIT-153](sv-common-pitfalls.md#sv-pit-153) |
| A maintenance operation affects more than one ordinary word. | Hazard comparison at the operation's complete footprint. | Word, line, page or region operations can overlap even when their request addresses differ. | [SV-PIT-154](sv-common-pitfalls.md#sv-pit-154), [SV-ARC-019](#sv-arc-019) |
| Cancel an assertion obligation under a synchronous reset contract. | Sampled cancellation or a qualified clocked obligation observer. | A between-edge pulse must not erase an obligation that the DUT never cancelled. | [SV-PIT-155](sv-common-pitfalls.md#sv-pit-155), [SV-FV-011](test/sv-tests-formal.md#sv-fv-011) |
| Apply an environment restriction to every lane. | Explicit finite enumeration of input-only assumptions. | Constraining one solver-chosen lane does not impose a universal condition on all lanes. | [SV-PIT-156](sv-common-pitfalls.md#sv-pit-156), [SV-FV-012](test/sv-tests-formal.md#sv-fv-012) |
| Detect a location-selection fault after a request-integrity boundary. | Retained expected identity and protection of the final selection path. | A valid data codeword may belong to the wrong location; detection depends on the declared fault model. | [SV-PIT-157](sv-common-pitfalls.md#sv-pit-157) |
| Isolate cached state across security domains. | Partitioned replacement metadata as well as tags/data. | Shared policy state can change another domain's observations even when it cannot access the first domain's lines. | [SV-PIT-158](sv-common-pitfalls.md#sv-pit-158) |
| Distinguish production and reduced-protection key uses. | Trusted, unambiguous derivation context including relevant mode state. | Encoding uniqueness is a prerequisite to domain separation, not a proof of the KDF's cryptographic security. | [SV-PIT-159](sv-common-pitfalls.md#sv-pit-159) |

### Recovery, temporal meaning, and representation boundaries

These eight rows cover recovery, temporal meaning, and representation boundaries. Each
row links to a complete paired case and retains that case's contract and limits.

| Design or verification need | Pattern to consider | Required boundary or tradeoff | Paired case |
| --- | --- | --- | --- |
| Recover a speculative resource pool | Track allocation history for the recovery epoch | Endpoint snapshots omit resources freed and then reallocated; nested recovery needs its own ownership model | [SV-PIT-160](sv-common-pitfalls.md#sv-pit-160) |
| Recover a destructively updated stack | Preserve affected payload versions or use an explicit snapshot | Restoring depth/top alone cannot undo overwritten lower entries; a small full snapshot is a reference, not a scaling claim | [SV-PIT-161](sv-common-pitfalls.md#sv-pit-161) |
| Exercise every combination once | Cycle over the complete packed tuple or schedule explicit cross coverage | Independent element cycles do not guarantee Cartesian-product coverage | [SV-PIT-162](sv-common-pitfalls.md#sv-pit-162) |
| Enforce an invariant after a phase change | Keep an explicit phase monitor and check each required sample | A strong sequence may complete after its shortest finite match | [SV-PIT-163](sv-common-pitfalls.md#sv-pit-163) |
| Check a fixed delay after a counted event | Anchor the endpoint at the counted occurrence | Nonconsecutive repetition admits trailing false samples | [SV-PIT-164](sv-common-pitfalls.md#sv-pit-164) |
| Review fault-dependent suppression | Model the joint release/detection observation under a declared fault cut | Individually unbiased detectors and correct accepted results do not establish independence of acceptance | [SV-PIT-165](sv-common-pitfalls.md#sv-pit-165) |
| Serialize masked share roles | Analyze adjacent registered transitions across roles and invocations | A scoped overwrite demonstration does not establish physical leakage security | [SV-PIT-166](sv-common-pitfalls.md#sv-pit-166) |
| Export status from redundant arithmetic | Decode or prove an equivalent representation-specific predicate | The status domain must match exact or modular value semantics | [SV-PIT-167](sv-common-pitfalls.md#sv-pit-167) |

### Academic composition, progress, and numerical contracts

These eight informative rows extend the selection map to **53 patterns**.
Each is conditional on the linked example's explicit design and evidence contract.

| Design or verification need | Pattern to consider | Required boundary or tradeoff | Paired guidance |
| --- | --- | --- | --- |
| Reduce a model after individual equation-removal experiments. | Retain one demonstrated sufficient proof core. | Recheck the combined retained set; alternative cores can have an insufficient intersection. | [SV-PIT-168](sv-common-pitfalls.md#sv-pit-168), [SV-FV-012](test/sv-tests-formal.md#sv-fv-012), [SV-VER-022](sv-compliance.md#sv-ver-022) |
| Reuse a client, lane, or bank proof across instances. | Verify every justified symmetry class. | Establish the full renaming correspondence, including initial state and assumptions, or check every instance. | [SV-PIT-169](sv-common-pitfalls.md#sv-pit-169), [SV-FV-008](test/sv-tests-formal.md#sv-fv-008), [SV-ARC-037](#sv-arc-037) |
| Produce a result before an unused but promised operand arrives. | Early evaluation with retained discard obligations. | Every stream produces one token per logical row; completing the output does not release unmatched input ownership. Bound debt or backpressure later rows. | [SV-PIT-170](sv-common-pitfalls.md#sv-pit-170), [SV-ARC-041](#sv-arc-041) |
| Keep a registered cyclic transport able to move resident packets. | Admission that reserves the topology's required free space. | Transit can relocate a bubble, while injection consumes one; establish the exact movement, packet, credit, and fairness assumptions. | [SV-PIT-171](sv-common-pitfalls.md#sv-pit-171), [SV-ARC-042](#sv-arc-042) |
| A partial write touches authority-bearing tagged storage. | Operation-defined provenance invalidation with atomic data/tag update. | Ordinary writes clear every affected tag even if the bytes do not change; only a trusted complete capability store copies a source tag. | [SV-SEC-005](sv-compliance.md#sv-sec-005), [SV-PIT-172](sv-common-pitfalls.md#sv-pit-172) |
| A second integrity layer consumes data after an earlier decoder. | Composed-code analysis with an explicit residual-error policy. | Qualify post-decoding error multiplicity and location; per-layer correction strengths do not add automatically. | [SV-ARC-043](#sv-arc-043), [SV-PIT-173](sv-common-pitfalls.md#sv-pit-173) |
| Convert through several fixed-point formats. | Preserve final rounding information or use a qualified round-to-odd intermediate. | Local nearest rounding can create a false midpoint; specify every lattice, range and intervening operation. | [SV-PIT-174](sv-common-pitfalls.md#sv-pit-174), [SV-RTL-019](sv-code-standard.md#sv-rtl-019) |
| Pipeline or parameterize an iterative numerical algorithm. | Publish an explicit ordered operation schedule. | Execution-stage number may differ from shift index; repeats, tables, gain and error bounds must agree. | [SV-PIT-175](sv-common-pitfalls.md#sv-pit-175), [SV-ARC-023](#sv-arc-023) |

---

## Contracts and types

---

<a id="sv-arc-001"></a>

### SV-ARC-001: Give each block one defined responsibility

**Applicability:** RTL.

**Requirement:** Each module MUST declare its transformation or service and the state it
owns. Partitioning MUST follow invariants and observable boundaries. An arbitrary line
limit or one-function-per-module rule MUST NOT be the sole criterion.

Put the block's observable contract above its declaration. Use the
[RTL module template](sv-documentation.md#build-module) for the file header, public
ports and private implementation sections. Record who drives each interface and what
the block guarantees at the sampling edge.

**Rationale:** Partitioning should make local invariants easier to understand and verify
while keeping integration dependencies manageable.

**Acceptance evidence:** An independent contract, block test, and state/effect ownership
map; policy changes remain localized to the responsible owner.

**Examples.**

**Context for the correct pattern.** Module-body fragment for a counter service: it owns only an accepted-byte
count, with synchronous active-low reset and modulo-65536 wrap. Framing and transport
remain the caller's responsibilities.

**Counterexample.**

```systemverilog
// This block's published service is only an accepted-byte counter.
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    accepted_bytes_q <= '0;
    spi_start_o <= 1'b0;
  end else begin
    if (byte_accept_i) accepted_bytes_q <= accepted_bytes_q + 1'b1;
    spi_start_o <= byte_accept_i;
  end
end
```

**Why it is incorrect.** The counter also launches an unrelated SPI operation that its contract never declares.
This hidden responsibility makes a harmless accounting event control another service. The corrected counter owns
only its declared count; protocol launch belongs to an explicitly contracted owner.

**Example.**

```systemverilog
logic [15:0] accepted_bytes_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    accepted_bytes_q <= '0;
  end else if (byte_accept_i) begin
    accepted_bytes_q <= accepted_bytes_q + 1'b1;
  end
end
assign accepted_bytes_o = accepted_bytes_q;
```

**Technical basis:** [S02](sv-code-standard.md#s02), [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-002"></a>

### SV-ARC-002: Specify the complete interface contract

**Applicability:** RTL.

**Requirement:** An interface MUST define types, directions, clock, reset, acceptance,
retention, ordering, errors, cancellation, throughput, and timing bounds. Accepted
request and completed operation MUST be distinct events when latency exists.

Protocol identity MUST include the selected mode and supported subset. Matching pin names or a protocol revision
label do not establish matching acceptance rules: a classic qualifier held until termination cannot be treated as
a new pipelined request on every unstalled edge. Document acceptance separately from completion, the outstanding
limit, and the mappings of stall, error, retry, and reset/abort. See
[SV-PIT-135](sv-common-pitfalls.md#sv-pit-135), the [Libre-SOC
discussion](https://bugs.libre-soc.org/show_bug.cgi?id=806), and the NEORV32 single-pending subset
discussion. WISHBONE B4 includes both classic and pipelined
traffic; this guide does not equate its revision with one mode.

**Rationale:** The contract describes concurrent requests, reset, and a blocked consumer
in addition to the pin list.

**Acceptance evidence:** Timing diagrams/tables for normal flow, stall, error, simultaneous
events, and reset; correspondence with assertions.

**Examples.**

**Context for the correct pattern.** Module-body fragment with separate request and response channels. The
contract permits one request outstanding, retains responses under stall, and aborts
outstanding work only on the specified system reset.

**Counterexample.**

```systemverilog
assign request_accept = rst_ni && request_valid_i && request_ready_o;
assign response_complete = request_accept;
```

**Why it is incorrect.** For the stated operation with response latency, request acceptance does not mean the
response was delivered. The corrected contract identifies each event from its own channel and retains a pending
response under backpressure.

**Example.**

```systemverilog
logic request_accept;
logic response_complete;
assign request_accept = rst_ni && request_valid_i && request_ready_o;
assign response_complete = rst_ni && response_valid_o && response_ready_i;
a_response_retained: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (response_valid_o && !response_ready_i) |=>
    response_valid_o && $stable(response_payload_o));
```

**Technical basis:** [S01](sv-code-standard.md#s01), [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-003"></a>

### SV-ARC-003: Type payloads by transfer unit

**Applicability:** RTL.

**Requirement:** Data, tags, destination, flags, and attributes belonging to one transfer
MUST share a packed type when aggregation is appropriate. Transport MUST preserve every
field, including fields that a particular block does not interpret.

**Rationale:** The complete semantic transaction must remain associated through acceptance,
retention, and delivery.

**Acceptance evidence:** Whole-structure comparison, interleaved tags, and varying metadata.

**Examples.**

**Context for the correct pattern.** Contract-package declaration fragment.

**Counterexample.**

```systemverilog
logic [31:0] retained_data_q;
always_ff @(posedge clk_i) begin
  if (input_accept) retained_data_q <= input_payload_i.data;
end
assign output_payload_o.data = retained_data_q;
assign output_payload_o.tag = input_payload_i.tag;
assign output_payload_o.last = input_payload_i.last;
assign output_payload_o.error = input_payload_i.error;
```

**Why it is incorrect.** Only data is retained; the tag and flags follow a later live input transaction. The
complete output can therefore describe several different transfers. The corrected packed payload identifies the
full unit that storage and transport must retain together.

**Example.**

```systemverilog
typedef struct packed {
  logic [31:0] data;
  logic [3:0]  tag;
  logic        last;
  logic        error;
} payload_t;
```

Every field is qualified by the same `valid` and transferred by the same
`valid && ready` event. Field order is part of the packed layout if exposed as bits.
Changing that order requires consumer and cast review.

**Technical basis:** [S01](sv-code-standard.md#s01), [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-004"></a>

### SV-ARC-004: Separate payload from flow control

**Applicability:** RTL.

**Requirement:** At a ready/valid boundary, `valid` and `ready` MUST remain separate from
the payload. An interface MAY group all three and their modports. An internal stored
token MAY contain validity and payload together when its semantics describe local state
and do not place an oppositely driven `ready` inside the data type.

**Rationale:** Payload fields share validity; `ready` belongs to the receiver. Internal
validity can simplify storage without becoming application data.

**Acceptance evidence:** Boundary and storage types identified separately; stability
checkers observe validity and the entire transaction.

**Examples.**

**Context for the correct pattern.** Module-body declarations using a shared `payload_t` contract. The token is
local storage; boundary readiness remains a separate signal owned by the receiver.

**Counterexample.**

```systemverilog
typedef struct packed {
  logic ready;
  logic valid;
  payload_t payload;
} forwarded_token_t;

forwarded_token_t token_q;
assign downstream_token_o = token_q;
```

**Why it is incorrect.** The forward token incorrectly stores and forwards the receiver-owned `ready` decision as
if it were producer-owned payload. An interface may group opposite directions, but a stored forward token must
separate payload validity from boundary readiness.

**Example.**

```systemverilog
typedef struct packed {
  logic valid;
  payload_t payload;
} token_t;

token_t token_q;
logic downstream_ready;
assign downstream_valid = token_q.valid;
assign downstream_payload = token_q.payload;
```

**Technical basis:** [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-005"></a>

### SV-ARC-005: Qualify interfaces and declare their roles

**Applicability:** RTL.

**Requirement:** RTL interfaces MUST have explicit modports, one owner per signal, and a
parameter contract. Adoption MUST pass the elaboration, synthesis, formal, and integration
stages required by the profile. An incompatible boundary MUST have an adapter using
equivalent explicit ports/structs.

**Rationale:** lowRISC discourages RTL interfaces, and Google describes tool and physical
integration difficulties. This proposal permits them after flow qualification, making the
adoption decision explicit. DV interfaces follow their own profile.

**Acceptance evidence:** Capability tests with each required tool; complete producer/
consumer composition and adapter comparison.

**Examples.**

**Context for the correct pattern.** Complete interface contract in `byte_channel_if.sv`; qualification of any
particular synthesis/formal frontend is a separate gate.

**Counterexample.**

```systemverilog
interface byte_channel_if(input logic clk_i, input logic rst_ni);
  logic valid;
  logic ready;
  logic [7:0] payload;
  // No source, sink, or monitor modports are declared.
endinterface
```

**Why it is incorrect.** This interface leaves producer/consumer roles unrestricted and omits the modports
required by this profile. The corrected declaration assigns each signal's direction by role; target-flow
qualification is still a separate acceptance gate.

**Example.**

```systemverilog
`default_nettype none
interface byte_channel_if(input logic clk_i, input logic rst_ni);
  logic valid, ready;
  logic [7:0] payload;
  modport source(input clk_i, rst_ni, ready, output valid, payload);
  modport sink(input clk_i, rst_ni, valid, payload, output ready);
  modport monitor(input clk_i, rst_ni, valid, ready, payload);
endinterface : byte_channel_if
`default_nettype wire
```

**Technical basis:** [S02](sv-code-standard.md#s02), [S03](sv-code-standard.md#s03),
[S04](sv-code-standard.md#s04).

---

<a id="sv-arc-006"></a>

### SV-ARC-006: Declare interface direction and domain explicitly

**Applicability:** RTL.

**Requirement:** Each modport MUST identify the driver of each signal. Interfaces
connected to the same wrapper MUST share a clock/reset domain or cross a declared
CDC/RDC adapter. Equal names and widths MUST NOT be accepted as compatibility evidence.

**Rationale:** Modports aid connection checking; domain identity and payload semantics
remain integration obligations.

**Acceptance evidence:** Connectivity, type, and clock review; integration assertions/checks
where possible; CDC analysis of actual crossings.

**Examples.**

**Context for the correct pattern.** Composition fragment using the accompanied `stream_if`; both channels are
explicitly in the same core domain and use the same payload type.

**Counterexample.**

```systemverilog
stream_if #(.PayloadT(stream_pkg::payload_t)) input_channel (
  .clk_i(clk_core_i), .rst_ni(rst_core_ni)
);
stream_if #(.PayloadT(stream_pkg::payload_t)) output_channel (
  .clk_i(clk_bus_i), .rst_ni(rst_bus_ni)
);
assign output_channel.valid = input_channel.valid;
assign output_channel.payload = input_channel.payload;
assign input_channel.ready = output_channel.ready;
```

**Why it is incorrect.** Equal payload types do not make the core and bus domains identical. These direct
connections cross valid, payload, and readiness without a CDC protocol. The corrected same-domain composition uses
one declared clock/reset domain; a different-domain design requires an explicit reviewed crossing adapter.

**Example.**

```systemverilog
stream_if #(.PayloadT(stream_pkg::payload_t)) input_channel (
  .clk_i(clk_core_i), .rst_ni(rst_core_ni)
);
stream_if #(.PayloadT(stream_pkg::payload_t)) output_channel (
  .clk_i(clk_core_i), .rst_ni(rst_core_ni)
);
```

**Technical basis:** [S01](sv-code-standard.md#s01), [S03](sv-code-standard.md#s03),
[S04](sv-code-standard.md#s04).

---

<a id="sv-arc-007"></a>

### SV-ARC-007: Give interface parameters one source of truth

**Applicability:** RTL.

**Requirement:** A consumer of a parameterized interface MUST derive widths/configuration
from one contract, using supported accessible parameters or shared types. Duplicated
module/interface parameters MUST have equality checks. A package MUST NOT be treated as
instance-parameterized without a valid language mechanism.

**Rationale:** Interfaces are elaborated per instance; packages are not instantiated
factories in the same way. Module type parameters or generated configuration are
alternatives with their own limitations.

**Acceptance evidence:** Minimum and asymmetric widths; deliberately mismatched
configurations are detected. See the memory example and frontend observation below.

**Examples.**

**Context for the correct pattern.** Module-body fragment for a `memory_if.device mem` port, matching the form
exercised in the accompanied memory. The supported configuration limits are checked by
the build before this elaboration.

**Counterexample.**

```systemverilog
// Module body with memory_if.device mem; the interface may be configured to 64 bits.
localparam int unsigned AddrWidth = 4;
localparam int unsigned DataWidth = 32;
logic [DataWidth-1:0] memory [0:(2**AddrWidth)-1];
always_ff @(posedge mem.clk_i) begin
  if (mem.wr_en) memory[mem.wr_addr] <= mem.wr_data;
end
```

**Why it is incorrect.** The storage geometry is independently hard-coded instead of following the interface's
parameters. A wider or deeper interface can be silently truncated or indexed outside the intended array. The
corrected wrapper derives its configuration from the single interface contract.

**Example.**

```systemverilog
localparam int unsigned AddrWidth = mem.AddrWidth;
localparam int unsigned DataWidth = mem.DataWidth;
localparam int unsigned Depth = 2 ** AddrWidth;
logic [DataWidth-1:0] storage [0:Depth-1];
```

**Technical basis:** [S01](sv-code-standard.md#s01).

---

<a id="sv-arc-008"></a>

### SV-ARC-008: Keep contract types independent of implementation cycles

**Applicability:** RTL.

**Requirement:** Boundary types MUST reside in a contract package or be supplied through
a type parameter. The contract package MUST NOT import its consumers' implementations
or change layout through a define invisible to the integrator.

**Rationale:** An independently usable block needs a contract independent of its neighbor's
internal organization.

**Acceptance evidence:** Compile the contract with minimal dependencies, no dependency
cycles, and a manifest of defines affecting representation.

**Examples.**

**Context for the correct pattern.** Complete `request_pkg.sv`; consumers import its type locally after the package
has been compiled.

**Counterexample.**

```systemverilog
package request_pkg;
  import core_implementation_pkg::*;
  typedef core_implementation_pkg::private_request_t request_t;
endpackage
```

**Why it is incorrect.** The shared public contract depends on one consumer's private implementation package. That
couples unrelated consumers to implementation details and can create a dependency cycle when the core also imports
its public request contract. Define the shared type independently.

**Example.**

```systemverilog
`default_nettype none
package request_pkg;
  typedef struct packed {
    logic [31:0] address_bytes;
    logic [31:0] data;
    logic write;
  } request_t;
endpackage : request_pkg
`default_nettype wire
```

**Technical basis:** [S01](sv-code-standard.md#s01), [S02](sv-code-standard.md#s02),
[S03](sv-code-standard.md#s03).

---

## Ready/valid and pipelines

The diagram shows signal values sampled at three rising clock edges with reset inactive.
Item A remains pending through the first two edges. The consumer accepts it at the third edge.

```mermaid
sequenceDiagram
    participant P as Producer
    participant C as Consumer
    Note over P,C: Edge 1
    P->>C: valid = 1, data = A
    C-->>P: ready = 0
    Note over P,C: Edge 2, A remains pending
    P->>C: valid = 1, data = A
    C-->>P: ready = 0
    Note over P,C: Edge 3, accept A once
    P->>C: valid = 1, data = A
    C-->>P: ready = 1
```

The arrows identify the signal drivers. Transfer is a single event at the sampling edge. If the producer
substitutes item B at edge 2, item A disappears before acceptance. See [SV-ARC-009](#sv-arc-009).

---

<a id="sv-arc-009"></a>

### SV-ARC-009: Update consumption state only on a transfer event

**Applicability:** RTL.

**Requirement:** Under this guide's synchronous ready/valid contract, a transfer MUST
occur at the declared edge when `valid && ready` is true and reset is inactive. State
associated with consumption MUST update on that event, except for other specified events
such as flush.

**Rationale:** The event used for accounting must match the event that actually transfers
ownership of the transaction.

**Acceptance evidence:** Acceptance and no-effect-without-acceptance assertions; a scoreboard
using the same transfer event and an independent data oracle.

**Examples.**

**Context for the correct pattern.** Module-body fragment; the transfer count wraps modulo its declared width.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    transfer_count_q <= '0;
  end else if (valid_i) begin
    transfer_count_q <= transfer_count_q + 1'b1;
  end
end
```

**Why it is incorrect.** A stalled valid offer is counted on every clock even though no transfer occurs. The
corrected counter advances only on the channel's accepted `valid && ready` event outside reset.

**Example.**

```systemverilog
logic transfer_accept;
assign transfer_accept = rst_ni && valid_i && ready_o;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    transfer_count_q <= '0;
  end else if (transfer_accept) begin
    transfer_count_q <= transfer_count_q + 1'b1;
  end
end
```

**Technical basis:** [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-010"></a>

### SV-ARC-010: Retain an offer until it is accepted

**Applicability:** RTL.

**Requirement:** Once `valid` is asserted, the producer MUST retain `valid` and a stable
payload until transfer, except for explicitly permitted cancellation. It MUST NOT wait
for `ready` before offering a transaction that is already available. The receiver MAY
vary readiness according to capacity.

**Rationale:** Progress and stable transaction identity depend on complementary producer
and receiver obligations. A protocol sampling changing data under continuously asserted
validity requires its own distinct contract and name.

**Acceptance evidence:** An offer-retention property aligned with reset/abort semantics;
short and long stalls. See [SV-PIT-031](sv-common-pitfalls.md#sv-pit-031) and
[SV-PIT-032](sv-common-pitfalls.md#sv-pit-032).

**Examples.**

**Context for the correct pattern.** Checker-body property for a channel permitting reset cancellation only.
`payload_i` contains every transferred data and metadata field.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    valid_o <= 1'b0;
  end else begin
    valid_o <= new_payload_i;
    if (new_payload_i) payload_o <= new_payload_value_i;
  end
end
```

**Why it is incorrect.** This produces an event pulse rather than a retained ready/valid offer: validity
disappears when no new payload arrives, even if the consumer stalled. The corrected observer states the required
retention of both validity and the complete payload until acceptance.

**Example.**

```systemverilog
a_offer_retained: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (valid_i && !ready_i) |=> (valid_i && $stable(payload_i)));
```

**Technical basis:** [S03](sv-code-standard.md#s03). The stated obligation is this guide's
policy; external AXI channels also follow [S15](sv-code-standard.md#s15).

---

<a id="sv-arc-011"></a>

### SV-ARC-011: Publish combinational handshake paths

**Applicability:** RTL.

**Requirement:** Internal channels MAY propagate `ready` combinationally or bypass
`valid`/data when the graph has no combinational cycle and timing closes. The path MUST
appear in the contract. External protocols such as AXI MUST follow their own input/output
path restrictions; a generic elastic stage is not automatically a compliant register slice.

**Rationale:** Composition must account for forward and reverse timing paths, including
paths crossing multiple individually correct blocks.

**Acceptance evidence:** Structural loop analysis, STA of the reverse path, and composition
tests; use an appropriate skid buffer/register slice where temporal isolation is required.

**Examples.**

**Context for the correct pattern.** Internal zero-storage bypass fragment. The caller must analyze both forward
and reverse combinational paths; this is not offered as an AXI register-slice implementation.

**Counterexample.**

```systemverilog
assign in_ready_o = rst_ni && out_ready_i && out_valid_o;
assign out_valid_o = rst_ni && in_valid_i && in_ready_o;
assign out_payload_o = in_payload_i;
```

**Why it is incorrect.** Readiness depends on output validity, which in turn depends on the same readiness,
creating a combinational cycle. The corrected bypass exposes forward and reverse paths without this feedback
cycle; composition must still check the complete path graph and timing.

**Example.**

```systemverilog
assign in_ready_o = rst_ni && out_ready_i;
assign out_valid_o = rst_ni && in_valid_i;
assign out_payload_o = in_payload_i;
```

**Technical basis:** [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-012"></a>

### SV-ARC-012: Publish the effects of pipeline parameters

**Applicability:** RTL.

**Requirement:** `Stages` MUST declare nominal latency, capacity, throughput, ready path,
reset/flush policy, and allowed bounds. Every change MUST trigger review of consumers,
deadlines, and temporal properties, even when the port type is unchanged.

A register added inside a feedback loop MUST preserve a derived state recurrence,
or explicitly change the algorithm and admission rate. Align carries, operand
fragments, result fragments, and enables to the same contribution. A latency
label alone cannot repair an accumulator that now feeds back an older sum. Verify
prefix/result correspondence, bubbles, wrap or saturation, and reset of pending
contributions; see [SV-PIT-123](sv-common-pitfalls.md#sv-pit-123).

**Additional discussion basis:** Ray Andraka's [staged accumulator explanation,
comp.arch.fpga article 30137](https://www.fpga-faq.org/archives/30125.html).
The general recurrence obligation is this guide's policy; its PPA must be
established on the selected target.

**Rationale:** The parameter changes microarchitecture. Observed latency under
backpressure depends on stalls rather than one fixed number.

**Acceptance evidence:** Regression for zero, one, and larger stage counts; transaction
accounting and timing for released configurations.

**Examples.**

**Context for the correct pattern.** Integration record for the accompanied pipeline
with three storage slots, nominal latency of three cycles, one transfer per cycle after
fill, combinational reverse readiness, and reset cancellation of stored transactions.
This selected profile guarantees an always-ready consumer during operation. Its revised
consumer contract therefore permits three cycles from input acceptance to output
acceptance. A consumer that must retain the original one-cycle deadline cannot use this
configuration. Profiles admitting stalls need a separately justified deadline budget.

**Counterexample.**

```yaml
module: elastic_pipeline
parameters:
  Stages: 3
consumer_contract:
  response_deadline_cycles: 1
  input_to_output_nominal_latency_cycles: 1
integration_action: keep_existing_consumer_contract
```

**Why it is incorrect.** The selected pipeline introduces three nominal cycles while
the consumer still requires one. Changing a parameter alone does not update the timing
contract. The corrected record changes the consumer's declared latency and deadline to
three cycles under an explicit no-backpressure profile. This remains a proposed
configuration until the consuming block and integration evidence are reviewed.

**Example.**

```yaml
module: elastic_pipeline
parameters: {PayloadT: "stream_pkg::payload_t", Stages: 3}
consumer_contract:
  revision: 2
  clock: clk_i
  latency_start: input_handshake
  latency_end: output_handshake
  input_to_output_nominal_latency_cycles: 3
  response_deadline_cycles: 3
  readiness: out_ready_i_high_on_every_operating_edge
  reset_policy: cancel_pending_transactions
integration_action: review_revised_consumer_contract_and_configuration
qualification_status: NOT_RUN
```

**Technical basis:** [S01](sv-code-standard.md#s01), [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-013"></a>

### SV-ARC-013: Distinguish fixed delay, enabled advancement, and elasticity

**Applicability:** RTL.

**Requirement:** A block MUST state whether it advances on each clock cycle, each enabled
cycle, or each transfer. A fixed-latency delay line MUST NOT be replaced by an elastic
pipeline, or vice versa, without changing the contract.

A buffer variant that overwrites unread items to retain the latest sample has a different loss/retention contract
from a lossless transaction queue. Its circular or overwrite option is not an interchangeable timing optimization
for commands, packets, or other exactly-once streams. Specify whether a stalled offer may change, which accepted
items may be discarded, and how the consumer identifies the sampled value. The normal and circular modes of
LaForest's [Half-Buffer](https://fpgacpu.ca/fpga/Pipeline_Half_Buffer.html) and [Skid
Buffer](https://fpgacpu.ca/fpga/Pipeline_Skid_Buffer.html) illustrate the distinction. The maximum transfer rate
and combinational paths also depend on the selected implementation, not merely the name 'buffer'.

**Rationale:** A property such as `out == $past(in, N)` describes a fixed sampling timeline.
An elastic pipeline retains tokens individually according to occupancy.

**Acceptance evidence:** A cycle table of inputs, acceptance, validity, and outputs; a
checker using the correct unit of advancement.

**Examples.**

**Context for the correct pattern.** Module-body fragment for one **enabled-cycle** delay, not a ready/valid queue.
Its consumer advances under the same `advance_i` contract.

**Counterexample.**

```systemverilog
// Published contract: advance only on advance_i.
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    data_q <= '0;
    valid_q <= 1'b0;
  end else begin
    data_q <= data_i;
    valid_q <= valid_i;
  end
end
```

**Why it is incorrect.** The implementation advances every clock even when the shared advancement enable is low.
The corrected enabled-cycle register retains both data and validity until the contract's advance event.

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    data_q <= '0;
    valid_q <= 1'b0;
  end else if (advance_i) begin
    data_q <= data_i;
    valid_q <= valid_i;
  end
end
```

**Technical basis:** [S01](sv-code-standard.md#s01).

---

<a id="sv-arc-014"></a>

### SV-ARC-014: Conserve and order transactions

**Applicability:** RTL.

**Requirement:** A lossless transformation MUST demonstrate that accepted transactions
equal delivered transactions plus occupancy plus authorized discards. Identity and order
MUST be preserved unless documented reordering provides tags/correlation.

An identifier contract MUST distinguish a unique operation tag from an ordering
class and state its namespace, permitted live multiplicity, response-order
relation, and reuse event. Per-ID counts do not retain per-operation metadata;
each live operation needs the context required to correlate its response. See
[SV-PIT-143](sv-common-pitfalls.md#sv-pit-143). If a response can be accepted on the
request-acceptance edge, the ownership model MUST account for that current
acceptance as well as stored requests. Response readiness MUST preserve the
adopted protocol's cross-channel dependency rules; see
[SV-PIT-144](sv-common-pitfalls.md#sv-pit-144).

**Rationale:** Data integrity, ordering, and count conservation are separate obligations.

**Acceptance evidence:** An independent scoreboard and occupancy/order invariants.
Reset discarding outstanding work must reconcile the ledger rather than erase its history.

**Examples.**

**Context for the correct pattern.** DV observer fragment for an identity channel,
processing already-sampled acceptance events in one monitor process. `expected` is a
queue of the complete payload type; counters are initialized, sufficiently wide, and
discarded items are accounted for by the reset/flush branch. Input is processed first
to permit a zero-stage simultaneous bypass transfer.

Ordinary accounting checkpoints permit outstanding work. For the separate final drain
phase, the test controller stops new input, keeps the clock running, and drives output
readiness high; reset and flush are forbidden during this phase. Before its first sample,
it initializes `drain_cycles_remaining` to a justified positive completion bound and
`drain_complete` to zero. The monitor records `output_ready_sample` at the same edge as
the acceptance events and performs the drain check after the queue updates. Test
completion requires `drain_complete` as well as the other criteria in
[SV-VER-011](sv-compliance.md#sv-ver-011).

**Counterexample.**

```systemverilog
// Sole checker for a lossless identity channel that can buffer transactions.
if (input_accept && output_accept) begin
  if (output_payload !== input_payload) $fatal(1, "Payload mismatch");
end
```

**Why it is incorrect.** This compares only simultaneous transfers, so it neither
associates a later output with its accepted input nor detects a missing output. The
corrected queue checks transaction identity/order and keeps a conservation ledger
including authorized discards. Its separate bounded drain detects a missing final
delivery without requiring every ordinary checkpoint to have an empty queue.

**Example.**

```systemverilog
if (input_accept) begin
  expected.push_back(input_payload);
  accepted_count++;
end
if (output_accept) begin
  if (expected.size() == 0) $fatal(1, "Unexpected output");
  if (output_payload !== expected.pop_front()) $fatal(1, "Payload/order mismatch");
  delivered_count++;
end
if (accepted_count != delivered_count + discarded_count + expected.size()) begin
  $fatal(1, "Transaction accounting mismatch");
end

// This branch runs once per drain sample, after the queue operations above.
if (drain_active) begin
  if (reset_active || flush_accept || input_accept || !output_ready_sample) begin
    $fatal(1, "Final-drain environment contract was violated");
  end
  if (expected.size() == 0) begin
    drain_complete = 1'b1;
  end else if (drain_cycles_remaining <= 1) begin
    $fatal(1, "Missing delivery: %0d items remain at the deadline", expected.size());
  end else begin
    drain_cycles_remaining--;
  end
end
```

**Technical basis:** [S01](sv-code-standard.md#s01), [S03](sv-code-standard.md#s03).

**Burst and split-operation accounting.** A burst-capable contract MUST distinguish address/descriptor acceptance,
each accepted data beat, and terminal response retirement. Retained state MUST preserve the adopted length,
address progression, byte lanes, response identity, and termination rules. An early error MUST NOT erase remaining
protocol obligations; see [SV-PIT-097](sv-common-pitfalls.md#sv-pit-097). For a parent decomposed into child
operations, the contract MUST define aggregate errors, required draining, and partial-effect reporting. It MUST
NOT equate parent failure with rollback of already visible child effects; see
[SV-PIT-096](sv-common-pitfalls.md#sv-pit-096). These refinements apply conservation at each protocol level
without assuming that every protocol has the same burst or fault-atomicity policy.

---

<a id="sv-arc-015"></a>

### SV-ARC-015: Treat reset, flush, and cancellation as protocol events

**Applicability:** RTL.

**Requirement:** A block MUST specify which accepted requests survive, which are
discarded, and how that outcome is observed. Traffic restart MUST require consistent
producer/consumer state. Retransmission after reset MUST have a duplication policy.

Cancellation includes partially assembled transactions, not only complete
requests in queues. For a serial profile in which deselection aborts a partial
word, the receiver MUST observe that boundary even when no further serial-clock
edge arrives. State the observation/CDC contract, minimum visibility interval,
and priority against a coincident sample; do not gate abort recognition with
the event that has stopped. See [SV-PIT-127](sv-common-pitfalls.md#sv-pit-127).

**Discussion basis:** D@n's 2019 reply on SPI joystick framing (Digilent forum, topic 18613)
distinguishes frame-select boundaries from serial clocks that idle between
transfers. The partial-state cancellation obligation is an original application
of the selected interface contract, not a universal SPI framing rule.

For a multi-phase clear/reset sequence, distinguish transport admission, remote receipt, and completion of
the requested effect. Enqueuing an isolation command into a decoupled CDC buffer MUST NOT authorize the next
destructive phase unless the protocol proves the required remote isolation is already effective. Preserve
that distinction through buffering or retiming changes and verify backpressured phase execution. One reset
controller design uses a non-decoupled phase handshake together with explicit isolation and clear
acknowledgements; these are conditions of that implementation, not a prohibition on buffered command
channels with separate completion responses.

**Restart point and committed effects.** Where a trap, debug event, or cancellation
restarts execution from a saved instruction/descriptor position, the saved position
and the committed-effect boundary MUST describe the same completed prefix. Under
an exactly-once contract, do not commit an item and simultaneously identify that
same item as the next unexecuted work. Where partial execution is architecturally
allowed, establish the specified restart/replay invariant instead. Tests MUST use
an observable effect at the boundary and the intended resume behavior; a no-op or
a handler that skips the item can conceal duplicate execution.

The pinned RISC-V trigger specification source, Actions and Multiple State Change Instructions defines
restart-position and partial-execution considerations. If a deferred trigger coincides with the next
instruction committing, resuming from that instruction can apply its effect twice. Retain the first
uncommitted position.

**Recovery metadata and retained contents.** A checkpoint MUST retain enough
information to recover the state promised by its contract. Availability snapshots
alone can lose an intervening release and reallocation; track the ownership
changes that must be undone, as in [SV-PIT-160](sv-common-pitfalls.md#sv-pit-160).
Restoring pointers and validity also requires that every value becoming live again
has survived speculative writes. Exercise below-top pop/push sequences and inspect
the recovered sequence, as in [SV-PIT-161](sv-common-pitfalls.md#sv-pit-161).
The chosen snapshot, event log, or persistent representation MUST define nesting,
resolution order, capacity, reclamation, and safe reuse for the actual design.
Neither example makes a recovery edge sufficient to stop an external user that
can still access a reclaimed resource.

**Rationale:** The system needs a defined relationship among accepted requests, committed
effects, pending responses, and recovery.

**Acceptance evidence:** Reset/flush in every stage and coincident with acceptance/delivery;
verification of exactly-once behavior or the alternative actually promised.

**Examples.**

**Context for the correct pattern.** DV ledger fragment for a contract that cancels every queued item on reset or
flush. Sampling and reset precedence are provided by the enclosing monitor.

**Counterexample.**

```systemverilog
// This campaign's ledger is required to cover resets and flushes.
if (reset_active || flush_accept) begin
  expected.delete();
  accepted_count = 0;
  delivered_count = 0;
  discarded_count = 0;
end
```

**Why it is incorrect.** Clearing every counter erases evidence of accepted but undelivered work at the
cancellation boundary. The corrected campaign ledger records queued items as authorized discards before removing
them, preserving the specified accounting across reset/flush.

**Example.**

```systemverilog
if (reset_active || flush_accept) begin
  discarded_count += expected.size();
  expected.delete();
end
if (accepted_count != delivered_count + discarded_count + expected.size()) begin
  $fatal(1, "Reset/flush ledger mismatch");
end
```

The DUT and its integrator must implement the same authorized cancellation policy;
editing the scoreboard does not authorize additional discards.

**Technical basis:** [S01](sv-code-standard.md#s01).

---

<a id="sv-arc-016"></a>

### SV-ARC-016: Budget throughput and backpressure

**Applicability:** RTL.

**Requirement:** The contract MUST specify sustained/peak rate, bursts, capacity, and
external-availability assumptions. Deadline-bounded progress MUST have a bounded external
delay or an appropriate timeout/isolation mechanism.
When an accepted operation produces an unbackpressurable response, admission MUST
reserve enough completion storage for both in-flight and already buffered results.
A reservation MUST remain owned until the result is consumed, safely discarded,
or otherwise reconciled under the cancellation contract; observing only current
FIFO occupancy is insufficient. See [SV-PIT-087](sv-common-pitfalls.md#sv-pit-087).

For an output stream that cannot pause inside a packet, justify the initial
prefill against the maximum consumption-minus-arrival deficit over every admitted
packet prefix. Include packet length, independent oscillator tolerance, burst
phasing, flag latency, and any permitted input gap. Equal nominal clock rates do
not bound accumulated drift. Use a proven arrival/service envelope or wait for
complete-packet storage when that is the selected architecture; neither strategy
is established by an arbitrary fixed prefill.

**Discussion trigger:** the [2007 asynchronous-FIFO discussion][ref-2007-asynchronous-fifo-discussion]
contains the premise that two buffered words and nearly equal oscillators prevent
underflow. The prefix-deficit requirement above is an independent integration
deduction, not a quoted guarantee from that thread.

**Elastic throughput and critical cycles.** A buffer or pipeline transformation
MUST be evaluated for both timing closure and the token/space dependencies that
limit useful throughput. In a timed marked-graph model, identify forward data
tokens, backward capacity tokens, initial markings, and modeled delays. Adding
an empty pipeline stage changes the graph and can create a new limiting cycle;
increasing an existing buffer's capacity is a different transformation. State
when the marked-graph assumptions apply and validate the resulting prediction
against the actual ready/valid implementation and workload.

Carmona et al., [Elastic Circuits][ref-elastic-circuits],
sections VIII-A–B, develops this distinction and its critical-cycle analysis.
The model's throughput result is not an unconditional claim that arbitrary RTL
buffering improves frequency, capacity utilization, latency, or system rate.

**Rationale:** Capacity and progress depend on the admitted consumer behavior. An adversary
must not be assumed cooperative when evaluating denial-of-service resistance.

**Acceptance evidence:** Capacity, saturation, and starvation analysis; safety under
arbitrary stalls and liveness under explicit justified assumptions.

A throughput budget MUST identify the workload and service conditions under which
it applies, including burst shape and relevant long-delay contention. Separate
pipeline capacity, latency hiding and the achieved rate of the composed system.
An ideal performance model is a design hypothesis; qualify its assumptions using
the observable measurements required by
[SV-VER-033](sv-compliance.md#sv-ver-033). NVIDIA's
[NVDLA performance model](https://nvdla.org/hw/v2/integration_guide.html#performance-model)
explicitly omits some software overhead; this release-specific limitation does
not set a universal model or latency budget.

**Examples.**

**Context for the correct pattern.** Formal-harness fragment. The bounded-readiness assumption is permitted only
when an integration contract actually guarantees it. The target frontend must support
these SVA constructs; this is not a claim that the accompanied SBY fixture accepts them.

**Counterexample.**

```systemverilog
// The integration contract allows bounded downstream stalls.
as_consumer_always_ready: assume property (@(posedge clk_i)
  disable iff (!rst_ni) out_ready);
a_capacity: assert property (@(posedge clk_i)
  disable iff (!rst_ni) occupancy <= Capacity);
```

**Why it is incorrect.** The assumption excludes legal stalled operation and can hide the capacity or progress
behavior that needs analysis. The corrected harness uses only the actual justified stall bound; hostile-consumer
analysis must not import that guarantee without evidence.

**Example.**

```systemverilog
as_bounded_consumer_stall: assume property (@(posedge clk_i)
  disable iff (!rst_ni)
  out_valid |-> ##[0:MaxStallCycles] out_ready);
a_capacity: assert property (@(posedge clk_i)
  disable iff (!rst_ni) occupancy <= Capacity);
```

A hostile-consumer analysis must retain arbitrary legal stalls instead of importing
that assumption without evidence.

**Technical basis:** [S03](sv-code-standard.md#s03).

---

<a id="sv-arc-017"></a>

### SV-ARC-017: Review every change to external protocol timing

**Applicability:** RTL.

**Requirement:** Blocks driving UART, SPI, I2C, CAN, or another timed protocol MUST separate
internal transactions from pin scheduling. Pipeline changes MUST preserve the setup/hold,
frequency, timeout, and phase relationships required by the selected specification.

**External observation.** For shared or externally delayed lines, the contract
MUST distinguish drive intent from observed state. In an I2C profile that admits
clock stretching, releasing SCL does not establish the start of its high interval;
see [SV-PIT-118](sv-common-pitfalls.md#sv-pit-118). Budget synchronizer/filter delay,
clock quantization, rise/fall time, and the individual high/low and setup/hold
requirements. A nominal bit rate alone is insufficient. The NXP employee timing
review (NXP Community, “RT1064 I2C communication abnormality at 400 kHz”, post 2384618)
is a product-specific example of this boundary check.

For each admitted bus fault, define detection, a bounded recovery attempt, and
escalation when recovery fails. [TI SCPA069](https://www.ti.com/lit/an/scpa069/scpa069.pdf)
explains how unequal filters can desynchronize endpoints. Recovery behavior MUST
follow the selected bus mode and product: do not import an SMBus timeout, a buffer's
pulse count, or SDA-recovery behavior into an unrelated SCL-stuck-low case.

**Rationale:** Programmable hardware needs a timing budget for its program and I/O path,
in addition to the elasticity of internal channels.

**Acceptance evidence:** Versioned timing requirements, boundary tests, and timing
analysis. These guides do not claim to implement or certify all listed protocols.

**Examples.**

**Context for the correct pattern.** Python configuration-gate fragment using reviewed worst-case cycle bounds.
Physical setup/hold and clock-domain analyses remain separate inputs to acceptance.

**Counterexample.**

```python
compute_bound_cycles = 1
pipeline_stage_count = 1
arbitration_bound_cycles = 2
io_launch_bound_cycles = 1
deadline_cycles = 4
required_cycles = compute_bound_cycles + pipeline_stage_count
if required_cycles > deadline_cycles:
    raise ValueError("Pin-event deadline exceeded")
```

**Why it is incorrect.** The gate accepts two cycles because it omits arbitration and I/O launch, although the
specified worst-case path totals five cycles against a four-cycle deadline. The corrected budget includes all
admitted contributors in the same time base; physical setup/hold analysis remains separate.

**Example.**

```python
required_cycles = (
    compute_bound_cycles
    + pipeline_stage_count
    + arbitration_bound_cycles
    + io_launch_bound_cycles
)
if required_cycles > deadline_cycles:
    raise ValueError("The selected implementation exceeds the pin-event deadline")
```

Every term must use the same declared reference clock or a justified conversion.
The recurring parameter-change scenario is [SV-PIT-035](sv-common-pitfalls.md#sv-pit-035).

**Technical basis:** [S01](sv-code-standard.md#s01).

---

## Memories, primitives, and configuration

---

<a id="sv-arc-018"></a>

### SV-ARC-018: Put target memory implementations behind a common contract

**Applicability:** RTL.

**Requirement:** A memory API MUST publish operations, latency, and collision behavior.
FPGA implementations, SRAM macros, and behavioral models MUST reside behind wrappers.
Adapters MUST preserve the contract or declare a difference requiring another configuration.
If write acceptance precedes physical commitment, the API MUST define the visibility
point for subsequent reads. A wrapper that promises ordered visibility MUST preserve
it through its pending-write buffers, forwarding or interlocking as needed; it MUST
NOT rely solely on the macro's same-cycle read-during-write behavior. See
[SV-PIT-090](sv-common-pitfalls.md#sv-pit-090).

Algorithmic multiport memories add ownership metadata and arbitration to the storage contract. Publish the update
granule represented by a live-value table, the winner or retry policy for conflicting writes, and the alignment of
selected-bank metadata with read data. A byte-enabled physical bank does not make a word-level ownership table
byte coherent; see [SV-PIT-141](sv-common-pitfalls.md#sv-pit-141). Choi et al., [section IV-A][ref-section-iv-a],
explicitly serialize conflicting cache-line updates even when the requested byte ranges differ. The choice between
per-byte metadata and owned full-granule merging is architectural and requires target-specific area and timing
evaluation.

**Failed writeback ownership.** A writeback contract MUST distinguish terminal
transport completion from successful transfer of responsibility for dirty data.
On an error, it MUST specify the surviving data owner, the recovery/escalation
policy, and whether physical effects remain uncertain. Freeing an entry or
clearing dirty state MUST NOT silently discard the last authoritative copy when
the contract still requires it. A sticky alarm alone does not retain that copy.
See [SV-PIT-153](sv-common-pitfalls.md#sv-pit-153). Quarantine is one permitted
restricted policy; blindly retrying is not a general correction for writes whose
effects or idempotency are unknown.

**Dependent-address reads.** If a memory value supplies a later memory address,
review the address-generation dependency separately from returned-data forwarding.
Forwarding a corrected head, tail, or descriptor pointer after a dependent read
was issued does not change the address already read. Establish the required pointer
version before issuing that read, interlock the dependency, or redirect and reissue
under an explicit cancellation/accounting contract. A response must remain
associated with the address and version actually requested. Test consecutive
operations on the same linked structure across every read-latency boundary.

Atre, Sadok, and Sherry's [BBQ paper, section 4.2, hazard H3](https://www.usenix.org/system/files/nsdi24-atre.pdf)
distinguishes this stale-address hazard from ordinary write forwarding. Its queue
implementation is research evidence for the mechanism, not an upstream regression
executed by this guide. The order tradeoff of its chosen remedy is addressed in
[SV-ARC-029](#sv-arc-029).

**Rationale:** Technology selection includes array/output reset and read-during-write
semantics, as well as resource choice.

**Acceptance evidence:** Inference reports, wrapper behavior tests, and a table of
technology-specific differences.

**Examples.**

**Context for the correct pattern.** Composition fragment for two project-specific adapters implementing the
same qualified `memory_if.device` contract. The adapters themselves are dependencies to
be delivered and verified; this fragment is not a supplied physical SRAM implementation.

**Counterexample.**

```systemverilog
// Read-path fragment; storage is the declared memory array.
if (UseSramMacro) begin : gen_macro_read
  assign mem.rd_data = storage[mem.rd_addr];
end else begin : gen_model_read
  always_ff @(posedge mem.clk_i) begin
    if (mem.rd_en) mem.rd_data <= storage[mem.rd_addr];
  end
end
```

**Why it is incorrect.** The technology-selection parameter silently changes a synchronous enabled read into an
asynchronous read path. A common wrapper must preserve the advertised contract through qualified adapters rather
than expose technology-dependent timing under one interface name.

**Example.**

```systemverilog
if (UseSramMacro) begin : gen_macro
  sram_contract_adapter u_memory (.mem(mem));
end else begin : gen_model
  sync_memory u_memory (.mem(mem));
end
```

**Technical basis:** [S09](sv-code-standard.md#s09).

---

<a id="sv-arc-019"></a>

### SV-ARC-019: Define memory geometry and address semantics together

**Applies to:** RTL.

**Requirement.** Memory parameters MUST define the relationships among depth, address
width, data width, byte lanes, and ECC. An implementation that admits a depth that is
not a power of two MUST prevent operations on addresses outside that depth. The
contract MUST distinguish byte addresses from word indices and define concurrent
reads and writes, partial writes, and collision behavior.

**Operation footprints.** The geometry contract MUST state the byte set affected
by each operation class, including maintenance and integrity operations. An
ordering or conflict detector MUST use the relevant overlap relation for those
sets, rather than assuming every operation has the ordinary data-port word size.
The comparison MUST cover every pending-owner location, including insertion and
bypass paths that participate in the ordering contract. Compare same-word,
different-word/same-block, adjacent-block, and distinct-high-address cases; see
[SV-PIT-154](sv-common-pitfalls.md#sv-pit-154). A conservative page-offset check
and a precise full-address check have different false-dependency behavior; neither
may omit an actual required overlap.

**Rationale.** A port width establishes the representable range; the memory contract
establishes which addresses and operations exist. Both the host and the implementation
need the same geometry and address units.

**Acceptance evidence.** Boundary, invalid-address, partial-access, and collision cases;
configuration checks before synthesis.

**Examples.**

**Context for the correct pattern.** Module-body fragment for a word-indexed memory. The configuration validator
has established `1 <= Depth <= 2**AddrWidth`, `AddrWidth >= 1`, and a positive data
width. The extended comparison also represents the bound when every address is valid.
`address_i` has `AddrWidth` bits; `write_request_i`, `write_enable_o`, and
`address_valid_o` are single-bit signals. A byte-write variant additionally requires
`DataWidth % 8 == 0` and defines one enable bit per byte lane.

**Counterexample.**

```systemverilog
// Word-indexed memory: Depth=10 and AddrWidth=4.
assign address_valid_o = 1'b1;
assign write_enable_o = write_request_i;
always_ff @(posedge clk_i) begin
  if (write_enable_o) memory[address_i] <= write_data_i;
end
```

**Why it is incorrect.** The four-bit port represents addresses 10 through 15, but those entries do not exist in
the declared ten-word memory. The corrected extended comparison validates the logical depth before accepting a
memory effect and also handles a full power-of-two address range.

**Example.**

```systemverilog
localparam logic [AddrWidth:0] DepthBound = (AddrWidth + 1)'(Depth);

assign address_valid_o = ({1'b0, address_i} < DepthBound);
assign write_enable_o = write_request_i && address_valid_o;
```

The response path MUST implement the specified invalid-address behavior as well as
suppressing the memory operation. This fragment implements the address check, not the
complete response protocol.

**Technical basis:** [S01](sv-code-standard.md#s01), [S09](sv-code-standard.md#s09). The
stated obligation is this guide's policy.

**Width-boundary integration.** A width adapter MUST document a canonical byte-address mapping and preserve each
enabled byte's address through data and strobe selection. Memory endianness, bus lane placement, packed field
order, and word-index conversion are distinct mappings. Qualification of a memory geometry alone does not
authorize wider reads or repeated device effects; apply [SV-ARC-045](#sv-arc-045) and exercise
[SV-PIT-095](sv-common-pitfalls.md#sv-pit-095).

---

<a id="sv-arc-020"></a>

### SV-ARC-020: Separate retention, initialization, and zeroization

**Applies to:** RTL.

**Requirement.** Reset of a memory interface MUST state what happens to both the stored
contents and the output. A contract MUST describe retention and validity invalidation
accurately. When zeroization is required, it MUST cover every relevant copy and have a
completion protocol.

**Rationale.** Storage state, output state, and access permission are distinct parts of
the design. Their lifetime matters when ownership changes or debug accesses the block.
Recurring confusion between invalidation and erasure is covered by
[SV-PIT-039](sv-common-pitfalls.md#sv-pit-039) and
[SV-PIT-048](sv-common-pitfalls.md#sv-pit-048).

**Acceptance evidence.** Read-after-reset behavior matching the contract, an inventory
of retained copies, and the applicable security checks in
[sv-compliance.md](sv-compliance.md).

A disposal barrier MUST account for delayed writers and incoming results as well as stored copies; see
[SV-PIT-110](sv-common-pitfalls.md#sv-pit-110). Distinguish local storage disposal, producer shutdown, transport
draining, and permission to reuse a context. They need not be the same event.

**Examples.**

**Context for the correct pattern.** Completion aggregation for a project whose zeroization contract covers an
array, its shadow copy, and key registers. Each completion input is synchronized into
this domain and belongs to the **current** `zeroize_active_i` request; the subcontrollers
clear their completion state before acknowledging a new request. This expression is
only the protocol aggregation, not evidence of physical data removal.

**Counterexample.**

```systemverilog
assign zeroize_done_o = !payload_valid_q;
assign new_owner_access_o = ownership_granted_i && zeroize_done_o;
```

**Why it is incorrect.** Invalidating one visible payload says nothing about retained array, shadow, or
key-register copies. This falsely acknowledges zeroization and releases ownership early. The corrected completion
aggregates every contracted copy for the current zeroization request and uses the controller's recorded completion
for reuse.

**Example.**

```systemverilog
assign zeroize_done_o = zeroize_active_i &&
                        array_scrub_done_i &&
                        shadow_scrub_done_i &&
                        key_registers_clear_done_i;

assign new_owner_access_o = ownership_granted_i &&
                            !zeroize_active_i &&
                            zeroization_recorded_i;
```

`zeroization_recorded_i` is the controller's retained acknowledgement for the required
ownership transition. The controller MUST establish it only after the relevant
completion and clear it whenever that acknowledgement no longer authorizes reuse.

**Technical basis:** [S01](sv-code-standard.md#s01), [S09](sv-code-standard.md#s09). The
stated obligation is this guide's policy.

---

<a id="sv-arc-021"></a>

### SV-ARC-021: Centralize qualified clock and reset primitives

**Applies to:** RTL.

**Requirement.** Synchronizers, asynchronous FIFOs, reset generation, and clock gating
MUST use reviewed primitives with technology-specific implementations. A local duplicate
of a sensitive circuit MUST be replaced by the primitive or carry an equivalent,
reviewed justification.

**Rationale.** Reuse includes constraints, attributes, and physical assumptions as well
as the logical circuit. A primitive's integration contract keeps these obligations
attached to its implementation.

**Acceptance evidence.** Primitive revision, preserved attributes, applicable CDC/RDC
checks, and placement and timing requirements.

**Examples.**

**Context for the correct pattern.** Illustrative dependency record for a project primitive. The revision below
is a local release label to be resolved in the project's lockfile. Paths identify
required project artifacts; they are not claims that this guide supplies a qualified
technology implementation.

**Counterexample.**

```yaml
primitive_dependency:
  name: reset_release_sync
  revision: main
  source: rtl/copied_reset_release.sv
  implementation: generic
  constraints: []
  required_evidence:
    - rtl_simulation
```

**Why it is incorrect.** A local copy tracked by a moving revision and qualified only by RTL simulation omits the
target-specific attributes, physical constraints, and CDC/RDC obligations. The corrected dependency keeps a
reviewed revision and its required implementation evidence together.

**Example.**

```yaml
primitive_dependency:
  name: reset_release_sync
  revision: reset-primitives-v2
  source: primitives/reset_release_sync.sv
  implementation: target_fpga
  constraints:
    - constraints/reset_release_sync.xdc
  contract:
    assertion: asynchronous
    deassertion: destination_clock_synchronous
    minimum_assertion: defined_in_target_constraints
  required_evidence:
    - reset_reconvergence_review
    - synchronizer_attribute_check
    - destination_clock_timing_report
```

**Technical basis:** [S03](sv-code-standard.md#s03), [S10](sv-code-standard.md#s10). The
stated obligation is this guide's policy.

---

<a id="sv-arc-022"></a>

### SV-ARC-022: Give arithmetic blocks a bit-accurate contract

**Applies to:** RTL.

**Requirement.** Adders, multipliers, CORDICs, approximators, and dividers MUST expose
numeric format, input domain, error bounds, latency, throughput, and exception policy.
A reusable block MAY select among algorithms, but each variant MUST preserve its
advertised contract.

That contract MUST identify intermediate widths and ordered quantization boundaries,
not only the final result format. A variant that replaces per-step saturation with
one final saturation changes the algorithm unless equivalence over the admitted
input domain is established. Review arithmetic restructuring under
[SV-PIT-084](sv-common-pitfalls.md#sv-pit-084).

Unary negation and absolute value also need an endpoint policy: a same-width signed
result cannot represent the positive magnitude of the most-negative input. Expose
an exact representation, a specified saturation, or a specified error; see
[SV-PIT-100](sv-common-pitfalls.md#sv-pit-100).

Specify numeric status with the same precision as the result: discarded fractional bits, unrepresentable rounded
values, and clipping are not equivalent flags. A reusable quantizer keeps its rounding and destination-range
decisions together so an integration wrapper cannot silently reinterpret them. See
[SV-PIT-136](sv-common-pitfalls.md#sv-pit-136). Convergent rounding is one selectable policy, not a universal
requirement; [AMD UG1399 2025.2 quantization modes][ref-amd-ug1399-2025-2-quantization-modes] provides a primary
comparison of midpoint policies in its HLS type system, not an SV implementation mandate.

For stateful arithmetic, the contract MUST include the state transition, enable event,
reset/restart policy, and relevant long-term behavior. Review zero-input fixed points
and cycles, deliberate modular cancellation, and fractional-phase conservation where
applicable. Distinguish a one-step numerical error bound from a bound on the resulting
trajectory or cumulative event count. The small independent witnesses in
[SV-PIT-150](sv-common-pitfalls.md#sv-pit-150) through
[SV-PIT-152](sv-common-pitfalls.md#sv-pit-152) demonstrate three different obligations;
their local corrections are not interchangeable.

**Rationale.** Finite representations determine overflow and rounding behavior.
Iterative and fully pipelined implementations also have different acceptance schedules
unless an interface adapter makes those schedules equivalent.

**Acceptance evidence.** An independent exact model, boundary vectors, and comparisons
for each variant; proof or refinement evidence where claimed.

**Examples.**

**Context for the correct pattern.** Package declarations for an unsigned eight-bit saturating addition.
Inputs span `0..255`; the returned value is `min(a+b,255)`, and `overflow` reports an
unrepresentable mathematical sum. This pure function has no transaction interface;
a module wrapping it must separately specify acceptance, latency, and throughput.

**Counterexample.**

```systemverilog
function automatic saturating_sum_t add_u8_saturating(
  input logic [7:0] a,
  input logic [7:0] b
);
  saturating_sum_t result;
  result.value = a + b;
  result.overflow = 1'b0;
  return result;
endfunction
```

**Why it is incorrect.** The function name promises saturation, but an unrepresentable sum wraps in eight bits and
never reports overflow. For example, 255 plus 1 returns zero. The corrected implementation retains the ninth bit,
saturates the value, and returns the contracted overflow indicator.

**Example.**

```systemverilog
typedef struct packed {
  logic       overflow;
  logic [7:0] value;
} saturating_sum_t;

function automatic saturating_sum_t add_u8_saturating(
  input logic [7:0] a,
  input logic [7:0] b
);
  logic [8:0] sum;
  saturating_sum_t result;
  sum = {1'b0, a} + {1'b0, b};
  result.overflow = sum[8];
  result.value = sum[8] ? 8'hff : sum[7:0];
  return result;
endfunction
```

**Technical basis:** [S01](sv-code-standard.md#s01).

**Additional technical basis:** The numerical-boundary review is illustrated by [Arm CMSIS-DSP v1.17.1 FIR
contracts][ref-arm-cmsis-dsp-v1-17-1-fir-contracts]; tree structure remains a target-dependent implementation
choice, as described in [Altera Adder Trees][ref-altera-adder-trees].

**Additional technical basis:** [Arm CMSIS-DSP v1.17.1, Vector Absolute
Value][ref-arm-cmsis-dsp-v1-17-1-vector-absolute-value] supplies a concrete saturating endpoint contract;
saturation is not mandatory for every interface.

---

<a id="sv-arc-023"></a>

### SV-ARC-023: Specify every algorithm parameter and state role

**Applies to:** RTL.

**Requirement.** A CRC interface MUST declare its polynomial, representation convention,
initial value, input and output reflection, final XOR, byte and bit ordering, framing,
and a reference vector. Cryptographic blocks MUST distinguish key, nonce, working
state, and lifecycle state.

Iterative numerical blocks MUST publish their ordered operation schedule,
including repeated indices, and distinguish it from execution-stage count.
Parameters that change this schedule MUST update all participating coordinate
operations, lookup constants, gain/scaling compensation, convergence domain,
and finite-precision error contract together. The classic hyperbolic CORDIC
repeat sequence is a concrete example in
[SV-PIT-175](sv-common-pitfalls.md#sv-pit-175); merely increasing the loop bound
does not establish a valid parameterized algorithm.

**Rationale.** An algorithm's width is only one part of its identity. A selected CRC
contract describes accidental-error detection; a security contract must separately
justify any authentication property.

**Acceptance evidence.** Known-answer tests from the selected specification,
incremental-versus-block equivalence, and empty and partial-message cases.

**Examples.**

**Context for the correct pattern.** Package function for an explicitly defined educational CRC update: eight-bit
state, polynomial `x^8 + x^2 + x + 1` represented without its leading term as `8'h07`,
initial state zero, no reflection, most-significant input bit first, and final XOR zero.
The caller processes bytes in message order and applies the update only for accepted
bytes. An empty message produces zero; the one-byte message `8'h01` produces `8'h07`
under this definition. These are definition-derived examples, not claimed vectors from
an external named CRC specification.

**Counterexample.**

```systemverilog
function automatic logic [7:0] crc8_update_msb_first(
  input logic [7:0] state,
  input logic [7:0] data_byte
);
  logic [7:0] next_state;
  next_state = state ^ data_byte;
  for (int unsigned bit_index = 0; bit_index < 8; bit_index++) begin
    if (next_state[0]) next_state = (next_state >> 1) ^ 8'h07;
    else               next_state = next_state >> 1;
  end
  return next_state;
endfunction
```

**Why it is incorrect.** For the stated non-reflected, most-significant-bit-first polynomial convention, this uses
the opposite shift and feedback end without the required representation change. Sharing an eight-bit width and the
literal `8'h07` does not preserve the algorithm. The corrected function follows the declared bit order and
polynomial representation.

**Example.**

```systemverilog
function automatic logic [7:0] crc8_update_msb_first(
  input logic [7:0] state,
  input logic [7:0] data_byte
);
  logic [7:0] next_state;
  next_state = state ^ data_byte;
  for (int unsigned bit_index = 0; bit_index < 8; bit_index++) begin
    if (next_state[7]) begin
      next_state = (next_state << 1) ^ 8'h07;
    end else begin
      next_state = next_state << 1;
    end
  end
  return next_state;
endfunction
```

The eight-bit shift intentionally reduces the intermediate polynomial modulo `x^8`;
this is part of the declared algorithm. Packet start, accepted-byte enable, and packet
completion belong to the surrounding CRC block's framing contract.

**Technical basis:** [S01](sv-code-standard.md#s01).

---

<a id="sv-arc-024"></a>

### SV-ARC-024: Bound parameterization by useful, testable configurations

**Applies to:** RTL.

**Requirement.** Parameters MUST represent useful and testable variants. Features that
multiply combinations without a known consumer MUST be omitted. The released
configuration catalog MUST state limits on area, latency, capacity, and security.
Unsupported combinations MUST be identified explicitly.

**Rationale.** A reusable module has a qualified domain. Each interaction among features
adds obligations to the configuration and verification strategy.

**Acceptance evidence.** A configuration matrix, the rationale for excluded
combinations, and tests for every `generate` branch used in production.

**Examples.**

**Context for the correct pattern.** Candidate configuration catalog for the accompanied elastic pipeline.
This illustrative catalog requests qualification; it does not declare that a new
campaign has run. A real release fills the evidence references and budgets from its
selected target and consumer requirements.

**Counterexample.**

```yaml
module: elastic_pipeline
released_configuration_domain:
  payload_bits: all_positive_integers
  stages: all_nonnegative_integers
validated_configurations:
  - payload_bits: 32
    stages: 1
resource_limits: unbounded
```

**Why it is incorrect.** One tested configuration is presented as evidence for unlimited parameter values and
resources. The corrected catalog bounds the admitted variants and requires configuration-specific timing,
capacity, resource, and security evidence before release.

**Example.**

```yaml
module: elastic_pipeline
configuration_domain:
  payload_bits: [8, 38]
  stages: [0, 1, 3]
  other_configurations: unsupported_until_qualified
release_requirements:
  behavior: preserve_accepted_transaction_order
  reset: discard_in_flight_transactions
  latency: nominal_stages_cycles_without_stalls
  capacity: stages_transactions
  resource_budget: constraints/pipeline_resource_budget.yaml
  timing_budget: constraints/pipeline_timing_budget.yaml
  security_domain: single_domain_per_instance
qualification_records: evidence/configurations.json
```

For `stages: 0`, capacity is zero and nominal latency is zero; the producer and consumer
share a combinational transfer path. Those semantics remain part of qualification.

**Technical basis:** [S01](sv-code-standard.md#s01).

---

<a id="sv-arc-025"></a>

### SV-ARC-025: Let composition select configuration and dependencies

**Applies to:** RTL.

**Requirement.** The composition top MUST select instances, parameters, types, clocks,
and wrappers. Derived constants MUST use `localparam`; independent overrides MUST NOT
allow the same relationship to be configured inconsistently.

**Rationale.** A single configuration source keeps the implementation and its interface
in agreement.

**Acceptance evidence.** A top-level manifest and reproducible elaboration using
explicit paths and compilation order.

**Examples.**

**Context for the correct pattern.** Composition-module fragment using the accompanied memory interface and
model. Both instances use one interface object; data width and byte-lane count derive
from the composition's constants. `clk_i` and `rst_ni` are the composition's input ports.
The selected data width is an integer number of bytes.

**Counterexample.**

```systemverilog
parameter int unsigned DataWidthBits = 64;
parameter int unsigned ByteLaneCount = 4;
parameter int unsigned AddressWidthBits = 6;
logic [DataWidthBits-1:0] write_data;
logic [ByteLaneCount-1:0] write_byte_enable;
```

**Why it is incorrect.** The supposedly related data width and byte-lane count can be overridden independently;
these defaults already provide only four lane controls for eight bytes. The corrected composition derives the lane
count from its one data-width source instead of exposing contradictory knobs.

**Example.**

```systemverilog
localparam int unsigned DataWidthBits = 32;
localparam int unsigned ByteLaneCount = DataWidthBits / 8;
localparam int unsigned AddressWidthBits = 6;

memory_if #(
  .AddrWidth(AddressWidthBits),
  .DataWidth(DataWidthBits)
) memory_link (
  .clk_i,
  .rst_ni
);

sync_memory u_memory (.mem(memory_link));
```

`ByteLaneCount` is available to a byte-access adapter in the same composition. The
accompanied `sync_memory` performs full-word writes; adding byte enables requires an
adapter or a memory implementation whose contract supports them.

**Technical basis:** [S01](sv-code-standard.md#s01), [S02](sv-code-standard.md#s02),
[S03](sv-code-standard.md#s03).

---

## Evolution and integration

---

<a id="sv-arc-026"></a>

### SV-ARC-026: Define the contract preserved by a refactoring

**Applies to:** RTL.

**Requirement.** A change described as a refactoring MUST state which observations it
preserves: values, cycles, order, errors, reset behavior, and effects. Changes to latency,
externally visible encoding, or error behavior MUST be classified as contract changes.

**Rationale.** An explicit comparison relation lets reviewers decide whether the
baseline and candidate satisfy the same integration requirements.

**Acceptance evidence.** Versioned baseline and candidate, affected regression results,
and the appropriate equivalence relation. Formal methods are specified in
[sv-tests-formal.md](test/sv-tests-formal.md).

Retiming and register duplication MUST preserve the admitted startup-state relation,
or document a qualified convergence interval before any affected observation or effect
is allowed. A tool's reported warm-up cycle requirement belongs to the reset/release
contract; it is not permission to suppress comparisons for an arbitrary interval.
Do not discard required power-up state merely to remove a retiming restriction,
particularly for an opaque FIFO or other stateful IP. Pipeline around a qualified
boundary when that preserves the required contract.

**Additional technical basis:** [Altera AN 917 version 25.1.1, C-Cycle
Equivalence](https://docs.altera.com/r/docs/683539/25.1.1/an-917-reset-design-techniques-for-hyperflex-architecture-fpgas/c-cycle-equivalence)
explains startup-state changes from duplication. The authored Altera Community reply
by KennyT_altera on FIFO
retiming (Altera Community, “Retiming issue”, reply 353427)
provides a concrete startup-restriction case; it is scoped support advice, not a universal
corporate coding standard.

**Examples.**

**Context for the correct pattern.** Observer fragment for a cycle-preserving refactoring. Baseline and candidate
receive the same legal inputs, reset, and downstream readiness. Their response payload
types and encoding match, and reset establishes the relation before `compare_enable_i`
becomes true. Side effects and error outputs need corresponding comparisons if they
are part of this block's contract.

**Counterexample.**

```systemverilog
// Sole comparison used to claim a cycle-preserving refactoring.
a_values_when_both_valid: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (compare_enable_i && reference_valid_i && candidate_valid_i) |->
    (reference_payload_i == candidate_payload_i));
```

**Why it is incorrect.** A candidate that shifts or drops validity can avoid the antecedent, and acceptance timing
is not compared at all. This property alone cannot establish the promised cycle-preserving relation. The corrected
observer compares validity, valid payloads, and readiness separately, with additional observables checked as
required.

**Example.**

```systemverilog
a_same_valid: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  compare_enable_i |-> (reference_valid_i == candidate_valid_i));

a_same_payload: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (compare_enable_i && reference_valid_i) |->
    (reference_payload_i == candidate_payload_i));

a_same_acceptance: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  compare_enable_i |-> (reference_ready_i == candidate_ready_i));
```

These properties state a comparison goal. Their presence is not a proof result; the
harness, initialization relation, assumptions, and executed engines determine what
has been established.

**Technical basis:** This guide's contract-preservation policy, with complementary
refactoring motivation in [S06](sv-code-standard.md#s06).

---

<a id="sv-arc-027"></a>

### SV-ARC-027: Version integration contracts as they evolve

**Applies to:** RTL.

**Requirement.** Changes to payloads, admitted parameter values, reset, latency, or
register semantics MUST update documentation and consumers. Temporary bridges MUST
identify the versions they translate and the limits of compatibility.

**Rationale.** Consumers depend on both representation and the conditions under which
an interface value is meaningful.

**Acceptance evidence.** A consumer inventory, contract change log, and integration
tests for supported combinations.

**Examples.**

**Context for the correct pattern.** Package and producer fragments for a versioned serialized trace record.
This project's external format contains an explicit version field; internal interfaces
may instead be versioned by their package and release contract. Named member assignment
keeps the chosen layout visible in review.

**Counterexample.**

```systemverilog
// Published version 1 contained only format_version and instruction_address_bytes.
typedef struct packed {
  logic [7:0] format_version;
  logic [31:0] instruction_address_bytes;
  logic error;
} trace_record_v1_t;

trace_record_v1_t trace_record;
assign trace_record = '{
  format_version: 8'd1,
  instruction_address_bytes: retired_address_bytes_i,
  error: retired_error_i
};
```

**Why it is incorrect.** Appending a packed field changes the serialized width/layout while the producer still
labels the record as the old contract. The corrected format uses a new version and requires documented packing and
a translation or rejection policy for older consumers.

**Example.**

```systemverilog
typedef struct packed {
  logic [7:0]  format_version;
  logic [31:0] instruction_address_bytes;
  logic        error;
} trace_record_v2_t;

// Producer-module fragment; the typedef is imported from the contract package.
trace_record_v2_t trace_record;
assign trace_record = '{
  format_version: 8'd2,
  instruction_address_bytes: retired_address_bytes_i,
  error: retired_error_i
};
```

The serializer MUST publish bit order and byte packing, including any padding. A
consumer advertised as version 1 needs a specified translation or a rejection policy
for this record.

**Technical basis:** This guide's contract-evolution policy.

---

<a id="sv-arc-028"></a>

### SV-ARC-028: Build and verify reusable blocks in isolation

**Applies to:** RTL.

**Requirement.** Each reusable block MUST have a test top or harness that uses only
declared dependencies and models its environment through the interface contracts.
Boundary conditions SHOULD be exercised first at block level and then at integration
level.

**Rationale.** Isolation provides direct control over corner cases and makes the
block's dependencies observable to its integrator.

**Acceptance evidence.** Isolated elaboration, block tests, and a mapping from harness
assumptions to producer guarantees at integration.

**Examples.**

**Context for the correct pattern.** Illustrative ordered source manifest for an isolated test top. The testbench
and package are project dependencies. Compilation order is explicit and the testbench
connects the block through its declared ports, without a parent system hierarchy.

**Counterexample.**

```systemverilog
// Claimed block test; it can run only inside the full-system testbench hierarchy.
initial begin
  force tb_soc.u_soc.u_pipeline.in_valid_i = 1'b1;
  force tb_soc.u_soc.u_pipeline.in_payload_i = '0;
  @(posedge tb_soc.clk_i);
  release tb_soc.u_soc.u_pipeline.in_valid_i;
  release tb_soc.u_soc.u_pipeline.in_payload_i;
end
```

**Why it is incorrect.** The claimed isolated test requires the SoC hierarchy and forces an internal instance
instead of constructing the block from declared dependencies. The corrected manifest supports a dedicated block
top whose stimulus and observation use the block's public contract.

**Example.**

```text
rtl/stream_pkg.sv
rtl/elastic_pipeline.sv
tb/pipeline_reference_pkg.sv
tb/tb_pipeline_block.sv
```

A block test using this manifest supplies accepted input transactions, independent
expected output transactions, controlled downstream stalls, and reset at documented
boundaries. It must identify any environmental assumptions separately from checked
DUT behavior.

**Technical basis:** [S04](sv-code-standard.md#s04).

---

<a id="sv-arc-029"></a>

### SV-ARC-029: Measure and verify optimizations across boundaries

**Applies to:** RTL.

**Requirement.** Flattening, retiming, resource sharing, width conversion, and pipeline
insertion MUST trigger a review of observability and timing. Shared state across
security domains MUST have an explicit policy and a leakage review.

**Ordering after a hazard-avoidance transformation.** A schedule or data-structure
change MUST preserve the required tie-breaking and element order, not only the
selected priority class and element count. If equal-priority elements require FIFO
service, switching between opposite ends of their bucket changes the contract.
The [BBQ paper, section 4.2, hazard H3](https://www.usenix.org/system/files/nsdi24-atre.pdf)
explicitly records that its operation-coloring remedy can remove consecutive
equal-priority elements out of FIFO order. That is a stated design tradeoff, not
a universally valid FIFO correction. Evaluate an interlock, a different structure,
or an explicitly permitted ordering relation for the actual interface.

**Associativity of the chosen representation.** A prefix/tree optimization
MUST establish closure, composition order, and finite representation bounds
for the operator actually being composed. A nonassociative numerical update
may admit an associative representation of its state-transition functions;
this does not make the original arithmetic operation associative or permit
reordering the input stream. Papadantonakis, Kapre, Chan, and DeHon,
[Pipelining Saturated Accumulation](https://nachiket.github.io/publications/sat-accum_trcomp-2009.pdf),
section III, retain ordered clipping by composing translation-and-clipping
functions. Such a design must still preserve every promised intermediate
output, state initialization, enable/stall behavior, and finite-width bound.
Re-establish target PPA rather than transferring the paper's measured results.
The existing arithmetic counterexample in
[SV-PIT-084](sv-common-pitfalls.md#sv-pit-084) remains applicable.

**Rationale.** The relevant comparison includes transaction order, latency, contention,
and observations admitted by the threat model, in addition to result values.

**Acceptance evidence.** Comparable PPA data, equivalence or refinement evidence,
concurrency tests, and security properties selected by the threat model.

**Examples.**

**Context for the correct pattern.** Illustrative review record for sharing an arithmetic unit between two
clients in the same security domain. It names the relationship to verify and the
required evidence without inventing a tool-specific configuration or reporting a pass.
The referenced files are project artifacts to produce.

**Counterexample.**

```yaml
change: share_multiplier_and_operand_registers
clients: [secure_key_engine, public_statistics]
state_policy: retain_between_clients
comparison_relation:
  results: equal_for_nonoverlapping_requests
security_domain_review: omitted
deadline_contract: unchanged_without_analysis
release_status: approved
```

**Why it is incorrect.** The change shares retained state across security domains and approves it after checking
only nonconcurrent result values. It omits the required leakage, contention, ordering, and timing review. The
corrected review record states the relation and required evidence before release.

**Example.**

```yaml
change: share_unsigned_multiplier
clients: [filter_stage, statistics_stage]
security_domain: telemetry
comparison_relation:
  results: exact_for_each_accepted_request
  ordering: preserved_per_client
  latency: bounded_by_updated_interface_contract
  reset: cancel_pending_work_as_specified
required_evidence:
  - evidence/request_response_refinement.json
  - evidence/arbitration_concurrency_tests.json
  - evidence/same_target_same_constraints_ppa.json
  - evidence/deadline_budget_review.json
  - evidence/security_domain_review.md
release_status: pending_evidence
```

**Technical basis:** This guide's optimization and observability policy.

---

<a id="sv-arc-030"></a>

### SV-ARC-030: Deliver a reproducible integration package

**Applies to:** All profiles.

**Requirement.** An IP package MUST contain sources and generators, contracts, file
lists, qualified configurations, constraints, models, checkers, build instructions,
and validation results and limits. Every project file needed to reproduce the declared
behavior MUST be included. External tool and library prerequisites MUST be identified
by version and acquisition instructions.

**Rationale.** A reusable delivery gives the integrator enough information to reconstruct
the assumptions and repeat the relevant checks.

**Acceptance evidence.** Integration in a clean directory, independent review of
prerequisites, and a hash inventory of the delivered set.

For shared-memory accelerators or DMA, the integration package MUST include the ownership, address-space,
cache/coherence, visibility, and notification contract described in [SV-ARC-047](#sv-arc-047), including the
software obligations needed to make that contract true. An RTL response event must not be documented as globally
visible completion without its fabric qualification.

**Examples.**

**Context for the correct pattern.** Python fragment for generating a deterministic file-hash inventory of a
staged IP package. The staging directory already contains only the intended delivery;
versioned external prerequisites are listed in its manifest. The inventory excludes
itself. This does not replace the clean-directory build or prove that the manifest is
complete.

**Counterexample.**

```python
from pathlib import Path
from zipfile import ZipFile

with ZipFile("ip_delivery.zip", "w") as delivery:
    for source in Path("rtl").glob("*.sv"):
        delivery.write(source, source.as_posix())
```

**Why it is incorrect.** This claims an integration delivery but includes only top-level RTL source files,
omitting required manifests, contracts, constraints, generators, models, and validation evidence. Stage the
complete package and verify its required artifacts and hash inventory as in the corrected pattern; a
clean-directory rebuild remains necessary.

**Example.**

```python
import hashlib
import json
from pathlib import Path

package = Path("staged_ip")
required = ["manifest.json", "README.md", "files.f", "validation.json"]
for relative_path in required:
    if not (package / relative_path).is_file():
        raise SystemExit(f"Missing delivery file: {relative_path}")

inventory = {}
for path in sorted(package.rglob("*")):
    if path.is_file() and path.name != "sha256-inventory.json":
        relative_path = path.relative_to(package).as_posix()
        inventory[relative_path] = hashlib.sha256(path.read_bytes()).hexdigest()

(package / "sha256-inventory.json").write_text(
    json.dumps(inventory, indent=2, sort_keys=True) + "\n",
    encoding="utf-8",
)
```

**Technical basis:** [S02](sv-code-standard.md#s02), [S03](sv-code-standard.md#s03). The
stated obligation is this guide's policy.

---

<a id="observability-and-debug"></a>

## Observability, diagnostics, and debug control

For a processor debug interface, define who samples each event, who transports the trace, and who can change
execution. Source inspection establishes the block boundaries. Simulation and proof address their behavior.

---

<a id="sv-arc-031"></a>

### SV-ARC-031: Distinguish passive observation from invasive control

**Applies to:** Debug, trace, performance counters, and service interfaces.

**Requirement.** The design MUST distinguish observation paths from commands that
change state, memory, execution, or timing. Enabling a path described as passive MUST
preserve architectural behavior except for temporal effects explicitly allowed by its
contract. Capture, storage, and transport MUST have identified responsibilities. Any
connection between host readiness and execution MUST have an explicit flow-control
policy.

**Rationale.** An observation contract makes the monitor's influence on the observed
system reviewable. Physical probe loading still requires implementation timing analysis
even when logical behavior is preserved.

**Acceptance evidence.** Compare functional observations with observation enabled and
disabled, using the same stimulus and no invasive commands. Pause the trace consumer.
Inspect STA and resource evidence for physical instrumentation. A lossless trace mode
that may stop the producer MUST be classified as capable of affecting timing.

**Examples.**

**Context for the correct pattern.** Module-body fragment for a passive observer. All inputs are in one clock
domain. `retired_valid_i` is an architectural event pulse. These outputs affect only the
trace storage and its loss accounting; the observer has no output connected to core
issue, clock, reset, or memory enables. This mode drops an event when trace storage has
no capacity and exposes that decision to its loss counter.

**Counterexample.**

```systemverilog
// The declared observation mode is passive and permits no execution stalls.
assign core_issue_enable_o = functional_issue_enable_i &&
                             (!observe_enable_i || trace_ready_i);
assign trace_capture_o = observe_enable_i && retired_valid_i;
```

**Why it is incorrect.** When observation is enabled, a stalled host directly suppresses core issue despite the
passive contract. The corrected observer confines its outputs to trace capture/loss accounting; a lossless mode
that stalls execution must instead advertise that temporal effect explicitly.

**Example.**

```systemverilog
assign trace_capture_o = observe_enable_i &&
                         retired_valid_i &&
                         trace_capacity_i;
assign trace_drop_o = observe_enable_i &&
                      retired_valid_i &&
                      !trace_capacity_i;
```

The retained payload must be captured on `trace_capture_o` from the fields belonging to
that same retirement event. The composition still needs to verify the stated absence
of a functional feedback path.

**Technical basis:** Separation of breakpoint comparison, observation registers, and
trace in [debug example, S16](sv-code-standard.md#s16). The noninterference obligation is a
policy generalized by this guide, not a proven result for that repository.

---

<a id="sv-arc-032"></a>

### SV-ARC-032: Give snapshots an identity, sampling event, and coherent lifetime

**Applies to:** State exposed through CSRs, debug buses, or multiple word reads.

**Requirement.** Every observation group MUST identify its sampling event and the
record or operation to which its fields belong. Fields described as one snapshot MUST
be coherent. A multi-transaction read while the producer advances MUST use frozen
capture, a version or epoch protocol with retry, a double buffer, or another technique
with demonstrated coherence. A crossing between clocks MUST also satisfy the CDC
contract for the complete transfer.

The interface MUST identify whether the view represents fetch, decode, execution,
retirement, or current telemetry. PC, opcode, execution phase, and result MUST carry the
operation association required by that view. Current-value reads with no atomicity
guarantee MAY be provided, but MUST be identified as such. See
[SV-PIT-059](sv-common-pitfalls.md#sv-pit-059) for recurring coherence failures.

**Rationale.** A coherent lifetime allows a host, scoreboard, or diagnostic tool to
interpret all words as one specified observation.

**Acceptance evidence.** Producer updates during multiword reads, capture identifier
wraparound, reset and CDC behavior, and association between operation identity and
captured fields.

**Examples.**

**Context for the correct pattern.** Single-domain module-body fragment. Every `retire_*_i` field belongs to the
same completed instruction when `retire_valid_i` is true. A capture request records that
instruction only when the slot is empty. Host reads use `snapshot_q` while
`snapshot_valid_q` is true; release has priority over a simultaneous capture request.
This example provides frozen capture, with no queue of missed capture requests.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    snapshot_q <= '0;
    snapshot_valid_q <= 1'b0;
  end else if (retire_valid_i) begin
    snapshot_q <= '{
      sequence_id: retire_sequence_i,
      pc_bytes: retire_pc_bytes_i,
      instruction: retire_instruction_i,
      error: retire_error_i
    };
    snapshot_valid_q <= 1'b1;
  end
end
```

**Why it is incorrect.** Each individual capture is grouped, but the record can change between the host's
multiword reads while still advertised as one snapshot. The corrected slot freezes the selected retirement record
until release, with explicit reset and capture priority.

**Example.**

```systemverilog
typedef struct packed {
  logic [15:0] sequence_id;
  logic [31:0] pc_bytes;
  logic [31:0] instruction;
  logic        error;
} retirement_snapshot_t;

retirement_snapshot_t snapshot_q;
logic snapshot_valid_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    snapshot_q <= '0;
    snapshot_valid_q <= 1'b0;
  end else if (snapshot_release_i) begin
    snapshot_valid_q <= 1'b0;
  end else if (snapshot_capture_i && retire_valid_i && !snapshot_valid_q) begin
    snapshot_q <= '{
      sequence_id: retire_sequence_i,
      pc_bytes: retire_pc_bytes_i,
      instruction: retire_instruction_i,
      error: retire_error_i
    };
    snapshot_valid_q <= 1'b1;
  end
end
```

Reset invalidates the host's read sequence. Crossing this snapshot into a different
host clock requires an additional reviewed atomic-transfer mechanism.

**Technical basis:** Grouped sampling in
debug_unit_debug_regs.sv,
with additional integration obligations defined here.

---

<a id="sv-arc-033"></a>

### SV-ARC-033: Specify trace events, capacity, and loss policy

**Applies to:** Trace channels and buffers, telemetry, and hardware logs.

**Requirement.** Trace MUST define its producing event, payload-valid condition,
capacity, ordering, latency, and behavior when the consumer falls behind. The mode
MUST select a defined policy for backpressure, dropping, overwriting, or conditional
capture. Loss that matters to interpretation MUST be detectable through a counter,
sticky flag, sequence gap, discontinuity marker, or another contracted mechanism.

Transfer and retention semantics MUST follow the actual validity and flow-control
signals. Related fields SHOULD travel together in an internal packed type. An
externally serialized representation MUST have a stable layout and version. Recurring
confusion between an event register and guaranteed delivery is covered by
[SV-PIT-060](sv-common-pitfalls.md#sv-pit-060).

**Rationale.** A trace consumer needs enough information to distinguish retained data,
delivered events, and a discontinuity in the captured history.

**Acceptance evidence.** Consecutive events, long consumer pauses, overflow, reset,
sequence wraparound, and accounting for produced, delivered, and discarded events.

**Examples.**

**Context for the correct pattern.** Single-slot trace buffer fragment. `trace_payload_t` is a packed project
contract type, `event_payload_i` has that type, and `trace_event_i` is a one-cycle event.
Capacity is one record, nominal latency is one cycle, and retained records preserve
order. A full stalled slot drops a new event and sets a flag cleared only by reset.
Host readiness does not stall the functional event producer.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    trace_valid_q <= 1'b0;
    trace_payload_q <= '0;
  end else begin
    trace_valid_q <= trace_event_i;
    if (trace_event_i) trace_payload_q <= event_payload_i;
  end
end
assign trace_overflow_o = 1'b0;
```

**Why it is incorrect.** A stalled valid record can be overwritten or lose validity, and the fixed overflow flag
conceals any dropped event. The corrected one-slot buffer retains its offer under backpressure, accepts
replacement only when capacity is available, and reports the defined drop policy.

**Example.**

```systemverilog
trace_payload_t trace_payload_q;
logic trace_valid_q;
logic trace_overflow_q;
logic trace_slot_available;
logic trace_drop;

assign trace_slot_available = !trace_valid_q || trace_ready_i;
assign trace_drop = rst_ni && trace_event_i && !trace_slot_available;
assign trace_valid_o = trace_valid_q;
assign trace_payload_o = trace_payload_q;
assign trace_overflow_o = trace_overflow_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    trace_payload_q <= '0;
    trace_valid_q <= 1'b0;
    trace_overflow_q <= 1'b0;
  end else begin
    if (trace_slot_available) begin
      trace_valid_q <= trace_event_i;
      if (trace_event_i) begin
        trace_payload_q <= event_payload_i;
      end
    end
    trace_overflow_q <= trace_overflow_q || trace_drop;
  end
end
```

A simultaneous delivery and new event replaces the slot at the same edge. Stalling
keeps the current valid record stable. Reset discards any retained record under this
example's contract; system-level accounting must include that discard boundary.

**Technical basis:** The observable contract of
debug_unit_instruction_trace.sv.
Loss detection is a proposed composition requirement, not a capability attributed to
that isolated register.

---

<a id="sv-arc-034"></a>

### SV-ARC-034: Define sticky-event capture and clear priority

**Applies to:** Fault status, halt causes, interrupts, and overflow indicators.

**Requirement.** The contract MUST distinguish a current level, an event pulse, and
sticky history. Every persistent bit MUST define set events, authorized clearing,
reset behavior, and priority when set and clear coincide. Associated cause, address,
and data MUST share a capture policy: first event, last event, or an event queue.
Reserved bits and map width MUST remain stable for consumers.

An event-wins-clear policy MAY use the update equation shown below. A different policy
MUST have the matching equation and tests. The update equation alone does not define
all software-visible W1C semantics. Status cleared only by reset MUST say so explicitly.

When a read begins a new reporting interval, define which interval owns a coincident event and any event arriving
while the old response is buffered. Clearing the response bitmap at delivery can still erase a second occurrence
on an already reported bit. Coupling sampling and interval change, as scoped in
[SV-PIT-142](sv-common-pitfalls.md#sv-pit-142), avoids that ambiguity. A bit remains a coalescing indicator;
preserving the count or order of repeated occurrences requires a counter or queue with its own overflow policy.
[PeakRDL-regblock][ref-peakrdl-regblock] separately describes software sampling and modification events; an
integration must connect them according to the actual register contract.

**Rationale.** The flag and its associated context form one diagnostic contract. Their
update priority determines which occurrence the consumer observes.

**Acceptance evidence.** Simultaneous event and clear, multiple events, reset, repeated
reads, and the association between flags and captured context.

**Examples.**

**Context for the correct pattern.** Flag-storage fragment for an eight-bit map whose low four bits are defined
and whose upper bits read as zero. `event_mask_i` contains the current event pulses.
`clear_mask_i` is the decoded mask from an accepted, authorized clear operation. An
event wins a simultaneous clear of the same bit. The project separately defines which
occurrence supplies any associated context registers.

**Counterexample.**

```systemverilog
// Contract: an event wins a simultaneous clear of the same bit.
assign sticky_d = ((sticky_q | event_mask_i) & ~clear_mask_i) & 8'h0f;
```

**Why it is incorrect.** This equation gives clear priority, so a coincident event is lost under the stated
event-wins contract. The corrected ordering applies clear to existing history before OR-ing in the new events. A
clear-wins policy is valid only when deliberately specified and verified as that different contract.

**Example.**

```systemverilog
localparam logic [7:0] DefinedStatusMask = 8'h0f;
logic [7:0] sticky_q;
logic [7:0] sticky_d;

assign sticky_d = ((sticky_q & ~clear_mask_i) | event_mask_i) &
                  DefinedStatusMask;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    sticky_q <= '0;
  end else begin
    sticky_q <= sticky_d;
  end
end
```

**Technical basis:** Accumulated flags in
debug_unit_debug_regs.sv
and [CSR contracts](sv-compliance.md#sv-sec-007). A name borrowed from another processor
requires a separate compatibility claim if its map or exception architecture is also
intended to match.

---

<a id="sv-arc-035"></a>

### SV-ARC-035: Define halt, step, and breakpoint at architectural boundaries

**Applies to:** Processors, sequencers, and programmable machines with invasive debug.

**Requirement.** The contract MUST state whether a breakpoint compares a fetched,
executing, or completed instruction and whether stopping occurs before or after its
effects. `halt_requested`, `halted`, trap, busy, and quiescence MUST have distinct,
defined meanings. Step MUST advance the unit promised by the contract, such as a
clock cycle, micro-operation, or completed instruction; its name and result MUST
identify that unit.

Before state or memory editing is authorized, the composition MUST account for pending
writes, bus transactions, DMA, timers, and other active producers. It MUST establish and
maintain the required quiescence. The contract MUST also define whether a breakpoint
at the current PC retriggers on resume. See
[SV-PIT-062](sv-common-pitfalls.md#sv-pit-062) for recurring errors in these boundaries.

**Rationale.** A breakpoint comparator supplies a condition. The controller and its
composition determine the architectural stop event and its relationship to outstanding
work.

**Acceptance evidence.** Multicycle instructions, memory stalls, a breakpoint at the
current PC, traps during step, halt requests with pending work, and resume without
duplicated or omitted effects. Verification, including any claimed formal proof, MUST
observe the actual architectural event.

**Examples.**

**Context for the correct pattern.** Controller fragment for a three-state stop protocol. `stop_new_issue_o`
prevents starting another instruction while allowing the current instruction and
already accepted transactions to finish. The composition supplies a qualified
`all_effects_settled_i` acknowledgement and keeps the other relevant producers stopped
while halted. `at_architectural_boundary_i` is a held level indicating that the core
has reached the selected instruction boundary and has not begun another instruction.
It remains asserted while new issue is stopped, including while outstanding effects
drain. It is not a one-cycle retirement pulse: the core must expose this level or retain
the boundary event until the stop protocol releases it. Thus a boundary reached in
`Running`, or before `all_effects_settled_i`, remains observable in `Draining`.
Resume is accepted only from `Halted`. Step control is a separate contracted operation.

**Counterexample.**

```systemverilog
assign stop_new_issue_o = halt_request_i;
assign halted_o = halt_request_i;
assign state_edit_allowed_o = halted_o;
```

**Why it is incorrect.** The request is immediately treated as an achieved halt and permission to edit state,
without waiting for the current instruction or accepted effects to settle. The corrected controller distinguishes
running, draining, and halted states and relies on qualified composition-level quiescence acknowledgements.

**Example.**

```systemverilog
typedef enum logic [1:0] {Running, Draining, Halted} stop_state_t;
stop_state_t stop_state_q;
stop_state_t stop_state_d;

always_comb begin
  stop_state_d = stop_state_q;
  unique case (stop_state_q)
    Running: begin
      if (halt_request_i) stop_state_d = Draining;
    end
    Draining: begin
      if (at_architectural_boundary_i && all_effects_settled_i) begin
        stop_state_d = Halted;
      end
    end
    Halted: begin
      if (resume_i) stop_state_d = Running;
    end
    default: stop_state_d = Draining;
  endcase
end

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) stop_state_q <= Running;
  else stop_state_q <= stop_state_d;
end

assign stop_new_issue_o = (stop_state_q != Running) || halt_request_i;
assign halted_o = (stop_state_q == Halted);
assign state_edit_allowed_o = halted_o && all_effects_settled_i;
```

Access authorization and the full protocol for stopping other producers remain separate
requirements; this local state machine does not establish them by itself.

**Technical basis:** The comparator in
debug_unit_breakpoint.sv
and the separation of acceptance from effects in [SV-ARC-009](#sv-arc-009).

---

<a id="sv-arc-036"></a>

### SV-ARC-036: Track protocol completion independently of requester timeouts

**Applies to:** Debug and service bridges, buses, and commands with late responses.

**Requirement.** The architecture MUST distinguish the requester's deadline, internal
operation state, and transport-protocol completion. Timer expiration MUST NOT withdraw
an offer or forget an accepted effect when the protocol does not permit that
cancellation. The contract MUST define draining, quarantine, identifiers, permitted
reset or abort, and late-response handling before a conflicting operation is accepted.
A timeout response MUST be generated once per command and retained until the response
protocol completes.

For AXI, `VALID` and payload obligations MUST be preserved until the handshake, subject
to the protocol's specified reset behavior. A local timeout MUST NOT be treated as a
protocol cancellation feature. Write-address and write-data channels MUST have their
own acceptance accounting. Retrying a non-idempotent operation MUST account for the
possibility that its first attempt already produced an effect. The recurring failure
patterns are documented in [SV-PIT-061](sv-common-pitfalls.md#sv-pit-061).

**Rationale.** Transport ownership and response identity remain relevant after the host
has received a timeout result. Recovery must preserve a usable, correctly accounted
channel.

**Acceptance evidence.** Missing READY, partial acceptance, a response arriving after
timeout, reset during an operation, backpressured timeout responses, and retries of
writes with effects. Check for duplicate effects, lost tracking, and blocked recovery.

**Examples.**

**Context for the correct pattern.** Module-body fragment for the timeout-report subcontroller of a single-command
bridge. A new `command_start_i` is permitted only after the previous command's transport
has been drained or otherwise legally resolved and its local response has completed.
`deadline_elapsed_i` may remain high. `timeout_response_ready_i` acknowledges this
specific timeout response; a surrounding response arbiter must route that acknowledgement
correctly. The transport ledger remains independent of these flags.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    aw_valid_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
  end else if (deadline_elapsed_i) begin
    aw_valid_q <= 1'b0;
    timeout_response_valid_q <= 1'b1;
  end else if (timeout_response_ready_i) begin
    timeout_response_valid_q <= 1'b0;
  end
end
```

**Why it is incorrect.** A local deadline withdraws an unaccepted AXI address offer, and a continuously expired
deadline reissues the timeout response instead of completing it once. The corrected report controller has a
per-command issued flag and retained response, while transport ownership and its hold obligations remain
independent.

**Example.**

```systemverilog
logic timeout_issued_q;
logic timeout_response_valid_q;
logic new_timeout;

assign new_timeout = command_active_i && !command_start_i &&
                     deadline_elapsed_i && !timeout_issued_q;
assign timeout_response_valid_o = timeout_response_valid_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    timeout_issued_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
  end else if (command_start_i) begin
    timeout_issued_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
  end else begin
    if (new_timeout) begin
      timeout_issued_q <= 1'b1;
      timeout_response_valid_q <= 1'b1;
    end else if (timeout_response_ready_i) begin
      timeout_response_valid_q <= 1'b0;
    end
  end
end

// AXI4-Lite AW observer: the full AW payload here is address plus protection.
a_aw_offer_held: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (aw_valid_i && !aw_ready_i) |=>
    (aw_valid_i && $stable({aw_addr_i, aw_prot_i})));
```

The property has no timeout exception. Separate properties and state are required for
write-data acceptance, write responses, reads, identifiers where present, and the
legality of starting another command. The fragment is not a complete AXI bridge.

**Technical basis:** [Arm AXI, S15](sv-code-standard.md#s15),
[SV-ARC-010](#sv-arc-010), and source inspection of the debug integration in
[debug example, S16](sv-code-standard.md#s16). This generalized architecture rule does not
represent an executed validation campaign on that repository.

---

## Arbitration and credit-based capacity

**Partial effects after decomposition.** Retrying a parent operation that was split into separately committed
children MUST use its declared partial-progress and idempotency contract. A later child's error or timeout does
not establish that earlier children had no visible effect. Preserve the required child outcomes and drain owned
responses; [SV-PIT-096](sv-common-pitfalls.md#sv-pit-096) illustrates a retained aggregate result. Whether
unissued children are subsequently issued remains specific to the adopted operation contract.

---

<a id="sv-arc-037"></a>

### SV-ARC-037: Preserve arbitration ownership and define fair service

**Applicability:** RTL arbiters and shared-resource schedulers.

**Requirement:** An arbiter MUST state whether each grant means selection, readiness,
or an accepted service event. Selection, requester identity, payload, and grant MUST
agree. A ready/valid offer MUST retain its selected owner and payload while stalled,
even when other requests arrive. The request-withdrawal policy and any packet/burst
ownership boundary MUST be explicit.

Priority updates MUST follow the specified service event. A fixed-priority arbiter
MAY be used when its starvation policy is acceptable; it MUST NOT be described as
fair merely because every requester can win in some trace. Round-robin fairness MUST
identify the measure, participating requests, maximum ownership duration, and sink
availability assumptions. A bound in accepted service opportunities is not a bound
in clock cycles when the sink may stall.

**Fairness through request qualification.** The fairness contract MUST distinguish
pending requests from currently eligible requests. Include capacity masks,
retirement-to-eligibility latency, retry/reentry behavior, and retained priority or
age in the review. A fair arbiter over its instantaneous eligible set does not by
itself establish eventual service for a persistent request that the qualification
logic repeatedly excludes. Test an older pending requester against a newcomer
arriving at each resource-release boundary. Any claimed end-to-end bound MUST
include the qualification mechanism and its justified availability assumptions.

AMD [PG059 v2.1, Transaction Arbitration][ref-pg059-v2-1-transaction-arbitration], release dated 2025-12-19,
documents a concrete retirement-cycle priority inversion that can cause starvation, together with an
IP-specific pipeline mitigation. That mitigation is not a universal fix for other arbiters. Also specify the
exact priority policy: selection among active requesters determines the grant order. Round-robin arbiters
can differ in how they skip inactive inputs.

**Rationale:** A one-hot grant does not establish stable ownership, correct routing,
or progress. Fairness depends on both the policy and the environment.

**Acceptance evidence:** One-hot-or-zero grants, grant/request correspondence,
owner/payload agreement, held selection under stall, arrival and withdrawal cases,
and the stated service bound. Cover reset, one requester, simultaneous contenders,
and any packet lock. Compose progress assumptions under
[SV-FV-005](test/sv-tests-formal.md#sv-fv-005).

**Examples.**

**Context for both patterns.** Module-body alternatives for two requesters with
eight-bit `payload_i[0:1]`. `request_i` and `grant_o` are two-bit vectors. Each
requester holds its request and payload until its grant; a grant is one word
accepted by the sink. Reset is synchronous and active low, and cancels the local
offer. There is no packet lock. The corrected arbiter alternates accepted service
between two persistent contenders, while holding the winner through any stall.

**Counterexample.**

```systemverilog
logic prefer_q, selected;
assign selected = (request_i == 2'b11) ? prefer_q : request_i[1];
assign out_valid_o = rst_ni && (|request_i);
assign out_payload_o = selected ? payload_i[1] : payload_i[0];
assign grant_o = out_valid_o && out_ready_i
               ? (selected ? 2'b10 : 2'b01) : 2'b00;
always_ff @(posedge clk_i) begin
  if (!rst_ni) prefer_q <= 1'b0;
  else if (out_valid_o) prefer_q <= ~selected;
end
```

**Why it is incorrect.** With both requests asserted and the sink stalled, the
priority rotates despite no accepted service. The selected payload can change
while `out_valid_o` stays asserted. Updating priority only on acceptance is
necessary for this contract, but also needs an owner lock: a new contender can
otherwise change the combinational winner during the stalled offer.

**Example.**

```systemverilog
logic prefer_q, locked_q, owner_q, selected;
always_comb begin
  if (locked_q) selected = owner_q;
  else if (request_i == 2'b11) selected = prefer_q;
  else selected = request_i[1];
end
assign out_valid_o = rst_ni && (|request_i);
assign out_payload_o = selected ? payload_i[1] : payload_i[0];
assign grant_o = out_valid_o && out_ready_i
               ? (selected ? 2'b10 : 2'b01) : 2'b00;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    prefer_q <= 1'b0;
    locked_q <= 1'b0;
    owner_q <= 1'b0;
  end else begin
    locked_q <= out_valid_o && !out_ready_i;
    if (out_valid_o && !out_ready_i) owner_q <= selected;
    if (out_valid_o && out_ready_i) prefer_q <= ~selected;
  end
end
```

The requester stability obligation is part of the protocol; the arbiter does not
store each requester's payload. Under persistent requests, the two-requester
service bound counts accepted output words, including neither stalled cycles nor
reset cancellation. Generalizing this fragment to more requesters or packets
requires its own selection, width, lock-duration, and fairness analysis.

**Technical basis:** a tree arbiter with a held selection, held-winner contract and grant/ownership/fairness
checks; a round-robin arbiter with a lock on the selected input, `LockIn`, `FairArb`, and accepted-transfer
priority updates. The requirement and example are this guide's policy and original illustration, not a
claim that the external arbiters were verified here. See the corresponding failure in
[SV-PIT-068](sv-common-pitfalls.md#sv-pit-068).

---

<a id="sv-arc-038"></a>

### SV-ARC-038: Conserve credits across launch, release, and restart

**Applicability:** Credit-based channels and shared-capacity controllers.

**Requirement:** A credit MUST identify a real capacity reservation. The contract
MUST define initial capacity, launch/consumption, resource release, return delivery,
simultaneous return and consumption, overflow/underflow response, and whether a
same-cycle return can be used immediately. One accepted launch consumes its
declared credits exactly once, and one resource release returns them exactly once.

The end-to-end ledger MUST account for sender credits, launched work in transit,
occupied receiver resources, and released credits in return transit, without
double-counting an item moving between those states. A count-range assertion alone
does not detect every duplicate return. Returns MUST be associated with actual
outstanding ownership, using the protocol's tags, sequence/order guarantees, or
another reviewed mechanism.

Reset and restart MUST reconcile both endpoints and in-flight messages before
capacity is reissued. A local counter reset MUST NOT create credits for still-owned
remote resources. Define stale-return rejection and any identifier/epoch wrap
condition. Ready/valid remains the default local channel; credit flow is an
explicit alternative where feedback latency or physical composition requires it.

**Credit return timing.** A throughput claim MUST identify the interval from an
accepted credit-consuming launch until the corresponding validated return becomes
usable by the sender. Include forward storage, receiver release, return transport,
return batching, and counter/bypass timing, plus the permitted service variability.
Distinguish a capacity that prevents overflow from a credit window sufficient to
sustain the promised launch rate. Qualify the exact full-rate boundary, including
same-cycle return use, rather than importing another implementation's FIFO formula.

Charles Eric LaForest's [Pipeline Credit Buffer](https://fpgacpu.ca/fpga/Pipeline_Credit_Buffer.html)
provides a worked pipeline, return path, and capacity calculation. Its stated FIFO
and counter latencies belong to that implementation; they are not constants for
all credit links. Its reset-flushing mechanism likewise assumes its specific
pipeline, rather than establishing a general independent-endpoint restart scheme.

**Rationale:** Credits represent ownership of finite storage, including the interval
when neither endpoint's local queue shows the in-flight reservation.

**Acceptance evidence:** Conservation against an independent ownership ledger;
empty/full, simultaneous events, capacity one, delayed or duplicated returns,
stopped clocks, independent reset, restart, and wrap scenarios. State the return
latency and capacity budget needed for the promised throughput.

**Examples.**

**Context for both patterns.** Four receiver slots; at most one accepted launch and
one validated credit return per cycle. `credit_return_i` is produced by the
protocol's ownership checker and refers to a previously outstanding reservation.
A return is usable from the following cycle; there is no same-cycle return bypass.
`link_operational` is cleared during reset/recovery and asserted only after a
coordinated initialization establishes four genuinely free slots and excludes old
returns. The fragment is the sender's counter, not that recovery controller.
Every restart in this profile applies the shown local reset while the link is
inoperative before admitting traffic again.

**Counterexample.**

```systemverilog
logic [2:0] credits_q;
logic return_accept;
assign request_ready_o = rst_ni && link_operational
                       && tx_ready_i && (credits_q != 3'd0);
assign send_o = request_valid_i && request_ready_o;
assign return_accept = link_operational && credit_return_i;
always_ff @(posedge clk_i) begin
  if (!rst_ni) credits_q <= 3'd4;
  else begin
    if (return_accept) credits_q <= credits_q + 3'd1;
    if (send_o) credits_q <= credits_q - 3'd1;
  end
end
```

**Why it is incorrect.** Both nonblocking assignments read the old count. With
two credits and simultaneous return/launch, the second assignment wins and leaves
one credit instead of two. Repeated simultaneous events can lose capacity and
eventually stall a link that still has free slots.

**Example.**

```systemverilog
logic [2:0] credits_q;
logic return_accept;
assign request_ready_o = rst_ni && link_operational
                       && tx_ready_i && (credits_q != 3'd0);
assign send_o = request_valid_i && request_ready_o;
assign return_accept = link_operational && credit_return_i;
always_ff @(posedge clk_i) begin
  if (!rst_ni) credits_q <= 3'd4;
  else begin
    unique case ({return_accept, send_o})
      2'b10: credits_q <= credits_q + 3'd1;
      2'b01: credits_q <= credits_q - 3'd1;
      default: credits_q <= credits_q;
    endcase
  end
end
```

This correction preserves the count for simultaneous events under the stated
validated-return contract. It does not itself authenticate a return, detect a
stale transaction, or recover an independently reset endpoint. The detailed
ownership failure and a tagged illustration are in
[SV-PIT-069](sv-common-pitfalls.md#sv-pit-069).

**Technical basis:** [Google,
Credit/Valid](https://google.github.io/styleguide/verilogguide.html#credit-valid) for the feedback-latency
motivation, and a local credit counter for local give/take, initialization, and bounds. End-to-end
conservation and restart obligations are this guide's explicit integration policy; the cited counter is not
evidence for a complete link-recovery mechanism.

---

## Advanced ownership, power, and memory integrity

---

<a id="sv-arc-039"></a>

### SV-ARC-039: Acknowledge quiescence before removing a clock or supply

**Applicability:** Blocks whose functional clock or supply can be withdrawn while
other parts of the system remain operational.

**Requirement:** Resource withdrawal MUST follow an acknowledged shutdown
contract. An inactivity hint, local empty flag, or software sleep request MUST NOT
substitute for an acknowledgement that the block has stopped admission and
completed or explicitly canceled all affected obligations. Keep the required
resources available while obtaining that acknowledgement. Define denial,
cancellation, timeout, and reset behavior; a timeout MUST NOT silently authorize
an unsafe shutdown.

Wake detection and the controller that restores resources MUST remain operational
while the target resources are absent. Preserve a wake request until the wake
protocol consumes it. Restore and qualify clocks/supplies before releasing
quiescence, then complete the return handshake before starting another shutdown.
Power removal additionally needs the isolation/retention sequencing in
[SV-ARC-040](#sv-arc-040). Use the qualified clock and power infrastructure required
by [SV-RTL-039](sv-code-standard.md#sv-rtl-039); a controller output is a request to
that infrastructure, not a fabric-generated clock.

**Rationale:** A block can be idle locally while it still owes a response or needs
a clock edge to finish shutdown. A wake detector on the stopped clock cannot
reliably restore that clock.

**Acceptance evidence:** Outstanding work at shutdown, delayed acknowledgement,
wake during drain and while stopped, withdrawal cancellation, reset, and any
denial/timeout paths. Check resource availability throughout each protocol phase
and the physical clock/power controls, including test-mode ownership.

**Context.** a simple always-on stop controller. All inputs are already
qualified in `clk_aon_i`; the actual crossings are outside these modules.
`quiescent_ack_i` follows a four-phase request/acknowledge contract: it rises only
after the target is safe to stop and stays high until the request is released.
This profile has no denial response; an unacknowledged request leaves resources
enabled. `wake_pending_i` is retained outside the managed domain until the
controller acknowledges wake. `resource_available_i` comes from live clock/power
infrastructure and acknowledges the current enable request: an earlier disable
must have completed or been canceled, so it cannot withdraw resources after this
acknowledgement. A stale availability level from an earlier request is not a
valid acknowledgement. Availability remains valid while the current enable stays
asserted, except for a separately handled resource fault. The infrastructure
provides this request/availability ordering and its own safe enable/disable
sequencing. Startup also completes the request/acknowledge phase before releasing
quiescence. The example is a generic protocol, not an implementation claim for
the complete Arm Q-channel.

**Counterexample.**

```systemverilog
module resource_stop_controller (
  input  logic clk_aon_i, rst_aon_ni,
  input  logic sleep_req_i, wake_pending_i,
  input  logic quiescent_ack_i, resource_available_i,
  output logic resource_enable_o, quiesce_req_o, awake_ack_o
);
  assign quiesce_req_o = sleep_req_i;
  assign resource_enable_o = !sleep_req_i;
  assign awake_ack_o = !sleep_req_i && resource_available_i;
endmodule
```

**Why it is incorrect.** The first sleep request withdraws resources before the
target acknowledges shutdown. It also ignores a retained wake while the sleep
request remains asserted.

**Example.**

```systemverilog
module resource_stop_controller (
  input  logic clk_aon_i, rst_aon_ni,
  input  logic sleep_req_i, wake_pending_i,
  input  logic quiescent_ack_i, resource_available_i,
  output logic resource_enable_o, quiesce_req_o, awake_ack_o
);
  typedef enum logic [2:0] {Run, Drain, Stopped, PowerUp, Release} state_t;
  state_t state_q, state_d;

  always_comb begin
    state_d = state_q;
    unique case (state_q)
      Run: if (sleep_req_i && !wake_pending_i && !quiescent_ack_i)
        state_d = Drain;
      Drain: if (quiescent_ack_i)
        state_d = (wake_pending_i || !sleep_req_i) ? Release : Stopped;
      Stopped: if (wake_pending_i || !sleep_req_i) state_d = PowerUp;
      PowerUp: if (resource_available_i && quiescent_ack_i) state_d = Release;
      Release: if (!quiescent_ack_i) state_d = Run;
      default: state_d = PowerUp;
    endcase
  end

  always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
    if (!rst_aon_ni) begin
      state_q <= PowerUp;
      resource_enable_o <= 1'b1;
      quiesce_req_o <= 1'b1;
      awake_ack_o <= 1'b0;
    end else begin
      state_q <= state_d;
      resource_enable_o <= (state_d != Stopped);
      quiesce_req_o <= (state_d == Drain) || (state_d == Stopped)
                      || (state_d == PowerUp);
      awake_ack_o <= (state_d == Run) && resource_available_i;
    end
  end
endmodule
```

Wake during drain finishes the outstanding stop handshake and proceeds to
release without intentionally withdrawing resources. Wake while stopped first
requests resources and waits for current-request availability and the outstanding
quiescence acknowledgement. Outputs are registered so state-decode glitches are
not published as control transitions. The same resource request cannot replace
power isolation, reset sequencing, a qualified gating cell, or an independent
timeout/fault response.

**Technical basis:** [Arm AMBA Low Power Interface Specification, IHI
0068D][ref-arm-amba-low-power-interface-specification-ihi-0068d],
Q-channel state, QACTIVE, and implementation rules; and
[OpenTitan power-manager theory of operation](https://opentitan.org/book/hw/ip/pwrmgr/doc/theory_of_operation.html),
slow/fast FSM, wakeup, and low-power entry behavior. The generic protocol above
adapts their resource-availability principles without importing either interface.

---

<a id="sv-arc-040"></a>

### SV-ARC-040: Specify isolation values and ordered release at every power boundary

**Applicability:** Interfaces crossing a switchable supply boundary or another
boundary that requires physical isolation.

**Requirement:** The power contract MUST state each boundary signal's isolation
value and its protocol meaning. An inactive active-low request normally needs a
high clamp; a valid qualifier normally needs a low clamp. Derive these values
from the actual interface, including bidirectional ownership and backpressure,
rather than applying a universal zero clamp.

Establish the required quiescence and isolation before removing a source supply.
The implementation MUST meet the target's isolation timing and live-supply
requirements. Release isolation only after the necessary supplies, clocks,
reset/initialization, and retention restoration are ready. A power-good indicator
alone MUST NOT authorize release. Define the behavior for failed restoration,
unexpected supply loss, and independent reset. Isolation control and wake/control
state MUST remain valid in all relevant power states. Keep the RTL boundary
contract consistent with the implemented power intent and isolation cells.

**Rationale:** An isolated signal can be electrically stable while commanding a
transaction. A restored supply can also contain state that is not yet safe to
observe.

**Acceptance evidence:** Pin-by-pin clamp semantics; shutdown/release ordering;
isolation cell supply and placement; power-intent consistency; and restoration,
abort, retention, reset, and fault scenarios. Use power-aware checks for the
implemented power model; ordinary Boolean simulation alone does not establish
cell behavior when a supply is absent.

**Context.** controlled power cycling. Module-body alternatives in an always-on
controller. All status inputs are qualified in `clk_aon_i`. The shutdown request
remains asserted through power removal. `drain_ack_i` is held until release.
`isolation_established_i` represents the qualified implementation's completed
isolation sequence and required lead time; it is not merely a wire loopback of
`isolate_o`. `restoration_done_i` is tied to a justified constant only when the
profile has no retained state to restore. These fragments generate requests to
power infrastructure; they do not implement physical isolation cells or a
brownout response.

**Counterexample.**

```systemverilog
assign isolate_o = !power_good_i;
assign permit_power_off_o = shutdown_req_i;
```

**Why it is incorrect.** Isolation begins only after power has already become
invalid. When power returns, it releases immediately, before initialization and
restoration are known to be complete.

**Example.**

```systemverilog
logic isolate_q;
always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
  if (!rst_aon_ni) isolate_q <= 1'b1;
  else if (shutdown_req_i && drain_ack_i) isolate_q <= 1'b1;
  else if (!shutdown_req_i && release_req_i && power_good_i &&
           clocks_ready_i && initialization_done_i && restoration_done_i)
    isolate_q <= 1'b0;
end

assign isolate_o = isolate_q;
assign permit_power_off_o = shutdown_req_i && drain_ack_i && isolate_q
                          && isolation_established_i;
```

The power sequencer must wait for the permission before removing power and keep
its status/reset contract valid through the transition. Deasserting a command
does not by itself prove that a physical isolation cell has switched. See
[SV-PIT-079](sv-common-pitfalls.md#sv-pit-079) for clamp-polarity failure and
[SV-SEC-016](sv-compliance.md#sv-sec-016) for retained security context.

**Technical basis:** [OpenTitan AST interfaces](https://opentitan.org/book/hw/top_earlgrey/ip/ast/doc/interfaces.html)
specify separate isolation controls and ordering around supply changes and reset.
Its concrete timing values are device-specific and are not adopted as universal
limits here. [OpenTitan power-manager sequencing](https://opentitan.org/book/hw/ip/pwrmgr/doc/theory_of_operation.html)
separates power/clock restoration from initialization. The per-pin inactive-value
rule is this guide's protocol-level deduction; it is not a quotation of IEEE 1801.

---

<a id="sv-arc-041"></a>

### SV-ARC-041: Track transaction ownership across forks and joins

**Applicability:** RTL with replicated or converging transaction paths.

**Requirement:** A fork MUST deliver each accepted input exactly once to every
selected branch, except for cancellations explicitly admitted by its contract.
Branch acceptance MUST be tracked independently when branches can transfer in
different cycles. A join MUST consume only the participants of the same logical
transaction; it MUST retain unmatched inputs or withhold their acceptance until
the matching set can transfer. Dynamic selection, transaction identity, ordering,
and cancellation MUST remain attached to the transaction throughout the operation.

**Required participants.** Document whether a node replicates to every selected
output, routes to one output, joins required operands, or chooses among alternative
inputs. The required participant set MUST follow the accepted operation and remain
stable through its relevant stalls. Define empty selection, unused input retention,
and any permitted reordering. A result that does not need an input MUST NOT acquire
an unexplained wait for that input. Any intentional barrier or lockstep policy
needs its own progress assumptions. See [SV-PIT-137](sv-common-pitfalls.md#sv-pit-137).

[Fluid Pipelines, sections III–IV][fluid-pipelines-paper] provides the dependency
distinction. A configurable join uses a configurable required-input set and suppresses an empty-selection
output. Those examples do not authorize changing a specified join into a merge or discarding unmatched
transaction data.

**Early evaluation and unused-input obligations.** If every logical operation
produces a token on an input even when that value is not needed for its result,
the result's early acceptance MUST NOT erase the corresponding consumption or
cancellation obligation. Retain bounded discard state or use a qualified
cancellation protocol; define its capacity, backpressure, and coordinated reset.
A stream that never produces an unselected operand has a different contract.
[SV-PIT-170](sv-common-pitfalls.md#sv-pit-170) demonstrates the late-token
misassociation and a one-obligation implementation.

Cortadella and Kishinevsky's [DAC 2007 extended report][ref-dac-2007-extended-report],
sections 4.1–4.4, also states a positive-unate validity condition for its
early-evaluation guards: for fixed data-dependent selection, the guard uses
the presence of valid operands rather than treating an absent operand as data.
Check that condition when adopting that elastic construction. It is not a ban
on arbiters or merges whose declared semantics intentionally depend on which
offers are available.

**Rationale:** A single input acceptance event does not imply simultaneous
acceptance by every output. Likewise, independent input handshakes do not imply
that a complete joined transaction was produced. Requiring all branch readiness
signals to coincide can introduce a progress assumption that the consumers do not
provide.

**Acceptance evidence:** Independent branch stalls, alternating readiness,
different input arrival times, selected and unselected branches, and cancellation
after partial delivery. Scoreboards MUST track each branch's transaction identity
and multiplicity. A join of reordered streams requires identity matching; matching
by position is sufficient only for a contract that preserves the corresponding order.

**Context.** Complete combinational join for two
internal channels. The nth accepted item of A belongs to the nth accepted item of
B. Both producers hold valid/data while stalled, produce in this correspondence
order, and do not wait for ready before offering valid. The composed path has been
checked for combinational cycles under SV-ARC-011. This is not an AXI interface
template. Reset/cancellation of both input streams is coordinated by their owner.

**Counterexample.**

```systemverilog
module ordered_pair_join (
  input  logic a_valid_i, b_valid_i, pair_ready_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o, pair_valid_o,
  output logic [15:0] pair_data_o
);
  assign pair_valid_o = a_valid_i && b_valid_i;
  assign pair_data_o = {a_data_i, b_data_i};
  assign a_ready_o = pair_ready_i;
  assign b_ready_o = pair_ready_i;
endmodule : ordered_pair_join
```

**Example.**

```systemverilog
module ordered_pair_join (
  input  logic a_valid_i, b_valid_i, pair_ready_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o, pair_valid_o,
  output logic [15:0] pair_data_o
);
  assign pair_valid_o = a_valid_i && b_valid_i;
  assign pair_data_o = {a_data_i, b_data_i};
  assign a_ready_o = pair_ready_i && b_valid_i;
  assign b_ready_o = pair_ready_i && a_valid_i;
endmodule : ordered_pair_join
```

**Why the correction works.** With A valid, B absent, and the output ready, the
incorrect join consumes A without producing a pair. The corrected join transfers
A, B, and the pair on the same edge. Its output valid does not depend on output
ready. A buffered implementation can accept inputs earlier, provided that each
accepted item has its own storage and identity. The fork counterpart appears in
[SV-PIT-085](sv-common-pitfalls.md#sv-pit-085).

**Technical basis:** a buffered stream fork, Charles Eric LaForest's [Pipeline
Join](https://fpgacpu.ca/fpga/Pipeline_Join.html) and [Pipeline Fork
(Blocking)](https://fpgacpu.ca/fpga/Pipeline_Fork_Blocking.html). The obligation and examples are this
bundle's policy and original illustrations.

**Independent protocol channels.** When an operation is assembled from independently acknowledged address, data,
or metadata channels, every accepted component MUST remain associated with its operation until it is consumed.
Readiness on one channel does not imply acceptance on another, and a response MUST satisfy the adopted protocol's
dependency rules. An endpoint may withhold acceptance when permitted; independent early acceptance is not
mandatory. The AXI4-Lite write-channel example in [SV-PIT-094](sv-common-pitfalls.md#sv-pit-094) illustrates
retained assembly without treating this rule's internal combinational join as an AXI implementation.

---

<a id="sv-arc-042"></a>

### SV-ARC-042: Review system dependencies before admitting outstanding work

**Applicability:** RTL with multiple outstanding transactions, destinations,
shared resources, or independently backpressured channels.

**Requirement:** The architecture MUST identify which resource or ordering
obligation each transaction holds while waiting for another. Admission, routing,
response ordering, and buffer allocation MUST prevent unsupported cyclic waits
across the composed system. An implementation MUST state its prevention strategy,
such as consistent resource ordering, destination restrictions, independent escape
capacity, or sufficient response reordering resources. Local ready/valid compliance
and a locally fair arbiter MUST NOT be used as proof of system deadlock freedom.

**Stored versus consumable work.** The dependency review MUST include publication
thresholds and partial-batch/end/age triggers, as well as occupied storage. A token
held in an unpublished batch cannot satisfy a consumer's dependency. Establish
progress for the minimum admitted circulating population and a producer that
waits for prior results. A necessary flush/control event also needs an available
path to the publishing block; it cannot depend on the blocked result it must
release. See [SV-PIT-140](sv-common-pitfalls.md#sv-pit-140).

The failure mechanism is motivated by Li, Beard, and Buhler's
[stream-buffer analysis](https://api.crossref.org/works/10.1177/1094342016675679),
sections 2, 3.2.2, and 4.2. The broader RTL dependency obligation is this guide's
integration policy. That paper's unit-rate model and timer result do not prove
arbitrary variable-rate hardware deadlock-free, and do not permit unsupported
partial transactions.

**Burst ownership on a shared port.** Review whether a logical burst retains an
internal physical resource while its next beat is backpressured. A copying engine
can need writes to drain before it accepts further reads; a shared memory port
that remains reserved to the stalled read burst then closes a dependency cycle.
Separately specify logical transaction context and physical arbitration lifetime.
Permitted remedies include independently serviceable paths, a justified buffering
or admitted-burst bound, or beat-level resource scheduling that preserves the
protocol's burst context and ordering. Do not assume that a larger FIFO proves
progress for every admitted burst.

With a single memory port, a long read burst can prevent the writes needed to drain its responses. Check the
read and write dependencies for the selected priority and interleaving policy. Measure throughput
separately.

**Space reserved for movement.** Capacity admission MUST preserve any free space
needed by the topology's progress argument. Distinguish adding a new resident
packet from transferring an already resident packet: transit may move an empty
slot while injection consumes it. A reserved escape path also needs usable
capacity and a reviewed entry/exit policy. The local overflow bound alone does
not establish those properties. [SV-PIT-171](sv-common-pitfalls.md#sv-pit-171)
gives a four-slot ring with an explicit registered movement rule and one reserved
bubble. This number is specific to that contract; multi-flit, wormhole, multiple
dependency classes, or delayed credits need their own invariant. State separately
whether service of a particular injection is guaranteed under continuing traffic.

The original [Adaptive Bubble Router paper](https://www.ce.unican.es/pdf/BUBBLE-JPDC-2001.pdf),
sections 2.2–2.3.1, derives injection restrictions and distinguishes starvation.
[García et al. (2012), section IV-C](https://jornadassarteco.org/js2012/papers/paper_156.pdf)
applies bubble admission to an escape ring and limits departures from that ring
to address a separate livelock concern. Those results retain their stated routing
and flow-control assumptions.

**Rationale:** A response can occupy a target's output while waiting for an older
response from a different target. Another requester can create the opposite
dependency even when each channel obeys its local handshake contract.

**Acceptance evidence:** A reviewed dependency graph including request, response,
ordering, lock, and buffer resources; adversarial mixed-destination traffic; and
progress checks under explicitly justified environmental assumptions. The evidence
MUST distinguish deadlock, starvation, and throughput loss. Adding pipeline stages
or FIFO capacity requires rechecking the graph when allocation dependencies change.

**Context.** Module-body admission fragment for one
requester, one transaction-ID ordering class, two destinations, and up to four
outstanding requests. `issue_fire` is the downstream request handshake;
`retire_fire_i` is the terminal response handshake and refers to an existing
outstanding request. `pending_q` counts issued requests minus terminal responses;
`owner_q` records the destination of the first outstanding request. The surrounding
counter and owner updates are as stated in SV-PIT-086. Request fields remain stable
while stalled; reset has drained or reconciled all outstanding responses.

This profile conservatively keeps one destination per ID class until all of its
responses retire. Separate ID classes and read/write directions need separate
accounting if the selected protocol treats them independently. This is one
architecture choice, not an AXI requirement or a proof for every surrounding fabric.

**Counterexample.**

```systemverilog
logic capacity_ok, route_ok, issue_fire;
assign capacity_ok = pending_q < 3'd4;
assign route_ok = 1'b1;
assign fabric_valid_o = rst_ni && request_valid_i
                      && capacity_ok && route_ok;
assign request_ready_o = rst_ni && fabric_ready_i
                       && capacity_ok && route_ok;
assign fabric_target_o = request_target_i;
assign issue_fire = fabric_valid_o && fabric_ready_i;
```

**Example.**

```systemverilog
logic capacity_ok, route_ok, issue_fire;
assign capacity_ok = pending_q < 3'd4;
assign route_ok = (pending_q == 3'd0)
              || (request_target_i == owner_q);
assign fabric_valid_o = rst_ni && request_valid_i
                      && capacity_ok && route_ok;
assign request_ready_o = rst_ni && fabric_ready_i
                       && capacity_ok && route_ok;
assign fabric_target_o = request_target_i;
assign issue_fire = fabric_valid_o && fabric_ready_i;
```

**Why the correction works.** An ID class cannot accumulate outstanding responses
from opposite destinations under this policy. The destination changes only after
the class is empty; a final response and a request to a new destination use a
conservative one-cycle boundary. The policy's throughput cost must be measured.
Other architectures may admit more concurrency with a separately justified
deadlock strategy.

**Technical basis:** AMD PG059 v2.1, [How Deadlock Occurs][ref-how-deadlock-occurs]
and [Avoiding Deadlock Using Single Slave Per ID][ref-avoiding-deadlock-using-single-slave-per-id].
The general review obligation is this guide's policy; the admission example is
an explicitly restricted design choice derived from that documented strategy.

---

<a id="sv-arc-043"></a>

### SV-ARC-043: Preserve memory integrity across partial writes and repair

**Applicability:** RTL that maintains ECC or another code across partial writes,
read-modify-write operations, correction, or background repair.

**Requirement:** A partial update that preserves old bytes MUST validate the old
codeword before using those bytes. When correction is supported, it MUST merge
new bytes with the qualified corrected value before generating the replacement
codeword. An uncorrectable or uninitialized old value MUST follow an explicit
error/initialization policy and MUST NOT silently become a newly valid codeword.
Full-codeword replacement MAY bypass the old read when the contract permits it.

The complete read/modify/write or repair operation MUST retain ownership of the
affected location, or detect and resolve intervening updates before writeback.
Error disposition, poisoning, correction reporting, initialization, and background
repair MUST be part of the memory contract. Reset and cancellation MUST not leave
data and its integrity metadata belonging to different accepted updates.

An aborted maintenance operation can still have a non-cancellable memory response in flight. Retain its response
ownership information until that response returns or is explicitly drained; current scrubber FSM state alone must
not classify it as foreground data. The [Open Logic FT private scrubber][ref-open-logic-ft-private-scrubber]
documents an independent latency-aligned validity pipeline for this purpose. Its VHDL implementation and assumed
control-register protection do not establish fault coverage for an unrelated SystemVerilog design. This is a
response-routing refinement of the existing cancellation and repair contracts, not another duplicate of
SV-PIT-089.

When integrity codes or correction layers are composed, the downstream error model MUST include the patterns
produced by upstream decoding, including miscorrection and changes in error multiplicity or location. State the
exact code, bit/symbol interleaving, decoder policy, reported status, and fault cut used in the composition
argument. Per-layer correction strengths MUST NOT be added as a system guarantee. A detection-only stage, an
erasure indication, or a different mapping may be appropriate only under its own contract. [Patel et al., BEER,
sections 2.2 and 7.2.1][ref-patel-et-al-beer-sections-2-2-and-7-2-1] motivates this obligation;
[SV-PIT-173](sv-common-pitfalls.md#sv-pit-173) provides an original finite concatenated-code example.

**Rationale:** Re-encoding a corrupt retained byte makes its corruption consistent
with a fresh codeword. Separately, delayed repair can overwrite a newer legitimate
write unless the read and writeback share an ownership or validation protocol.

**Acceptance evidence:** Inject errors into each retained and overwritten byte,
exercise every supported partial mask, and distinguish correctable, uncorrectable,
and uninitialized reads. Interleave foreground writes with correction and scrub
writeback. Check both architectural data and error reporting; absence of a decoder
error after a write is insufficient evidence of correct data preservation.

**Context.** Complete decision stage for a serialized
32-bit, four-byte update. Inputs describe one aligned candidate commit and are
held stable together. A separately qualified decoder supplies `corrected_old_i`
and `uncorrectable_i`; `old_initialized_i` covers the whole old codeword. Zero-byte
updates have already been rejected. An external qualified encoder consumes only
`encode_valid_o`, and the memory owner permits writeback only from that qualified
result. `update_error_o` routes to the transaction's explicit error completion.
This example supplies no ECC implementation and establishes no code-distance claim.

**Counterexample.**

```systemverilog
module integrity_update_decision (
  input  logic candidate_commit_i, old_initialized_i, uncorrectable_i,
  input  logic [3:0] byte_enable_i,
  input  logic [31:0] raw_old_i, corrected_old_i, new_data_i,
  output logic encode_valid_o, update_error_o,
  output logic [31:0] encode_data_o
);
  always_comb begin
    encode_data_o = raw_old_i;
    for (int unsigned lane = 0; lane < 4; lane++) begin
      if (byte_enable_i[lane])
        encode_data_o[8*lane +: 8] = new_data_i[8*lane +: 8];
    end
  end
  assign encode_valid_o = candidate_commit_i;
  assign update_error_o = 1'b0;
endmodule : integrity_update_decision
```

**Example.**

```systemverilog
module integrity_update_decision (
  input  logic candidate_commit_i, old_initialized_i, uncorrectable_i,
  input  logic [3:0] byte_enable_i,
  input  logic [31:0] raw_old_i, corrected_old_i, new_data_i,
  output logic encode_valid_o, update_error_o,
  output logic [31:0] encode_data_o
);
  logic full_word, old_word_usable;
  assign full_word = &byte_enable_i;
  assign old_word_usable = old_initialized_i && !uncorrectable_i;
  always_comb begin
    encode_data_o = corrected_old_i;
    for (int unsigned lane = 0; lane < 4; lane++) begin
      if (byte_enable_i[lane])
        encode_data_o[8*lane +: 8] = new_data_i[8*lane +: 8];
    end
  end
  assign encode_valid_o = candidate_commit_i
                      && (full_word || old_word_usable);
  assign update_error_o = candidate_commit_i
                      && !full_word && !old_word_usable;
endmodule : integrity_update_decision
```

**Why the correction works.** A valid partial update preserves corrected old
bytes; a full-word write replaces every byte without requiring old contents.
An invalid partial update produces an error instead of an encoder request.
Holding the address against intervening updates is a separate obligation,
illustrated by [SV-PIT-089](sv-common-pitfalls.md#sv-pit-089).

**Technical basis:** OpenTitan SRAM controller [read-modify-write integrity check
and read/write sequencing](https://opentitan.org/book/hw/ip/sram_ctrl/doc/theory_of_operation.html),
AMD AM011 v2.0 [ECC Protection][ref-ecc-protection],
and Intel 7300 MCH datasheet 318082-001, sections 7.3.8–7.3.10
([PDF](https://web.archive.org/web/20240204055021/https://www.intel.com/content/dam/doc/datasheet/7300-chipset-memory-controller-hub-datasheet.pdf)).
The reviewed public examples inform this guide's integrity policy; no external
implementation has been verified by this review.

---

<a id="sv-arc-044"></a>

### SV-ARC-044: Activate configuration as a coherent version

**Applicability:** Blocks whose operation depends on multiple writable fields or
whose software can prepare a later configuration while work is active.

**Requirement, MUST.** Define a configuration transaction: its writer/owner,
required fields, validation, activation event, and lifetime. Partially programmed
fields MUST NOT become the active configuration. An accepted operation must use
one coherent configuration version until its final relevant effect, or follow an
explicit cancellation/revalidation protocol. Version numbers alone do not preserve
the underlying values.

Use a reviewed staged commit, bank switch, or captured descriptor as appropriate.
Specify activation versus simultaneous writes/start/completion, access to an active
bank, reset/abort behavior, byte enables, and missing or invalid fields. A commit
acknowledgement reports the actual activation boundary. Configuration crossing a
clock or power boundary also needs its qualified transfer protocol.

**Rationale.** Individually legal register writes can expose a combination that was
never intended as an operating mode. A later update can also change the meaning of
an already accepted request.

**Evidence.** Observe active values throughout partial programming, invalid commit,
active work, reset, and activation. Associate every result with its accepted
configuration; see [SV-PIT-092](sv-common-pitfalls.md#sv-pit-092).

**Context.** staged range configuration. Module-body alternatives. `begin_update_i`,
`write_field_i`, and `commit_i` are mutually exclusive accepted one-cycle commands
from one serialized owner in `clk_i`. The owner begins each update before writing
both fields. `field_sel_i=0` selects the lower bound; one selects the upper bound.
All inputs are known at their qualified event. The two fields are 16-bit unsigned
values; packed output bits `[31:16]` are lower and `[15:0]` are upper.

`engine_quiescent_i` is a qualified acknowledgement that no operation still consumes
the active configuration. New work starts only after `cfg_applied_o` is observed.
Reset establishes the defined default range `[0,0]`. Error/application outputs are
one-cycle events collected by the surrounding status owner. An invalid commit
preserves the active configuration and may be repaired or abandoned by beginning
another update. This example implements coherent activation, not fault-resistant
redundant storage or the peripheral bus itself.

**Counterexample.**

```systemverilog
typedef struct packed {
  logic [15:0] lower;
  logic [15:0] upper;
} range_cfg_t;
range_cfg_t staged_q, active_q;
logic [1:0] written_q;

assign active_cfg_o = staged_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    staged_q <= '0;
    active_q <= '0;
    written_q <= '0;
    cfg_applied_o <= 1'b0;
    cfg_error_o <= 1'b0;
  end else begin
    cfg_applied_o <= 1'b0;
    cfg_error_o <= 1'b0;
    if (begin_update_i) written_q <= '0;
    else if (write_field_i) begin
      if (field_sel_i) staged_q.upper <= write_value_i;
      else staged_q.lower <= write_value_i;
      written_q[field_sel_i] <= 1'b1;
    end else if (commit_i) begin
      if (engine_quiescent_i && (&written_q) &&
          (staged_q.lower <= staged_q.upper)) begin
        active_q <= staged_q;
        written_q <= '0;
        cfg_applied_o <= 1'b1;
      end else cfg_error_o <= 1'b1;
    end
  end
end
```

**Why this is incorrect:** The commit machinery exists, but the datapath consumes
the staging bank. Writing one bound immediately changes active behavior, including
while the engine is busy or the pair is incomplete.

**Example.**

```systemverilog
typedef struct packed {
  logic [15:0] lower;
  logic [15:0] upper;
} range_cfg_t;
range_cfg_t staged_q, active_q;
logic [1:0] written_q;

assign active_cfg_o = active_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    staged_q <= '0;
    active_q <= '0;
    written_q <= '0;
    cfg_applied_o <= 1'b0;
    cfg_error_o <= 1'b0;
  end else begin
    cfg_applied_o <= 1'b0;
    cfg_error_o <= 1'b0;
    if (begin_update_i) written_q <= '0;
    else if (write_field_i) begin
      if (field_sel_i) staged_q.upper <= write_value_i;
      else staged_q.lower <= write_value_i;
      written_q[field_sel_i] <= 1'b1;
    end else if (commit_i) begin
      if (engine_quiescent_i && (&written_q) &&
          (staged_q.lower <= staged_q.upper)) begin
        active_q <= staged_q;
        written_q <= '0;
        cfg_applied_o <= 1'b1;
      end else cfg_error_o <= 1'b1;
    end
  end
end
```

**Why this is correct:** Active fields change together after completeness, range,
and quiescence checks. The registered acknowledgement accompanies their new value.
The same-clock example excludes simultaneous command kinds; an interface admitting
them must implement and verify their declared priority instead of relying on this
environment contract.

**Technical basis:** [NVDLA hardware architecture, ping-pong
synchronization][ref-nvdla-hardware-architecture-ping-pong-synchronizatio]
provides a concrete configuration-ownership design. Its bank-switching mechanism
does not copy inactive values into a primary bank. The staged-copy example and
validation policy above are original alternatives, not an NVDLA implementation.

---

## Transaction adaptation and shared-memory publication

---

<a id="sv-arc-045"></a>

### SV-ARC-045: Preserve access semantics through transaction transformations

**Applicability:** Width converters, burst splitters, protocol bridges, read
combiners, prefetchers, and other RTL that changes a memory transaction.

**Requirement:** A transformer MUST declare its supported input profiles and the
relation between each accepted operation and its generated accesses. That relation
MUST preserve the required addressed bytes, byte enables, operation multiplicity,
ordering, memory attributes, security attributes, and completion semantics. A
transformation that widens a read, combines operations, splits an effect, speculates,
or retries MUST be permitted by the target's access contract. Unsupported
transformations MUST follow a defined legal rejection/completion path.

The contract MUST distinguish ordinary memory from side-effecting device regions
and distinguish read idempotency from write idempotency. An adapter MUST NOT infer
that an extra device access is harmless because its returned bytes are discarded.
The classification and capabilities used for admission MUST describe the actual
destination and remain associated with the retained request. Width conversion
MUST preserve the byte-address-to-lane mapping; see
[SV-PIT-095](sv-common-pitfalls.md#sv-pit-095).

Identifier translation MUST preserve the admitted upstream ordering relation,
not merely produce an unused downstream number. The bridge needs both valid
downstream allocation and any required response reordering; see
[SV-PIT-143](sv-common-pitfalls.md#sv-pit-143). For ordinary AXI transactions,
read and write channels have separate ordering domains: equal numeric `ARID`
and `AWID` values do not order a read against a write. Establish a required
cross-direction dependency through the adopted completion/ordering contract,
and interpret that completion at the visibility scope described in
[SV-ARC-047](#sv-arc-047). Arm
[IHI 0022 Issue K, A6.3](https://documentation-service.arm.com/static/651c285c15583d1bff972f94)
states the separate-channel ordering rule; a response at an intermediate
component must not be silently promoted into an unrelated global visibility
guarantee.

**Rationale:** A response can contain the expected value even though an adapter
also read a neighboring destructive register, repeated an effect, or wrote the
wrong byte lanes. Value comparison alone cannot establish effect preservation.

**Acceptance evidence:** Compare downstream address/byte/effect traces against an
independent transformation model for every supported size, alignment, lane mask,
memory type, and boundary. Exercise side-effecting neighbors and unsupported
transformations. Verify response identity, errors, and held request metadata.

**Context.** Complete combinational decision stage for
one held read request with a 32-bit byte address. `size_log2_i` encodes one, two,
or four bytes; a surrounding decoder has already checked its legality and
alignment. `exact_read_supported_i` qualifies this exact request.
`widen_read_permitted_i` and `word_read_supported_i` jointly authorize a read of
the containing four-byte word, including its full range, target access rules, and
absence of forbidden additional effects. These trusted decisions remain stable
with the request. The selected issue or rejection owner supplies storage,
handshakes, response retention, and requested-byte extraction; this module is not
a complete bus bridge. It intentionally permits widening only when the complete
word access has been qualified.

**Counterexample.**

```systemverilog
module read_transform_decision (
  input  logic request_valid_i,
  input  logic [31:0] byte_address_i,
  input  logic [1:0] size_log2_i,
  input  logic exact_read_supported_i,
  input  logic widen_read_permitted_i, word_read_supported_i,
  output logic issue_valid_o, reject_valid_o,
  output logic [31:0] target_byte_address_o,
  output logic [1:0] target_size_log2_o
);
  assign issue_valid_o = request_valid_i;
  assign reject_valid_o = 1'b0;
  assign target_byte_address_o = {byte_address_i[31:2], 2'b00};
  assign target_size_log2_o = 2'd2;
endmodule : read_transform_decision
```

**Example.**

```systemverilog
module read_transform_decision (
  input  logic request_valid_i,
  input  logic [31:0] byte_address_i,
  input  logic [1:0] size_log2_i,
  input  logic exact_read_supported_i,
  input  logic widen_read_permitted_i, word_read_supported_i,
  output logic issue_valid_o, reject_valid_o,
  output logic [31:0] target_byte_address_o,
  output logic [1:0] target_size_log2_o
);
  always_comb begin
    issue_valid_o = 1'b0;
    reject_valid_o = request_valid_i;
    target_byte_address_o = byte_address_i;
    target_size_log2_o = size_log2_i;
    if (widen_read_permitted_i && word_read_supported_i) begin
      issue_valid_o = request_valid_i;
      reject_valid_o = 1'b0;
      target_byte_address_o = {byte_address_i[31:2], 2'b00};
      target_size_log2_o = 2'd2;
    end else if (exact_read_supported_i) begin
      issue_valid_o = request_valid_i;
      reject_valid_o = 1'b0;
    end
  end
endmodule : read_transform_decision
```

**Why the correction works.** The incorrect stage always expands a narrow read's
footprint. The corrected stage selects a qualified word access, preserves the
original access when supported, or requests explicit rejection. Its decision
does not itself discharge a protocol response or prove the supplied capabilities.

**Technical basis:** Arm [IHI 0022 Issue K](https://documentation-service.arm.com/static/651c285c15583d1bff972f94),
A5.2.2–A5.3.1; AMD [PG453 v1.0 Burst Conversion](https://docs.amd.com/r/en-US/pg453-axi-switch/Burst-Conversion),
released 2026-06-24; and the RISC-V [v20260120 Machine-Level ISA][ref-v20260120-machine-level-isa],
Supported Access Type and Idempotency PMAs. Arm specifies qualified exceptions to
non-modifiable restrictions; AMD's supported modes are product-specific. The
bundle requires explicit qualification of a transformation rather than treating
either document as a universal prohibition on width conversion.

---

<a id="sv-arc-046"></a>

### SV-ARC-046: Preserve atomic-operation support and completion end to end

**Applicability:** Paths that admit atomic read/modify/write operations, exclusive
accesses, or reservation-based operations.

**Requirement:** The end-to-end contract MUST identify supported operations,
widths, alignment, memory regions, competing access ports, atomicity domain, outcome
encoding, response obligations, and any progress guarantee. A bridge MUST preserve
the admitted operation, implement an applicable protocol-defined unsupported
fallback, or reject it using the adopted protocol's complete response path. It
MUST NOT strip an atomic attribute and silently execute an ordinary operation.
An atomic implementation MUST retain ownership of the affected location
or use an equivalent qualified protocol across its complete read/modify/write
sequence and every competing owner.

Before forwarding an operation, the path MUST establish endpoint support or an
applicable unsupported-operation fallback defined by the adopted protocol. Where
that protocol defines a fallback, the path MUST implement and report the specified
effects and status; this differs from silently stripping an attribute. A rejection
owner MUST discharge all required response channels and transfers,
including any read result required by the selected atomic protocol. Atomicity,
ordering, cache visibility, and forward progress MUST be specified separately.
Success or failure MUST be interpreted according to the adopted protocol;
AXI exclusives, AXI atomic transactions, and RISC-V LR/SC are distinct contracts.
The path MUST NOT claim successful atomic completion for a non-atomic substitute.

**Rationale:** Protecting one local read/modify/write sequence does not establish
support across bridges and alternate writers. Likewise, returning one error status
does not complete an operation whose protocol also requires a read response.

**Acceptance evidence:** Competing ordinary and atomic operations through every
reachable port; unsupported opcodes, regions, sizes, and alignments; correct result
identity and success/failure effects; independent response stalls; and any claimed
progress bound. Test that an unsupported atomic cannot become a normal write.

**Context.** Complete routing-decision stage for an
internal assembled request. Encodings 0, 1, and 2 mean ordinary read, ordinary
write, and atomic add; encoding 3 is unsupported. `policy_valid_i` qualifies the
accepted request's trusted policy, and `atomic_add_supported_i` covers its address,
size, and the entire atomic path. The normal, atomic, and error owners are separate
qualified dependencies. They accept the unchanged request identity and retain the
required completion; the atomic owner serializes all competing accesses. Route
choices and payload remain stable until the selected owner accepts the request.
This is not an AXI channel encoder, an atomic executor, or an exclusive monitor.

**Counterexample.**

```systemverilog
module atomic_route_decision (
  input  logic request_valid_i, policy_valid_i,
  input  logic atomic_add_supported_i,
  input  logic [1:0] operation_i,
  output logic normal_route_o, atomic_route_o, error_route_o,
  output logic [1:0] forwarded_operation_o
);
  localparam logic [1:0] ReadOp = 2'd0;
  localparam logic [1:0] WriteOp = 2'd1;
  assign normal_route_o = request_valid_i && policy_valid_i;
  assign atomic_route_o = 1'b0;
  assign error_route_o = request_valid_i && !policy_valid_i;
  assign forwarded_operation_o = (operation_i == ReadOp) ? ReadOp : WriteOp;
endmodule : atomic_route_decision
```

**Example.**

```systemverilog
module atomic_route_decision (
  input  logic request_valid_i, policy_valid_i,
  input  logic atomic_add_supported_i,
  input  logic [1:0] operation_i,
  output logic normal_route_o, atomic_route_o, error_route_o,
  output logic [1:0] forwarded_operation_o
);
  localparam logic [1:0] ReadOp = 2'd0;
  localparam logic [1:0] WriteOp = 2'd1;
  localparam logic [1:0] AtomicAddOp = 2'd2;
  always_comb begin
    normal_route_o = 1'b0;
    atomic_route_o = 1'b0;
    error_route_o = request_valid_i;
    forwarded_operation_o = operation_i;
    if (request_valid_i && policy_valid_i) begin
      case (operation_i)
        ReadOp, WriteOp: begin
          normal_route_o = 1'b1;
          error_route_o = 1'b0;
        end
        AtomicAddOp: begin
          if (atomic_add_supported_i) begin
            atomic_route_o = 1'b1;
            error_route_o = 1'b0;
          end
        end
        default: begin end
      endcase
    end
  end
endmodule : atomic_route_decision
```

**Why the correction works.** The incorrect decision changes an atomic add into
an ordinary write. The corrected decision retains the operation and selects either
its qualified owner or an error owner. The surrounding owners must still implement
the stated atomicity and completion contracts; a one-hot route decision alone
proves neither.

**Technical basis:** Arm [IHI 0022 Issue
K](https://documentation-service.arm.com/static/651c285c15583d1bff972f94), A7.3–A7.4, the independent
request and response accounting of an atomic-operation filter, and the RISC-V [Atomicity and Reservability
PMAs](https://docs.riscv.org/reference/isa/v20260120/priv/machine.html). An AXI4 plus ATOP profile extends
plain AXI4. Arm Issue K describes AXI5 profiles; its unsupported-exclusive behavior MUST NOT be generalized
into a claim that every unsuccessful or unsupported exclusive write necessarily has no effect. The stated
integration obligation is this guide's policy.

---

<a id="sv-arc-047"></a>

### SV-ARC-047: Publish shared-memory ownership only after the required visibility

**Requirement:** A block sharing descriptors or payload memory with software or
another device MUST define its ownership and visibility contract in both directions.
The contract MUST identify the DMA address space, coherence domain, required cache
maintenance, release/acquire ordering, descriptor publication, completion publication,
and notification order. Acceptance by a local request queue MUST NOT be substituted
for the required memory visibility. A response qualifies as publication evidence
only when the adopted fabric contract establishes that meaning.

Identify coherence for the exact initiator, interconnect port/path, memory region, attributes, and platform
configuration. A processor family or an older board's behavior does not establish that a later DMA path is
coherent. The [2018 HiFive Unleashed discussion][ref-2018-hifive-unleashed-discussion] and the [2025 PCIe DMA
discussion][ref-2025-pcie-dma-discussion] concern different contexts. Their contrast motivates
configuration-specific evidence, not a universal statement about SiFive products.

Descriptor prefetch or caching MUST preserve the ownership generation: a newly
observed ownership bit does not automatically refresh fields fetched earlier.
Revalidate, invalidate/refetch, or use a separately verified coherent/versioned
scheme before consuming the published descriptor. Define recycling and version-wrap
conditions. Coherent allocation does not by itself eliminate ordering requirements;
software barriers, cache maintenance, and MMIO notification have distinct roles.

**Example, check ownership publication at the integration boundary.** These are
checker fragments for one identified descriptor generation, not a DMA implementation.
The integration monitor independently correlates memory observations and ownership
events. `descriptor_generation_current` means the consumed descriptor belongs to
the ownership transfer being checked; `descriptor_and_input_visible` records the
required producer release and consumer acquisition. `output_payload_visible` and
`completion_record_visible` are observations at the documented consumer visibility
point, not aliases of DUT `valid`, request acceptance, or an unqualified AXI B event.
Reset cancels these checks only under the separately verified shared-memory reset
contract. Successful completion is distinct from an error notification.

**Counterexample.**

```systemverilog
a_descriptor_launch: assert property (@(posedge clk_i) disable iff (!rst_ni)
  descriptor_launch |-> descriptor_cached);
a_success_notification: assert property (@(posedge clk_i) disable iff (!rst_ni)
  success_notification |-> all_output_writes_accepted);
```

**Why this is incorrect:** A cache can contain a descriptor from the previous
owner. Accepted writes can still be buffered before the consumer's visibility
point, so neither condition establishes a safe ownership transfer.

**Example.**

```systemverilog
a_descriptor_launch: assert property (@(posedge clk_i) disable iff (!rst_ni)
  descriptor_launch |-> (device_owns_descriptor &&
                         descriptor_generation_current &&
                         descriptor_and_input_visible));
a_completion_publication: assert property (@(posedge clk_i) disable iff (!rst_ni)
  completion_owner_publish |-> output_payload_visible);
a_success_notification: assert property (@(posedge clk_i) disable iff (!rst_ni)
  success_notification |-> (output_payload_visible &&
                            completion_record_visible));
```

**Why this is correct:** The obligations name the ownership generation and the
visibility relationships that the interface promises. They can be falsified by an
integration environment that models delayed writes, stale descriptor prefetch,
cache maintenance, and reordered notification. Connecting all monitor terms to
the same DUT completion bit would make the check circular.

**Evidence and limits:** Test stale prefetched descriptors, delayed payload writes,
separate completion writes, noncoherent buffers where supported, ring reuse, and
the firmware ordering sequence. Retain the address/attribute mapping and the exact
meaning of each completion event. The example does not implement a memory model,
prove a CPU cache protocol, or prescribe Linux APIs for every platform.

**Basis:** The [Linux DMA API guide](https://docs.kernel.org/core-api/dma-api-howto.html)
separates DMA mappings from CPU addresses and explicitly retains ordering needs for
coherent descriptors. The [Linux 6.18 memory-barrier guide][ref-linux-6-18-memory-barrier-guide]
explains descriptor ownership ordering and distinguishes DMA barriers from MMIO
ordering. [AMD AM026, revision 1.4, Programming the Controller][ref-amd-am026-revision-1-4-programming-the-controller]
provides a product example of payload, ownership, then interrupt publication.
The general requirement above is this guide's integration policy inferred from
those sources; their platform details are not universal RTL requirements.

---

<a id="accompanied-implementations-pipeline-and-memory"></a>

## Reference implementations for pipeline and memory

Paths in this section illustrate the file layout of an adopting design. For source that can be copied directly
from a guide, use the [complete register and formal harness](test/sv-tests-formal.md#symbiyosys).

A pipeline and memory design can separate these responsibilities into six files.

| File | Demonstration | Relevant boundary |
| --- | --- | --- |
| `rtl/stream_pkg.sv` | A 38-bit payload containing data, tag, last, and error | This concrete layout defines the accompanied protocol only |
| `rtl/stream_if.sv` | A parameterized interface with modports | Composition owns clock and reset obligations |
| `rtl/elastic_pipeline.sv` | A typed core with `Stages=0` and elastic stages | The reverse ready path is combinational |
| `rtl/stream_pipeline.sv` | An adapter using the interface | Both ends require matching payload semantics and the same clock/reset domain |
| `rtl/memory_if.sv` | Grouped widths and read/write channels | No backpressure; enables represent single-cycle operations |
| `rtl/sync_memory.sv` | Synchronous-read memory with old-data behavior on collision | Reset retains the array; its contract does not provide zeroization |

The memory wrapper uses `mem.AddrWidth` and `mem.DataWidth` as its configuration source.
The recorded validation campaign accepted an alternative with
`localparam ... = $bits(mem.wr_addr)` in pyslang 12.2.0, while the selected Verilator
rejected that alternative with `HIERPARAM`. The example uses the form accepted by both frontends.
Check `$bits` separately in other declaration contexts.

### Timing example for a one-stage pipeline

The table uses values **sampled before the edge's sequential updates**. `A` and `B` are
complete transactions. The stage starts empty, and reset has already been released.

| Edge | `in_valid` / `in_ready` | `out_valid` / `out_ready` | Event | Contents after the edge |
| --- | --- | --- | --- | --- |
| 0 | 1 / 1, payload A | 0 / 0 | Accept A | A valid |
| 1 | 1 / 0, payload B | 1 / 0, payload A | No transfer; both producers retain their offers | A valid |
| 2 | 1 / 1, payload B | 1 / 1, payload A | Deliver A and accept B | B valid |
| 3 | 0 / 1 | 1 / 1, payload B | Deliver B | Empty |

Without stalls, the stage sustains one transfer per cycle after filling. With stalls,
a transaction's latency depends on downstream capacity. For `Stages=0`, the bypass
stores no items and relies on the producer's stability contract. A pipeline with
registered ready requires a different architecture and may need extra capacity to
absorb a transfer already authorized before backpressure reaches the source.

### Review latency parameters against the complete timing budget

A pipeline-depth change MUST satisfy the admitted worst-case budget, including
arbitration, CDC, and bounded stalls where applicable. [SV-ARC-017](#sv-arc-017) gives
a reviewable budget example. The recurring deadline violation caused by changing only
a pipeline parameter belongs in [SV-PIT-035](sv-common-pitfalls.md#sv-pit-035).

---

## Recommended architecture decision record

A decision record SHOULD contain the problem, invariants, alternatives considered,
decision, contract impact, parameters, tools, risks, and evidence. For a memory-interface
choice, record which frontends accept the parameters, how the technology wrapper maps
the ports, and which variants were elaborated and synthesized. This connects the
architectural preference to evidence that an integrator can assess.

[ref-2007-asynchronous-fifo-discussion]: https://www.fpgarelated.com/showthread/comp.arch.fpga/70286-1.php
[ref-elastic-circuits]: https://www.cs.upc.edu/~jordicf/Research/gavina/BIB/files/ElasticCircuits_tcad2009.pdf
[ref-section-iv-a]: https://janders.eecg.utoronto.ca/pdfs/james_fccm.pdf
[ref-amd-ug1399-2025-2-quantization-modes]: https://docs.amd.com/r/2025.2-English/ug1399-vitis-hls/Quantization-Modes
[ref-arm-cmsis-dsp-v1-17-1-fir-contracts]: https://arm-software.github.io/CMSIS-DSP/v1.17.1/group__FIR.html
[ref-altera-adder-trees]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/adder-trees
[ref-arm-cmsis-dsp-v1-17-1-vector-absolute-value]: https://arm-software.github.io/CMSIS-DSP/v1.17.1/group__BasicAbs.html
[ref-peakrdl-regblock]: https://peakrdl-regblock.readthedocs.io/en/stable/props/field.html
[ref-pg059-v2-1-transaction-arbitration]: https://docs.amd.com/r/en-US/pg059-axi-interconnect/Transaction-Arbitration?contentId=bSuYXFvAlrJQC~E9YZ3O4Q
[ref-arm-amba-low-power-interface-specification-ihi-0068d]: https://documentation-service.arm.com/static/617a637283e60c5c768e2241
[ref-dac-2007-extended-report]: https://upcommons.upc.edu/bitstreams/39b10af9-656f-47b7-9e53-12496c0db092/download
[ref-how-deadlock-occurs]: https://docs.amd.com/r/en-US/axi_interconnect/How-Deadlock-Occurs?contentId=41gf7dpbP5oEPz8D4Pncsw
[ref-avoiding-deadlock-using-single-slave-per-id]: https://docs.amd.com/r/en-US/axi_interconnect/Avoiding-Deadlock-Using-Single-Slave-Per-ID?contentId=nsoIh~zoaLBicdjUVSffTw
[ref-open-logic-ft-private-scrubber]: https://openspacehdl.org/open-logic-ft/doc/ft/olo_ft_private_scrubber.html
[ref-patel-et-al-beer-sections-2-2-and-7-2-1]: https://people.inf.ethz.ch/omutlu/pub/BEER-bit-exact-ECC-recovery_micro20.pdf
[ref-ecc-protection]: https://docs.amd.com/r/en-US/am011-versal-acap-trm/ECC-Protection?contentId=MbUaG6LvBmZU7wWNlbYslg
[ref-nvdla-hardware-architecture-ping-pong-synchronizatio]: https://nvdla.org/hw/v1/hwarch.html#ping-pong-synchronization-mechanism
[ref-v20260120-machine-level-isa]: https://docs.riscv.org/reference/isa/v20260120/priv/machine.html
[ref-2018-hifive-unleashed-discussion]: https://forums.sifive.com/t/how-to-flush-invalidate-cache/1457
[ref-2025-pcie-dma-discussion]: https://forums.sifive.com/t/pcie-dma-coherent-problems/7149
[ref-linux-6-18-memory-barrier-guide]: https://docs.kernel.org/6.18/core-api/wrappers/memory-barriers.html
[ref-amd-am026-revision-1-4-programming-the-controller]: https://docs.amd.com/r/en-US/am026-versal-ai-edge-prime-gen2-trm/Programming-the-Controller

[fluid-pipelines-paper]: https://web.archive.org/web/20250616034144/http://masc.soe.ucsc.edu/docs/iccd16.pdf

<!-- EOF -->

