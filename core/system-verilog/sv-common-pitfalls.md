<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Common SystemVerilog Pitfalls

[SystemVerilog development guides](README.md)

This guide describes symptoms, causes, and detection methods for recurring RTL and
verification failures. The `SV-PIT-*` identifiers classify scenarios; they do not
introduce competing design requirements. The applicable obligation belongs to the
linked code, architecture, documentation, verification, or compliance rule. A CWE
association guides investigation and does not by itself establish a vulnerability.

For source revisions and adoption decisions, see the
[technical sources](sv-code-standard.md#sources-and-adaptation-decisions).

Adapt the inline examples to the design under review. The [language index](README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

- [Navigation and use](#navigation-and-use)
- [1. Types, representation, and arithmetic](#1-types-representation-and-arithmetic)
- [2. Parameters and elaboration](#2-parameters-and-elaboration)
- [3. Processes, priority, and states](#3-processes-priority-and-states)
- [4. Reset, clocks, and crossings](#4-reset-clocks-and-crossings)
- [5. Handshake, pipelines, and memory](#5-handshake-pipelines-and-memory)
- [6. Assertions, formal verification, and oracles](#6-assertions-formal-verification-and-oracles)
- [7. Security and interpretation of results](#7-security-and-interpretation-of-results)
- [Additional cases: inference, constraints, and observability](#additional-cases-inference-constraints-and-observability)
- [Additional cases: flow control, proof models, and security](#additional-cases-flow-control-proof-models-and-security)
- [Advanced cases: publication, power, ownership, and implementation](#advanced-cases-publication-power-ownership-and-implementation)
- [Further cases: bus effects, arithmetic, and verification semantics](#further-cases-bus-effects-arithmetic-and-verification-semantics)
- [Further cases: vendor integration and verification code](#further-cases-vendor-integration-and-verification-code)
- [Further cases: specialist forum discussions](#further-cases-specialist-forum-discussions)
- [Further cases: deeper community design discussions](#further-cases-deeper-community-design-discussions)
- [Documentation case study: a debug header describes a different artifact](#documentation-case-study-a-debug-header-describes-a-different-artifact)
- [Documentation extraction case: a successful build omits the API](#documentation-extraction-case-a-successful-build-omits-the-api)
- [8. CWE: weakness classes and mapping boundaries](#8-cwe-weakness-classes-and-mapping-boundaries)
- [9. Published CVEs and lessons for RTL review](#9-published-cves-and-lessons-for-rtl-review)
  - [CVE-2024-44067, GhostWrite](#cve-2024-44067-ghostwrite)
  - [CVE-2023-20593, Zenbleed](#cve-2023-20593-zenbleed)
  - [CVE-2022-40982, Gather Data Sampling](#cve-2022-40982-gather-data-sampling)
  - [CVE-2019-18827, JTAG access during the boot window](#cve-2019-18827-jtag-access-during-the-boot-window)
- [10. Recording a finding](#10-recording-a-finding)

<details>
<summary>1. Types, representation, and arithmetic</summary>

- [SV-PIT-001: One frontend accepts a construct that another rejects](#sv-pit-001)
- [SV-PIT-002: A spelling error creates a different signal](#sv-pit-002)
- [SV-PIT-003: An array and a packed word appear interchangeable](#sv-pit-003)
- [SV-PIT-004: Two-state values hide incorrect initialization](#sv-pit-004)
- [SV-PIT-005: A wider destination receives a carry that was already lost](#sv-pit-005)
- [SV-PIT-006: A negative operand participates in an unsigned comparison](#sv-pit-006)
- [SV-PIT-007: Arithmetic shift does not preserve the expected sign](#sv-pit-007)
- [SV-PIT-008: A cast turns a warning into silent truncation](#sv-pit-008)
- [SV-PIT-009: An operator implements the wrong arithmetic contract](#sv-pit-009)
- [SV-PIT-010: An enum cast is mistaken for input validation](#sv-pit-010)

</details>

<details>
<summary>2. Parameters and elaboration</summary>

- [SV-PIT-011: Depth one produces an unexpected address width](#sv-pit-011)
- [SV-PIT-012: The address width permits nonexistent elements](#sv-pit-012)
- [SV-PIT-013: An unsigned type does not validate a configuration](#sv-pit-013)
- [SV-PIT-014: A generate branch loses its checker](#sv-pit-014)
- [SV-PIT-015: The DUT and checker use different configurations](#sv-pit-015)

</details>

<details>
<summary>3. Processes, priority, and states</summary>

- [SV-PIT-016: An always\_comb process still infers a latch](#sv-pit-016)
- [SV-PIT-017: Combinational statement order reads an old temporary](#sv-pit-017)
- [SV-PIT-018: Two registers become a same-event pass-through](#sv-pit-018)
- [SV-PIT-019: Two processes compete for one register](#sv-pit-019)
- [SV-PIT-020: Simultaneous push and pop change occupancy](#sv-pit-020)
- [SV-PIT-021: A wildcard case turns an unknown control into a command](#sv-pit-021)
- [SV-PIT-022: A unique case is treated as complete validation](#sv-pit-022)
- [SV-PIT-023: Synthesis removes an encoding used as a defense](#sv-pit-023)

</details>

<details>
<summary>4. Reset, clocks, and crossings</summary>

- [SV-PIT-024: Simulation initialization is mistaken for physical reset](#sv-pit-024)
- [SV-PIT-025: Reset release creates inconsistent state](#sv-pit-025)
- [SV-PIT-026: Uninitialized data becomes observable](#sv-pit-026)
- [SV-PIT-027: A clock is built with an ordinary logic gate](#sv-pit-027)
- [SV-PIT-028: Two flops per bit produce an incoherent word](#sv-pit-028)
- [SV-PIT-029: A pulse disappears in the slower domain](#sv-pit-029)
- [SV-PIT-030: Resetting one side creates a phantom transaction](#sv-pit-030)

</details>

<details>
<summary>5. Handshake, pipelines, and memory</summary>

- [SV-PIT-031: Producer and consumer wait for each other](#sv-pit-031)
- [SV-PIT-032: Metadata changes while data is stalled](#sv-pit-032)
- [SV-PIT-033: A valid pulse is counted as delivery](#sv-pit-033)
- [SV-PIT-034: A zero-stage pipeline still indexes a register](#sv-pit-034)
- [SV-PIT-035: Extra stages change the contract without updating verification](#sv-pit-035)
- [SV-PIT-036: A pipeline lengthens the combinational ready chain](#sv-pit-036)
- [SV-PIT-037: FIFO boundary cases follow an unintended policy](#sv-pit-037)
- [SV-PIT-038: Memory collisions work only in the behavioral model](#sv-pit-038)
- [SV-PIT-039: Output reset is mistaken for memory erasure](#sv-pit-039)
- [SV-PIT-040: An interface hides a semantic incompatibility](#sv-pit-040)

</details>

<details>
<summary>6. Assertions, formal verification, and oracles</summary>

- [SV-PIT-041: Reset disables the property that should check reset](#sv-pit-041)
- [SV-PIT-042: An implication passes because it never starts](#sv-pit-042)
- [SV-PIT-043: The harness assumes the property it should prove](#sv-pit-043)
- [SV-PIT-044: Past-value sampling uses invalid history](#sv-pit-044)
- [SV-PIT-045: Progress depends on cooperation the environment does not provide](#sv-pit-045)

</details>

<details>
<summary>7. Security and interpretation of results</summary>

- [SV-PIT-046: The error response arrives after the protected effect](#sv-pit-046)
- [SV-PIT-047: Debug is open before firmware closes it](#sv-pit-047)
- [SV-PIT-048: Hiding an output is called zeroization](#sv-pit-048)
- [SV-PIT-049: Constant latency is claimed as resistance to every side channel](#sv-pit-049)
- [SV-PIT-050: A bounded result becomes a general guarantee](#sv-pit-050)
- [SV-PIT-051: The first byte is authorized but the last is not](#sv-pit-051)
- [SV-PIT-052: A stimulus PRNG becomes a source of secrets](#sv-pit-052)
- [SV-PIT-053: Assertions exist in the source but not in execution](#sv-pit-053)
- [SV-PIT-054: The oracle reproduces the DUT's error](#sv-pit-054)

</details>

<details>
<summary>Additional cases: inference, constraints, and observability</summary>

- [SV-PIT-055: Variable initialization is mistaken for continuous assignment](#sv-pit-055)
- [SV-PIT-056: A logical operator replaces mask intersection or reduction](#sv-pit-056)
- [SV-PIT-057: A broad exception disables a required CDC constraint](#sv-pit-057)
- [SV-PIT-058: A memory attribute relaxes a collision the design depends on](#sv-pit-058)
- [SV-PIT-059: Fields from different epochs form a false snapshot](#sv-pit-059)
- [SV-PIT-060: A trace register is mistaken for guaranteed delivery](#sv-pit-060)
- [SV-PIT-061: Timeout restarts the response or erases a pending obligation](#sv-pit-061)
- [SV-PIT-062: Halt or one step cycle is mistaken for quiescence](#sv-pit-062)

</details>

<details>
<summary>Additional cases: flow control, proof models, and security</summary>

- [SV-PIT-063: Reset restarts a nonce sequence under the same key](#sv-pit-063)
- [SV-PIT-064: An invalid encoded control becomes an authorization](#sv-pit-064)
- [SV-PIT-065: An alert pulse disappears before it is acknowledged](#sv-pit-065)
- [SV-PIT-066: A late tag failure follows an already committed plaintext](#sv-pit-066)
- [SV-PIT-067: A synchronizer is embedded in an unsafe topology](#sv-pit-067)
- [SV-PIT-068: An arbiter changes the owner of a stalled offer](#sv-pit-068)
- [SV-PIT-069: A credit count loses or duplicates resource ownership](#sv-pit-069)
- [SV-PIT-070: A clock assumption removes the crossing being verified](#sv-pit-070)
- [SV-PIT-071: Reseeding turns a randomized loop into repeated stimulus](#sv-pit-071)
- [SV-PIT-072: Register-model bookkeeping is mistaken for a DUT check](#sv-pit-072)
- [SV-PIT-073: A time value loses fractions despite fine simulation precision](#sv-pit-073)
- [SV-PIT-074: A two-state model boundary makes an unknown comparison pass](#sv-pit-074)
- [SV-PIT-075: A derived phase silently removes its base checker connection](#sv-pit-075)
- [SV-PIT-076: A vector edge checker observes only the least significant bit](#sv-pit-076)

</details>

<details>
<summary>Advanced cases: publication, power, ownership, and implementation</summary>

- [SV-PIT-077: A Gray-code check is applied to skipped destination observations](#sv-pit-077)
- [SV-PIT-078: The wake request is stored on the clock that must wake](#sv-pit-078)
- [SV-PIT-079: A zero isolation clamp asserts an active-low request](#sv-pit-079)
- [SV-PIT-080: A shared clock is mistaken for protection against asynchronous reset assertion](#sv-pit-080)
- [SV-PIT-081: Per-chain MTBF is mistaken for the design reliability budget](#sv-pit-081)
- [SV-PIT-082: Removing a reset assignment leaves an unintended hold](#sv-pit-082)
- [SV-PIT-083: A new-request qualifier disables an accepted operation](#sv-pit-083)
- [SV-PIT-084: Arithmetic reassociation moves a specified quantization boundary](#sv-pit-084)
- [SV-PIT-085: A fast fork branch receives one transaction more than once](#sv-pit-085)
- [SV-PIT-086: Ordering ownership is released before the response completes](#sv-pit-086)
- [SV-PIT-087: Responses overflow a FIFO that was not full at request issue](#sv-pit-087)
- [SV-PIT-088: A partial write gives corrupt retained bytes a fresh valid codeword](#sv-pit-088)
- [SV-PIT-089: Background repair overwrites a newer foreground write](#sv-pit-089)
- [SV-PIT-090: A read bypasses an accepted write that has not reached memory](#sv-pit-090)
- [SV-PIT-091: A multicycle exception relaxes the wrong pins or hold edge](#sv-pit-091)
- [SV-PIT-092: An in-flight operation observes a later configuration](#sv-pit-092)
- [SV-PIT-093: Two writers accidentally complete one protected update](#sv-pit-093)

</details>

<details>
<summary>Further cases: bus effects, arithmetic, and verification semantics</summary>

- [SV-PIT-094: Accepted write-address and write-data halves disappear before assembly](#sv-pit-094)
- [SV-PIT-095: Width conversion sends the right bits to the wrong byte lanes](#sv-pit-095)
- [SV-PIT-096: A split-operation response forgets earlier errors and effects](#sv-pit-096)
- [SV-PIT-097: An early error response truncates the remaining burst](#sv-pit-097)
- [SV-PIT-098: Adding half implements the wrong midpoint rounding policy](#sv-pit-098)
- [SV-PIT-099: An arithmetic shift changes truncating signed division](#sv-pit-099)
- [SV-PIT-100: Absolute value leaves the minimum negative input negative](#sv-pit-100)
- [SV-PIT-101: A clock source stops before a glitchless handoff completes](#sv-pit-101)
- [SV-PIT-102: A narrow divider invariant accepts a modular alias](#sv-pit-102)
- [SV-PIT-103: Overlapping assertions overwrite one shared expected value](#sv-pit-103)
- [SV-PIT-104: A ranged antecedent checks more endpoints than the contract](#sv-pit-104)
- [SV-PIT-105: Simulation finishes with an unresolved weak consequent](#sv-pit-105)
- [SV-PIT-106: Assertion diagnostics print values different from those checked](#sv-pit-106)
- [SV-PIT-107: An assertion helper reads live state instead of sampled operands](#sv-pit-107)
- [SV-PIT-108: Forked loop workers observe the final loop index](#sv-pit-108)
- [SV-PIT-109: Reusing a transaction object changes retained observations](#sv-pit-109)
- [SV-PIT-110: A late result repopulates a zeroized secret](#sv-pit-110)
- [SV-PIT-111: DMA success is published when a write is only accepted](#sv-pit-111)

</details>

<details>
<summary>Further cases: vendor integration and verification code</summary>

- [SV-PIT-112: An outer cast preserves an already wrapped array sum](#sv-pit-112)
- [SV-PIT-113: Timeout cleanup terminates an unrelated monitor](#sv-pit-113)
- [SV-PIT-114: A propagation-delay chain becomes a pulse-width contract](#sv-pit-114)
- [SV-PIT-115: A throughput denominator silently excludes stalled cycles](#sv-pit-115)
- [SV-PIT-116: A downstream alarm test is reported as detector coverage](#sv-pit-116)
- [SV-PIT-117: Repeated faults extend the first-fault response deadline](#sv-pit-117)
- [SV-PIT-118: Releasing SCL is mistaken for observing a high bus level](#sv-pit-118)
- [SV-PIT-119: Low write enable is mistaken for memory timing safety](#sv-pit-119)

</details>

<details>
<summary>Further cases: specialist forum discussions</summary>

- [SV-PIT-120: A timed task output hides its intermediate signal changes](#sv-pit-120)
- [SV-PIT-121: A triggered event is mistaken for counted completion storage](#sv-pit-121)
- [SV-PIT-122: A nonempty registered-read FIFO is mistaken for a valid output](#sv-pit-122)
- [SV-PIT-123: An added pipeline register changes a feedback recurrence](#sv-pit-123)
- [SV-PIT-124: A sampling guard is mistaken for a coverage-model exclusion](#sv-pit-124)
- [SV-PIT-125: Merged coverage hides an unexercised requirement in each instance](#sv-pit-125)
- [SV-PIT-126: Callback arrival order changes the reference model configuration](#sv-pit-126)

</details>

<details>
<summary>Further cases: deeper community design discussions</summary>

- [SV-PIT-127: A partial serial frame survives deselection while the serial clock is idle](#sv-pit-127)
- [SV-PIT-128: Absolute timestamp comparisons fail when a counter wraps](#sv-pit-128)
- [SV-PIT-129: An inline constraint binds both operands to the randomized object](#sv-pit-129)
- [SV-PIT-130: Scope randomization bypasses an object invariant](#sv-pit-130)
- [SV-PIT-131: A procedural constraint helper is assumed to solve backward](#sv-pit-131)
- [SV-PIT-132: Opposite unpacked-array directions silently exchange lane identities](#sv-pit-132)
- [SV-PIT-133: Short-circuit aggregation suppresses later required checks](#sv-pit-133)
- [SV-PIT-134: An unknown expected value becomes an inside wildcard pattern](#sv-pit-134)
- [SV-PIT-135: A held classic request is accepted repeatedly by a pipelined target](#sv-pit-135)
- [SV-PIT-136: Rounding a small negative value to zero is mistaken for overflow](#sv-pit-136)
- [SV-PIT-137: An all-input join waits for an unselected alternative](#sv-pit-137)
- [SV-PIT-138: A child output assumption suppresses the parent's input violation](#sv-pit-138)
- [SV-PIT-139: Nested implication makes a required intermediate event optional](#sv-pit-139)
- [SV-PIT-140: A batch threshold withholds a token needed for further input](#sv-pit-140)
- [SV-PIT-141: A word-level bank selector loses untouched bytes after a masked write](#sv-pit-141)
- [SV-PIT-142: A delayed read response clears events it never reported](#sv-pit-142)
- [SV-PIT-143: A shared protocol ID overwrites an earlier request context](#sv-pit-143)
- [SV-PIT-144: A legal same-cycle response has no recorded request owner](#sv-pit-144)
- [SV-PIT-145: A clock-failure watchdog stops with the clock it must monitor](#sv-pit-145)
- [SV-PIT-146: One completion satisfies several overlapping assertion attempts](#sv-pit-146)
- [SV-PIT-147: An empty search result aliases a valid resource index](#sv-pit-147)
- [SV-PIT-148: Synchronizer skew turns an ordinary data transition into a control symbol](#sv-pit-148)
- [SV-PIT-149: Cancelling a worker strands a resource it acquired](#sv-pit-149)
- [SV-PIT-150: Real-number stability does not establish finite-word-length settling](#sv-pit-150)
- [SV-PIT-151: Saturating a CIC integrator destroys the intended modular cancellation](#sv-pit-151)
- [SV-PIT-152: Rounding every interval discards fractional phase and accumulates drift](#sv-pit-152)
- [SV-PIT-153: A failed writeback releases the last authoritative dirty copy](#sv-pit-153)
- [SV-PIT-154: A hazard comparator covers less than the operation's footprint](#sv-pit-154)
- [SV-PIT-155: Asynchronous assertion abort erases a synchronous cancellation obligation](#sv-pit-155)
- [SV-PIT-156: A watched-index assumption is mistaken for global input legality](#sv-pit-156)
- [SV-PIT-157: A valid data codeword comes from the wrong memory location](#sv-pit-157)
- [SV-PIT-158: Shared replacement state leaks across partitioned tag stores](#sv-pit-158)
- [SV-PIT-159: Recovery or debug mode is omitted from the key-derivation context](#sv-pit-159)
- [SV-PIT-160: A free-list snapshot loses a resource freed and reallocated after the checkpoint](#sv-pit-160)
- [SV-PIT-161: Restoring a stack pointer leaves speculative overwrites below the saved top](#sv-pit-161)
- [SV-PIT-162: Independent cyclic variables do not cover every combined tuple](#sv-pit-162)
- [SV-PIT-163: A strong finite match is mistaken for a persistent invariant](#sv-pit-163)
- [SV-PIT-164: Nonconsecutive repetition moves a following check's endpoint](#sv-pit-164)
- [SV-PIT-165: A fault detector leaks through the results it accepts](#sv-pit-165)
- [SV-PIT-166: Adjacent invocations join serialized shares in one register transition](#sv-pit-166)
- [SV-PIT-167: A status flag tests carry-save components instead of their represented value](#sv-pit-167)
- [SV-PIT-168: Individually dispensable equations are removed together](#sv-pit-168)
- [SV-PIT-169: A representative-port proof assumes a symmetry the design does not have](#sv-pit-169)
- [SV-PIT-170: An early result leaves a late unused operand for the next evaluation](#sv-pit-170)
- [SV-PIT-171: Injection consumes the last space required for ring movement](#sv-pit-171)
- [SV-PIT-172: A partial ordinary store preserves a capability's provenance tag](#sv-pit-172)
- [SV-PIT-173: An inner corrector amplifies errors beyond the outer decoder's assumption](#sv-pit-173)
- [SV-PIT-174: Intermediate rounding creates a false final midpoint](#sv-pit-174)
- [SV-PIT-175: A stage count silently replaces the hyperbolic CORDIC shift schedule](#sv-pit-175)

</details>

</details>

---

## Navigation and use

- [Code standard](sv-code-standard.md)
- [Module architecture](sv-module-architecture.md)
- [Documentation](sv-documentation.md)
- [Compliance, verification, and security](sv-compliance.md)
- [Formal verification](test/sv-tests-formal.md)
- Complete examples and validation records (`examples/`)

Each entry identifies a **condition/symptom**, explains its **cause**, links
**prevention** to the owning requirement, and proposes **detection** evidence.
Lint, simulation, formal verification, CDC/RDC analysis, and physical implementation
observe different classes of behavior. One tool does not automatically replace another.

All code below is **illustrative**, with its intended scope stated. Faulty and
corrected alternatives MUST NOT be compiled together as competing drivers. A checker
fragment assumes the surrounding declarations and reset/environment contract that its
text identifies. Examples are not claimed to have been compiled, simulated, synthesized,
or proved unless an accompanying validation record explicitly says so. Complete,
separately evaluated sources are supplied under `examples/`.

This file provides extended analysis of recurring failure scenarios. The other
guides state requirements and acceptance criteria with their own contract-specific
incorrect/correct examples.

---

## 1. Types, representation, and arithmetic

---

<a id="sv-pit-001"></a>

### SV-PIT-001: One frontend accepts a construct that another rejects

**Condition/symptom:** a test compiles, but synthesis or formal elaboration rejects an
interface, a type parameter, or an assertion.
**Cause:** treating acceptance by one tool as support throughout the flow.
**Prevention:** apply [SV-RTL-001](sv-code-standard.md#sv-rtl-001) to the actual profile.
**Detection:** elaborate the same minimal feature set with each required frontend;
record versions, flags, and diagnostics for ignored features.

**Context.** Frontend qualification gate. The project requires parser, simulation,
synthesis, and formal acceptance of its type-parameter/interface/modport probe.
These Python fragments consume normalized results from separately invoked tools;
results contains real records with status, `tool_version`, and command.
PASS is reserved for an exercised, supported feature; ignored constructs are
not passes. Neither fragment represents an executed qualification campaign.

**Counterexample.**

```python
qualified = results["parser"]["status"] == "PASS"
# The other required frontends were never checked.
```

**Example.**

```python
required_roles = {"parser", "simulation", "synthesis", "formal"}
missing = required_roles - results.keys()
if missing:
    raise RuntimeError(f"Missing frontend evidence: {sorted(missing)}")
for role in sorted(required_roles):
    record = results[role]
    if record["status"] != "PASS":
        raise RuntimeError(f"Feature not qualified for {role}: {record['status']}")
    if not record["tool_version"] or not record["command"]:
        raise RuntimeError(f"Unreproducible frontend evidence: {role}")
qualified = True
```

**Why the correction works.** The first gate promotes a parser result to a flow-wide claim. The corrected
gate rejects missing, unsupported, ignored, failed, and unexecuted required
stages. The probe must exercise the feature at the relevant stage, such as actual
synthesis of a consuming module; parsing an unused interface is insufficient.

---

<a id="sv-pit-002"></a>

### SV-PIT-002: A spelling error creates a different signal

**Condition/symptom:** a connection receives zero, X, or a single bit; the spelling
differs from the intended signal.
**Cause:** implicit nets or automatic connections based only on matching names.
**Prevention:** [SV-RTL-007](sv-code-standard.md#sv-rtl-007) and
[SV-RTL-008](sv-code-standard.md#sv-rtl-008).
**Detection:** an undeclared name must fail elaboration; review open ports and keep a
negative typo fixture in the lint/elaboration flow.

**Context.** Complete alternative modules. The incorrect fixture deliberately misspells
`paylod_o` and MUST fail under the directive that rejects implicit nets. Compile
each alternative separately; retain that directive in both.

**Counterexample.**

```systemverilog
`default_nettype none
module typo_probe (
  input wire logic [7:0] payload_i,
  output wire logic [7:0] payload_o
);
  assign paylod_o = payload_i; // Expected error: undeclared identifier.
endmodule : typo_probe
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module typo_probe (
  input wire logic [7:0] payload_i,
  output wire logic [7:0] payload_o
);
  assign payload_o = payload_i;
endmodule : typo_probe
`default_nettype wire
```

**Why the correction works.** Correcting the identifier connects the declared eight-bit output. Removing
the directive would allow the typo to become an unrelated implicit net in a
permissive context; it would not repair the intended connection.

---

<a id="sv-pit-003"></a>

### SV-PIT-003: An array and a packed word appear interchangeable

**Condition/symptom:** serialization swaps fields, a cast changes layout, or an access
selects an entire element where a bit was expected.
**Cause:** confusing packed and unpacked dimensions or inferring byte order from
`[Width-1:0]` alone.
**Prevention:** [SV-RTL-012](sv-code-standard.md#sv-rtl-012).
**Detection:** asymmetric patterns, serialization round trips, and field-by-field
comparison with the protocol layout.

**Context.** Module-body alternatives. The serialization contract places bytes[0]
in the high byte and bytes[1] in the low byte.

**Counterexample.**

```systemverilog
logic [7:0] bytes [0:1];
logic [15:0] serial_word;
assign serial_word = {bytes[1], bytes[0]}; // Reverses the contractual byte order.
```

**Example.**

```systemverilog
logic [7:0] bytes [0:1];
logic [15:0] serial_word;
assign serial_word = {bytes[0], bytes[1]};
// Test vector: bytes[0]=8'h12, bytes[1]=8'hA5 -> serial_word=16'h12A5.
// bytes[1] is an 8-bit element; serial_word[1] is one bit.
```

**Why the correction works.** For bytes 0x12 and 0xA5, the incorrect version produces 0xA512
while the corrected version produces 0x12A5. An unpacked element selection
still yields eight bits; indexing the packed result selects individual bits.

---

<a id="sv-pit-004"></a>

### SV-PIT-004: Two-state values hide incorrect initialization

**Condition/symptom:** a test using `bit` or a predominantly two-state simulator
passes even though a control has no defined initialization.
**Cause:** losing X/Z observability before checking its source.
**Prevention:** [SV-RTL-011](sv-code-standard.md#sv-rtl-011) and
[SV-RTL-033](sv-code-standard.md#sv-rtl-033).
**Detection:** a four-state campaign and `$isunknown` at the original control boundary;
two-state execution provides evidence of a different scope.

**Context.** Checker fragments for a four-state scalar `raw_valid_i`. The requirement
is that the hardware-facing control is known while reset is deasserted.

**Counterexample.**

```systemverilog
bit converted_valid;
assign converted_valid = raw_valid_i;
ap_control_known: assert property (@(posedge clk_i)
  rst_ni |-> !$isunknown(converted_valid));
```

**Example.**

```systemverilog
logic observed_valid;
assign observed_valid = raw_valid_i;
ap_control_known: assert property (@(posedge clk_i)
  rst_ni |-> !$isunknown(observed_valid));
```

**Why the correction works.** The two-state conversion destroys the unknown before the first checker
observes it. The corrected observation preserves X/Z until the check. This
distinction requires a four-state execution campaign; a two-state simulator
cannot establish the same knownness evidence.

---

<a id="sv-pit-005"></a>

### SV-PIT-005: A wider destination receives a carry that was already lost

**Condition/symptom:** `8'hff + 8'h01` becomes zero where the contract requires `9'h100`.
**Cause:** a self-determined expression, such as a concatenation operand, limits
width before assignment. This behavior must not be generalized to every addition
assigned to a wider destination.
**Prevention:** [SV-RTL-014](sv-code-standard.md#sv-rtl-014) and
[SV-RTL-016](sv-code-standard.md#sv-rtl-016).
**Detection:** width lint, maximum carry, and comparison against a widened model.

**Context.** Independent module-body alternatives. Inputs `a_i` and `b_i` are unsigned
eight-bit operands; `sum_o` is nine bits and must preserve their full sum.

**Counterexample.**

```systemverilog
// Faulty for a full unsigned sum: the concatenation operand is self-determined.
assign sum_o = {a_i + b_i};
```

**Example.**

```systemverilog
// Correct for the stated contract: preserve carry before assigning the result.
assign sum_o = {1'b0, a_i} + {1'b0, b_i};
```

**Why the correction works.** The concatenation operand in the incorrect version is self-determined and
loses the carry before assignment. Widening both operands preserves 255 + 1
as 256 in nine bits. This example does not imply that every ordinary addition
assigned to a wider destination has the same self-determined-width behavior.

---

<a id="sv-pit-006"></a>

### SV-PIT-006: A negative operand participates in an unsigned comparison

**Condition/symptom:** a comparison such as `-1 < 1` disagrees with the intended
mathematical interpretation.
**Cause:** mixing signed and unsigned operands without a common representation.
**Prevention:** [SV-RTL-015](sv-code-standard.md#sv-rtl-015).
**Detection:** test the minimum negative value, `-1`, zero, and both operands' maximums.

**Context.** Independent module-body alternatives. Input `delta_i` is signed and eight
bits; `limit_i` is unsigned and eight bits. The output must express the mathematical
comparison of a signed value with a nonnegative limit.

**Counterexample.**

```systemverilog
// Faulty for a mathematical signed-versus-nonnegative comparison:
assign below_o = delta_i < limit_i;
```

**Example.**

```systemverilog
logic signed [8:0] delta_ext;
logic signed [8:0] limit_ext;
assign delta_ext = $signed({delta_i[7], delta_i});
assign limit_ext = $signed({1'b0, limit_i});
assign below_o = delta_ext < limit_ext;
```

**Why the correction works.** A direct mixed-sign comparison can interpret a negative `delta_i` as an
unsigned value. Sign-extending the signed operand and zero-extending the unsigned
operand into nine-bit signed objects preserves both domains; -1 < 1 is true.

---

<a id="sv-pit-007"></a>

### SV-PIT-007: Arithmetic shift does not preserve the expected sign

**Condition/symptom:** the shift inserts zeros into a value intended to be negative.
**Cause:** the left operand is unsigned; selecting `>>>` does not change that interpretation.
**Prevention:** [SV-RTL-015](sv-code-standard.md#sv-rtl-015) and
[SV-RTL-017](sv-code-standard.md#sv-rtl-017).
**Detection:** negative operands and shift amounts zero, `Width-1`, `Width`, and the
largest representable amount, as permitted by the contract.

**Context.** Module-body alternatives for an eight-bit two's-complement encoding.
The output must implement an arithmetic right shift by one.

**Counterexample.**

```systemverilog
logic [7:0] encoded_sample;
logic signed [7:0] shifted_sample;
assign shifted_sample = encoded_sample >>> 1;
```

**Example.**

```systemverilog
logic [7:0] encoded_sample;
logic signed [7:0] signed_sample;
logic signed [7:0] shifted_sample;
assign signed_sample = signed'(encoded_sample);
assign shifted_sample = signed_sample >>> 1;
// encoded_sample >>> 1 would use an unsigned left operand and insert zero.
```

**Why the correction works.** The operator uses the left operand's interpretation. Assigning its result
into a signed destination does not retroactively sign-extend an unsigned shift.
For 0x80, the incorrect result is 0x40; the corrected result is 0xC0.

---

<a id="sv-pit-008"></a>

### SV-PIT-008: A cast turns a warning into silent truncation

**Condition/symptom:** reports become clean while large values become small or change sign.
**Cause:** adding casts to satisfy a tool without defining the conversion.
**Prevention:** [SV-RTL-021](sv-code-standard.md#sv-rtl-021): document the intended
extension, slicing, saturation, or wrap behavior.
**Detection:** exercise nonzero discarded bits and assert the required range when
truncation assumes a bound.

**Context.** Module-body alternatives. Input `wide_i` is 16 bits, `narrow_o` is eight bits,
and this contract permits only inputs from 0 to 255 on `accept_i`. Rejection or
prevention of larger accepted values is an integration obligation.

**Counterexample.**

```systemverilog
assign narrow_o = 8'(wide_i); // Warning suppression does not establish a bound.
```

**Example.**

```systemverilog
assign narrow_o = wide_i[7:0];
ap_no_information_loss: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  accept_i |-> (wide_i[15:8] == 8'h00)
);
// A cast such as 8'(wide_i) alone would not establish this bound.
```

**Why the correction works.** Both expressions narrow the value, but the corrected pattern identifies
the selected bits and checks the required precondition at acceptance. The check
must fail for an accepted 0x0100; it is not permission to discard valid data.
A contract admitting larger values needs rejection, saturation, or another
explicitly specified conversion implemented in the datapath.

---

<a id="sv-pit-009"></a>

### SV-PIT-009: An operator implements the wrong arithmetic contract

**Condition/symptom:** division by zero, signed overflow, or fixed-point multiplication
produces a value inconsistent with the mathematical model.
**Cause:** omitting the domain, scale, rounding, and endpoint policy.
**Prevention:** [SV-RTL-018](sv-code-standard.md#sv-rtl-018) and
[SV-RTL-019](sv-code-standard.md#sv-rtl-019).
**Detection:** a bit-accurate model, full products, tie cases, extremes, error responses,
and synthesis evidence for the required cost and latency.

**Context.** Combinational alternatives with signed eight-bit operands and quotient.
The policy rejects zero divisors and the unrepresentable -128 / -1 result,
returns zero on error, and otherwise uses SystemVerilog's division semantics.

**Counterexample.**

```systemverilog
assign arithmetic_error_o = 1'b0;
assign quotient_o = dividend_i / divisor_i;
```

**Example.**

```systemverilog
always_comb begin
  quotient_o = '0;
  arithmetic_error_o = (divisor_i == 8'sd0) ||
                       ((dividend_i == 8'sh80) && (divisor_i == 8'shff));
  if (!arithmetic_error_o) begin
    quotient_o = dividend_i / divisor_i;
  end
end
```

**Why the correction works.** The unguarded operator leaves forbidden arithmetic cases in the accepted
domain. The corrected logic identifies those cases before evaluation and gives
their output an explicit meaning. It does not define a different rounding mode
or justify the implementation cost of variable division.

The chosen error policy is an example, not a requirement that every divider return zero.
Rounding and scaling still need a separate contract for fixed-point use.

---

<a id="sv-pit-010"></a>

### SV-PIT-010: An enum cast is mistaken for input validation

**Condition/symptom:** reserved bits become a state or command without explicit rejection.
**Cause:** assuming a static cast proves membership in the declared enumerators.
**Prevention:** [SV-RTL-020](sv-code-standard.md#sv-rtl-020).
**Detection:** inject every undeclared encoding for small types; check the diagnosis and
absence of unauthorized external effects.

**Context.** Module-body alternatives. Input `raw_cmd_i` is an external two-bit field;
only encodings zero and one are legal commands.

**Counterexample.**

```systemverilog
typedef enum logic [1:0] {CmdIdle = 2'b00, CmdRead = 2'b01} command_t;
command_t command;
assign command = command_t'(raw_cmd_i);
assign command_valid = 1'b1;
```

**Example.**

```systemverilog
typedef enum logic [1:0] {CmdIdle = 2'b00, CmdRead = 2'b01} command_t;
command_t command;
always_comb begin
  command = CmdIdle;
  command_valid = 1'b0;
  case (raw_cmd_i)
    2'b00: begin command = CmdIdle; command_valid = 1'b1; end
    2'b01: begin command = CmdRead; command_valid = 1'b1; end
    default: ;
  endcase
end
// command_t'(raw_cmd_i) alone would allow undeclared encodings into command.
```

**Why the correction works.** A static enum cast supplies a type interpretation without rejecting
undeclared encodings. Explicit decoding reports command_valid=0 for other
values and gives the internal enum a safe default; consumers must honor validity.

---

## 2. Parameters and elaboration

---

<a id="sv-pit-011"></a>

### SV-PIT-011: Depth one produces an unexpected address width

**Condition/symptom:** `Depth=1` produces `[-1:0]`, which is not a useful zero-bit word.
**Cause:** using `$clog2(Depth)` directly without handling the minimum.
**Prevention:** [SV-RTL-023](sv-code-standard.md#sv-rtl-023).
**Detection:** elaborate and exercise `Depth=1`; reject `Depth=0` before elaboration
unless a separate contract explicitly defines it.

**Context.** Independent declarations for a configuration that has already passed
a Depth >= 1 configuration check. Depth one is an admitted case.

**Counterexample.**

```systemverilog
// Faulty for a domain that permits Depth=1:
localparam int unsigned AddrWidth = $clog2(Depth);
logic [AddrWidth-1:0] address;
```

**Example.**

```systemverilog
localparam int unsigned AddrWidth = (Depth > 1) ? $clog2(Depth) : 1;
logic [AddrWidth-1:0] address;
```

**Why the correction works.** The expression $clog2(1) is zero, so the incorrect range is [-1:0], a two-bit
range rather than a useful zero-bit address. The guarded expression produces one
bit; address acceptance still restricts a depth-one memory to address zero.

The formula neither permits extra addresses for `Depth=1` nor validates `Depth=0`.

---

<a id="sv-pit-012"></a>

### SV-PIT-012: The address width permits nonexistent elements

**Condition/symptom:** a ten-word memory receives addresses from ten through fifteen.
**Cause:** confusing the representable address space with the collection size.
**Prevention:** [SV-RTL-017](sv-code-standard.md#sv-rtl-017) and
[SV-RTL-043](sv-code-standard.md#sv-rtl-043).
**Detection:** invalid addresses, boundary occupancy, and explicit wrap behavior for
depths that are not powers of two.

**Context.** Module-body alternatives for a ten-word array of eight-bit elements.
Input `addr_i` has four bits, and invalid writes must be rejected with an error.

**Counterexample.**

```systemverilog
logic [7:0] memory [0:9];
assign address_error_o = 1'b0;
always_ff @(posedge clk_i) begin
  if (write_i) memory[addr_i] <= data_i;
end
```

**Example.**

```systemverilog
logic [7:0] memory [0:9];
assign addr_ok = addr_i < 4'd10;
assign address_error_o = write_i && !addr_ok;
always_ff @(posedge clk_i) begin
  if (write_i && addr_ok) memory[addr_i] <= data_i;
end
```

**Why the correction works.** Four address bits represent sixteen values, not ten. The corrected
acceptance condition prevents addresses ten through fifteen from indexing an
accepted write and reports the rejected request independently of array behavior.

---

<a id="sv-pit-013"></a>

### SV-PIT-013: An unsigned type does not validate a configuration

**Condition/symptom:** a converted negative input or an enormous value causes excessive
elaboration or an impractical structure.
**Cause:** treating a parameter's type as its admissible domain.
**Prevention:** [SV-RTL-022](sv-code-standard.md#sv-rtl-022).
**Detection:** validate the manifest before hardware construction; include invalid
configurations and resource bounds for each target.

**Context.** Python configuration-validation alternatives. The input text is an
untrusted textual depth before an RTL tool is invoked. The project admits depths
from 1 to 1024; that upper bound is a resource policy, not a language limit.

**Counterexample.**

```python
depth = int(text) & 0xffff_ffff
# A negative input silently becomes a very large unsigned configuration.
```

**Example.**

```python
import re

def checked_depth(raw: str) -> int:
    if re.fullmatch(r"[0-9]+", raw) is None:
        raise ValueError("Depth must be an unsigned decimal integer")
    depth = int(raw)
    if not 1 <= depth <= 1024:
        raise ValueError("Depth must be in [1, 1024]")
    return depth
```

**Why the correction works.** Masking emulates narrowing and can turn -1 into 4294967295. Parsing
and checking the original value before conversion rejects malformed text and
unsupported geometry before expensive elaboration.

---

<a id="sv-pit-014"></a>

### SV-PIT-014: A generate branch loses its checker

**Condition/symptom:** one variant works while another references a nonexistent instance
or no longer receives its bind or constraints.
**Cause:** unstable hierarchy, missing labels, or references valid in only one branch.
**Prevention:** [SV-RTL-035](sv-code-standard.md#sv-rtl-035) and
[SV-RTL-049](sv-code-standard.md#sv-rtl-049).
**Detection:** elaborate every supported branch and confirm actual checker/constraint
endpoints.

**Context.** Module-body alternatives for Stages equal to zero or one. All scalar
signals belong to `clk_i`; both variants mask output validity during reset.
The defect demonstrated here is checker placement, independently of the shown
functional implementation.

**Counterexample.**

```systemverilog
if (Stages == 0) begin : gen_bypass
  assign out_valid_o = rst_ni && in_valid_i;
end else begin : gen_stored
  logic valid_q;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) valid_q <= 1'b0;
    else         valid_q <= in_valid_i;
  end
  assign out_valid_o = rst_ni && valid_q;
  ap_reset: assert property (@(posedge clk_i)
    !rst_ni |-> (out_valid_o === 1'b0));
end
```

**Example.**

```systemverilog
if (Stages == 0) begin : gen_bypass
  assign out_valid_o = rst_ni && in_valid_i;
end else begin : gen_stored
  logic valid_q;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) valid_q <= 1'b0;
    else         valid_q <= in_valid_i;
  end
  assign out_valid_o = rst_ni && valid_q;
end
ap_reset: assert property (@(posedge clk_i)
  !rst_ni |-> (out_valid_o === 1'b0));
```

**Why the correction works.** The first checker does not exist in the bypass elaboration. Placing it
at the stable public boundary preserves the obligation in both configurations;
each supported branch must still be elaborated and exercised.

A checker bound only to `gen_stored` has the same coverage gap. Constraints
that reference generated internals require equally explicit endpoint checks.

---

<a id="sv-pit-015"></a>

### SV-PIT-015: The DUT and checker use different configurations

**Condition/symptom:** latency, width, or feature flags differ between the implementation
and its reference model.
**Cause:** duplicated constants, global macros, or incompatible filelists.
**Prevention:** [SV-RTL-009](sv-code-standard.md#sv-rtl-009),
[SV-RTL-010](sv-code-standard.md#sv-rtl-010), and
[SV-RTL-022](sv-code-standard.md#sv-rtl-022).
**Detection:** record elaborated values and compare manifests; test at least one
nondefault supported configuration.

**Context.** Testbench instantiation alternatives. Project-defined pipeline and
`pipeline_checker` modules use the shown ports and agree on the meaning of Stages.

**Counterexample.**

```systemverilog
localparam int unsigned TestStages = 3;
pipeline #(.Stages(TestStages)) u_dut (
  .clk_i(clk_i), .rst_ni(rst_ni), .in_valid_i(in_valid), .out_valid_o(out_valid)
);
pipeline_checker #(.Stages(1)) u_checker (
  .clk_i(clk_i), .rst_ni(rst_ni), .in_valid_i(in_valid), .out_valid_i(out_valid)
);
```

**Example.**

```systemverilog
localparam int unsigned TestStages = 3;
pipeline #(.Stages(TestStages)) u_dut (
  .clk_i(clk_i), .rst_ni(rst_ni), .in_valid_i(in_valid), .out_valid_o(out_valid)
);
pipeline_checker #(.Stages(TestStages)) u_checker (
  .clk_i(clk_i), .rst_ni(rst_ni), .in_valid_i(in_valid), .out_valid_i(out_valid)
);
```

**Why the correction works.** The first version builds a three-stage DUT with a one-stage expectation.
One named configuration authority prevents the accidental mismatch; the checker
must also model that parameter's actual stall and reset semantics.

---

## 3. Processes, priority, and states

---

<a id="sv-pit-016"></a>

### SV-PIT-016: An `always_comb` process still infers a latch

**Condition/symptom:** an output retains its previous value when a condition becomes false.
**Cause:** some paths do not assign the variable; the process keyword states intent
but does not complete missing assignments.
**Prevention:** [SV-RTL-024](sv-code-standard.md#sv-rtl-024) and
[SV-RTL-027](sv-code-standard.md#sv-rtl-027).
**Detection:** lint, inferred-cell reports, and changing the condition with distinct data.

**Context.** Independent combinational alternatives with equal-width `data_i` and
`value_o`. Disabled output must be zero, without retained state.

**Counterexample.**

```systemverilog
// Faulty: no assignment when enable_i is false.
always_comb begin
  if (enable_i) value_o = data_i;
end
```

**Example.**

```systemverilog
always_comb begin
  value_o = '0;
  if (enable_i) value_o = data_i;
end
```

**Why the correction works.** The first process leaves the disabled path unassigned. A complete default
implements the zero-output policy on every path; the `always_comb` keyword alone
does not add that assignment.

---

<a id="sv-pit-017"></a>

### SV-PIT-017: Combinational statement order reads an old temporary

**Condition/symptom:** a result follows a change only after another input changes.
**Cause:** reading a temporary before assigning it and expecting `always_comb` to
reexecute itself to repair the dependency.
**Prevention:** [SV-RTL-028](sv-code-standard.md#sv-rtl-028).
**Detection:** read-before-write analysis, simultaneous changes, and simplification
into continuous assignments when appropriate.

**Context.** Independent combinational alternatives. Inputs, temporary, and output
have matching widths; the output must reflect the current XOR result.

**Counterexample.**

```systemverilog
// Faulty alternative: result_o sees the previous intermediate value.
always_comb begin
  result_o = intermediate;
  intermediate = a_i ^ b_i;
end
```

**Example.**

```systemverilog
always_comb begin
  intermediate = a_i ^ b_i;
  result_o = intermediate;
end
```

**Why the correction works.** The first process reads the previous temporary before updating it.
Calculating the temporary before its consumer establishes the intended
dependency without relying on a process to retrigger itself.

---

<a id="sv-pit-018"></a>

### SV-PIT-018: Two registers become a same-event pass-through

**Condition/symptom:** observed latency is less than the intended number of stages.
**Cause:** blocking assignments propagate a new value within a sequential process.
**Prevention:** [SV-RTL-026](sv-code-standard.md#sv-rtl-026).
**Detection:** distinct words on successive cycles, cycle-by-cycle comparison, and
assignment-style lint.

**Context.** Independent sequential alternatives for two equal-width storage stages.
Reset is omitted only to isolate assignment scheduling; the full block retains
its separately specified reset contract.

**Counterexample.**

```systemverilog
// Faulty for two cycles of storage:
always_ff @(posedge clk_i) begin
  stage0_q = data_i;
  stage1_q = stage0_q;
end
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  stage0_q <= data_i;
  stage1_q <= stage0_q;
end
```

**Why the correction works.** Blocking assignments propagate the current input through both assignments
in one process activation. Nonblocking assignments make the second stage sample
the first stage's pre-edge value, preserving the intended stage relationship.

---

<a id="sv-pit-019"></a>

### SV-PIT-019: Two processes compete for one register

**Condition/symptom:** debug, reset, or normal updates win depending on the tool or event order.
**Cause:** distributing ownership of a variable across processes instead of arbitrating
the update requests.
**Prevention:** [SV-RTL-025](sv-code-standard.md#sv-rtl-025).
**Detection:** driver lint and update-mux review; exercise simultaneous requests.

**Context.** Sequential alternatives for a counter with matching-width debug data.
This contract gives reset priority over authorized debug write, then increment.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) count_q <= '0;
  else if (increment_i) count_q <= count_q + 1'b1;
end
always_ff @(posedge clk_i) begin
  if (debug_write_authorized) count_q <= debug_count_i;
end
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    count_q <= '0;
  end else if (debug_write_authorized) begin
    count_q <= debug_count_i;
  end else if (increment_i) begin
    count_q <= count_q + 1'b1;
  end
end
```

**Why the correction works.** Two owners can schedule conflicting writes to the same state, including
during reset. One process expresses the required priority in a single update
decision and removes the competing driver.

Adding a second process that also writes `count_q` would bypass this arbitration.

---

<a id="sv-pit-020"></a>

### SV-PIT-020: Simultaneous push and pop change occupancy

**Condition/symptom:** a queue changes size even though it accepts an input and delivers
an output at the same edge.
**Cause:** two assignments to the counter allow textual priority to erase an operation.
**Prevention:** [SV-RTL-029](sv-code-standard.md#sv-rtl-029) and
[SV-RTL-043](sv-code-standard.md#sv-rtl-043).
**Detection:** a simultaneous-event table and conservation invariant, including full
and empty according to the queue policy.

**Context.** Combinational next-state alternatives. Signals `push_fire` and `pop_fire`
already incorporate the queue's actual boundary and acceptance policy.

**Counterexample.**

```systemverilog
always_comb begin
  occupancy_d = occupancy_q;
  if (push_fire) occupancy_d = occupancy_q + 1'b1;
  if (pop_fire)  occupancy_d = occupancy_q - 1'b1;
end
```

**Example.**

```systemverilog
always_comb begin
  occupancy_d = occupancy_q;
  case ({push_fire, pop_fire})
    2'b10: occupancy_d = occupancy_q + 1'b1;
    2'b01: occupancy_d = occupancy_q - 1'b1;
    default: ; // Neither operation, or both: unchanged occupancy.
  endcase
end
```

**Why the correction works.** With both operations accepted, the second assignment in the incorrect
version overwrites the first and decrements occupancy. The event-pair case
leaves occupancy unchanged for simultaneous input and output.

---

<a id="sv-pit-021"></a>

### SV-PIT-021: A wildcard case turns an unknown control into a command

**Condition/symptom:** a decoder selects a valid operation despite X/Z in decisive bits.
**Cause:** using wildcards for convenience in a functional or security decision.
**Prevention:** [SV-RTL-031](sv-code-standard.md#sv-rtl-031) and
[SV-RTL-032](sv-code-standard.md#sv-rtl-032).
**Detection:** four-state X/Z injection, overlapping patterns, and an independent
legality assertion.

**Context.** Decoder alternatives with a two-bit command. Only encoding 01 selects
the write operation, additionally qualified by `authorized_i`.

**Counterexample.**

```systemverilog
always_comb begin
  write_enable_o = 1'b0;
  casex (command_i)
    2'b01: write_enable_o = authorized_i;
    default: ;
  endcase
end
```

**Example.**

```systemverilog
always_comb begin
  write_enable_o = 1'b0;
  case (command_i)
    2'b01: write_enable_o = authorized_i;
    default: ;
  endcase
end
ap_command_known: assert property (
  @(posedge clk_i) request_valid_i |-> !$isunknown(command_i)
);
```

**Why the correction works.** The casex statement can treat decisive unknown bits in 2'bx1 as a match.
Exact decoding preserves the safe default, and the independent knownness
assertion diagnoses invalid control observations under the request qualifier.

---

<a id="sv-pit-022"></a>

### SV-PIT-022: A unique case is treated as complete validation

**Condition/symptom:** an illegal input enters `default` without the expected diagnosis.
**Cause:** relying on qualifier warnings to check every encoding; `default` can remove
the no-match condition that would otherwise generate a warning.
**Prevention:** [SV-RTL-020](sv-code-standard.md#sv-rtl-020) and
[SV-RTL-030](sv-code-standard.md#sv-rtl-030).
**Detection:** set-membership assertions plus zero-match and overlapping-match tests.

**Context.** Module-body alternatives. The state enum contains StateIdle, StateBusy,
and StateError. Invalid encodings must cause safe recovery and a separately
observable verification failure.

**Counterexample.**

```systemverilog
always_comb begin
  state_d = state_q;
  unique case (state_q)
    StateIdle:  if (start_i) state_d = StateBusy;
    StateBusy:  if (done_i) state_d = StateIdle;
    StateError: state_d = StateError;
    default: state_d = StateError;
  endcase
end
// Incorrect claim: unique alone reports every illegal encoding.
```

**Example.**

```systemverilog
always_comb begin
  state_d = state_q;
  unique case (state_q)
    StateIdle:  if (start_i) state_d = StateBusy;
    StateBusy:  if (done_i) state_d = StateIdle;
    StateError: state_d = StateError;
    default: state_d = StateError;
  endcase
end
ap_state_legal: assert property (@(posedge clk_i) disable iff (!rst_ni)
  !$isunknown(state_q) && (state_q inside {StateIdle, StateBusy, StateError}));
```

**Why the correction works.** The safe default does not itself create the intended illegal-state
diagnostic. The explicit assertion checks membership and knownness independently
of whether the unique-case no-match warning has been suppressed by that default.

This remains relevant when the implementation uses `unique case` with a safe default;
the qualifier does not by itself establish state legality.

---

<a id="sv-pit-023"></a>

### SV-PIT-023: Synthesis removes an encoding used as a defense

**Condition/symptom:** RTL uses sparse states but the netlist uses another encoding.
**Cause:** assuming an enum declaration guarantees the intended Hamming distance or
physical independence.
**Prevention:** [SV-RTL-042](sv-code-standard.md#sv-rtl-042) and
[SV-SEC-020](sv-compliance.md#sv-sec-020).
**Detection:** inspect the implementation and inject faults into the appropriate
model; functional equivalence alone does not check every physical countermeasure.

**Context.** Python release-gate alternatives for a four-bit sparse-state defense.
Required source encodings are Locked=0011 and Open=1100. A reviewed backend-specific
report adapter supplies actual mapped encodings, the inspected netlist hash,
and a fault-campaign record tied to that same netlist. This gate does not perform
synthesis or extract encodings from RTL by itself.

**Counterexample.**

```python
source_encoding = {"Locked": 0b0011, "Open": 0b1100}
qualified = (source_encoding["Locked"] ^ source_encoding["Open"]).bit_count() == 4
# No implemented-state representation or fault response was examined.
```

**Example.**

```python
required_encoding = {"Locked": 0b0011, "Open": 0b1100}
if encoding_report["netlist_sha256"] != release_netlist_sha256:
    raise RuntimeError("Encoding evidence is for another implementation")
if encoding_report["state_width_bits"] != 4:
    raise RuntimeError("Implemented state width changed")
if encoding_report["mapped_encodings"] != required_encoding:
    raise RuntimeError("Required sparse encoding was not preserved")
if fault_campaign["netlist_sha256"] != release_netlist_sha256:
    raise RuntimeError("Fault evidence is for another implementation")
if fault_campaign["status"] != "PASS" or not fault_campaign["campaign_id"]:
    raise RuntimeError("Required implemented-state fault campaign is incomplete")
qualified = True
```

**Why the correction works.** A constant source-level Hamming-distance check says nothing about recoding.
The corrected gate rejects an implementation whose actual representation changed
and requires the specified fault campaign on that implementation. The synthesis
recipe must preserve the required state representation; physical independence,
campaign completeness, and fault-model adequacy remain reviewed obligations.

Functional equivalence alone does not establish preservation of a physical
countermeasure. Inspect the implemented representation and its required fault response.

---

## 4. Reset, clocks, and crossings

---

<a id="sv-pit-024"></a>

### SV-PIT-024: Simulation initialization is mistaken for physical reset

**Condition/symptom:** the test starts correctly, but the ASIC has no path that
establishes the same state.
**Cause:** depending on functional `initial` behavior without explicit target support.
**Prevention:** [SV-RTL-036](sv-code-standard.md#sv-rtl-036) and
[SV-RTL-038](sv-code-standard.md#sv-rtl-038).
**Detection:** target synthesis and startup-circuit review; distinguish FPGA configuration
resources from an ASIC reset.

**Context.** Independent startup mechanisms for a target that requires a physical
synchronous reset. The full design declares `enabled_q` and the scalar controls.

**Counterexample.**

```systemverilog
initial enabled_q = 1'b0; // Does not establish a portable physical reset circuit.
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) enabled_q <= 1'b0;
  else if (enable_write_i) enabled_q <= enable_value_i;
end
```

**Why the correction works.** The initializer describes startup behavior supported by some targets but
provides no portable ASIC reset circuit and no response to a later local reset.
The corrected owner process implements the declared synchronous reset behavior.

An FPGA power-up initializer may be legitimate in a qualified profile; it still
does not specify the behavior of a later local reset.

---

<a id="sv-pit-025"></a>

### SV-PIT-025: Reset release creates inconsistent state

**Condition/symptom:** intermittent failures occur after reset despite clean functional simulation.
**Cause:** deasserting asynchronous reset without the required recovery/removal and
destination-domain treatment.
**Prevention:** [SV-RTL-037](sv-code-standard.md#sv-rtl-037).
**Detection:** synchronizer/reset-controller review, RDC, and timing analysis; varying
reset phase tests the protocol but does not fully model analog metastability.

**Context.** Module-body alternatives for asynchronous assertion and release
synchronized to one destination clock. These demonstrate the logical reset
structure; they are not technology-qualified synchronizer macros.

**Counterexample.**

```systemverilog
assign domain_rst_no = raw_rst_ni;
// Every destination register now sees an asynchronous release directly.
```

**Example.**

```systemverilog
logic [1:0] release_q;
always_ff @(posedge clk_i or negedge raw_rst_ni) begin
  if (!raw_rst_ni) release_q <= 2'b00;
  else release_q <= {release_q[0], 1'b1};
end
assign domain_rst_no = release_q[1];
```

**Why the correction works.** Direct release can violate recovery/removal relationships at destination
registers. The release chain asserts reset asynchronously and releases it after
destination-clock samples. Its physical implementation and downstream reset
distribution still require the reviewed primitive and timing/RDC constraints.

The real implementation must use the project's reviewed reset primitive, appropriate
attributes, placement and timing checks, and a separate release structure per domain.

---

<a id="sv-pit-026"></a>

### SV-PIT-026: Uninitialized data becomes observable

**Condition/symptom:** the first response after reset exposes invalid data or content
from a previous session.
**Cause:** validity, permission, or a pointer remains undefined although the unreset
datapath was assumed harmless.
**Prevention:** [SV-RTL-038](sv-code-standard.md#sv-rtl-038).
**Detection:** nonobservability properties until initialization; X tests and reset
with transactions in flight.

**Context.** Module-body alternatives with matching-width `data_i` and `data_q`. This
interface requires zero data on the public output whenever validity is false;
the internal data bank may retain its content.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) valid_q <= 1'b0;
  else if (load_i) valid_q <= 1'b1;
  if (rst_ni && load_i) data_q <= data_i;
end
assign valid_o = rst_ni && valid_q;
assign data_o = data_q; // Exposes retained or uninitialized data while invalid.
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) valid_q <= 1'b0;
  else if (load_i) valid_q <= 1'b1;
  if (rst_ni && load_i) data_q <= data_i;
end
assign valid_o = rst_ni && valid_q;
assign data_o = valid_o ? data_q : '0;
```

**Why the correction works.** Resetting validity alone does not implement the stated invalid-output-zero
contract. Qualifying the output with reset and validity prevents that particular
public path from exposing the retained bank.

Masking the ordinary output does not prove that a debug, test, or subsequent ownership
path cannot expose the retained bank. Confidentiality must cover those paths too.

---

<a id="sv-pit-027"></a>

### SV-PIT-027: A clock is built with an ordinary logic gate

**Condition/symptom:** short edges, post-layout differences, or test-mode failures appear.
**Cause:** using `clk & enable` without an appropriate clock-gating structure.
**Prevention:** [SV-RTL-039](sv-code-standard.md#sv-rtl-039).
**Detection:** clock-gating checks, STA, a generated-clock inventory, and technology-cell review.

**Context.** Module-body alternatives where the architecture requires conditional
register updates and does not require physical clock gating. The data widths
match; the scalar enable can change while the clock is high.

**Counterexample.**

```systemverilog
// Faulty clock construction if enable_i can change while clk_i is high:
assign gated_clk = clk_i & enable_i;
```

**Example.**

```systemverilog
// Independent alternative: the original clock drives the register.
always_ff @(posedge clk_i) begin
  if (!rst_ni) data_q <= '0;
  else if (enable_i) data_q <= data_i;
end
```

**Why the correction works.** An ordinary logic gate can create an unintended clock edge when enable
changes. The corrected register uses the original clock and samples enable as
data-path control, so enable does not create a new clock event.

If physical clock gating is required, use the qualified clock-gating/buffer primitive
and its enable, test, and timing contract instead of substituting this example blindly.

---

<a id="sv-pit-028"></a>

### SV-PIT-028: Two flops per bit produce an incoherent word

**Condition/symptom:** a captured word contains bits from two distinct updates.
**Cause:** independently synchronizing bits that require atomic transfer.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040): choose a handshake,
encoding, or asynchronous FIFO appropriate to the contract.
**Detection:** CDC analysis and proof of the abstract protocol; review reconvergence
and the chosen structure's physical constraints.

**Context.** Module-body alternatives for an atomic 32-bit transfer between two
unrelated clocks. The correct example is a bundled-data request/acknowledge
structure: the source honors `src_ready_o`; the destination consumes every
`dst_valid_o` pulse without backpressure. Both sides are reset together before
operation. Synchronizer cells, release, placement, and a payload-settling bound
are required physical obligations, not supplied by these RTL statements.

**Counterexample.**

```systemverilog
logic [31:0] payload_meta_q, payload_sync_q;
always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
  if (!dst_rst_ni) begin
    payload_meta_q <= '0;
    payload_sync_q <= '0;
  end else begin
    payload_meta_q <= src_payload_i;
    payload_sync_q <= payload_meta_q;
  end
end
assign dst_payload_o = payload_sync_q; // No atomic transfer identity or hold.
```

**Example.**

```systemverilog
logic [31:0] payload_hold_q;
logic req_q, ack_q, capture_pending_q, dst_valid_q;
logic [1:0] req_sync_q, ack_sync_q;

assign src_ready_o = src_rst_ni && (req_q == ack_sync_q[1]);
assign dst_valid_o = dst_rst_ni && dst_valid_q;

always_ff @(posedge src_clk_i or negedge src_rst_ni) begin
  if (!src_rst_ni) begin
    req_q <= 1'b0;
    ack_sync_q <= '0;
    payload_hold_q <= '0;
  end else begin
    ack_sync_q <= {ack_sync_q[0], ack_q};
    if (src_valid_i && src_ready_o) begin
      payload_hold_q <= src_payload_i;
      req_q <= ~req_q;
    end
  end
end

always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
  if (!dst_rst_ni) begin
    req_sync_q <= '0;
    ack_q <= 1'b0;
    capture_pending_q <= 1'b0;
    dst_payload_o <= '0;
    dst_valid_q <= 1'b0;
  end else begin
    req_sync_q <= {req_sync_q[0], req_q};
    dst_valid_q <= 1'b0;
    if (capture_pending_q) begin
      dst_payload_o <= payload_hold_q;
      dst_valid_q <= 1'b1;
      ack_q <= req_sync_q[1];
      capture_pending_q <= 1'b0;
    end else if (req_sync_q[1] != ack_q) begin
      capture_pending_q <= 1'b1; // One additional settling cycle before capture.
    end
  end
end
```

**Why the correction works.** Independent bit synchronizers do not preserve the identity of a changing
word. The corrected source holds the entire bundle until acknowledgment; the
destination detects one outstanding request, allows settling time, captures
once, and acknowledges that capture. The payload path must physically settle
before the capture edge; a fixed RTL delay alone does not establish that bound.

This structure assumes coordinated reset and a destination that accepts every
reported event. A backpressured destination needs acknowledgment after actual capture
into available storage; independently resetting either side needs an explicit recovery
protocol such as the separately qualified policy discussed in SV-PIT-030.

---

<a id="sv-pit-029"></a>

### SV-PIT-029: A pulse disappears in the slower domain

**Condition/symptom:** occasional events never reach the consumer.
**Cause:** a level does not remain present long enough to be sampled, or a toggle
changes again before the previous change is acknowledged.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040).
**Detection:** minimum/maximum event-rate contracts, phase variation, and end-to-end
event counting; use acknowledgment when loss is unacceptable.

**Context.** Module-body alternatives for a lossless event crossing. Source events
use valid/ready, and the producer retains or retries an event until accepted.
The destination consumes each one-cycle `event_o` pulse. Reset is coordinated;
the two-flop control crossings stand for physically qualified synchronizers.

**Counterexample.**

```systemverilog
logic [1:0] pulse_sync_q;
always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
  if (!dst_rst_ni) pulse_sync_q <= '0;
  else pulse_sync_q <= {pulse_sync_q[0], event_pulse_i};
end
assign event_o = pulse_sync_q[1]; // A short source pulse may never be sampled.
```

**Example.**

```systemverilog
logic req_q, ack_q, event_q;
logic [1:0] req_sync_q, ack_sync_q;
assign event_ready_o = src_rst_ni && (req_q == ack_sync_q[1]);
assign event_o = dst_rst_ni && event_q;

always_ff @(posedge src_clk_i or negedge src_rst_ni) begin
  if (!src_rst_ni) begin
    req_q <= 1'b0;
    ack_sync_q <= '0;
  end else begin
    ack_sync_q <= {ack_sync_q[0], ack_q};
    if (event_valid_i && event_ready_o) req_q <= ~req_q;
  end
end

always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
  if (!dst_rst_ni) begin
    req_sync_q <= '0;
    ack_q <= 1'b0;
    event_q <= 1'b0;
  end else begin
    req_sync_q <= {req_sync_q[0], req_q};
    event_q <= (req_sync_q[1] != ack_q);
    if (req_sync_q[1] != ack_q) ack_q <= req_sync_q[1];
  end
end
```

**Why the correction works.** A pulse can rise and fall between destination samples. A held toggle
persists until acknowledged, and source backpressure prevents two changes from
canceling before observation. The accepted event rate is therefore bounded by
the round-trip handshake; a faster producer needs additional storage.

Physical synchronizer qualification, coordinated reset, and end-to-end event
counting remain required. A one-cycle source pulse that ignores `event_ready_o` still
violates this corrected interface contract.

---

<a id="sv-pit-030"></a>

### SV-PIT-030: Resetting one side creates a phantom transaction

**Condition/symptom:** a FIFO or bridge duplicates or loses an item after partial reset.
**Cause:** pointers, toggles, or validity state recover at incompatible times.
**Prevention:** [SV-RTL-041](sv-code-standard.md#sv-rtl-041).
**Detection:** one-sided reset with in-flight data, a stopped domain, and different
restart orders; verify the condition that re-enables communication.

**Context.** Reset-wrapper alternatives for an existing qualified asynchronous FIFO.
This example's explicit recovery policy flushes both sides when either reset
asserts. Pending transactions are reported as canceled by the enclosing protocol;
they are not silently preserved. The `qualified_async_fifo` name denotes a project
dependency with asynchronous reset on all pointer/control state, not an included
implementation. Reset-tree implementation and synchronizer attributes require
target qualification. Source and destination clocks may restart separately.

**Counterexample.**

```systemverilog
qualified_async_fifo #(.Width(32), .Depth(4)) u_fifo (
  .wr_clk_i(src_clk_i), .wr_rst_ni(src_rst_ni),
  .wr_valid_i(in_valid_i), .wr_ready_o(in_ready_o), .wr_data_i(in_payload_i),
  .rd_clk_i(dst_clk_i), .rd_rst_ni(dst_rst_ni),
  .rd_valid_o(out_valid_o), .rd_ready_i(out_ready_i), .rd_data_o(out_payload_o)
);
// Fault: either pointer set can reset while the other continues the old epoch.
```

**Example.**

```systemverilog
logic link_rst_n, src_link_rst_n, dst_link_rst_n;
logic [1:0] src_release_q, dst_release_q;
logic [1:0] dst_up_sync_q, src_up_sync_q;
logic src_online, dst_online, fifo_wr_ready, fifo_rd_valid;

assign link_rst_n = src_rst_ni && dst_rst_ni;
always_ff @(posedge src_clk_i or negedge link_rst_n) begin
  if (!link_rst_n) begin
    src_release_q <= '0;
    dst_up_sync_q <= '0;
  end else begin
    src_release_q <= {src_release_q[0], 1'b1};
    dst_up_sync_q <= {dst_up_sync_q[0], dst_link_rst_n};
  end
end
always_ff @(posedge dst_clk_i or negedge link_rst_n) begin
  if (!link_rst_n) begin
    dst_release_q <= '0;
    src_up_sync_q <= '0;
  end else begin
    dst_release_q <= {dst_release_q[0], 1'b1};
    src_up_sync_q <= {src_up_sync_q[0], src_link_rst_n};
  end
end
assign src_link_rst_n = src_release_q[1];
assign dst_link_rst_n = dst_release_q[1];
assign src_online = src_link_rst_n && dst_up_sync_q[1];
assign dst_online = dst_link_rst_n && src_up_sync_q[1];
assign in_ready_o = src_online && fifo_wr_ready;
assign out_valid_o = dst_online && fifo_rd_valid;

qualified_async_fifo #(.Width(32), .Depth(4)) u_fifo (
  .wr_clk_i(src_clk_i), .wr_rst_ni(src_link_rst_n),
  .wr_valid_i(src_online && in_valid_i),
  .wr_ready_o(fifo_wr_ready), .wr_data_i(in_payload_i),
  .rd_clk_i(dst_clk_i), .rd_rst_ni(dst_link_rst_n),
  .rd_valid_o(fifo_rd_valid),
  .rd_ready_i(dst_online && out_ready_i), .rd_data_o(out_payload_o)
);
```

**Why the correction works.** The first wrapper permits incompatible pointer epochs after partial reset.
The corrected policy propagates either reset to both pointer sets, synchronizes
release per clock, and blocks transfers until peer initialization is observed.
If flushing is illegal for the protocol, this policy is unsuitable: a reviewed
drain/epoch-reconciliation protocol must replace it.

Old transactions and delayed responses still need an explicit external disposition.
A synchronizer on a remote reset level alone does not reconcile outstanding effects.

---

## 5. Handshake, pipelines, and memory

---

<a id="sv-pit-031"></a>

### SV-PIT-031: Producer and consumer wait for each other

**Condition/symptom:** both sides are idle and able to work, yet no transaction starts.
**Cause:** the producer announces valid only after seeing ready, while the consumer
waits for valid.
**Prevention:** [SV-RTL-042](sv-code-standard.md#sv-rtl-042) and the handshake contract
in the [architecture guide](sv-module-architecture.md).
**Detection:** start with the consumer not ready; check progress under stated environment assumptions.

**Context.** Module-body alternatives for a producer holding one available item.
The item owner retains `item_available_q` and `item_q` until transfer or a permitted
reset; the consumer is allowed to wait for valid before asserting ready.

**Counterexample.**

```systemverilog
assign valid_o = rst_ni && item_available_q && ready_i;
assign payload_o = item_q;
assign transfer = valid_o && ready_i;
```

**Example.**

```systemverilog
assign valid_o = rst_ni && item_available_q;
assign payload_o = item_q;
assign transfer = valid_o && ready_i;
```

**Why the correction works.** The incorrect producer waits for ready and can deadlock with a consumer
waiting for valid. Advertising an available item independently of ready lets the
consumer respond, while transfer remains qualified by both signals.

---

<a id="sv-pit-032"></a>

### SV-PIT-032: Metadata changes while data is stalled

**Condition/symptom:** a delivered word has another transaction's tag, error, or privilege.
**Cause:** data and sideband registers use different enables.
**Prevention:** [SV-RTL-013](sv-code-standard.md#sv-rtl-013) and
[SV-RTL-046](sv-code-standard.md#sv-rtl-046).
**Detection:** compare the entire struct in the scoreboard and check payload stability
during stall; interleave distinct identities and tags.

**Context.** Independent sequential functional branches inside the single owner
process, after reset handling. In the corrected version, `payload_q` is a packed
struct containing both data and its metadata. Signals use the same clock.

**Counterexample.**

```systemverilog
if (load) data_q <= data_i;
tag_q <= tag_i; // Faulty: metadata ignores the data hold condition.
```

**Example.**

```systemverilog
// Functional branch after reset, in the single owner of valid_q/payload_q:
if (!valid_q || ready_i) begin
  valid_q <= valid_i;
  if (valid_i) payload_q <= payload_i;
end
```

**Why the correction works.** The first branch changes the tag while its data may be stalled. The
corrected branch gives validity and the entire payload one acceptance/hold
condition, preventing metadata from moving to a different transaction.

Here `ready_i` comes from the consumer and input readiness is `!valid_q || ready_i`.
The complete example is supplied under `examples/`.

---

<a id="sv-pit-033"></a>

### SV-PIT-033: A valid pulse is counted as delivery

**Condition/symptom:** the producer's counter advances but the consumer misses items.
**Cause:** withdrawing valid or advancing payload without `valid && ready`.
**Prevention:** [SV-RTL-013](sv-code-standard.md#sv-rtl-013) and
[SV-RTL-046](sv-code-standard.md#sv-rtl-046).
**Detection:** accepted-event scoreboards, long stalls, and valid/payload hold properties.

**Context.** Passive delivery-counter alternatives. The channel owner separately
obeys valid/payload persistence. The counter is wide enough for the campaign;
the full design must define overflow behavior.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) delivered_q <= '0;
  else if (valid_i) delivered_q <= delivered_q + 1'b1;
end
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) delivered_q <= '0;
  else if (valid_i && ready_o) delivered_q <= delivered_q + 1'b1;
end
// Incrementing for valid_i alone would count a stalled item repeatedly.
```

**Why the correction works.** A held valid during a stall is one unaccepted offer, not a delivery every
cycle. Counting only valid && ready records the actual accepted event and agrees
with transaction scoreboards.

---

<a id="sv-pit-034"></a>

### SV-PIT-034: A zero-stage pipeline still indexes a register

**Condition/symptom:** `Stages=0` creates an invalid range or selects `stage_q[-1]`.
**Cause:** treating bypass as an ordinary numeric case of a stored structure.
**Prevention:** [SV-RTL-023](sv-code-standard.md#sv-rtl-023) and
[SV-RTL-035](sv-code-standard.md#sv-rtl-035).
**Detection:** separate elaboration and tests for zero, one, and multiple stages,
including reset and simultaneous transfers.

**Context.** Module-body alternatives for a fixed-rate delay: input and output
have no ready signals, and validity advances on every clock. Stages is a validated
nonnegative parameter; PayloadT is a fixed-size packed type. Elastic channels
need their own hold and capacity logic.

**Counterexample.**

```systemverilog
PayloadT stage_q [Stages];
logic [Stages-1:0] valid_q;
assign out_payload_o = stage_q[Stages-1];
assign out_valid_o = rst_ni && valid_q[Stages-1];
// Stages=0 still elaborates the array and negative selection.
```

**Example.**

```systemverilog
if (Stages == 0) begin : gen_bypass
  assign out_valid_o = rst_ni && in_valid_i;
  assign out_payload_o = in_payload_i;
end else begin : gen_registered
  PayloadT stage_q [0:Stages-1];
  logic [Stages-1:0] valid_q;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      valid_q <= '0;
      for (int unsigned s = 0; s < Stages; s++) stage_q[s] <= '0;
    end else begin
      valid_q[0] <= in_valid_i;
      stage_q[0] <= in_payload_i;
      for (int unsigned s = 1; s < Stages; s++) begin
        valid_q[s] <= valid_q[s-1];
        stage_q[s] <= stage_q[s-1];
      end
    end
  end
  assign out_valid_o = rst_ni && valid_q[Stages-1];
  assign out_payload_o = stage_q[Stages-1];
end
```

**Why the correction works.** The bypass branch creates no storage and never refers to element -1.
The positive-stage branch contains all declarations and updates that require
storage. Payload is meaningful only when output validity is asserted.

---

<a id="sv-pit-035"></a>

### SV-PIT-035: Extra stages change the contract without updating verification

**Condition/symptom:** the mathematical function remains correct but responses are
associated with the wrong requests or miss a deadline.
**Cause:** fixed latency in the scoreboard, tags, or control after changing the pipeline.
**Prevention:** [SV-RTL-022](sv-code-standard.md#sv-rtl-022),
[SV-RTL-046](sv-code-standard.md#sv-rtl-046), and
[SV-ARC-017](sv-module-architecture.md#sv-arc-017).
**Detection:** measure nominal latency, compare by transaction, and verify under
backpressure; distinguish elastic delay from a fixed duration.

**Context.** Python configuration alternatives. The illustrative response budget
is four cycles, with three cycles of computation plus I/O. The proposed extra
pipeline stages are two; this is a budget deduction, not a measured IP result.

**Counterexample.**

```python
deadline_cycles = 4
compute_and_io_cycles = 3
extra_stages = 2
dut_stages = extra_stages
scoreboard_latency_cycles = compute_and_io_cycles
configuration_accepted = True  # Neither budget nor expected latency was updated.
```

**Example.**

```python
deadline_cycles = 4
compute_and_io_cycles = 3
extra_stages = 2
required_cycles = compute_and_io_cycles + extra_stages
if required_cycles > deadline_cycles:
    raise ValueError("Pipeline configuration exceeds the response deadline")
scoreboard_latency_cycles = required_cycles
```

**Why the correction works.** The first version accepts a five-cycle minimum path against a four-cycle
deadline and leaves the checker at three cycles. The corrected gate rejects
that configuration; for admitted configurations, the expectation uses the same
derived latency. Stall bounds and transaction metadata remain separate checks.

A larger elastic buffer may preserve ordering while still violating this timing
contract. Its capacity is not evidence that the deadline is met.

---

<a id="sv-pit-036"></a>

### SV-PIT-036: A pipeline lengthens the combinational ready chain

**Condition/symptom:** adding stages fails to improve the expected critical path or
creates a combinational loop after integration.
**Cause:** registering data and valid while retaining a combinational readiness return path.
**Prevention:** [SV-RTL-048](sv-code-standard.md#sv-rtl-048) and the temporal contract
in the [architecture guide](sv-module-architecture.md).
**Detection:** timing and loop reports for the full composition; use an appropriate
buffer structure if readiness must be registered.

**Context.** Module-body alternatives where integration requires no combinational
path from downstream ready to upstream ready. The incorrect recurrence may be
legal in another architecture. The corrected example is a two-entry FIFO cut
with a fixed 32-bit payload, synchronous reset, and no fall-through. It permits
a recovery bubble after a full queue pops; that throughput tradeoff is explicit.

**Counterexample.**

```systemverilog
logic [Stages:0] ready;
assign ready[Stages] = downstream_ready_i;
for (genvar s = 0; s < Stages; s++) begin : gen_ready_chain
  assign ready[s] = !valid_q[s] || ready[s+1];
end
assign upstream_ready_o = ready[0];
```

**Example.**

```systemverilog
logic [31:0] storage_q [0:1];
logic write_ptr_q, read_ptr_q;
logic [1:0] count_q;
logic push_fire, pop_fire;
assign in_ready_o = rst_ni && (count_q < 2'd2);
assign out_valid_o = rst_ni && (count_q != 2'd0);
assign out_payload_o = storage_q[read_ptr_q];
assign push_fire = in_valid_i && in_ready_o;
assign pop_fire = out_valid_o && out_ready_i;

always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    write_ptr_q <= 1'b0;
    read_ptr_q <= 1'b0;
    count_q <= '0;
  end else begin
    if (push_fire) begin
      storage_q[write_ptr_q] <= in_payload_i;
      write_ptr_q <= ~write_ptr_q;
    end
    if (pop_fire) read_ptr_q <= ~read_ptr_q;
    case ({push_fire, pop_fire})
      2'b10: count_q <= count_q + 1'b1;
      2'b01: count_q <= count_q - 1'b1;
      default: ;
    endcase
  end
end
```

**Why the correction works.** The recurrence propagates downstream readiness through every stage. The
corrected upstream readiness depends only on stored occupancy, and two entries
retain accepted payloads without registering ready too late to provide capacity.
Data is ignored while invalid. Timing and loop reports must confirm the result.

A combinational ready chain may be an intentional internal choice. It does not
by itself promise a timing cut or satisfy another protocol's combinational-path rules.

---

<a id="sv-pit-037"></a>

### SV-PIT-037: FIFO boundary cases follow an unintended policy

**Condition/symptom:** full+pop+push loses an input, or empty+push+pop returns an
unexpected value.
**Cause:** leaving simultaneous replacement, fall-through, or flush priority unspecified.
**Prevention:** [SV-RTL-029](sv-code-standard.md#sv-rtl-029) and
[SV-RTL-043](sv-code-standard.md#sv-rtl-043).
**Detection:** simultaneous-event tables and occupancy/conservation invariants,
including depth one.

**Context.** Module-body alternatives for a non-fall-through FIFO whose contract
allows replacing an entry when a full queue accepts a simultaneous pop. An empty
queue never pops in this policy; requests and empty/full are known scalars.

**Counterexample.**

```systemverilog
assign pop_fire = pop_i && !empty;
assign push_fire = push_i && !full; // Incorrectly rejects allowed full replacement.
```

**Example.**

```systemverilog
assign pop_fire = pop_i && !empty;
assign push_fire = push_i && (!full || pop_fire);
// At empty: pop_fire=0, even if push_i=1.
// At full: push_fire is allowed when a pop is accepted at the same edge.
```

**Why the correction works.** A pop from a nonempty full queue creates capacity at the same edge.
Including that accepted pop in push eligibility implements replacement without
admitting an empty pop. The storage and pointer logic must match this policy.

The memory datapath, read-during-write behavior, pointer updates, and flush handling
must implement the same policy, especially for `Depth=1`.

---

<a id="sv-pit-038"></a>

### SV-PIT-038: Memory collisions work only in the behavioral model

**Condition/symptom:** a simultaneous read/write returns old data in simulation and
another result from the real memory macro.
**Cause:** read-first, write-first, no-change, or undefined collision behavior was
never reconciled.
**Prevention:** [SV-RTL-044](sv-code-standard.md#sv-rtl-044).
**Detection:** collisions by port and address plus inference-report or macro-contract
review; adapt or prohibit incompatible conditions.

**Context.** Single-clock memory alternatives for a write-first response contract:
an accepted same-address read/write must return the newly written byte. All
addresses are in range. The corrected bypass assumes the target memory's
collision read has no additional observable side effect or required error
indication; that assumption must be checked against the macro contract.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (write_i) memory[write_addr_i] <= write_data_i;
  if (read_i) read_data_q <= memory[read_addr_i];
end
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (write_i) memory[write_addr_i] <= write_data_i;
  if (read_i) begin
    if (write_i && (read_addr_i == write_addr_i)) begin
      read_data_q <= write_data_i;
    end else begin
      read_data_q <= memory[read_addr_i];
    end
  end
end
```

**Why the correction works.** In the first behavioral process, nonblocking assignments make the read see
pre-edge storage, violating this write-first contract. The explicit bypass selects
the accepted write data on collision. It addresses the returned value; it does not
qualify an arbitrary macro's other collision behavior.

For a read-first contract, use a target mode or adapter that preserves old data;
the write-first bypass above would be inappropriate. A behavioral simulation alone
does not qualify a dual-clock collision window or a macro with different side effects.

---

<a id="sv-pit-039"></a>

### SV-PIT-039: Output reset is mistaken for memory erasure

**Condition/symptom:** a new read after reset retrieves previous content.
**Cause:** only `rd_valid` and `rd_data` are reset while the array retains its bits.
**Prevention:** [SV-RTL-038](sv-code-standard.md#sv-rtl-038),
[SV-RTL-044](sv-code-standard.md#sv-rtl-044), and
[SV-SEC-011](sv-compliance.md#sv-sec-011).
**Detection:** write a pattern, reset, and read it again; distinguish functional
retention, initialization, and secret erasure.

**Context.** Sequential alternatives for a small four-word, eight-bit register bank
implemented as resettable flops. The contract requires contents and read outputs
to be zero after a sampled reset; addresses are two bits. This is not a proposed
reset implementation for an inferred SRAM or a large memory.

**Counterexample.**

```systemverilog
logic [7:0] memory [0:3];
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    read_valid_q <= read_i;
    if (write_i) memory[write_addr_i] <= write_data_i;
    if (read_i) read_data_q <= memory[read_addr_i];
  end
end
```

**Example.**

```systemverilog
logic [7:0] memory [0:3];
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    for (int unsigned word_index = 0; word_index < 4; word_index++) begin
      memory[word_index] <= '0;
    end
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    read_valid_q <= read_i;
    if (write_i) memory[write_addr_i] <= write_data_i;
    if (read_i) read_data_q <= memory[read_addr_i];
  end
end
```

**Why the correction works.** The first reset affects the read interface while old array content remains
readable later. The corrected reset actually clears every element of this small
bank. Larger or macro-backed memories need a compatible scrub mechanism and a
completion protocol before access resumes.

Adding an array reset without target analysis may prevent RAM inference. If erasure
is required, implement and verify a mechanism compatible with the storage technology.

---

<a id="sv-pit-040"></a>

### SV-PIT-040: An interface hides a semantic incompatibility

**Condition/symptom:** types have equal widths but different field meanings, or the
connected clocks/resets differ.
**Cause:** assuming an interface or modport validates its protocol by itself.
**Prevention:** [SV-RTL-007](sv-code-standard.md#sv-rtl-007),
[SV-RTL-013](sv-code-standard.md#sv-rtl-013), and
[SV-RTL-040](sv-code-standard.md#sv-rtl-040).
**Detection:** a shared contract, domain matrix, and integration tests; qualify the
chosen parameterized interface form in the actual tools.

**Context.** Module-body alternatives for a response-format adapter. A request holds
address then data; a response holds data then status. Status zero means accepted
and one means rejected. `address_allowed` is the separately evaluated permission
for this request; rejected responses must expose zero data.

**Counterexample.**

```systemverilog
typedef struct packed {
  logic [7:0] address;
  logic [7:0] data;
} request_t;
typedef struct packed {
  logic [7:0] data;
  logic [7:0] status;
} response_t;
request_t request;
response_t response;
assign response = request; // Equal width silently reinterprets different fields.
```

**Example.**

```systemverilog
typedef struct packed {
  logic [7:0] address;
  logic [7:0] data;
} request_t;
typedef struct packed {
  logic [7:0] data;
  logic [7:0] status;
} response_t;
request_t request;
response_t response;
assign response = '{
  data: address_allowed ? request.data : 8'h00,
  status: address_allowed ? 8'h00 : 8'h01
};
```

**Why the correction works.** Both types have sixteen packed bits, yet the direct assignment maps address
into response data and request data into status. Named field construction
implements the stated semantic mapping; width equality alone cannot do that.

---

## 6. Assertions, formal verification, and oracles

---

<a id="sv-pit-041"></a>

### SV-PIT-041: Reset disables the property that should check reset

**Condition/symptom:** an output remains active during reset while every assertion passes.
**Cause:** aborting the property precisely when its requirement applies.
**Prevention:** [SV-RTL-037](sv-code-standard.md#sv-rtl-037) and
[SV-VER-016](sv-compliance.md#sv-ver-016).
**Detection:** a mutation that violates the reset output, observed by a property that
remains active during reset.

**Context.** Independent checker alternatives. The specified interface masks `valid_o`
to zero during reset, including at sampled edges; the corrected checker also
requires the reset control to be known.

**Counterexample.**

```systemverilog
// Ineffective as evidence of behavior during reset:
ap_reset: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  !rst_ni |-> !valid_o
);
```

**Example.**

```systemverilog
ap_reset_known: assert property (@(posedge clk_i) !$isunknown(rst_ni));
ap_reset_masks_valid: assert property (
  @(posedge clk_i) !rst_ni |-> (valid_o === 1'b0)
);
```

**Why the correction works.** The first property disables every attempt precisely when its antecedent
can hold. The corrected reset property is active during reset and observes the
public signal, while the independent reset-knownness check diagnoses X/Z.

This checks clock samples. It does not prove recovery/removal timing or absence of
glitches between edges.

---

<a id="sv-pit-042"></a>

### SV-PIT-042: An implication passes because it never starts

**Condition/symptom:** `request |-> response` passes although no request is exercised
or reachable in the harness.
**Cause:** confusing logical implication with scenario coverage.
**Prevention:** [SV-RTL-050](sv-code-standard.md#sv-rtl-050) and
[SV-FV-003](test/sv-tests-formal.md#sv-fv-003).
**Detection:** cover the antecedent and relevant path, review constraints, and drive
the initiating event in simulation.

**Context.** Checker alternatives for a channel that promises a response one sample
after an accepted request. The harness must actually permit requests; a coverage
task reaching each required cover is a separate acceptance gate.

**Counterexample.**

```systemverilog
ap_response: assert property (
  @(posedge clk_i) disable iff (!rst_ni) request_fire |=> response_valid
);
```

**Example.**

```systemverilog
ap_response: assert property (
  @(posedge clk_i) disable iff (!rst_ni) request_fire |=> response_valid
);
cp_request_reachable: cover property (
  @(posedge clk_i) rst_ni && request_fire
);
cp_response_path: cover property (
  @(posedge clk_i) disable iff (!rst_ni) request_fire ##1 response_valid
);
```

**Why the correction works.** The single implication can pass without any accepted request. The added
reachability goals expose that empty proof domain and demonstrate a request and
response trace. Declaring cover statements is insufficient: missing or unreachable
required witnesses must fail the campaign gate.

A cover witness establishes reachability of that path, not universal correctness.

---

<a id="sv-pit-043"></a>

### SV-PIT-043: The harness assumes the property it should prove

**Condition/symptom:** a mutation that breaks the DUT produces no counterexample.
**Cause:** constraining DUT outputs or internal state by an assumption equivalent
to the requirement.
**Prevention:** [SV-RTL-050](sv-code-standard.md#sv-rtl-050),
[SV-FV-002](test/sv-tests-formal.md#sv-fv-002), and
[SV-SEC-025](sv-compliance.md#sv-sec-025).
**Detection:** independent assumption review, covers, and deliberate removal of a
protection to confirm detection.

**Context.** Independent formal checker alternatives for the DUT's occupancy bound.
Any environment assumptions must come from the real input contract, not from
the desired internal-state conclusion.

**Counterexample.**

```systemverilog
// Circular evidence: the conclusion is already an assumption.
assume property (@(posedge clk_i) occupancy_q <= Depth);
assert property (@(posedge clk_i) occupancy_q <= Depth);
```

**Example.**

```systemverilog
assert property (@(posedge clk_i) occupancy_q <= Depth);
cover property (@(posedge clk_i) occupancy_q == Depth);
```

**Why the correction works.** Assuming the bound prevents the engine from exploring a violation of the
very property it must establish. Removing that circular assumption restores the
obligation; the cover separately checks that the capacity boundary is reachable.

The harness still must specify initial state, reset, and permitted inputs. Legitimate
environment assumptions remain when the contract justifies them.

---

<a id="sv-pit-044"></a>

### SV-PIT-044: Past-value sampling uses invalid history

**Condition/symptom:** an initial or post-reset check fails spuriously, or a comparison
depends on a tool-selected initial value.
**Cause:** not distinguishing the first sample from cycles with usable history.
**Prevention:** [SV-RTL-037](sv-code-standard.md#sv-rtl-037) and
[SV-VER-017](sv-compliance.md#sv-ver-017).
**Detection:** review the first sample, guard history according to the reset contract,
and exercise intermediate resets.

**Context.** Checker-local history alternatives. The DUT samples `data_i` when `load_i`
is high and reset is deasserted. The corrected initializer is verification
bookkeeping, not an initializer of the DUT; asynchronous clearing records reset
pulses occurring between sampled clock edges.

**Counterexample.**

```systemverilog
ap_loaded_value: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  $past(load_i) |-> data_q == $past(data_i)
);
```

**Example.**

```systemverilog
logic past_valid_q = 1'b0;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) past_valid_q <= 1'b0;
  else past_valid_q <= 1'b1;
end
ap_loaded_value: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  past_valid_q && $past(load_i) |-> data_q == $past(data_i)
);
```

**Why the correction works.** The first property may consult nonexistent or pre-reset history. The
corrected marker permits the comparison only after a valid sample in the current
reset epoch, preserving the relationship to the DUT's previous load event.

A longer `$past(..., N)` requires enough valid history for all N samples.
For `$past(data, N, enable)`, those are N prior clock samples with a true
sampled `enable`; an elapsed-cycle counter can become valid too early when
enable is sparse. Reset invalidation and eligible-sample counting must agree
with the monitored history domain. Exercise sparse enables, a check before
the Nth eligible historical sample, and reset between eligible samples. See
[the authored gated-history explanation][ref-the-authored-gated-history-explanation].

---

<a id="sv-pit-045"></a>

### SV-PIT-045: Progress depends on cooperation the environment does not provide

**Condition/symptom:** a proof needs the consumer to become ready or an adversarial
agent to return a credit.
**Cause:** a fairness assumption stronger than the real environment.
**Prevention:** [SV-RTL-042](sv-code-standard.md#sv-rtl-042),
[SV-FV-005](test/sv-tests-formal.md#sv-fv-005), and
[SV-SEC-022](sv-compliance.md#sv-sec-022).
**Detection:** separate safety from liveness; state response bounds and test unbounded
stall or timeout as applicable.

**Context.** Alternatives for a one-entry producer whose consumer may stall forever.
No environment contract promises a ready deadline. The corrected module-body
fragment retains the offer, accepts no replacement while occupied, and raises
a sticky local timeout after eight stalled samples. A timeout is a diagnostic;
it does not cancel the transport offer or promise eventual delivery.

**Counterexample.**

```systemverilog
// Unsupported environment promise: excludes an allowed permanent stall.
assume property (@(posedge clk_i) disable iff (!rst_ni)
  out_valid_o |-> ##[0:7] out_ready_i);
assert property (@(posedge clk_i) disable iff (!rst_ni)
  out_valid_o |-> ##[0:7] (out_valid_o && out_ready_i));
```

**Example.**

```systemverilog
logic pending_q, timeout_q;
logic [31:0] payload_q;
logic [2:0] waited_q;
logic input_fire, output_fire;
assign in_ready_o = rst_ni && !pending_q;
assign out_valid_o = rst_ni && pending_q;
assign out_payload_o = payload_q;
assign local_timeout_o = timeout_q;
assign input_fire = in_valid_i && in_ready_o;
assign output_fire = out_valid_o && out_ready_i;

always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    pending_q <= 1'b0;
    payload_q <= '0;
    waited_q <= '0;
    timeout_q <= 1'b0;
  end else if (input_fire) begin
    pending_q <= 1'b1;
    payload_q <= in_payload_i;
    waited_q <= '0;
    timeout_q <= 1'b0;
  end else if (output_fire) begin
    pending_q <= 1'b0;
    waited_q <= '0;
  end else if (pending_q && !out_ready_i) begin
    if (waited_q == 3'd7) timeout_q <= 1'b1;
    else waited_q <= waited_q + 1'b1;
  end
end

ap_offer_survives_stall: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  out_valid_o && !out_ready_i |=> out_valid_o && $stable(out_payload_o));
```

**Why the correction works.** The first proof manufactures a readiness guarantee absent from integration.
The corrected behavior remains safe under an indefinite stall and provides
bounded local reporting without dropping the pending item. Eventual delivery
still requires real cooperation; a local timeout cannot create it.

---

## 7. Security and interpretation of results

---

<a id="sv-pit-046"></a>

### SV-PIT-046: The error response arrives after the protected effect

**Condition/symptom:** a rejected transaction has already written memory or exposed data.
**Cause:** authorization arrives too late or belongs to another pipelined request.
**Prevention:** [SV-RTL-046](sv-code-standard.md#sv-rtl-046) and
[SV-SEC-004](sv-compliance.md#sv-sec-004).
**Detection:** assert at the commit point, not only at the response; include stalls,
late errors, and privilege changes with pending operations.

**Context.** Module-body alternatives at a memory commit point. Authorization and
error metadata belong to the same retained transaction as `commit_valid`; downstream
readiness and reset determine whether an effect can occur.

**Counterexample.**

```systemverilog
assign memory_write_enable = rst_ni && commit_valid && commit_ready;
assign response_error = commit_valid && (!commit_authorized || commit_error);
// Reporting an error does not undo the write already enabled above.
```

**Example.**

```systemverilog
assign memory_write_enable = rst_ni && commit_valid && commit_ready &&
                             commit_authorized && !commit_error;
ap_no_unauthorized_write: assert property (
  @(posedge clk_i)
  memory_write_enable |-> commit_authorized && !commit_error
);
```

**Why the correction works.** The first version rejects the response while still performing the protected
effect. The corrected enable incorporates the transaction's permission and error
decision at the actual write point; its assertion observes that same enable.

The checker must observe the signal that reaches the memory. Checking an unrelated
response error bit would not establish absence of a write.

---

<a id="sv-pit-047"></a>

### SV-PIT-047: Debug is open before firmware closes it

**Condition/symptom:** the system appears protected after boot but grants access in an
initial or maintenance state.
**Cause:** an incomplete lifecycle policy or a lock bypass through debug/reset.
**Prevention:** [SV-RTL-038](sv-code-standard.md#sv-rtl-038),
[SV-SEC-008](sv-compliance.md#sv-sec-008), and
[SV-SEC-009](sv-compliance.md#sv-sec-009).
**Detection:** a state-by-capability table and tests from the first accessible instant,
including DFT paths.

**Context.** Sequential capability-state alternatives in a synchronous domain.
The authentication grant comes from a separately verified policy mechanism.
Reset and revocation must deny access immediately at the public enable.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) debug_authorized_q <= 1'b1;
  else if (firmware_lock_i) debug_authorized_q <= 1'b0;
end
assign debug_memory_enable = rst_ni && debug_authorized_q;
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni || revoke_i) debug_authorized_q <= 1'b0;
  else if (authentication_grant_i) debug_authorized_q <= 1'b1;
end
assign debug_memory_enable = rst_ni && !revoke_i &&
                             lifecycle_allows_debug && debug_authorized_q;
```

**Why the correction works.** The first policy exposes a boot window before firmware closes access.
The corrected reset default is denied, and lifecycle plus live revocation gate
the effect even before the next state update. Authentication does not override
lifecycle restrictions or imply permission for every other debug capability.

Lifecycle decoding, boot accessibility before the first clock, partial resets, and
all other debug capabilities need their own implementation checks.

---

<a id="sv-pit-048"></a>

### SV-PIT-048: Hiding an output is called zeroization

**Condition/symptom:** an output shows zero but a later path retrieves the secret.
**Cause:** invalidating or masking only the view while leaving accessible copies.
**Prevention:** [SV-RTL-038](sv-code-standard.md#sv-rtl-038) and
[SV-SEC-011](sv-compliance.md#sv-sec-011).
**Detection:** inventory all copies and check after ownership changes; assess physical
remanence separately.

**Context.** Sequential alternatives for the sole 128-bit key register in this
narrow example. A sampled wipe must clear the key and validity, with priority
over a simultaneous key load. The public output masks invalid data.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni || wipe_fire) key_valid_q <= 1'b0;
  else if (key_load_i) key_valid_q <= 1'b1;
  if (rst_ni && key_load_i) key_q <= key_i;
end
assign key_o = key_valid_q ? key_q : '0;
```

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni || wipe_fire) begin
    key_q <= '0;
    key_valid_q <= 1'b0;
  end else if (key_load_i) begin
    key_q <= key_i;
    key_valid_q <= 1'b1;
  end
end
assign key_o = key_valid_q ? key_q : '0;
```

**Why the correction works.** Masking or clearing validity leaves the first register's stored secret
intact; a simultaneous load can even replace it during wipe. The corrected
owner actually clears the storage and gives wipe priority over load.

Copies in FIFOs, memories, pipelines, and derived state remain separate obligations.
Wipe completion must cover all required copies and temporal priorities. Clearing this
digital register does not by itself establish resistance to physical remanence.

---

<a id="sv-pit-049"></a>

### SV-PIT-049: Constant latency is claimed as resistance to every side channel

**Condition/symptom:** cycle count is constant but switching activity, power, or
emissions depend on secrets.
**Cause:** extending a digital property to unmodeled physical phenomena.
**Prevention:** [SV-RTL-048](sv-code-standard.md#sv-rtl-048),
[SV-SEC-017](sv-compliance.md#sv-sec-017), and
[SV-SEC-018](sv-compliance.md#sv-sec-018).
**Detection:** compare the digital observations defined by policy and perform the
physical evaluation required by the threat model.

**Context.** Python assessment-gate alternatives using actual, separately generated
result records. The timing result concerns completion at the fourth sample
after a request, with no earlier completion, under a stated request/reset
contract. It does not model power or electromagnetic observations. These
snippets are illustrative reporting logic, not completed assessment results.

**Counterexample.**

```python
if timing_result["status"] == "PASS":
    release_claim = "Resistant to all side channels"
```

**Example.**

```python
claims = [{
    "scope": "four_cycle_completion_under_documented_request_reset_contract",
    "status": timing_result["status"],
    "artifact": timing_result["artifact"],
}]
required_assessments = {
    "digital_public_observations", "power_leakage", "electromagnetic_leakage"
}
for name in sorted(required_assessments):
    evidence = side_channel_results.get(name)
    if evidence is None or evidence["status"] != "PASS":
        raise RuntimeError(f"Required assessment incomplete: {name}")
    if evidence["threat_model_revision"] != approved_threat_model_revision:
        raise RuntimeError(f"Wrong assessment scope: {name}")
# Any release claim is limited to the approved models, measurements, and criteria.
release_claim = approved_threat_model_scope
```

**Why the correction works.** The first gate extends one digital timing property to phenomena absent
from that model. The corrected gate records the narrow claim and requires
independent evidence for the other observations named by the threat model.
It does not implement countermeasures or claim universal side-channel immunity.

A four-cycle assertion also needs the correct sampling relationship: three
subsequent samples without done, then done on the fourth. Overlapping requests,
unsolicited completions, and secret-dependent public backpressure require their own
properties if the interface permits them. Physical evaluation remains separate.

---

<a id="sv-pit-050"></a>

### SV-PIT-050: A bounded result becomes a general guarantee

**Condition/symptom:** one hundred cycles, three seeds, or one configuration passes
and the report claims correctness of the entire IP.
**Cause:** omitting temporal, parameter, or physical bounds from the evidence.
**Prevention:** [SV-RTL-022](sv-code-standard.md#sv-rtl-022),
[SV-RTL-050](sv-code-standard.md#sv-rtl-050), and
[SV-FV-004](test/sv-tests-formal.md#sv-fv-004).
**Detection:** report by configuration, assumption, and property; distinguish proof,
bounded search, inconclusive, and not run.

**Context.** Python result-classification alternatives. A reviewed adapter supplies
the completed task's actual mode, status, depth, and scope (configuration,
harness revision, assumptions, and property IDs). Missing or unrecognized
metadata must not become a proof claim.

**Counterexample.**

```python
def classify(mode, status, depth, scope):
    return {"result": "PROVED" if status == "PASS" else status, "scope": scope}
```

**Example.**

```python
def classify(mode, status, depth, scope):
    if mode not in {"bmc", "prove", "cover"}:
        raise ValueError("Unrecognized formal task mode")
    if status not in {"PASS", "FAIL", "UNKNOWN", "TIMEOUT", "NOT_RUN"}:
        raise ValueError("Unrecognized formal task status")
    if not scope:
        raise ValueError("Missing configuration/harness/assumption scope")
    if status != "PASS":
        return {"result": status, "scope": scope}
    if mode == "bmc":
        if type(depth) is not int or depth < 1:
            raise ValueError("Missing bounded-search depth")
        return {"result": "BOUNDED_PASS", "depth": depth, "scope": scope}
    if mode == "cover":
        return {"result": "COVER_REACHED", "scope": scope}
    return {"result": "PROVED_UNDER_RECORDED_ASSUMPTIONS", "scope": scope}
```

**Why the correction works.** The first classifier discards the task semantics. The corrected classifier
keeps a successful 20-step BMC bounded, distinguishes a reached cover from a
proof, and preserves inconclusive and unexecuted statuses. Even an unbounded
logical proof retains its model and assumptions.

A complete SBY task also needs its script/files sections, selected engines, and
identified harness. This illustrative classifier has no executed proof result associated
with it and cannot validate a tool-result parser that supplied incorrect metadata.

---

<a id="sv-pit-051"></a>

### SV-PIT-051: The first byte is authorized but the last is not

**Condition/symptom:** a burst crosses a protected region or address-plus-length wraps.
**Cause:** checking only the starting address or computing the endpoint at insufficient width.
**Prevention:** [SV-RTL-016](sv-code-standard.md#sv-rtl-016),
[SV-RTL-046](sv-code-standard.md#sv-rtl-046), and
[SV-SEC-006](sv-compliance.md#sv-sec-006).
**Detection:** carry, last permitted byte, first prohibited byte, aliases, and overlapping
regions; classify the particular cause.

**Context.** Module-body alternatives for inclusive region endpoints. Addresses
and region bounds are unsigned 32-bit values; request length is an unsigned
16-bit byte count. This contract rejects zero-length requests.

**Counterexample.**

```systemverilog
assign range_allowed = (request_addr_i >= region_low_i) &&
                       (request_addr_i <= region_high_i);
// The final byte and address overflow are never checked.
```

**Example.**

```systemverilog
logic [32:0] last_addr_ext;
assign last_addr_ext = {1'b0, request_addr_i} +
                       {17'b0, request_bytes_i} - 33'd1;
assign range_allowed = (request_bytes_i != 16'd0) && !last_addr_ext[32] &&
                       (request_addr_i >= region_low_i) &&
                       (last_addr_ext[31:0] <= region_high_i);
```

**Why the correction works.** Authorizing the first byte permits a burst to cross the end of the region.
The corrected 33-bit endpoint calculation checks the last byte, rejects carry
beyond the address space, and handles zero length before treating the range as
authorized.

This checks one interval. Region precedence, remapping, alignment, and authorization
attributes remain part of the complete access-control design.

---

<a id="sv-pit-052"></a>

### SV-PIT-052: A stimulus PRNG becomes a source of secrets

**Condition/symptom:** an LFSR or counter is reused for production keys or challenges.
**Cause:** confusing varied stimulus with cryptographic unpredictability.
**Prevention:** [SV-RTL-002](sv-code-standard.md#sv-rtl-002) and
[SV-SEC-021](sv-compliance.md#sv-sec-021).
**Detection:** review entropy/DRBG construction and source failures; statistical tests
alone do not establish cryptographic security.

**Context.** Module-body alternatives for obtaining a production 128-bit key.
The incorrect example expands a predictable 32-bit test PRNG state. The
corrected example consumes full-width output from a separately qualified,
correctly seeded cryptographic DRBG interface; it does not implement that DRBG.
This provisions one key per reset/revocation epoch; the prior key must be
revoked before another provisioning request. The requester holds `key_request_i`
until a valid key is produced. Health,
revocation, and authentication policy are known, trusted control inputs.

**Counterexample.**

```systemverilog
function automatic logic [31:0] next_stimulus(input logic [31:0] state);
  logic [31:0] value;
  value = state ^ (state << 13);
  value = value ^ (value >> 17);
  return value ^ (value << 5);
endfunction : next_stimulus
// Do not drive production key material from this predictable state transition.
always_ff @(posedge clk_i) begin
  if (!rst_ni) prng_q <= 32'h00000001; // Public deterministic seed.
  else if (key_request_i) begin
    prng_q <= next_stimulus(prng_q);
    key_q <= {4{next_stimulus(prng_q)}};
  end
end
```

**Example.**

```systemverilog
assign drbg_ready_o = rst_ni && !revoke_i && drbg_health_ok_i &&
                      key_request_i && !key_valid_q;
assign key_valid_o = rst_ni && !revoke_i && drbg_health_ok_i && key_valid_q;
assign key_o = key_valid_o ? key_q : '0;

always_ff @(posedge clk_i) begin
  if (!rst_ni || revoke_i || !drbg_health_ok_i) begin
    key_q <= '0;
    key_valid_q <= 1'b0;
  end else if (drbg_valid_i && drbg_ready_o) begin
    key_q <= drbg_key_i;
    key_valid_q <= 1'b1;
  end
end
```

**Why the correction works.** Repeating a PRNG word does not create 128 bits of unpredictability. The
corrected consumer accepts only an actual handshake from the qualified source,
denies use while health is invalid or authorization is revoked, and clears its
local copy. Entropy quality, reseeding, security strength, and source-failure
handling must be established for the source itself; varied stimulus is not
substitute evidence.

---

<a id="sv-pit-053"></a>

### SV-PIT-053: Assertions exist in the source but not in execution

**Condition/symptom:** a known defect does not fail even though the property looks correct.
**Cause:** build options, macros, file selection, or unsupported features remove the check.
**Prevention:** [SV-RTL-001](sv-code-standard.md#sv-rtl-001),
[SV-RTL-050](sv-code-standard.md#sv-rtl-050), and
[SV-VER-020](sv-compliance.md#sv-ver-020).
**Detection:** a deliberate checker failure must produce an error exit in its gate;
inspect logs and the property inventory.

**Context.** Python harness-qualification alternatives for an isolated intentionally
failing assertion fixture. A zero-exit run with assertions omitted is not a
qualification success. The corrected fragment builds its own fixture with an
expected marker and requires that marker plus a failing execution status.
Commands are examples for a qualified Verilator profile, not claimed executions.

**Counterexample.**

```python
import subprocess
subprocess.run([
    "verilator", "--binary", "--timing", "--top-module", "tb_assertion_negative",
    "--Mdir", "build_negative", "-o", "Vnegative", "tb_assertion_negative.sv",
], check=True)  # Assertion enabling was omitted.
subprocess.run(["build_negative/Vnegative"], check=True)
qualified = True  # A clean exit did not demonstrate checker activation.
```

**Example.**

```python
from pathlib import Path
import subprocess

marker = "EXPECTED_ASSERTION_ACTIVATION_FAILURE"
Path("tb_assertion_negative.sv").write_text("""
module tb_assertion_negative;
  initial begin
    assert (1'b0) else $fatal(1, "EXPECTED_ASSERTION_ACTIVATION_FAILURE");
    $finish;
  end
endmodule
""")
subprocess.run([
    "verilator", "--binary", "--timing", "--assert",
    "--top-module", "tb_assertion_negative",
    "--Mdir", "build_negative", "-o", "Vnegative", "tb_assertion_negative.sv",
], check=True)
run = subprocess.run(["build_negative/Vnegative"], text=True, capture_output=True)
if run.returncode == 0 or marker not in run.stdout + run.stderr:
    raise RuntimeError("Expected assertion failure was not observed")
qualified = True
```

**Why the correction works.** The corrected gate distinguishes the intentional assertion failure from
successful execution, compilation errors, missing executables, and unrelated
crashes. A separate positive control and actual property inventory are still
needed; this single fixture qualifies only the checker path it exercises.

The negative fixture belongs in an isolated qualification gate. It must not enter
a normal product regression as an ignored error; a missing expected diagnostic or a
passing process must fail its outer test.

---

<a id="sv-pit-054"></a>

### SV-PIT-054: The oracle reproduces the DUT's error

**Condition/symptom:** the DUT and scoreboard agree while both violate the specification.
**Cause:** copying the same algorithm, lookup table, or intermediate width into both sides.
**Prevention:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019),
[SV-RTL-050](sv-code-standard.md#sv-rtl-050), and
[SV-VER-006](sv-compliance.md#sv-ver-006).
**Detection:** independent vectors, algebraic properties, a differently formulated
reference, and mutations that alter the expected result.

**Context.** Python reference-model alternatives for an unsigned eight-bit saturating
adder. Inputs must be integers from 0 to 255; expected output is min(a+b,255).

**Counterexample.**

```python
def expected_sum(a, b):
    truncated_sum = (a + b) & 0xff  # Repeats the DUT's faulty narrow intermediate.
    return min(truncated_sum, 255)
```

**Example.**

```python
def saturating_add8(a: int, b: int) -> int:
    if type(a) is not int or type(b) is not int:
        raise ValueError("Operands must be integers")
    if not (0 <= a <= 255 and 0 <= b <= 255):
        raise ValueError("Operands must fit in unsigned eight-bit values")
    return min(a + b, 255)

assert saturating_add8(255, 1) == 255
assert saturating_add8(0, 0) == 0
```

**Why the correction works.** The first oracle discards carry before applying saturation, so it agrees
with a wrapped DUT at the wrong value. The corrected oracle uses unbounded
arithmetic before applying the output contract and should be checked against
independent boundary vectors such as 255 + 1.

---

## Additional cases: inference, constraints, and observability

The following scenarios connect language and implementation rules to diagnostic
contracts. Debug scenarios are engineering generalizations; they do not automatically
attribute every symptom to the repository used as a case study.

---

<a id="sv-pit-055"></a>

### SV-PIT-055: Variable initialization is mistaken for continuous assignment

**Condition/symptom:** an output computed in a declaration retains its initial value
although the inputs change after time zero.
**Cause:** treating a static variable initializer as an `assign`; an automatic
variable initializes when its lifetime begins, not continuously.
**Prevention:** [SV-RTL-052](sv-code-standard.md#sv-rtl-052) and
[SV-RTL-024](sv-code-standard.md#sv-rtl-024).
**Detection:** initializer review, semantic lint, and input changes after initialization.
FPGA power-up support does not establish combinational updates or local reset behavior.

**Context.** Module-scope alternatives with one-bit inputs. The required signal
tracks the current AND of `enable_i` and `data_i` throughout simulation.

**Counterexample.**

```systemverilog
logic selected_once = enable_i & data_i; // One-time variable initialization.
```

**Example.**

```systemverilog
logic selected;
assign selected = enable_i & data_i;
```

**Why the correction works.** The static variable initializer executes once rather than continuously.
An explicit continuous assignment updates when either operand changes and
matches the combinational contract.

A net declaration such as `wire logic selected_net = enable_i & data_i` instead
declares a continuous net assignment. Similar spelling does not make the two forms
interchangeable. Initializing an automatic local in a pure function may legitimately
compute a value per call; that is a different lifetime and context.

---

<a id="sv-pit-056"></a>

### SV-PIT-056: A logical operator replaces mask intersection or reduction

**Condition/symptom:** control reports a match between masks whose set bits are in
different positions, or the result width differs from the intended width.
**Cause:** confusing Boolean conversion of vectors with bitwise operations and reductions.
`&&` checks whether both operands are nonzero; it does not find shared set positions.
**Prevention:** [SV-RTL-053](sv-code-standard.md#sv-rtl-053),
[SV-RTL-011](sv-code-standard.md#sv-rtl-011), and
[SV-RTL-033](sv-code-standard.md#sv-rtl-033).
**Detection:** disjoint/asymmetric masks, zero, all bits set, and four-state campaigns
when X/Z are relevant. Width lint alone does not detect the semantic error.

**Context.** Module-body alternatives for testing whether two four-bit masks share
any asserted position. The output is a one-bit predicate.

**Counterexample.**

```systemverilog
assign has_match = request_mask && grant_mask;
```

**Example.**

```systemverilog
assign has_match = |(request_mask & grant_mask);
```

**Why the correction works.** For masks 0001 and 0010, both vectors are nonzero, so logical AND reports
true. Their bitwise intersection is zero, so reducing that intersection reports
the required false result. Four-state propagation still needs its own review.

Replacing replicated-mask muxes with `?:`, or the reverse, also requires an X/Z
propagation review. Equivalence over 0/1 does not establish four-state equivalence.

---

<a id="sv-pit-057"></a>

### SV-PIT-057: A broad exception disables a required CDC constraint

**Condition/symptom:** the constraint file contains a crossing delay bound but the
effective report excludes the same paths from that analysis.
**Cause:** ignoring precedence and scope. In the documented Vivado flow, overlapping
`set_clock_groups` or `set_false_path` can override a required
`set_max_delay -datapath_only` constraint.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040),
[SV-RTL-047](sv-code-standard.md#sv-rtl-047), and
[SV-ARC-021](sv-module-architecture.md#sv-arc-021).
**Detection:** inspect effective paths/endpoints after loading all constraint files;
check empty collections, overlaps, methodology reports, and timing results. Lint or
protocol proof does not validate the resulting physical constraint.

**Context.** Alternative Vivado constraint fragments for a reviewed bundled-data
crossing. The example hierarchy contains exactly 32 source payload flops, 32
destination capture flops, and one request synchronizer first-stage D pin.
The 4 ns bound is illustrative and must be derived from the real settling
contract. Other crossings need their own reviewed constraints.

**Counterexample.**

```tcl
set source_clock [get_clocks source_clk]
set destination_clock [get_clocks destination_clk]
set_max_delay -datapath_only 4.0 -from $source_clock -to $destination_clock
# Fault: this broad exception can neutralize the required maximum-delay check.
set_clock_groups -asynchronous -group $source_clock -group $destination_clock
```

**Example.**

```tcl
set payload_from [get_cells u_cdc/src_payload_reg*]
set payload_to [get_cells u_cdc/dst_payload_reg*]
set request_first_d [get_pins u_cdc/req_sync_first_reg/D]
if {[llength $payload_from] != 32 || [llength $payload_to] != 32} {
  error "Unexpected payload constraint endpoints"
}
if {[llength $request_first_d] != 1} {
  error "Request synchronizer endpoint is missing or ambiguous"
}
set_max_delay -datapath_only 4.0 -from $payload_from -to $payload_to
# Scope the control exception to the asynchronous first-stage input only.
set_false_path -to $request_first_d
# No overlapping clock-group or false-path exception may suppress payload timing.
report_exceptions -coverage
report_timing -from $payload_from -to $payload_to -max_paths 5
```

**Why the correction works.** The broad clock-group exception in the first version can override the
intended payload bound. The corrected scope separates control synchronization
from bounded payload propagation, rejects empty/wrong endpoint collections, and
inspects effective exceptions and paths after all constraints are loaded.

The correction is a reviewed exception scope that leaves the intended CDC bound
effective, verified in reports; blindly deleting all exceptions is not the remedy.
See [AMD UG949, Clock Exceptions Precedence Over
`set_max_delay`][ref-amd-ug949-clock-exceptions-precedence-over-set-max-d].
Other tools require their own precedence analysis.

---

<a id="sv-pit-058"></a>

### SV-PIT-058: A memory attribute relaxes a collision the design depends on

**Condition/symptom:** inferred memory uses the intended resource but simultaneous
read/write behavior differs from the consumer's expectation.
**Cause:** treating `ramstyle="no_rw_check"` as only an area hint. In Quartus, it
allows the tool to choose read-during-write behavior instead of preserving the HDL's behavior.
**Prevention:** [SV-RTL-044](sv-code-standard.md#sv-rtl-044),
[SV-RTL-054](sv-code-standard.md#sv-rtl-054), and
[SV-ARC-018](sv-module-architecture.md#sv-arc-018).
**Detection:** compare inferred modes with RTL and implementation models. If collision
is prohibited, establish its exclusion in the real environment; if its result is
unused, establish nonobservability. Assuming away an allowed collision is not validation.

**Context.** Single-clock memory alternatives with eight-bit data and four-bit,
in-range addresses. Writes may proceed immediately; reads use valid/ready and
may wait when they collide with a write. Each accepted read produces a one-cycle
response that the consumer always accepts. The Quartus attribute is permitted
only after accepted same-address collisions are excluded by real hardware.

**Counterexample.**

```systemverilog
(* ramstyle = "no_rw_check" *) logic [7:0] memory [0:15];
assign write_ready_o = rst_ni;
assign read_ready_o = rst_ni;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    if (write_valid_i) memory[write_addr_i] <= write_data_i;
    read_valid_q <= read_valid_i;
    if (read_valid_i) read_data_q <= memory[read_addr_i];
  end
end
```

**Example.**

```systemverilog
(* ramstyle = "no_rw_check" *) logic [7:0] memory [0:15];
logic write_fire, read_fire;
assign write_ready_o = rst_ni;
assign write_fire = write_valid_i && write_ready_o;
assign read_ready_o = rst_ni &&
                      !(write_fire && (read_addr_i == write_addr_i));
assign read_fire = read_valid_i && read_ready_o;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    if (write_fire) memory[write_addr_i] <= write_data_i;
    read_valid_q <= read_fire;
    if (read_fire) read_data_q <= memory[read_addr_i];
  end
end
ap_no_accepted_collision: assert property (@(posedge clk_i)
  !(read_fire && write_fire && (read_addr_i == write_addr_i)));
```

**Why the correction works.** The first interface accepts a collision while the attribute permits the
tool to relax its returned-data behavior. The corrected arbiter postpones the
read, so it is accepted only after the conflicting write and reads the updated
storage then. The requester must retain address/valid while stalled; assuming
collisions away without this real contract would not provide the same guarantee.

Removing or adding a target attribute is a contract change to review, not just
an area adjustment. Check inferred modes and future read effects. Dual-clock macros
require their specified collision windows. Source:
[Altera, Check Read-During-Write Behavior][ref-altera-check-read-during-write-behavior].

---

<a id="sv-pit-059"></a>

### SV-PIT-059: Fields from different epochs form a false snapshot

**Condition/symptom:** a host or scoreboard associates the current PC with an earlier
opcode, or an old sticky cause with a new operation.
**Cause:** combining stages, events, or reads without capture identity. Sampling fields
at the same edge does not guarantee that they represent the same instruction.
**Prevention:** [SV-ARC-032](sv-module-architecture.md#sv-arc-032),
[SV-ARC-034](sv-module-architecture.md#sv-arc-034), and
[SV-DOC-006](sv-documentation.md#sv-doc-006).
**Detection:** producer changes between reads, reset and epoch wrap, and checks of
operation identity alongside fields. Live telemetry can be valid without being an atomic snapshot.

**Context.** Module-body alternatives for a host-readable retirement snapshot.
The retire PC, opcode, and tag are guaranteed to describe the same completed
instruction when `retire_valid_i` is high. A capture requester holds `capture_i`
until `capture_ready_o`; the host reads only a valid snapshot and releases it
after all field reads. Release has priority and prevents same-cycle capture.

**Counterexample.**

```systemverilog
typedef struct packed {
  logic [15:0] tag;
  logic [11:0] pc;
  logic [15:0] opcode;
} snapshot_t;
snapshot_t snapshot_q;
always_ff @(posedge clk_i) begin
  if (capture_i) begin
    snapshot_q <= '{tag: retire_tag_i, pc: decode_pc_i, opcode: retire_opcode_i};
  end
end
assign snapshot_o = snapshot_q; // May change between separate host field reads.
```

**Example.**

```systemverilog
typedef struct packed {
  logic [15:0] tag;
  logic [11:0] pc;
  logic [15:0] opcode;
} snapshot_t;
snapshot_t snapshot_q;
logic snapshot_valid_q;
assign capture_ready_o = rst_ni && !release_i && !snapshot_valid_q && retire_valid_i;
assign snapshot_valid_o = rst_ni && snapshot_valid_q;
assign snapshot_o = snapshot_valid_o ? snapshot_q : '0;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    snapshot_q <= '0;
    snapshot_valid_q <= 1'b0;
  end else if (release_i) begin
    snapshot_valid_q <= 1'b0;
  end else if (capture_i && capture_ready_o) begin
    snapshot_q <= '{tag: retire_tag_i, pc: retire_pc_i, opcode: retire_opcode_i};
    snapshot_valid_q <= 1'b1;
  end
end
```

**Why the correction works.** The first capture combines decode and retirement epochs and can overwrite
the record between host reads. The corrected capture uses already aligned
retirement fields, supplies identity/validity, and freezes the complete record
until release. Sampling unrelated fields at one edge would still be wrong.

Reset invalidates any interrupted host read; the host restarts the snapshot
transaction. Tag wrap, ownership changes, CDC to the host, and software-visible field
encoding require the additional rules promised by the full snapshot contract.

---

<a id="sv-pit-060"></a>

### SV-PIT-060: A trace register is mistaken for guaranteed delivery

**Condition/symptom:** the consumer loses back-to-back events or counts a retained
payload again while valid is low.
**Cause:** confusing local capture with host consumption and omitting capacity,
loss policy, or event qualification. A register without ready is not a queue for a slower consumer.
**Prevention:** [SV-ARC-031](sv-module-architecture.md#sv-arc-031),
[SV-ARC-033](sv-module-architecture.md#sv-arc-033), and
[SV-VER-007](sv-compliance.md#sv-ver-007).
**Detection:** consecutive events, consumer pauses, saturation, reset, and produced/
delivered/discarded accounting. For passive observation claims, compare functional
observables with capture enabled and disabled, without invasive commands.

**Context.** Module-body alternatives for passive trace capture. Input `trace_valid_i`
is a one-cycle event, not a backpressured producer offer; payloads have 32 bits.
A one-entry output queue retains a stalled event, drops a new event when full,
and records any loss in a sticky flag. Capture must not stall the functional core.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) trace_valid_q <= 1'b0;
  else begin
    trace_valid_q <= trace_valid_i;
    if (trace_valid_i) trace_payload_q <= trace_payload_i;
  end
end
assign trace_valid_o = rst_ni && trace_valid_q;
assign trace_payload_o = trace_payload_q; // A stalled old event can be overwritten.
```

**Example.**

```systemverilog
logic [31:0] trace_payload_q;
logic trace_valid_q, trace_loss_q, slot_available, trace_drop;
assign slot_available = !trace_valid_q || trace_ready_i;
assign trace_drop = rst_ni && trace_valid_i && !slot_available;
assign trace_valid_o = rst_ni && trace_valid_q;
assign trace_payload_o = trace_payload_q;
assign trace_loss_o = trace_loss_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    trace_payload_q <= '0;
    trace_valid_q <= 1'b0;
    trace_loss_q <= 1'b0;
  end else begin
    if (slot_available) begin
      trace_valid_q <= trace_valid_i;
      if (trace_valid_i) trace_payload_q <= trace_payload_i;
    end
    trace_loss_q <= trace_loss_q || trace_drop;
  end
end
```

**Why the correction works.** The first register pulse follows production rather than actual delivery
and can erase or replace a stalled item. The corrected slot remains valid with
stable payload until acceptance, supports simultaneous consume/replace, and
makes drop-new loss visible without backpressuring the core.

This sticky indication reports that some loss occurred; exact loss counts or sequence
reconstruction require the stronger metadata promised by the trace contract.

---

<a id="sv-pit-061"></a>

### SV-PIT-061: Timeout restarts the response or erases a pending obligation

**Condition/symptom:** an error response never completes, a bus offer disappears during
stall, or a late response is attributed to the next command.
**Cause:** treating a saturated timer as a fresh event every cycle, repeatedly restarting
response transmission, or assuming the host deadline cancels an offered/accepted operation.
**Prevention:** [SV-ARC-036](sv-module-architecture.md#sv-arc-036),
[SV-ARC-010](sv-module-architecture.md#sv-arc-010),
[SV-ARC-015](sv-module-architecture.md#sv-arc-015), and
[SV-FV-005](test/sv-tests-formal.md#sv-fv-005).
**Detection:** timeout before, at, and after acceptance; late responses; response
backpressure; separately accepted write address/data; and retries of operations with effects.
Check a single completion per command, protocol-required persistence, and reachable recovery.

**Context.** Module-body alternatives for a single-command transport controller.
Command payloads have 32 bits. A request offer must persist until its handshake;
`transport_done_i` is produced by a separate ledger only after the accepted
request's full transport has completed. Completion wins over a simultaneous
deadline. A one-beat timeout report is local: it does not cancel or clear the
ledger. A new command is accepted only after transport drainage and local
response completion. The ordinary response owner exposes `normal_response_pending_i`
and uses `timeout_issued_q` to suppress a second host completion for a late response.
Reset cancellation follows the transport's actual rules.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    request_valid_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
    command_active_q <= 1'b0;
  end else if (deadline_elapsed_i) begin
    request_valid_q <= 1'b0; // Withdraws an unaccepted offer.
    command_active_q <= 1'b0; // Loses ownership of a possible late response.
    timeout_response_valid_q <= 1'b1; // Reasserts every expired cycle.
  end else if (timeout_response_ready_i) begin
    timeout_response_valid_q <= 1'b0;
  end
end
```

**Example.**

```systemverilog
logic active_q, offer_q, timeout_issued_q, timeout_response_valid_q;
logic [31:0] request_payload_q;
logic command_fire, request_fire;
assign command_ready_o = rst_ni && !active_q && !timeout_response_valid_q &&
                         !normal_response_pending_i;
assign command_fire = command_start_i && command_ready_o;
assign request_valid_o = rst_ni && offer_q;
assign request_payload_o = request_payload_q;
assign request_fire = request_valid_o && request_ready_i;
assign timeout_response_valid_o = rst_ni && timeout_response_valid_q;

always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    active_q <= 1'b0;
    offer_q <= 1'b0;
    request_payload_q <= '0;
    timeout_issued_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
  end else if (command_fire) begin
    active_q <= 1'b1;
    offer_q <= 1'b1;
    request_payload_q <= command_payload_i;
    timeout_issued_q <= 1'b0;
    timeout_response_valid_q <= 1'b0;
  end else begin
    if (request_fire) offer_q <= 1'b0;
    if (active_q && transport_done_i) active_q <= 1'b0;
    if (active_q && !transport_done_i &&
        deadline_elapsed_i && !timeout_issued_q) begin
      timeout_issued_q <= 1'b1;
      timeout_response_valid_q <= 1'b1;
    end else if (timeout_response_valid_q && timeout_response_ready_i) begin
      timeout_response_valid_q <= 1'b0;
    end
  end
end

ap_request_retained: assert property (@(posedge clk_i) disable iff (!rst_ni)
  request_valid_o && !request_ready_i |=>
    request_valid_o && $stable(request_payload_o));
```

**Why the correction works.** The first controller treats a level deadline as a new event on every
cycle and confuses local timeout with protocol completion. The corrected flags
issue the timeout once, retain the response until acceptance, preserve the
request offer, and retain command ownership until the ledger reports drainage.
A stalled late operation can therefore block new commands instead of being
misattributed to them.

This fragment is not a complete AXI bridge: independent address/data acceptance,
read/write responses, identifiers, and legal abort/reset need their own ledger. An
in-flight side effect cannot be retried safely merely because the local host timed out.

---

<a id="sv-pit-062"></a>

### SV-PIT-062: Halt or one step cycle is mistaken for quiescence

**Condition/symptom:** the state machine stops while DMA, timers, or a pending write
continues, or one enable pulse executes only part of an instruction advertised as complete.
**Cause:** equating halt request, acknowledgment, trap, clock enable, and the absence
of all system effects; counting cycles without defining the architectural step unit.
**Prevention:** [SV-ARC-035](sv-module-architecture.md#sv-arc-035),
[SV-RTL-039](sv-code-standard.md#sv-rtl-039), and
[SV-VER-005](sv-compliance.md#sv-ver-005).
**Detection:** halt during multicycle work and memory stalls, a breakpoint at the
current PC, trap during step, other active producers, and resume without duplicated
effects. Count the unit the contract actually promises, including operations that wait for external inputs.

**Context.** Module-body alternatives for quiescent core halt and one-instruction
stepping. The core is single-issue; `issue_fire_i` reports a newly accepted
instruction and honors `stop_new_issue_o`. Retirement or the specified step-abort
event terminates that instruction. Boundary and outstanding-write indications
cover all core effects; unrelated DMA is outside this halt contract. Resume
has priority over step while halted.

**Counterexample.**

```systemverilog
assign halted_o = halt_request_i;
assign core_enable_o = !halt_request_i || step_pulse_i;
assign state_edit_allowed_o = halted_o;
// One enabled cycle need not finish an instruction or drain a write.
```

**Example.**

```systemverilog
typedef enum logic [1:0] {Running, Draining, Halted, Stepping} run_state_t;
run_state_t run_state_q, run_state_d;
logic step_issue_seen_q;
always_comb begin
  run_state_d = run_state_q;
  case (run_state_q)
    Running: if (halt_request_i) run_state_d = Draining;
    Draining: if (at_instruction_boundary_i && (outstanding_writes_q == '0))
      run_state_d = Halted;
    Halted: begin
      if (resume_i) run_state_d = Running;
      else if (step_request_i) run_state_d = Stepping;
    end
    Stepping: if (retire_i || step_abort_i) run_state_d = Draining;
    default: run_state_d = Draining;
  endcase
end
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    run_state_q <= Running;
    step_issue_seen_q <= 1'b0;
  end else begin
    run_state_q <= run_state_d;
    if (run_state_q == Halted && run_state_d == Stepping)
      step_issue_seen_q <= 1'b0;
    else if (run_state_q == Stepping && issue_fire_i)
      step_issue_seen_q <= 1'b1;
  end
end
assign stop_new_issue_o = !(
  (run_state_q == Running && !halt_request_i) ||
  (run_state_q == Stepping && !step_issue_seen_q)
);
assign halted_o = (run_state_q == Halted);
assign state_edit_allowed_o = halted_o && at_instruction_boundary_i &&
                              (outstanding_writes_q == '0);
```

**Why the correction works.** An immediate halt acknowledgment and one clock-enable pulse say nothing
about architectural completion. The corrected controller stops new issue, lets
existing effects drain before acknowledgment, and permits one accepted instruction
during step before waiting for its terminal event and drainage. Variable-latency
instructions may require many cycles; waiting for external input can be unbounded.

A step checker counts the accepted instruction and its retirement/defined abort,
not only enabled clocks. Timers, DMA, debug-induced effects, traps, and any activities
that continue while halted must remain explicit in the architecture contract.

---

## Additional cases: flow control, proof models, and security

---

<a id="sv-pit-063"></a>

### SV-PIT-063: Reset restarts a nonce sequence under the same key

**Condition/symptom:** the cryptographic engine repeats a nonce/IV after reset, key reload, or sequence exhaustion
even though each uninterrupted run appeared monotonic.
**Cause:** treating the reset epoch, driver instance, or software key handle as the cryptographic key's lifetime;
nonce state is reset while the underlying key is retained.
**Prevention:** [SV-SEC-029](sv-compliance.md#sv-sec-029), [SV-SEC-021](sv-compliance.md#sv-sec-021), and
[SV-ARC-023](sv-module-architecture.md#sv-arc-023).
**Detection:** compare key/nonce pairs across reset and reinitialization, exercise the last permitted allocation
and exhaustion, and interleave all consumers sharing a key. Test interrupted persistence separately.

**Context.** a finite allocation model. This Python model uses 256 invocation values per key context to make
exhaustion observable. The key-context label represents the same actual cryptographic key; changing a label is not
rekeying. The corrected dictionary represents a serialized, durable next-value ledger that survives a frontend
reset. Its update must become durable before the pair is released in a real implementation. The model does not
implement that storage, atomicity, a full IV construction, or key establishment.

**Counterexample.**

```python
def allocate_nonce(counter, key_context):
    value = counter["next"] % 256
    counter["next"] += 1
    return key_context, value

counter = {"next": 0}
before_reset = allocate_nonce(counter, "retained-key-A")
counter = {"next": 0}  # The key survives this reset.
after_reset = allocate_nonce(counter, "retained-key-A")
assert before_reset != after_reset  # Detects the repeated key/nonce pair.
```

**Example.**

```python
def allocate_nonce(durable_next, key_context):
    value = durable_next.get(key_context, 0)
    if value >= 256:
        raise OverflowError("Nonce space exhausted; rekey or reject the operation")
    durable_next[key_context] = value + 1  # Durably commit before exposing value.
    return key_context, value

durable_next = {}
before_reset = allocate_nonce(durable_next, "retained-key-A")
# Frontend reset preserves the same durable ledger for the retained key.
after_reset = allocate_nonce(durable_next, "retained-key-A")
assert before_reset != after_reset
assert (before_reset[1], after_reset[1]) == (0, 1)
```

**Why the correction works.** Allocation is indexed by the retained key's actual context, does not wrap, and
survives the modeled frontend reset. If durable state cannot be recovered safely, the correct response is to block
use of that key until an allowed recovery or fresh-key operation succeeds. Crash-safe reservation, concurrency,
key-context authenticity, full IV formatting, and algorithm-specific invocation limits are additional
implementation obligations. No fresh randomness is required merely to make this deterministic counter advance.

**Source and scope:** [NIST SP 800-38D][ref-nist-sp-800-38d], Sections 8 and 9.1. Do not classify this
automatically as a CBC unpredictable-IV weakness; the algorithm and construction determine the relevant property.

---

<a id="sv-pit-064"></a>

### SV-PIT-064: An invalid encoded control becomes an authorization

**Condition/symptom:** a malformed multibit permission grants access even though the valid disabled encoding is
rejected.
**Cause:** interpreting “not exactly disabled” as “enabled,” or applying a nonzero test to an encoded value.
**Prevention:** [SV-SEC-030](sv-compliance.md#sv-sec-030), [SV-SEC-013](sv-compliance.md#sv-sec-013), and
[SV-SEC-014](sv-compliance.md#sv-sec-014).
**Detection:** exhaust all finite codewords and inject X/Z where relevant; observe the actual protected effect and
required invalid-code diagnostic. Repeat the chosen fault model at the assessed implementation boundary.

**Context.** independent decoder alternatives. The four-bit permission uses `0101` for enabled and `1010` for
disabled. The surrounding logic owns invalid-code diagnostics. These helpers return only the permission decision
and make no claim of physical fault hardening.

**Counterexample.**

```systemverilog
function automatic logic permission_enabled(input logic [3:0] code);
  return code != 4'b1010;
endfunction
// For example, 4'b0000 is invalid but this function grants permission.
```

**Example.**

```systemverilog
function automatic logic permission_enabled(input logic [3:0] code);
  case (code)
    4'b0101: return 1'b1;
    default: return 1'b0;
  endcase
endfunction
```

**Why the correction works.** Only the exact enabled code grants permission; disabled and invalid values cannot
pass by merely differing from the disabled code. X/Z-containing values reach the default in simulation. An inhibit
or alarm code needs its own safe-polarity decoder, and implementation preservation remains separate from this
functional decoding rule.

**Source and scope:** [OpenTitan lifecycle controls][ref-opentitan-lifecycle-controls] demonstrate exact multibit
meanings; this illustrative helper is not a replacement for a qualified security primitive.

---

<a id="sv-pit-065"></a>

### SV-PIT-065: An alert pulse disappears before it is acknowledged

**Condition/symptom:** a short fault is visible at its source but is never accepted by the destination, or the
source waits indefinitely without reporting a broken path.
**Cause:** transmitting an event pulse where the contract requires retained delivery, ignoring unsolicited
acknowledgements, and omitting a bounded transport-failure response.
**Prevention:** [SV-SEC-031](sv-compliance.md#sv-sec-031), [SV-SEC-020](sv-compliance.md#sv-sec-020), and
[SV-ARC-002](sv-module-architecture.md#sv-arc-002).
**Detection:** delay or suppress acknowledgement, inject acknowledgement without an outstanding alert, combine a
new event with acknowledgement, and exercise declared reset/clock/power transitions. Check local escalation
separately from remote delivery.

**Context.** local synchronous alert sender. Inputs are sampled in one clock domain. The contract coalesces
multiple events while an alert episode is pending; it does not count each event separately. Acknowledgement is a
single-cycle pulse only while pending. The corrected sender retains the alert and raises sticky
`local_escalation_o` after four unacknowledged pending samples, or after an unsolicited acknowledgement. New
events take precedence over acknowledgement. Only the specified reset clears escalation; physical link encoding,
asynchronous transfer, health tests, protected configuration, and the protective action are separate assessed
components.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) alert_pending_q <= 1'b0;
  else alert_pending_q <= fault_event_i;
end
assign alert_pending_o = alert_pending_q;
assign local_escalation_o = 1'b0;
```

**Example.**

```systemverilog
localparam int unsigned MaxAckCycles = 4;
localparam int unsigned AgeWidthBits = $clog2(MaxAckCycles + 1);
typedef logic [AgeWidthBits-1:0] alert_age_t;
alert_age_t age_q;
logic channel_fault_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    alert_pending_q <= 1'b0;
    age_q <= '0;
    channel_fault_q <= 1'b0;
  end else begin
    if (alert_ack_i && !alert_pending_q) channel_fault_q <= 1'b1;
    if (alert_pending_q && !alert_ack_i) begin
      if (age_q == alert_age_t'(MaxAckCycles - 1))
        channel_fault_q <= 1'b1;
      else
        age_q <= age_q + alert_age_t'(1);
    end else begin
      age_q <= '0;
    end
    if (fault_event_i)
      alert_pending_q <= 1'b1;
    else if (alert_ack_i && alert_pending_q)
      alert_pending_q <= 1'b0;
  end
end
assign alert_pending_o = alert_pending_q;
assign local_escalation_o = channel_fault_q;
```

**Why the correction works.** A fault remains pending under destination delay. The source reports a missing or
unowned acknowledgement, and a simultaneous new event is retained. Timeout raises local escalation without
pretending that the destination accepted the event. A stopped source clock can also stop this counter; an
independent health mechanism is required when that failure is within the threat model. Reset handling cannot be
generalized beyond the declared channel policy.

**Source and scope:** [OpenTitan alert handler theory][ref-opentitan-alert-handler-theory], particularly ping
testing and low-power channel recovery. This sender is a teaching fragment, not the OpenTitan differential
protocol. [CWE-1320](https://cwe.mitre.org/data/definitions/1320.html) is applicable only when the finding's
actual cause fits its alert-protection definition.

---

<a id="sv-pit-066"></a>

### SV-PIT-066: A late tag failure follows an already committed plaintext

**Condition/symptom:** a consumer executes or stores plaintext before its message authentication fails;
suppressing the last beat or raising an error does not undo the earlier effect.
**Cause:** equating decryption completion with authenticated-message acceptance, or using a previous message's
success result for the current payload.
**Prevention:** [SV-SEC-032](sv-compliance.md#sv-sec-032), [SV-SEC-004](sv-compliance.md#sv-sec-004), and
[SV-SEC-005](sv-compliance.md#sv-sec-005).
**Detection:** corrupt or omit tags, mismatch message/key-context IDs, delay authentication after decryption,
stall output, and assert reset/abort at each phase. Observe protected downstream effects, not only the final error
flag.

**Context.** one bounded complete-message buffer. Module-body alternatives use one 128-bit complete plaintext
message and one 16-bit message ID. The key context is fixed for the entire transaction. Candidate and
authentication-result channels are in this clock domain; known-control checks are required.
`candidate_valid_i && candidate_ready_o` accepts the complete candidate. Authentication is reported only while
that candidate waits in `WaitingAuth`, never on its capture edge. Candidate and result retire together on output
acceptance or discard; a held result must be invalidated before another candidate is admitted. An ID is not reused
while an older completion can arrive or remain asserted. A mismatched or failed result discards the candidate.
Reset or `abort_i` cancels the transaction, including a stalled output. The external integrator must drain or
invalidate old engine results before presenting a new `candidate_valid_i`, including after reset or abort;
alternatively it must provide an assessed generation/epoch protocol preventing stale completion reuse. Merely
observing the result low for one cycle is not proof that an older result cannot arrive later. This buffer does not
implement that engine-drain or generation mechanism. A real streaming interface needs sufficient private capacity,
framing, backpressure, and the equivalent complete-message authentication boundary.

**Counterexample.**

```systemverilog
assign candidate_ready_o = plaintext_ready_i;
assign plaintext_valid_o = candidate_valid_i;
assign plaintext_data_o = candidate_data_i;
assign authentication_error_o = authentication_done_i && !authentication_pass_i;
```

**Example.**

```systemverilog
typedef enum logic [1:0] {Empty, WaitingAuth, ReadyRelease} release_state_t;
release_state_t release_state_q;
logic [127:0] private_message_q;
logic [15:0] private_message_id_q;

assign candidate_ready_o = rst_ni && !abort_i && (release_state_q == Empty);
assign plaintext_valid_o = rst_ni && !abort_i && (release_state_q == ReadyRelease);
assign plaintext_data_o = plaintext_valid_o ? private_message_q : '0;
assign authentication_error_o = (release_state_q == WaitingAuth) &&
    authentication_done_i &&
    (!authentication_pass_i || authentication_message_id_i != private_message_id_q);

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    release_state_q <= Empty;
    private_message_q <= '0;
    private_message_id_q <= '0;
  end else if (abort_i) begin
    release_state_q <= Empty;
    private_message_q <= '0;
    private_message_id_q <= '0;
  end else begin
    case (release_state_q)
      Empty: if (candidate_valid_i && candidate_ready_o) begin
        private_message_q <= candidate_data_i;
        private_message_id_q <= candidate_message_id_i;
        release_state_q <= WaitingAuth;
      end
      WaitingAuth: if (authentication_done_i) begin
        if (authentication_pass_i &&
            authentication_message_id_i == private_message_id_q) begin
          release_state_q <= ReadyRelease;
        end else begin
          private_message_q <= '0;
          private_message_id_q <= '0;
          release_state_q <= Empty;
        end
      end
      ReadyRelease: if (plaintext_ready_i) begin
        private_message_q <= '0;
        private_message_id_q <= '0;
        release_state_q <= Empty;
      end
      default: begin
        private_message_q <= '0;
        private_message_id_q <= '0;
        release_state_q <= Empty;
      end
    endcase
  end
end
```

**Why the correction works.** The private candidate cannot become an output until a later, matching successful
authentication result changes its release state. Output remains stable during permitted backpressure; failure,
abort, and reset discard the candidate under the example's cancellation policy. This is a logical quarantine
controller, not authentication logic, a general packet buffer, or evidence of physical side-channel-safe
zeroization. The caller must enforce the stated input/result sequencing and fixed-key-context contract.

**Source and scope:** [NIST SP 800-38D][ref-nist-sp-800-38d], Section 5.2.2 and Algorithm 5, motivates the
authenticated-release contract. The internal buffering design is an engineering adaptation; no GCM execution,
cryptographic certification, or formal proof is claimed.

---

<a id="sv-pit-067"></a>

### SV-PIT-067: A synchronizer is embedded in an unsafe topology

**Condition/symptom:** coordinated destination consumers observe different enable
cycles, a transient source decode becomes a destination event, or a metastable
first stage drives functional logic despite a nominal two-stage chain.
**Cause:** combinational fanin before synchronization, use of an unresolved stage,
or independent synchronization of one correlated control several times into the
same destination domain. A qualified primitive does not make every surrounding
topology safe.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040),
[SV-RTL-041](sv-code-standard.md#sv-rtl-041), and
[SV-ARC-021](sv-module-architecture.md#sv-arc-021): qualify the entire crossing and
share the resolved destination control when consumers require the same observation.
**Detection:** structural CDC analysis, first-stage fanout inspection, source
glitch analysis, destination reconvergence review, and implemented-cell/constraint
checks. A deterministic digital simulation does not model analog metastability.

**Context.** Module-body alternatives for a persistent
mode-derived enable. `mode_src_q` is a two-bit source-domain state; destination
consumers must observe the enable together. Source registration adds one permitted
source cycle of latency. The state remains stable long enough for the qualified
level-crossing contract; this is not a lossless pulse/event synchronizer. Both
domain resets have the release policy required by their clocks.

**Counterexample.**

```systemverilog
logic enable_async;
logic meta_a_q, sync_a_q, meta_b_q, sync_b_q;
assign enable_async = ^mode_src_q;
always_ff @(posedge clk_dst_i) begin
  if (!rst_dst_ni) begin
    meta_a_q <= 1'b0;
    sync_a_q <= 1'b0;
    meta_b_q <= 1'b0;
    sync_b_q <= 1'b0;
  end else begin
    meta_a_q <= enable_async;
    sync_a_q <= meta_a_q;
    meta_b_q <= enable_async;
    sync_b_q <= meta_b_q;
  end
end
assign count_enable_o = meta_a_q;
assign payload_enable_o = sync_b_q;
```

**Example.**

```systemverilog
logic enable_src_q, enable_dst;
always_ff @(posedge clk_src_i) begin
  if (!rst_src_ni) enable_src_q <= 1'b0;
  else enable_src_q <= ^mode_src_q;
end

qualified_level_sync u_enable_sync (
  .clk_dst_i(clk_dst_i),
  .rst_dst_ni(rst_dst_ni),
  .level_async_i(enable_src_q),
  .level_dst_o(enable_dst)
);
assign count_enable_o = enable_dst;
assign payload_enable_o = enable_dst;
```

**Why the correction works.** Registration removes the combinational source decode
from the asynchronous path. For example, `01` to `10` leaves the intended parity
high but can glitch during unequal bit transitions in the incorrect topology.
The corrected integration shares one qualified resolved output and exposes no
settling stage. Even replacing `meta_a_q` with `sync_a_q` in the incorrect version
would leave independent chains whose transition cycles can differ.

`qualified_level_sync` is a project-provided qualified implementation, not an IP
supplied by this example. It must include the selected depth, cells/attributes,
placement and timing constraints, and reset behavior. Synthesis replication or
retiming must not recreate independent synchronizers. Separate synchronization
into different destination clock domains is legitimate and is not prohibited by
the same-destination coherency rule. Review any intentional exception against the
actual protocol instead of waiving all fanout by name.

**Technical basis:** AMD UG906,
[Combinatorial Logic](https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Combinatorial-Logic),
[Fanout](https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Fanout), and
[CDC report rules][ref-cdc-report-rules],
consulted as edition 2026.2. These target-specific reports support the structural
review; a passing report is not a substitute for the crossing's protocol contract.

---

<a id="sv-pit-068"></a>

### SV-PIT-068: An arbiter changes the owner of a stalled offer

**Condition/symptom:** a valid output changes payload before acceptance, or a
requester is reported as served even though the sink did not accept its word.
**Cause:** rotating priority on request/selection instead of service, or recomputing
the winner from new contenders while an earlier offer is stalled. Freezing only
the round-robin pointer does not necessarily freeze the winner.
**Prevention:** [SV-ARC-037](sv-module-architecture.md#sv-arc-037),
[SV-ARC-010](sv-module-architecture.md#sv-arc-010), and
[SV-ARC-009](sv-module-architecture.md#sv-arc-009): hold owner and payload until
the specified acceptance event and update service state from that event.
**Detection:** start with one requester, hold the sink stalled, introduce a
higher-priority requester, and check output stability and eventual grant identity.
Also check continuously competing requests under intermittent readiness, measuring
fairness in actual accepted services rather than wall-clock cycles.

**Context.** Two-requester module-body fragments with
eight-bit `payload_i[0:1]`, two-bit request/grant vectors, and synchronous active-low
reset. Each requester must hold its request and payload until granted. A grant
is one accepted output word; there is no packet lock. Initially `prefer_q=0`.
Request 1 offers `8'hA6` while request 0 is absent and the sink stalls. Request 0
then offers `8'h5C` before the stalled word is accepted.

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
  else if (out_valid_o && out_ready_i) prefer_q <= ~selected;
end
```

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

**Why the correction works.** The incorrect pointer is already updated only after
acceptance, yet the new request 0 changes the combinational selection and replaces
`8'hA6` with `8'h5C` under a persistent valid offer. The correction captures and
holds the selected owner, then rotates preference after the owner is actually
served. It relies on the selected requester retaining its payload; protocols that
allow withdrawal need storage or a different explicit cancellation contract.

One-hot grants alone would not detect the original defect. Reset cancels the
offer in this example; packet locking, priority override, and burst fairness need
their own contracts. See [SV-FV-005](test/sv-tests-formal.md#sv-fv-005) for progress
assumptions rather than treating round robin as an unconditional latency proof.

**Technical basis:** Check that a stalled grant holds its selected input, and that round-robin priority
advances only when service is accepted.

---

<a id="sv-pit-069"></a>

### SV-PIT-069: A credit count loses or duplicates resource ownership

**Condition/symptom:** the sender stalls despite free capacity, or issues more work
than the receiver can store while the credit count still appears in range.
**Cause:** conflicting simultaneous updates, repeated return messages, stale
returns after tag reuse/reset, or reinitialization that ignores remote occupancy.
A free-space counter is not an ownership ledger.
**Prevention:** [SV-ARC-038](sv-module-architecture.md#sv-arc-038),
[SV-ARC-014](sv-module-architecture.md#sv-arc-014), and
[SV-ARC-015](sv-module-architecture.md#sv-arc-015): conserve every reservation,
associate each return with outstanding ownership, and reconcile link restart.
**Detection:** simultaneous send/return, duplicate or delayed returns, identifier
reuse, independent endpoint reset, and exact capacity-one/full/empty cases. Compare
the sender's accounting with independently tracked in-flight and occupied resources.

**Context.** A four-slot tagged-return protocol.
Each accepted launch carries a two-bit slot ID and a 64-bit transaction tag.
Returns carry the same pair. Duplicate or stale return packets must be rejected
and reported. Tags are not reused while any earlier return with that value can
arrive; the issuer's generation/epoch and wrap policy must establish that property.
Payloads, tags, and slots are known at their sampled valid events.

`link_operational` is asserted only after coordinated recovery has established
empty remote capacity and handled old traffic. Local reset clears that state in
the separate recovery owner; it cannot reopen the link on its own. The selected
slot must be free before launch; a returned slot is reusable from the next cycle.
The corrected example is an illustrative four-entry ownership bank, not a general
protocol implementation or a mandate to use 64-bit tags in every credit channel.

**Counterexample.**

```systemverilog
logic [2:0] credits_q;
logic return_accept;
assign request_ready_o = rst_ni && link_operational
                       && tx_ready_i && (credits_q != 3'd0);
assign send_o = request_valid_i && request_ready_o;
assign return_accept = link_operational && return_valid_i;
assign return_error_o = 1'b0;
assign available_credits_o = credits_q;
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

**Example.**

```systemverilog
typedef logic [2:0] credit_count_t;
logic [3:0] busy_q, busy_d;
logic [63:0] tag_q [0:3];
logic return_match;

assign request_ready_o = rst_ni && link_operational && tx_ready_i
                       && !busy_q[issue_slot_i];
assign send_o = request_valid_i && request_ready_o;
assign return_match = rst_ni && link_operational && return_valid_i
                   && busy_q[return_slot_i]
                   && (return_tag_i == tag_q[return_slot_i]);
assign return_error_o = rst_ni && link_operational
                     && return_valid_i && !return_match;
assign available_credits_o = credit_count_t'($countones(~busy_q));

always_comb begin
  busy_d = busy_q;
  if (return_match) busy_d[return_slot_i] = 1'b0;
  if (send_o) busy_d[issue_slot_i] = 1'b1;
end
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    busy_q <= '0;
    for (int unsigned slot = 0; slot < 4; slot++) tag_q[slot] <= '0;
  end else begin
    busy_q <= busy_d;
    if (send_o) tag_q[issue_slot_i] <= issue_tag_i;
  end
end
```

**Why the correction works.** Suppose two launches reduce four credits to two.
A valid return followed by its duplicate brings the incorrect count back to four,
even though one resource remains occupied; a `credits <= 4` check still passes.
The corrected bank releases only a currently busy slot with the matching tag.
The first return clears ownership; the duplicate is rejected. If the slot has
already been reused with a different tag, a delayed old return still cannot free
the new reservation. Launch and return use pre-edge ownership, preventing
same-edge return/reallocate ambiguity for one slot.

This mechanism depends on the stated tag lifetime and wrap contract. Reusing a tag
while an old matching return can arrive recreates the ambiguity. `return_error_o`
must reach the specified diagnostic/recovery owner; it is not a complete recovery
controller. An unreturned legitimate credit also requires the actual transport's
timeout/recovery policy, not an invented replacement credit. The simultaneous-update
loss case is illustrated separately in [SV-ARC-038](sv-module-architecture.md#sv-arc-038).

Every restart in this illustrative profile clears the local ownership bank with
the shown reset while the link is inoperative, then admits traffic only after the
recovery owner has established the stated empty-link and tag-lifetime conditions.

**Technical basis:** [Google,
Credit/Valid](https://google.github.io/styleguide/verilogguide.html#credit-valid) and a local credit counter
motivate credit flow and local arithmetic. Duplicate rejection and the original tagged example are this
bundle's explicit ownership policy; the cited standalone counter does not implement this protocol or
establish its recovery guarantees.

---

<a id="sv-pit-070"></a>

### SV-PIT-070: A clock assumption removes the crossing being verified

**Condition/symptom:** a multiple-clock proof passes, but failures appear when read
and write clocks advance independently or have a different phase.
**Cause:** a single-event abstraction or a convenience assumption forces unrelated
clocks to move together. Merely enabling a multiple-clock option does not remove
restrictions written into the harness.
**Prevention:** [SV-FV-019](test/sv-tests-formal.md#sv-fv-019),
[SV-FV-002](test/sv-tests-formal.md#sv-fv-002), and
[SV-RTL-040](sv-code-standard.md#sv-rtl-040).
**Detection:** inspect the effective clock assumptions and seek independent-edge
witnesses under exactly the assumptions used by the proof. Check a deliberate
event-order defect; a finite cover search with no witness is inconclusive until
its bound and restrictions are investigated.

**Context.** independent-clock reachability in a Yosys formal harness. Scalar
`wr_clk_i` and `rd_clk_i` are unconstrained external clocks of the retained
multiple-clock model; no phase/frequency relation is promised. Both alternatives
require the qualified Yosys `gclk` extension and SBY `multiclock on`.
`formal_timestep` represents the solver's global step, not a production clock.
The history flag is harness state. These covers examine reachability only; they
are not safety/progress proofs or analog CDC models.

**Counterexample.**

```systemverilog
(* gclk *) logic formal_timestep;
logic history_valid_q;
initial history_valid_q = 1'b0;
always @(posedge formal_timestep) begin
  history_valid_q <= 1'b1;
  assume (wr_clk_i == rd_clk_i);
  if (history_valid_q) begin
    cover ($rose(wr_clk_i) && !$rose(rd_clk_i));
    cover ($rose(rd_clk_i) && !$rose(wr_clk_i));
  end
end
```

**Example.**

```systemverilog
(* gclk *) logic formal_timestep;
logic history_valid_q;
initial history_valid_q = 1'b0;
always @(posedge formal_timestep) begin
  history_valid_q <= 1'b1;
  if (history_valid_q) begin
    cover ($rose(wr_clk_i) && !$rose(rd_clk_i));
    cover ($rose(rd_clk_i) && !$rose(wr_clk_i));
  end
end
```

**Why the correction works.** Removing the unjustified equality admits independent
clock events, and the two covers request witnesses of each ordering. They do not
require clocks to progress forever or enumerate every event history. Reset and
other harness assumptions still need review; any progress/fairness restriction
must come from the real environment contract.

**Primary references:** [YosysHQ AP011, clock signals][ref-yosyshq-ap011-clock-signals]
and [SBY global-clock extension](https://symbiyosys.readthedocs.io/en/latest/verilog.html#global-clock).

---

<a id="sv-pit-071"></a>

### SV-PIT-071: Reseeding turns a randomized loop into repeated stimulus

**Condition/symptom:** many successful randomizations produce the same transaction
stream prefix, while important legal cases remain unexercised.
**Cause:** restarting an object's RNG on each iteration, often with the test's
same root seed. Checking the success bit does not detect this campaign-design error.
**Prevention:** [SV-VER-027](sv-compliance.md#sv-ver-027),
[SV-VER-008](sv-compliance.md#sv-ver-008), and
[SV-VER-009](sv-compliance.md#sv-ver-009).
**Detection:** review RNG ownership and seed-call placement; preserve a transaction
trace for frozen-profile replay and inspect intended functional coverage. Repeated
values are legal, so an assertion that every adjacent value differs is not a valid
general replacement for this review.

**Context.** one eight-bit object stream. Compile the alternatives separately.
`samples` stores values rather than a shared mutable class handle. The profile
uses the same object, constraints, and simulator in each run. The illustrative
constant seed must be replaced by the validated campaign seed for normal use.

**Counterexample.**

```systemverilog
module rng_probe;
  class generated_word;
    rand bit [7:0] value;
  endclass : generated_word
  bit [7:0] samples[$];
  initial begin
    generated_word item;
    item = new();
    repeat (16) begin
      item.srandom(32'h1a2b_3c4d);
      if (!item.randomize()) $fatal(1, "Randomization failed");
      samples.push_back(item.value);
    end
  end
endmodule : rng_probe
```

**Example.**

```systemverilog
module rng_probe;
  class generated_word;
    rand bit [7:0] value;
  endclass : generated_word
  bit [7:0] samples[$];
  initial begin
    generated_word item;
    item = new();
    item.srandom(32'h1a2b_3c4d);
    repeat (16) begin
      if (!item.randomize()) $fatal(1, "Randomization failed");
      samples.push_back(item.value);
    end
  end
endmodule : rng_probe
```

**Why the correction works.** Moving seeding before the loop allows the stream to
advance. It does not guarantee unique values, a uniform observed sample, complete
coverage, or portable bit-for-bit replay across tools. Deliberate stream replay
is valid when explicitly required by a test; it must not be mistaken for new
random exploration.

**Primary references:** [Google, random-function policy][ref-google-random-function-policy]
and [Accellera primary discussion of thread random stability](https://www.accellera.org/images/eda/sv-ec/8489.html).

---

<a id="sv-pit-072"></a>

### SV-PIT-072: Register-model bookkeeping is mistaken for a DUT check

**Condition/symptom:** a register test passes even when the DUT ignores an accepted
write, or the model disagrees after another master accesses the register.
**Cause:** comparing against the register model's desired value rather than reading
the DUT, relying on incomplete prediction, or racing shared `set()`/`update()`
operations. A bus access status can be successful while the DUT implements the
written value incorrectly.
**Prevention:** [SV-VER-028](sv-compliance.md#sv-ver-028),
[SV-VER-006](sv-compliance.md#sv-ver-006), and
[SV-DOC-010](sv-documentation.md#sv-doc-010).
**Detection:** inject an ignored-write or decode fault and verify that frontdoor
checking catches it. Exercise concurrent model clients and writes outside the
initiating sequence; inspect the chosen predictor and model/DUT reset behavior.

**Context.** ordinary RW register readback. Both fragments run inside a UVM
sequence with an already configured `control_reg`, valid frontdoor map, local
`uvm_status_e status`, and `uvm_reg_data_t requested_value, observed_value`.
The register has no read side effects or autonomous writer, and the same sequence
owns it through this write/read pair. Completion includes the protocol's visibility
point. W1C, volatile, clear-on-read, and shared registers need different contracts.

**Counterexample.**

```systemverilog
control_reg.set(requested_value);
control_reg.update(status, UVM_FRONTDOOR);
if (status != UVM_IS_OK) $fatal(1, "Control update failed");
if (control_reg.get() !== requested_value) begin
  $fatal(1, "DUT control value mismatch");
end
```

**Example.**

```systemverilog
control_reg.write(status, requested_value, UVM_FRONTDOOR);
if (status != UVM_IS_OK) $fatal(1, "Control write failed");
control_reg.read(status, observed_value, UVM_FRONTDOOR);
if (status != UVM_IS_OK) $fatal(1, "Control read failed");
if (observed_value !== requested_value) begin
  $fatal(1, "DUT control readback mismatch");
end
```

**Why the correction works.** `get()` returns local desired/model state, which the
test just requested; it does not read the DUT. The corrected fragment checks the
actual returned frontdoor value after a completed write. Correct prediction is
still required for later model use, and a mirror comparison is not a substitute
for an independent reference for hardware-updated state. Required failures must
propagate through the project's UVM fatal-reporting policy; `$fatal` here makes
that outcome explicit.

**Primary references:** [Accellera UVM 1.2 User's Guide, §§5.2–5.3][ref-accellera-uvm-1-2-user-s-guide-5-2-5-3],
lowRISC RAL concurrency warning,
and [Doulos Register Layer guidance][ref-doulos-register-layer-guidance].

---

<a id="sv-pit-073"></a>

### SV-PIT-073: A time value loses fractions despite fine simulation precision

**Condition:** A clock or delay generator stores a fractional local-unit interval in
an integral `time` variable or parameter.

**Cause:** The author equates the `time` representation with the simulation's finest
tick. `timeprecision 1ps` permits fine scheduling, but does not make a `time` value
fractional under `timeunit 1ns`. `$time` also reports integral local units.

**Consequence:** The generated frequency, pulse width, or timeout differs from its
contract. Small positive intervals may collapse to zero, creating coincident events
or a nonterminating zero-delay clock loop. Labels such as `HalfPeriodNs` cannot
recover information already lost in conversion.

**Prevention:** Apply [SV-VER-029](sv-compliance.md#sv-ver-029). Choose precision and
representation separately. Use `realtime` for fractional local-unit quantities, or
an integer count of explicit finer ticks; validate the conversion and allowed range.
Keep cycle-based and physical-time deadlines distinct.

**Detection:** Measure actual transitions using a suitably precise observer, with
fractional and minimum nonzero inputs. A log printed only through integral `$time`
can hide the loss. The examples deliberately use a finite loop so their outcome can
be observed without relying on a watchdog to break a zero-time loop.

**Examples.** Independent complete DV modules. Four half-periods must total 13 ns.
Both alternatives have 1 ps precision; only the parameter representation differs.

**Counterexample.**

```systemverilog
module timing_storage_demo;
  timeunit 1ns;
  timeprecision 1ps;
  localparam time HalfPeriodNs = 3.25ns;
  bit clk = 1'b0;

  initial begin
    repeat (4) begin
      #(HalfPeriodNs) clk = ~clk;
    end
    $display("ELAPSED_NS=%0.3f", $realtime);
    $finish;
  end
endmodule : timing_storage_demo
```

**Why this is incorrect:** Assigning 3.25 local nanoseconds to integral `time`
rounds it to 3. The finer scheduler precision does not repair that conversion.

**Example.**

```systemverilog
module timing_storage_demo;
  timeunit 1ns;
  timeprecision 1ps;
  localparam realtime HalfPeriodNs = 3.25ns;
  bit clk = 1'b0;

  initial begin
    repeat (4) begin
      #(HalfPeriodNs) clk = ~clk;
    end
    $display("ELAPSED_NS=%0.3f", $realtime);
    $finish;
  end
endmodule : timing_storage_demo
```

**Why this is correct:** Both the stored quantity and the scheduler can represent
the requested half-period. A selected simulator must still demonstrate the expected
13 ns measurement. [Primary explanation of the integral conversion][ref-primary-explanation-of-the-integral-conversion].

---

<a id="sv-pit-074"></a>

### SV-PIT-074: A two-state model boundary makes an unknown comparison pass

**Condition:** A checker converts four-state DUT observations to two-state values
before comparing them with a software or other two-state reference result.

**Cause:** The checker treats the conversion as a harmless type adaptation. X/Z bits
are removed before the comparison, and an assertion on the converted value cannot
reconstruct the original observation.

**Consequence:** An uninitialized or unknown output can match a legitimate reference
value. The apparent agreement does not establish correct initialization or behavior.
This can happen with DPI arguments and with an ordinary SV cast at a model boundary.

**Prevention:** Preserve four-state values until their admissibility and comparison
have been checked. Apply [SV-VER-030](sv-compliance.md#sv-ver-030) at foreign boundaries
and [SV-RTL-011](sv-code-standard.md#sv-rtl-011) to hardware representation. Use case
inequality or a separate explicit unknown check according to the contract.

**Detection:** Inject X and Z into sampled model inputs and DUT outputs in a
four-state simulator. Verify that the independent error gate fires before conversion;
rerun without assertions if the required operation must not depend on assertion
enablement. A two-state-only campaign cannot qualify this detector.

**Examples.** Procedural checker fragments. `dut_result` is `logic [31:0]` and
`reference_result` is `bit [31:0]`. The comparison occurs after the agreed sampling
event. The input policy permits only known DUT results at this boundary.

**Counterexample.**

```systemverilog
typedef bit [31:0] model_word_t;
if (model_word_t'(dut_result) != reference_result) begin
  $fatal(1, "Reference mismatch");
end
```

**Why this is incorrect:** A DUT X/Z bit is converted to a two-state value before
the comparison. For example, an unknown bit can disappear into a zero-valued result.

**Example.**

```systemverilog
if ($isunknown(dut_result)) begin
  $fatal(1, "Unknown DUT result at the reference boundary");
end
if (dut_result !== reference_result) begin
  $fatal(1, "Reference mismatch");
end
```

**Why this is correct:** The checker tests the original four-state observation and
compares it without first discarding information. This addresses the adapter defect;
the foreign algorithm and its ABI remain separate verification obligations.

---

<a id="sv-pit-075"></a>

### SV-PIT-075: A derived phase silently removes its base checker connection

**Condition/symptom:** a derived test produces traffic and trace output without
scoreboard errors, but known DUT defects are no longer detected.
**Cause:** overriding a connection/lifecycle method and retaining only the derived
work. A valid analysis port can have a trace subscriber while the required checker
is absent; an emitted transaction is not evidence of scoreboard delivery.
**Prevention:** [SV-VER-031](sv-compliance.md#sv-ver-031),
[SV-COMP-006](sv-compliance.md#sv-comp-006), and
[SV-DOC-022](sv-documentation.md#sv-doc-022).
**Detection:** verify the actual required checker target and transaction count,
not merely a nonzero total subscriber count. An injected mismatch must still fail
the derived environment. Review base contracts whenever lifecycle methods change.

**Context.** add a trace subscriber without losing the scoreboard. These are
alternative methods inside a derived UVM environment. Its finite base
`connect_phase` connects `monitor.ap` to the required scoreboard. `monitor`,
`scoreboard`, and the derived `trace` component already exist after build. All
subscribers follow [SV-DOC-022](sv-documentation.md#sv-doc-022)'s ownership policy.

**Counterexample.**

```systemverilog
function void connect_phase(uvm_phase phase);
  monitor.ap.connect(trace.analysis_export);
endfunction : connect_phase
```

**Example.**

```systemverilog
function void connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  monitor.ap.connect(trace.analysis_export);
endfunction : connect_phase
```

**Why the correction works.** The corrected method preserves the base scoreboard
connection before adding the new subscriber. This ordering is valid for the
declared finite connection function; it is not a rule to call a forever-running
base `run_phase` before derived activity. Factory creation, required configuration,
phase termination, and subscriber lifetime still retain their own obligations.

**Primary references:** [Google, phase methods][ref-google-phase-methods]
and [Accellera UVM 1.2 User's Guide, §2.3.3 analysis communication][ref-accellera-uvm-1-2-user-s-guide-5-2-5-3].

---

<a id="sv-pit-076"></a>

### SV-PIT-076: A vector edge checker observes only the least significant bit

**Condition/symptom:** an assertion misses a required event when a previously zero
pending mask becomes nonzero through a bit other than bit zero.
**Cause:** `$rose(vector)` examines the least significant bit. It does not detect
an aggregate zero-to-nonzero transition of the entire vector.
**Prevention:** [SV-VER-015](sv-compliance.md#sv-ver-015) and
[SV-VER-016](sv-compliance.md#sv-ver-016). First define the sampled Boolean event,
then apply the edge function to that event. Treat history and unknown-value
validity as explicit obligations.
**Detection:** exercise `8'h00` to `8'h80`, `8'h00` to `8'h01`, a nonzero-to-nonzero
change, and return to zero. Inject unknown samples in a four-state execution and
confirm the known-value assertion fails. Review the first operational sample and
reset between samples separately.

**Context.** pulse on an aggregate zero-to-nonzero transition. These are
module-body alternatives for an 8-bit `pending_mask_i` and a scalar
`pending_event_i`, both sampled at `posedge clk_i`. The contract requires the event
to be one exactly when the previous valid mask sample was zero and the current
sample is nonzero. The event describes these samples; it is not an NBA update
that becomes visible later at the same edge. Reset is known, is asserted before
operation, and asynchronously clears the checker history. The first operational
sample establishes history without claiming an edge result. A separate assertion
rejects unknown mask/event samples; the edge comparison requires known current and
previous mask values. An execution that discards X/Z cannot establish that
unknown-value check.

**Counterexample.**

```systemverilog
logic history_valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) history_valid_q <= 1'b0;
  else history_valid_q <= 1'b1;
end

a_samples_known: assert property (@(posedge clk_i)
  disable iff (rst_ni !== 1'b1)
  !$isunknown({pending_mask_i, pending_event_i}));

a_pending_event: assert property (@(posedge clk_i)
  disable iff (rst_ni !== 1'b1)
  (history_valid_q &&
   !$isunknown({pending_mask_i, $past(pending_mask_i)})) |->
  (pending_event_i == $rose(pending_mask_i)));
```

**Example.**

```systemverilog
logic history_valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) history_valid_q <= 1'b0;
  else history_valid_q <= 1'b1;
end

a_samples_known: assert property (@(posedge clk_i)
  disable iff (rst_ni !== 1'b1)
  !$isunknown({pending_mask_i, pending_event_i}));

a_pending_event: assert property (@(posedge clk_i)
  disable iff (rst_ni !== 1'b1)
  (history_valid_q &&
   !$isunknown({pending_mask_i, $past(pending_mask_i)})) |->
  (pending_event_i == $rose(|pending_mask_i)));
```

**Why the correction works.** Reduction OR forms the one-bit condition that at
least one pending bit is set. Its sampled rise therefore represents the specified
aggregate transition. For `8'h00` to `8'h80`, the corrected expression rises while
bit zero remains zero. For `8'h80` to `8'h81`, the aggregate remains nonzero and
does not rise, although bit zero rises. Detecting each newly asserted bit while
other bits remain set is a different contract and needs a bit-specific or bitwise
historical comparison. The same least-significant-bit concern applies to
`$fell(vector)`; any-change detection has its own `$changed` semantics.

**Primary reference:** [SBY formal extensions, sampled-value
functions][ref-sby-formal-extensions-sampled-value-functions].
The known-value policy, reset history, and precise aggregate-event contract above
are this guide's explicit example assumptions; they are not a claim that SBY
provides four-state simulation.

---

## Advanced cases: publication, power, ownership, and implementation

---

<a id="sv-pit-077"></a>

### SV-PIT-077: A Gray-code check is applied to skipped destination observations

**Condition/symptom:** a supposedly illegal two-bit Gray transition is reported
when a slower receiver legitimately observes a pointer after several source
advances; meanwhile, illegal multi-bit source publications can remain unchecked.
**Cause:** a source publication constraint is confused with the distance between
successive destination samples. Legal source values `0000`, `0001`, `0011` can be
observed as `0000`, `0011` when the middle value is not sampled.
**Prevention:** [SV-RTL-055](sv-code-standard.md#sv-rtl-055). Check the publishing
sequence in the source domain. Verify the receiver's actual transport or FIFO
contract, and keep [SV-RTL-047](sv-code-standard.md#sv-rtl-047) physical constraints.
**Detection:** use multiple source advances between destination observations,
source wrap, a prohibited batch advance, and reset/restart. A destination
`$onehot0` failure alone is not evidence of a broken status-pointer crossing.

**Context.** source publication versus destination observation. Module-body
checkers for a four-bit Gray pointer in a qualified asynchronous FIFO whose
receiving protocol permits skipped intermediate pointer values. Clocks and reset
signals belong to their named domains. Each reset is asserted before operation;
reset recovery is separately verified. Unknown samples are rejected in a
four-state execution. The first sample after reset establishes checker history.
This profile is not interchangeable with a macro requiring every source count
to be observed. Neither checker measures analog metastability or route skew.

**Counterexample.**

```systemverilog
logic dst_history_valid_q;
always_ff @(posedge clk_dst_i or negedge rst_dst_ni) begin
  if (!rst_dst_ni) dst_history_valid_q <= 1'b0;
  else dst_history_valid_q <= 1'b1;
end

a_dst_known: assert property (@(posedge clk_dst_i)
  disable iff (rst_dst_ni !== 1'b1) !$isunknown(gray_dst_i));
a_dst_one_change: assert property (@(posedge clk_dst_i)
  disable iff (rst_dst_ni !== 1'b1)
  (dst_history_valid_q && !$isunknown({gray_dst_i, $past(gray_dst_i)}))
  |-> $onehot0(gray_dst_i ^ $past(gray_dst_i)));
```

**Example.**

```systemverilog
logic src_history_valid_q;
always_ff @(posedge clk_src_i or negedge rst_src_ni) begin
  if (!rst_src_ni) src_history_valid_q <= 1'b0;
  else src_history_valid_q <= 1'b1;
end

a_src_known: assert property (@(posedge clk_src_i)
  disable iff (rst_src_ni !== 1'b1) !$isunknown(gray_src_i));
a_src_one_change: assert property (@(posedge clk_src_i)
  disable iff (rst_src_ni !== 1'b1)
  (src_history_valid_q && !$isunknown({gray_src_i, $past(gray_src_i)}))
  |-> $onehot0(gray_src_i ^ $past(gray_src_i)));
```

**Why the correction works.** It checks adjacent publications, where the
one-bit-or-hold invariant actually applies. This source property is necessary
for this encoding profile but is not a complete FIFO proof. The destination
still needs ordering, occupancy, delivery, and reset properties appropriate to
its complete design; a known-value check alone cannot establish those properties.

**Primary reference:** a dual-clock FIFO with Gray-coded pointers, source pointer generation, independently
clocked destination, and delayed remote pointer use. The skipped-sample witness is a direct deduction from
that stated sampling architecture and the Gray sequence, rather than a claim that every Gray-crossing macro
permits skipped counts.

---

<a id="sv-pit-078"></a>

### SV-PIT-078: The wake request is stored on the clock that must wake

**Condition/symptom:** a block enters sleep and never resumes, or loses a brief
wake condition while its functional clock is stopped.
**Cause:** the pending-wake register or the only controller able to enable the
clock depends on the stopped clock. Combinationally forwarding an asynchronous
wake pulse into a clock gate creates a different implementation hazard.
**Prevention:** [SV-ARC-039](sv-module-architecture.md#sv-arc-039). Detect and retain
wake in infrastructure that is alive in the stopped state, then transfer a
persistent request through the qualified restart protocol.
**Detection:** stop the target clock completely, produce a qualified wake event,
and require the controller to retain it until the target's wake acknowledgement.
Also test a simultaneous new wake and acknowledgement, reset, and wake during
shutdown. An always-running-clock test misses this failure.

**Context.** retain one coalescible wake condition. `wake_event_aon_i` is a
one-cycle event already qualified to the always-on `clk_aon_i`; capturing a raw
external pulse requires its own width/handshake and CDC contract.
`wake_ack_aon_i` is a qualified acknowledgement that the always-on controller
has completed wake. Repeated events may coalesce while pending; an event-counting
interface requires a queue or counter instead. Always-on reset is asserted before
operation. The output drives the always-on restart controller, not a raw clock
gate input.

**Counterexample.**

```systemverilog
logic wake_pending_q;
always_ff @(posedge clk_managed_i or negedge rst_aon_ni) begin
  if (!rst_aon_ni) wake_pending_q <= 1'b0;
  else if (wake_event_aon_i) wake_pending_q <= 1'b1;
  else if (wake_ack_aon_i) wake_pending_q <= 1'b0;
end
assign wake_pending_o = wake_pending_q;
```

**Example.**

```systemverilog
logic wake_pending_q;
always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
  if (!rst_aon_ni) wake_pending_q <= 1'b0;
  else if (wake_event_aon_i) wake_pending_q <= 1'b1;
  else if (wake_ack_aon_i) wake_pending_q <= 1'b0;
end
assign wake_pending_o = wake_pending_q;
```

**Why the correction works.** Event capture remains clocked while the target
sleeps. A new event wins over clearing the previous request on the same edge,
and the pending level persists until acknowledged. Always-on placement, supply,
reset, clock availability, and the input qualification are integration
obligations; the register's name does not establish them.

**Primary references:** [Arm IHI 0068D](https://documentation-service.arm.com/static/617a637283e60c5c768e2241),
QACTIVE behavior and externally initiated wake;
[OpenTitan power manager](https://opentitan.org/book/hw/ip/pwrmgr/doc/theory_of_operation.html),
always-on slow FSM and wakeup recording. This coalescing latch is an original
illustration, not copied implementation code.

---

<a id="sv-pit-079"></a>

### SV-PIT-079: A zero isolation clamp asserts an active-low request

**Condition/symptom:** an always-on receiver observes a write, interrupt, or
request exactly when its producer powers down.
**Cause:** every boundary output is clamped low even though some controls are
asserted low. A stable zero can be an active command.
**Prevention:** [SV-ARC-040](sv-module-architecture.md#sv-arc-040). Review the
inactive value and ownership of each signal against its protocol. Reconcile the
same truth table with the physical isolation strategy and cell configuration.
**Detection:** for every boundary control, assert isolation while the unisolated
source is both inactive and active, then verify the permitted receiver behavior.
Power-aware verification must additionally exercise unavailable and restoring
source supplies. Check return-channel ready/credit behavior independently.

**Context.** behavioral truth table for an isolated interface. These complete
modules model an active-low request and an active-high response-valid signal.
`isolate_i` is a known control from a live domain. The model deliberately shows
only observable clamp semantics; synthesis of a normal ternary mux is not a
qualified physical isolation-cell implementation. Source values can be unknown
while isolated, but must satisfy the interface contract before isolation is
released. Shutdown/release sequencing is specified separately in SV-ARC-040.

**Counterexample.**

```systemverilog
module boundary_clamp_model (
  input  logic isolate_i,
  input  logic request_ni,
  input  logic response_valid_i,
  output logic request_no,
  output logic response_valid_o
);
  assign request_no = isolate_i ? 1'b0 : request_ni;
  assign response_valid_o = isolate_i ? 1'b0 : response_valid_i;
endmodule
```

**Example.**

```systemverilog
module boundary_clamp_model (
  input  logic isolate_i,
  input  logic request_ni,
  input  logic response_valid_i,
  output logic request_no,
  output logic response_valid_o
);
  assign request_no = isolate_i ? 1'b1 : request_ni;
  assign response_valid_o = isolate_i ? 1'b0 : response_valid_i;
endmodule
```

**Why the correction works.** With isolation asserted, both signals represent
inactivity in this declared protocol. The corrected value for `request_no` is
one because zero requests service. Other signals can require other clamp values,
retention, or an explicit disconnect protocol; this pair supplies no universal
polarity rule for them.

**Primary reference:** [OpenTitan AST interfaces](https://opentitan.org/book/hw/top_earlgrey/ip/ast/doc/interfaces.html)
for explicit live-domain isolation controls and ordering. The polarity witness
is the original Boolean consequence of the active-low protocol defined above;
it is not a claim that the cited AST exposes this example interface.

---

<a id="sv-pit-080"></a>

### SV-PIT-080: A shared clock is mistaken for protection against asynchronous reset assertion

**Condition/symptom:** a live receiver can sample a source register during an
asynchronous transition even though both registers use the same functional clock.
**Cause:** asserting the source's independent asynchronous reset changes its
output without waiting for that clock. Synchronizing reset deassertion does not
remove the assertion-side path to a receiver that remains active.
**Prevention:** [SV-RTL-041](sv-code-standard.md#sv-rtl-041). Use a reviewed RDC
strategy: for example, establish receiver hold/isolation before source reset,
reset the receiver in a proven safe order, or use a qualified crossing where the
information contract permits one. Do not infer safety from shared-clock names.
**Detection:** structural RDC analysis and the implemented control/timing
contract must cover the source reset while the receiver runs. Exercise reset
near receiver edges and verify hold/recovery ordering. Ordinary digital
simulation does not model analog metastability or prove that a hold arrived
early enough.

**Context.** hold an observation register before resetting its producer. Both
modules use the same `clk_i`. The receiver may pause observations during source
maintenance. In the corrected integration, the reset sequencer asserts the
receiver-local, timed `receiver_hold_i`, completes the required hold
acknowledgement, and only then asserts `src_rst_ni`. Hold remains asserted until
source reset is released through its qualified infrastructure and the source
value is valid and stable. The source input and hold meet their local timing
requirements. This is not a lossless transport for every source value.

**Counterexample.**

```systemverilog
module reset_boundary_observer (
  input  logic clk_i, src_rst_ni, dst_rst_ni,
  input  logic source_value_i, receiver_hold_i,
  output logic observed_o
);
  logic source_q;
  always_ff @(posedge clk_i or negedge src_rst_ni) begin
    if (!src_rst_ni) source_q <= 1'b0;
    else source_q <= source_value_i;
  end
  always_ff @(posedge clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) observed_o <= 1'b0;
    else observed_o <= source_q;
  end
endmodule
```

**Example.**

```systemverilog
module reset_boundary_observer (
  input  logic clk_i, src_rst_ni, dst_rst_ni,
  input  logic source_value_i, receiver_hold_i,
  output logic observed_o
);
  logic source_q;
  always_ff @(posedge clk_i or negedge src_rst_ni) begin
    if (!src_rst_ni) source_q <= 1'b0;
    else source_q <= source_value_i;
  end
  always_ff @(posedge clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) observed_o <= 1'b0;
    else if (!receiver_hold_i) observed_o <= source_q;
  end
endmodule
```

**Why the correction works.** Under the stated sequencing and implementation
contract, the receiver holds its own state before the asynchronous source change
can reach its sampling input. Asserting hold at the same instant as source reset
does not establish this protection. The correction therefore depends on the
sequencer and physical RDC/timing evidence, not merely the added `if` statement.

**Primary reference:** Wanggen Shi, Yuxin You, and Kurt Takara,
[Build Reliable and Efficient Reset Networks with a Comprehensive Reset Domain Crossing Verification
Solution][ref-build-reliable-and-efficient-reset-networks-with-a-c],
DVCon Europe 2020, reset-assertion metastability problem and mux/clock isolation
or reset-order solutions. The code and maintenance contract above are original.

---

<a id="sv-pit-081"></a>

### SV-PIT-081: Per-chain MTBF is mistaken for the design reliability budget

**Condition/symptom:** each reported synchronizer appears to meet an MTBF target,
but the combined crossing population does not meet the allocated design budget.
**Cause:** review takes the minimum individual MTBF, or counts only visible
warning paths, instead of aggregating the assessed failure rates. Optimistic
data-transition activity, wrong clock modes, or unreviewed implementation corners
can invalidate the individual inputs before aggregation even begins.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040). Inventory the physical
chains, qualify the device/cell model, and record actual input-transition rates,
receiving frequencies, available settling time, and operating conditions. Use
the assessment's stated system failure model to combine rates and allocate a
budget. Do not substitute switching-power settings for the tool's metastability
activity settings without checking its documented semantics.
**Detection:** compare inventory and report populations; inspect first-stage
transition-rate assumptions, fastest receiving modes, and post-implementation
settling time. A two-chain arithmetic witness catches a minimum-versus-rate-sum
mistake, but does not validate the physical MTBF estimates.

**Context.** an illustrative constant-rate aggregation. These Python snippets
use fictional, already-assessed MTBF inputs in hours. Assume independent constant
failure rates and that failure of either chain counts as a system failure. Under
that model the combined rate is the sum of the individual rates. Common-cause
failures, dependence, duplicate counting of one physical chain, diagnostic
coverage, recovery, and mission-specific consequences require a separate system
model. The numbers below are arithmetic inputs, not measurements or a recommended
hardware reliability target.

**Counterexample.**

```python
chain_mtbf_hours = {"status_crossing": 10_000.0, "wake_crossing": 10_000.0}
required_system_mtbf_hours = 7_500.0

system_mtbf_hours = min(chain_mtbf_hours.values())
accepted = system_mtbf_hours >= required_system_mtbf_hours
print(system_mtbf_hours, accepted)  # 10000.0 True: the wrong conclusion.
```

**Example.**

```python
from math import isfinite

chain_mtbf_hours = {"status_crossing": 10_000.0, "wake_crossing": 10_000.0}
required_system_mtbf_hours = 7_500.0

if not chain_mtbf_hours or any(
    not isfinite(value) or value <= 0.0 for value in chain_mtbf_hours.values()
):
    raise ValueError("Expected an inventoried set of positive finite MTBF inputs")

system_failure_rate_per_hour = sum(
    1.0 / value for value in chain_mtbf_hours.values()
)
system_mtbf_hours = 1.0 / system_failure_rate_per_hour
accepted = system_mtbf_hours >= required_system_mtbf_hours
print(system_mtbf_hours, accepted)  # 5000.0 False under the stated model.
```

**Why the correction works.** Both chains contribute to the assumed failure
rate. Taking their minimum MTBF omits one contribution. More synchronizer stages
can increase settling time in an appropriate implementation, but a stage count
or an RTL proof alone supplies neither a device MTBF nor a complete design
reliability assessment.

**Primary references:** [Altera, Understanding Metastability in FPGAs,
WP-01082][ref-altera-understanding-metastability-in-fpgas-wp-01082],
calculation and design-rate aggregation; and
[Quartus Prime Pro Design Recommendations, Synchronizer Data Toggle Rate in MTBF
Calculation][ref-quartus-prime-pro-design-recommendations-synchronize],
explicit activity semantics. The historical white paper's device constants must
not be transferred to a different device, process, or implementation.

---

<a id="sv-pit-082"></a>

### SV-PIT-082: Removing a reset assignment leaves an unintended hold

**Condition/symptom:** a supposedly free-running datapath still has a reset-controlled
enable or feedback path, preventing the intended mapping or reset-fanout reduction.
**Cause:** a register assignment was deleted from a reset branch while the update
remained inside that branch's `else`.
**Prevention:** [SV-RTL-038](sv-code-standard.md#sv-rtl-038) and
[SV-RTL-054](sv-code-standard.md#sv-rtl-054).
**Detection:** inspect behavior during reset and the inferred register controls; compare
the actual reset and enable connectivity with the intended datapath contract.

**Context.** Module-body alternatives for a 16-bit sample
register that must sample every rising edge, including edges during control reset.
Only validity requires asynchronous reset; the output must be zero while invalid.
No data-erasure requirement applies to this example. Clock and reset release meet
the domain contract.

**Counterexample.**

```systemverilog
logic [15:0] sample_q;
logic valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    valid_q <= 1'b0;
  end else begin
    sample_q <= sample_i;
    valid_q <= valid_i;
  end
end
assign sample_o = valid_q ? sample_q : 16'd0;
assign valid_o = valid_q;
```

**Example.**

```systemverilog
logic [15:0] sample_q;
logic valid_q;
always_ff @(posedge clk_i) begin
  sample_q <= sample_i;
end
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) valid_q <= 1'b0;
  else         valid_q <= valid_i;
end
assign sample_o = valid_q ? sample_q : 16'd0;
assign valid_o = valid_q;
```

**Why the correction works.** The first process holds `sample_q` whenever reset is
asserted. An omitted assignment describes retention, not independent sampling.
Separate processes express the two required update policies. A register that is
intentionally required to hold during reset needs its own documented policy; this
example does not prohibit such a contract.

**Technical basis:** [AMD UG949, Issues When Trying to Eliminate Reset in HDL
Code][ref-amd-ug949-issues-when-trying-to-eliminate-reset-in-h].
The example is original and makes its sampling requirement explicit.

---

<a id="sv-pit-083"></a>

### SV-PIT-083: A new-request qualifier disables an accepted operation

**Condition/symptom:** an operation returns zero or stale data after its requester drops
`valid`, despite the request having been accepted earlier.
**Cause:** operand isolation follows the current input request instead of the lifetime
of the accepted computation.
**Prevention:** [SV-RTL-056](sv-code-standard.md#sv-rtl-056) and
[SV-ARC-010](sv-module-architecture.md#sv-arc-010).
**Detection:** accept an operation, remove the request, vary unrelated inputs, and delay
completion; verify the original accepted operands still determine the result.

**Context.** Module-body alternatives for a delayed,
unsigned 16-by-16 multiplication. A separate controller supplies `accept_i`,
`operation_active_i`, and `finish_i`: it accepts only when idle, keeps the operation
active from the acceptance edge through the finishing edge, and never accepts and
finishes at the same edge. `finish_i` implies `operation_active_i`. Only a completed
`product_q` is observable. The requester may deassert `req_valid_i` after acceptance.
These fragments implement operand storage and use; they do not implement the controller.

**Counterexample.**

```systemverilog
logic [15:0] lhs_q, rhs_q;
logic [31:0] lhs_operand, rhs_operand;
logic [31:0] product_q;
assign lhs_operand = req_valid_i ? {16'd0, lhs_q} : 32'd0;
assign rhs_operand = req_valid_i ? {16'd0, rhs_q} : 32'd0;
always_ff @(posedge clk_i) begin
  if (accept_i) begin
    lhs_q <= lhs_i;
    rhs_q <= rhs_i;
  end
  if (finish_i) product_q <= lhs_operand * rhs_operand;
end
```

**Example.**

```systemverilog
logic [15:0] lhs_q, rhs_q;
logic [31:0] lhs_operand, rhs_operand;
logic [31:0] product_q;
assign lhs_operand = operation_active_i ? {16'd0, lhs_q} : 32'd0;
assign rhs_operand = operation_active_i ? {16'd0, rhs_q} : 32'd0;
always_ff @(posedge clk_i) begin
  if (accept_i) begin
    lhs_q <= lhs_i;
    rhs_q <= rhs_i;
  end
  if (finish_i) product_q <= lhs_operand * rhs_operand;
end
```

**Why the correction works.** The retained operand pair belongs to the accepted
operation. For a request accepting `7` and `9`, a later finish must produce `63` even
if `req_valid_i` is already low. The operation-lifetime qualifier preserves that use.
Cancellation must suppress completion through the controller's separate contract;
dropping a request signal is not retroactive cancellation.

**Technical basis:** [AMD UG949, Gate Clock or Data Paths][ref-amd-ug949-gate-clock-or-data-paths]
identifies application dependencies as necessary gating information. The transaction
lifetime failure and correction above are an original consequence of the explicitly
stated acceptance contract.

---

<a id="sv-pit-084"></a>

### SV-PIT-084: Arithmetic reassociation moves a specified quantization boundary

**Condition/symptom:** a rebalanced adder tree or DSP refactor changes results near
rounding, clipping, or overflow boundaries while real-number test vectors still agree.
**Cause:** an optimization treats arithmetic as associative across an intermediate
finite-width conversion that is part of the algorithm.
**Prevention:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019),
[SV-ARC-022](sv-module-architecture.md#sv-arc-022), and
[SV-ARC-026](sv-module-architecture.md#sv-arc-026).
**Detection:** compare against an independent bit-accurate model with the same ordered
conversions; include opposite-sign cancellation, intermediate overflow, and rounding
halfway cases.

**Context.** Module-body alternatives for three signed
eight-bit inputs. The specified operation is `sat8(sat8(a+b)+c)`, with saturation to
the interval `[-128,127]` after each addition. The order of the two saturations is
part of the contract. `sum_o` is signed and eight bits wide.

**Counterexample.**

```systemverilog
typedef logic signed [7:0] sample_t;
function automatic sample_t add_s8_saturating(
  input sample_t lhs, input sample_t rhs
);
  logic signed [8:0] wide_sum;
  wide_sum = $signed({lhs[7], lhs}) + $signed({rhs[7], rhs});
  if (wide_sum > 9'sd127)  return 8'sd127;
  if (wide_sum < -9'sd128) return 8'sh80;
  return sample_t'(wide_sum);
endfunction
assign sum_o = add_s8_saturating(a_i, add_s8_saturating(b_i, c_i));
```

**Example.**

```systemverilog
typedef logic signed [7:0] sample_t;
function automatic sample_t add_s8_saturating(
  input sample_t lhs, input sample_t rhs
);
  logic signed [8:0] wide_sum;
  wide_sum = $signed({lhs[7], lhs}) + $signed({rhs[7], rhs});
  if (wide_sum > 9'sd127)  return 8'sd127;
  if (wide_sum < -9'sd128) return 8'sh80;
  return sample_t'(wide_sum);
endfunction
assign sum_o = add_s8_saturating(add_s8_saturating(a_i, b_i), c_i);
```

**Why the correction works.** For `a=100`, `b=100`, and `c=-100`, the required sequence
returns `27`: the first sum clips to `127`, then subtracts `100`. Reassociation returns
`100`. Accumulating all terms exactly and saturating once would also return `100`,
which is a different numerical contract here. Reassociation within an exact-width
region can be valid; its proof must account for widths, signedness, and every later
conversion. Tree shape and pipeline choices still require target-specific PPA evidence.

**Technical basis:** [Arm CMSIS-DSP v1.17.1 FIR arithmetic
contracts][ref-arm-cmsis-dsp-v1-17-1-fir-arithmetic-contracts]
explicitly identify accumulator precision and the position of output conversions;
they illustrate why those boundaries belong in a numerical contract. This is a
software arithmetic reference, not an SV coding mandate. [Altera Design Recommendations,
Adder Trees](https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/adder-trees)
motivates evaluating tree structure for the selected FPGA. The saturation
counterexample and its SystemVerilog implementation are original.

---

<a id="sv-pit-085"></a>

### SV-PIT-085: A fast fork branch receives one transaction more than once

**Condition/symptom:** one branch observes repeated deliveries while another is
stalled, although the original input has not completed a second transfer.
**Cause:** broadcast valid is driven identically to every branch, while input
ready requires all branches to be ready. A branch that already accepted the item
continues to see a valid offer.
**Prevention:** [SV-ARC-041](sv-module-architecture.md#sv-arc-041): track delivery
per selected branch and hold its payload until every required branch has consumed
it. Do not require coincident readiness unless the downstream contracts provide it.
**Detection:** hold one branch ready and the other stalled for several cycles;
then alternate readiness so that it never coincides. Count accepted transaction
identities independently at each branch.

**Context.** Complete two-way broadcast of 8-bit
items. Both branches must receive each accepted item exactly once. Reset is a
coordinated cancellation of all in-flight items at both consumers; effects already
committed before reset are governed by the system's cancellation contract. The
correct example intentionally holds one item and accepts a replacement only
after both branches finish, so its best input rate is one item every two cycles.
This simple baseline makes ownership visible; a faster design needs its own checks.

**Counterexample.**

```systemverilog
module broadcast_pair (
  input  logic clk_i, rst_ni, in_valid_i,
  input  logic [7:0] in_data_i,
  input  logic [1:0] out_ready_i,
  output logic in_ready_o,
  output logic [1:0] out_valid_o,
  output logic [7:0] out_data_o
);
  assign in_ready_o = rst_ni && (&out_ready_i);
  assign out_valid_o = {2{rst_ni && in_valid_i}};
  assign out_data_o = in_data_i;
endmodule : broadcast_pair
```

**Example.**

```systemverilog
module broadcast_pair (
  input  logic clk_i, rst_ni, in_valid_i,
  input  logic [7:0] in_data_i,
  input  logic [1:0] out_ready_i,
  output logic in_ready_o,
  output logic [1:0] out_valid_o,
  output logic [7:0] out_data_o
);
  logic [1:0] pending_q;
  logic [7:0] data_q;
  assign in_ready_o = rst_ni && (pending_q == 2'b00);
  assign out_valid_o = pending_q & {2{rst_ni}};
  assign out_data_o = data_q;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q <= 2'b00;
      data_q <= '0;
    end else if (in_valid_i && in_ready_o) begin
      pending_q <= 2'b11;
      data_q <= in_data_i;
    end else begin
      pending_q <= pending_q & ~out_ready_i;
    end
  end
endmodule : broadcast_pair
```

**Why the correction works.** Each accepted input creates one pending obligation
per branch. A ready branch clears only its own valid bit on the transfer edge;
the other branch retains its obligation and the shared data remains unchanged.
The module accepts no new input until both obligations are complete.

**Technical basis:** a buffered stream fork and LaForest's [fork progress
caveat](https://fpgacpu.ca/fpga/Pipeline_Fork_Blocking.html). The code above is an original buffered
illustration, not a copy or verification of those implementations.

---

<a id="sv-pit-086"></a>

### SV-PIT-086: Ordering ownership is released before the response completes

**Condition/symptom:** individually legal transactions to different targets form
a circular response wait, or a destination restriction appears present but does
not remain effective while responses are outstanding.
**Cause:** the design releases an ordering/resource obligation when a request is
accepted downstream rather than when its terminal response is retired. Request
channel completion and transaction completion are different events.
**Prevention:** [SV-ARC-042](sv-module-architecture.md#sv-arc-042) and
[SV-ARC-014](sv-module-architecture.md#sv-arc-014): retain each obligation for its
actual lifetime and review composed resource dependencies.
**Detection:** two requesters each issue to destinations in opposite orders;
targets choose different response orders allowed by the protocol. Stall responses
and check that ordering ownership persists through the final response handshake.

**Context.** Module-body accounting for the admission
policy in SV-ARC-042. `pending_q` is a three-bit count bounded to four by admission,
and `owner_q` is a one-bit destination. `issue_fire` is the accepted fabric request;
`retire_fire_i` is the accepted terminal response for one existing transaction.
The fabric produces no unsolicited or duplicate responses, and at least one cycle
separates initial request issue from its response. Reset is coordinated with the
fabric. The request/response ledgers must be checked independently of this counter.

**Counterexample.**

```systemverilog
logic [2:0] pending_q;
logic owner_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    pending_q <= 3'd0;
    owner_q <= 1'b0;
  end else if (issue_fire) begin
    owner_q <= request_target_i;
    pending_q <= 3'd0; // Wrong: request acceptance is treated as completion.
  end
end
```

**Example.**

```systemverilog
logic [2:0] pending_q;
logic owner_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    pending_q <= 3'd0;
    owner_q <= 1'b0;
  end else begin
    unique case ({issue_fire, retire_fire_i})
      2'b10: pending_q <= pending_q + 3'd1;
      2'b01: pending_q <= pending_q - 3'd1;
      default: pending_q <= pending_q;
    endcase
    if (issue_fire && (pending_q == 3'd0))
      owner_q <= request_target_i;
  end
end
```

**Why the correction works.** The count includes accepted requests whose
responses have not yet been retired. The admission gate therefore continues to
restrict the destination throughout their lifetime. Simultaneous issue and
retirement preserve occupancy; the owner changes only when an empty class accepts
new work. This removes the illustrated premature-release defect, while the full
system still requires the dependency review specified by SV-ARC-042.

**Technical basis:** AMD PG059 v2.1 [documented cross-destination deadlock][ref-documented-cross-destination-deadlock]
and [single-destination policy lifetime][ref-single-destination-policy-lifetime].

---

<a id="sv-pit-087"></a>

### SV-PIT-087: Responses overflow a FIFO that was not full at request issue

**Condition/symptom:** a fixed-latency memory or accelerator response arrives
when the response buffer cannot accept it, despite every issue decision observing
available buffer space.
**Cause:** admission counts only responses already buffered and omits responses
that accepted requests will produce later. An unbackpressurable completion has
already consumed a future capacity obligation.
**Prevention:** [SV-ARC-016](sv-module-architecture.md#sv-arc-016) and
[SV-ARC-038](sv-module-architecture.md#sv-arc-038): reserve completion capacity at
request issue and release it at the contract's actual capacity-release event.
**Detection:** stall the consumer, issue requests during the memory latency, and
compare all issued-but-unconsumed responses with total available storage. Exercise
minimum depth and simultaneous issue/consumption at full and empty boundaries.

**Context.** Admission fragment for four exclusive
response slots and a memory that emits one unbackpressurable response per accepted
request, no sooner than the next cycle and at most one arrival per cycle. The FIFO
enqueue port accepts that arrival whenever its reserved slot exists; the memory
and FIFO arrival-bandwidth contract is qualified separately from storage capacity.
The FIFO consumes each response exactly once; `response_fire_i` is its consumer
handshake. A response is either in flight
or in the FIFO until that event. The FIFO cannot be occupied by other producers.
All old requests/responses are drained or reconciled before reset releases issue.
The complete payload FIFO and memory interface are separate implementation units.

**Counterexample.**

```systemverilog
logic issue_fire;
assign memory_request_valid_o = rst_ni && request_valid_i
                              && !response_fifo_full_i;
assign request_ready_o = rst_ni && memory_request_ready_i
                       && !response_fifo_full_i;
assign issue_fire = memory_request_valid_o && memory_request_ready_i;
```

**Example.**

```systemverilog
logic [2:0] reserved_q;
logic room, issue_fire;
assign room = reserved_q < 3'd4;
assign memory_request_valid_o = rst_ni && request_valid_i && room;
assign request_ready_o = rst_ni && memory_request_ready_i && room;
assign issue_fire = memory_request_valid_o && memory_request_ready_i;
always_ff @(posedge clk_i) begin
  if (!rst_ni) reserved_q <= 3'd0;
  else begin
    unique case ({issue_fire, response_fire_i})
      2'b10: reserved_q <= reserved_q + 3'd1;
      2'b01: reserved_q <= reserved_q - 3'd1;
      default: reserved_q <= reserved_q;
    endcase
  end
end
```

**Why the correction works.** The reservation starts when the operation becomes
unavoidable, before its response occupies a FIFO slot. It ends when the consumer
removes that response. Consequently the count includes both in-flight and buffered
results. The conservative example does not reuse a just-freed full-buffer slot
until the next cycle; a same-cycle optimization must match the actual FIFO contract.
Responses to cancelled requests still consume their reservation until drained or
otherwise safely reconciled.

**Technical basis:** a stream-to-memory adapter and the response protocol in [Ibex instruction
fetch][ref-ibex-instruction-fetch]. The capacity rule is this guide's policy; the example does not
instantiate or verify those external blocks.

---

<a id="sv-pit-088"></a>

### SV-PIT-088: A partial write gives corrupt retained bytes a fresh valid codeword

**Condition/symptom:** a memory word contains incorrect untouched bytes after a
partial write, yet a later integrity check reports a valid codeword.
**Cause:** read-modify-write merges new bytes with raw, uninitialized, or
uncorrectable old data and generates fresh integrity bits over that mixture.
Re-encoding does not establish that the retained data was correct.
**Prevention:** [SV-ARC-043](sv-module-architecture.md#sv-arc-043): validate and,
where supported, correct the old word before merging. Reject or explicitly poison
an update that cannot preserve valid old bytes. Initialize before partial writes,
or use another specified policy that establishes valid untouched bytes.
**Detection:** inject an error into an untouched byte, perform a byte write, and
compare all bytes against the architectural reference as well as checking the
syndrome. Cover correctable, uncorrectable, and never-initialized locations.

**Context.** Combinational decision fragment for a
write to byte zero of a 32-bit word. `partial_commit_i` is an aligned candidate
commit under exclusive location ownership. `corrected_old_i` comes from the
qualified decoder of the same old word. `old_initialized_i` covers all four bytes.
`encoder_request_o` is the only event that permits the external encoder/writeback
path to replace the codeword; `error_response_o` completes the rejected transaction.

**Counterexample.**

```systemverilog
assign replacement_data_o = {raw_old_i[31:8], new_byte_i};
assign encoder_request_o = partial_commit_i;
assign error_response_o = 1'b0;
```

**Example.**

```systemverilog
logic retained_bytes_usable;
assign retained_bytes_usable = old_initialized_i && !uncorrectable_i;
assign replacement_data_o = {corrected_old_i[31:8], new_byte_i};
assign encoder_request_o = partial_commit_i && retained_bytes_usable;
assign error_response_o = partial_commit_i && !retained_bytes_usable;
```

**Why the correction works.** A correctable error in an untouched byte is removed
before that byte is preserved. Uncorrectable and uninitialized old words never
produce a writeback request in this profile. A full-word replacement has different
preconditions and is handled explicitly by SV-ARC-043; the partial-write gate must
not be bypassed merely because new ECC can be computed.

**Technical basis:** OpenTitan SRAM controller [RMW integrity policy][ref-rmw-integrity-policy]
and AMD AM011 [uncorrectable RMW refusal][ref-uncorrectable-rmw-refusal].
The error policy here is explicit and need not match every product's chosen response.

---

<a id="sv-pit-089"></a>

### SV-PIT-089: Background repair overwrites a newer foreground write

**Condition/symptom:** a legitimate write disappears after a scrubber corrects an
older value from the same location.
**Cause:** the repair operation releases exclusivity at read completion, while
its delayed writeback still contains the old data version. An intervening
foreground write updates the location before stale repair data is written back.
**Prevention:** [SV-ARC-043](sv-module-architecture.md#sv-arc-043): serialize all
conflicting writers through writeback/abort, or validate the data version and
retry/discard stale repair with an explicit version-wrap policy.
**Detection:** inject an error, pause repair after its read, write a new value
through every other port, then resume repair. Check that the most recent accepted
architectural write survives and that nonconflicting work follows the declared
concurrency policy.

**Context.** Module-body ownership fragment for a
conservative whole-memory repair lock. `repair_begin_i` is a one-cycle event raised
only while idle, with no earlier foreground write in flight and no foreground
offer being held awaiting grant. It acquires ownership before any repair read can
issue. All foreground writers share this gate; their
grant is their actual commit edge. The separate repair sequencer holds its decoded
data and address. `repair_done_i` means its writeback committed or an abort has
drained all repair operations; `repair_read_done_i` means only its read completed.
Begin and done do not coincide. Reset coordinates both paths and cancels no
untracked memory side effect. Address-specific locks are a possible optimization.

**Counterexample.**

```systemverilog
logic repair_active_q;
assign foreground_write_req_o = rst_ni && foreground_write_valid_i
                             && !repair_active_q && !repair_begin_i;
assign foreground_write_ready_o = rst_ni && foreground_write_grant_i
                               && !repair_active_q && !repair_begin_i;
assign repair_read_allowed_o = rst_ni && repair_active_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) repair_active_q <= 1'b0;
  else if (repair_begin_i) repair_active_q <= 1'b1;
  else if (repair_read_done_i) repair_active_q <= 1'b0;
end
```

**Example.**

```systemverilog
logic repair_active_q;
assign foreground_write_req_o = rst_ni && foreground_write_valid_i
                             && !repair_active_q && !repair_begin_i;
assign foreground_write_ready_o = rst_ni && foreground_write_grant_i
                               && !repair_active_q && !repair_begin_i;
assign repair_read_allowed_o = rst_ni && repair_active_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) repair_active_q <= 1'b0;
  else if (repair_begin_i) repair_active_q <= 1'b1;
  else if (repair_done_i) repair_active_q <= 1'b0;
end
```

**Why the correction works.** No foreground write can commit between repair's
read and its completed writeback or drained abort. Blocking also covers the edge
that starts repair, so acquisition does not race a same-cycle foreground write.
The fragment deliberately serializes more addresses than necessary. It does not
make an unsynchronized second memory port safe; every conflicting owner must
participate in the lock or another reviewed coherence mechanism.

**Technical basis:** Intel 7300 MCH datasheet 318082-001, sections 7.3.8–7.3.10,
[PDF](https://web.archive.org/web/20240204055021/https://www.intel.com/content/dam/doc/datasheet/7300-chipset-memory-controller-hub-datasheet.pdf).
Its documented blocking of conflicting accesses during correction illustrates the
ownership principle. This historical source is used for a concurrency pattern,
not as a current product recommendation.

---

<a id="sv-pit-090"></a>

### SV-PIT-090: A read bypasses an accepted write that has not reached memory

**Condition/symptom:** a read returns the old value after the interface accepted
an earlier write to the same location.
**Cause:** a write buffer, scrambling pipeline, or technology adapter delays
physical commitment, while the read path observes only the underlying array.
Behavioral same-cycle read-during-write tests do not cover this deferred-write hazard.
**Prevention:** [SV-ARC-018](sv-module-architecture.md#sv-arc-018) and
[SV-ARC-014](sv-module-architecture.md#sv-arc-014): define the write visibility
point and preserve the promised order using qualified forwarding, interlocking,
or an explicitly weaker contract. Partial-write forwarding must merge byte masks
and preserve the integrity policy of SV-ARC-043.
**Detection:** delay physical write completion, issue a same-address read after
write acceptance, and compare the returned value against the specified visibility
point. Exercise partial masks, different addresses, and the commit/issue boundary.

**Context.** Admission fragment for an ordered
single-request input stream and one full-word pending write. Both compared
addresses are canonical aligned word indices for the same integrity granule;
different byte addresses of one word cannot evade the comparison. `pending_write_q`
retains its address until the physical write is committed and visible to a later
read. The input stream does not accept a new write on the same cycle as a read,
or while an earlier offered read is held stalled. New write acceptance and response
tracking are separate owners. Once a read is
issued, the memory's specified read latency and response path are unchanged.
The contract requires a read accepted after a write to see that write's value.

**Counterexample.**

```systemverilog
assign memory_read_valid_o = rst_ni && read_valid_i;
assign read_ready_o = rst_ni && memory_read_ready_i;
assign memory_read_address_o = read_address_i;
```

**Example.**

```systemverilog
logic pending_write_hazard;
assign pending_write_hazard = pending_write_q
                           && (read_address_i == pending_write_address_q);
assign memory_read_valid_o = rst_ni && read_valid_i && !pending_write_hazard;
assign read_ready_o = rst_ni && memory_read_ready_i && !pending_write_hazard;
assign memory_read_address_o = read_address_i;
```

**Why the correction works.** A same-address read does not reach the array until
the older write is visible. The gate permits unrelated addresses and conservatively
waits until the cycle after the pending-write flag clears. Forwarding can avoid
this stall, but it must use the newest applicable accepted write and retain the
correct address, byte mask, and integrity status through the read's response path.
This example does not impose strong ordering on interfaces that explicitly define
weaker visibility semantics.

**Technical basis:** OpenTitan SRAM controller [read/write sequencing and pending
write forwarding](https://opentitan.org/book/hw/ip/sram_ctrl/doc/theory_of_operation.html).
The example chooses interlocking to illustrate the same visibility obligation
without relying on a particular memory macro's collision behavior.

---

<a id="sv-pit-091"></a>

### SV-PIT-091: A multicycle exception relaxes the wrong pins or hold edge

**Condition/symptom:** A nominally slow datapath meets the reported setup target
while its enable/control paths are unchecked at their real rate, or the tool adds
large delays to meet an unintended positive hold requirement.
**Cause:** Applying a multicycle exception to destination cells rather than the
specific data pins, or moving setup without reviewing the resulting hold edges.
An exception changes timing analysis; it does not make RTL hold its operands.
**Prevention:** [SV-RTL-047](sv-code-standard.md#sv-rtl-047): establish the launch,
capture, enable, and operand-stability contract, then constrain exactly its paths.
**Detection:** Inspect selected data and enable pins, effective setup/hold edges,
ignored exceptions, and paths that must remain single-cycle. Test the minimum
legal spacing of enables and every reset/startup transition.

**Context.** one qualified common-clock three-cycle path. Vivado Tcl alternatives
after synthesis. This profile has two 32-bit banks on the same rising-edge clock;
a reviewed common enable permits updates only every third cycle, with the source
held between them. The launch/capture relationship admits three setup cycles and
the original same-edge hold relation. Enable inputs still require single-cycle
timing. The exact `u_filter` names and 32-pin counts are configuration-specific.
Other clock phases/frequencies or `-start`/`-end` selections require their own edge
analysis; setup N / hold N-1 is not a universal formula for arbitrary crossings.

**Counterexample.**

```tcl
set launch_cells [get_cells -hier -filter {NAME =~ u_filter/launch_q_reg*}]
set capture_cells [get_cells -hier -filter {NAME =~ u_filter/capture_q_reg*}]
set_multicycle_path 3 -setup -from $launch_cells -to $capture_cells
```

**Why this is incorrect:** The exception selects valid endpoint pins of the cells,
including enable pins that may change each cycle. It also leaves hold affected by
the moved setup relation, without establishing the intended hold edge.

**Example.**

```tcl
set launch_cells [get_cells -hier -filter {NAME =~ u_filter/launch_q_reg*}]
set capture_cells [get_cells -hier -filter {NAME =~ u_filter/capture_q_reg*}]
set launch_pins [get_pins -of_objects $launch_cells -filter {REF_PIN_NAME == C}]
set capture_pins [get_pins -of_objects $capture_cells -filter {REF_PIN_NAME == D}]
if {[llength $launch_pins] != 32 || [llength $capture_pins] != 32} {
  error "The reviewed 32-bit multicycle endpoint set was not found"
}
set_multicycle_path 3 -setup -from $launch_pins -to $capture_pins
set_multicycle_path 2 -hold -from $launch_pins -to $capture_pins
report_exceptions -ignored -file multicycle_ignored.rpt
report_timing -delay_type max -from $launch_pins -to $capture_pins -file multicycle_setup.rpt
report_timing -delay_type min -from $launch_pins -to $capture_pins -file multicycle_hold.rpt
```

**Why this is correct:** This profile targets data capture pins and restores its
intended hold relationship. Reports must be reviewed for their actual pins/edges;
nonempty collections alone do not prove that the selection is right. The separate
enable paths and all other constraints remain part of timing closure. These Tcl
commands are illustrative and were not executed in Vivado for this delivery.

**Technical basis:** [AMD UG1292 v2024.1, Avoiding Positive Hold Requirements,
p.4][ref-amd-ug1292-v2024-1-avoiding-positive-hold-requiremen]
and [UG903, Multicycle Paths](https://docs.amd.com/r/en-US/ug903-vivado-using-constraints/Multicycle-Paths).

---

<a id="sv-pit-092"></a>

### SV-PIT-092: An in-flight operation observes a later configuration

**Condition/symptom:** A result changes when software updates a mode or threshold
after the request was accepted but before computation completes.
**Cause:** The request captures its payload while a later stage reads live
configuration. Atomic register activation alone does not assign a stable version
to work already in flight.
**Prevention:** [SV-ARC-044](sv-module-architecture.md#sv-arc-044): retain the accepted
configuration or pin a protected bank until every consumer has finished.
**Detection:** Change each configuration field during active work and backpressure;
compare results with the configuration recorded at acceptance, including reset and
cancellation policy.

**Context.** one outstanding range test. Module-body alternatives. A request is
accepted when `request_valid_i && request_ready_o`. The surrounding engine later
asserts `complete_i` for that request while busy; it never completes on the request's
acceptance edge. The result consumer accepts every one-cycle result pulse. Reset
aborts pending work. No simultaneous completion/replacement is admitted.

`limits_i` is an already coherent packed `{lower, upper}` pair of known 16-bit
unsigned bounds with lower <= upper. The producer may publish a different valid
configuration after acceptance. A result must test the captured sample against the
configuration accepted with it. The prefix supplies `range_cfg_t` for that layout.

**Counterexample.**

```systemverilog
logic busy_q;
logic [15:0] sample_q;
assign request_ready_o = rst_ni && !busy_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    busy_q <= 1'b0;
    sample_q <= '0;
    result_valid_o <= 1'b0;
    in_range_o <= 1'b0;
  end else begin
    result_valid_o <= 1'b0;
    if (request_valid_i && request_ready_o) begin
      sample_q <= sample_i;
      busy_q <= 1'b1;
    end else if (complete_i && busy_q) begin
      in_range_o <= (sample_q >= limits_i.lower) &&
                    (sample_q <= limits_i.upper);
      result_valid_o <= 1'b1;
      busy_q <= 1'b0;
    end
  end
end
```

**Why this is incorrect:** A sample of 15 accepted under `[10,20]` incorrectly fails
if the live range changes to `[100,200]` before completion.

**Example.**

```systemverilog
logic busy_q;
logic [15:0] sample_q;
range_cfg_t limits_q;
assign request_ready_o = rst_ni && !busy_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    busy_q <= 1'b0;
    sample_q <= '0;
    limits_q <= '0;
    result_valid_o <= 1'b0;
    in_range_o <= 1'b0;
  end else begin
    result_valid_o <= 1'b0;
    if (request_valid_i && request_ready_o) begin
      sample_q <= sample_i;
      limits_q <= limits_i;
      busy_q <= 1'b1;
    end else if (complete_i && busy_q) begin
      in_range_o <= (sample_q >= limits_q.lower) &&
                    (sample_q <= limits_q.upper);
      result_valid_o <= 1'b1;
      busy_q <= 1'b0;
    end
  end
end
```

**Why this is correct:** Payload and configuration share acceptance and lifetime.
A large configuration may use bank ownership instead of copying; that bank then
needs protection until all outstanding references retire. An epoch tag whose data
bank can be overwritten does not provide this guarantee.

**Technical basis:** [NVDLA ping-pong register ownership][ref-nvdla-ping-pong-register-ownership]
illustrates separation of configuration under preparation from configuration in
use. The captured-range example is this guide's original local illustration.

---

<a id="sv-pit-093"></a>

### SV-PIT-093: Two writers accidentally complete one protected update

**Condition/symptom:** A protected register commits after one write from each of two
initiators, although neither initiator completed its own two-write operation.
**Cause:** A shared phase tracker compares only data while the integration admits
interleaved writers without a global ownership contract.
**Prevention:** [SV-SEC-033](sv-compliance.md#sv-sec-033): serialize the complete
protocol through the declared access paths, or retain and validate an appropriate
owner identity. A software mutex that excludes only one execution context does not
necessarily exclude another core, debug master, or DMA path.
**Detection:** Interleave accepted writes/reads from all admitted initiators;
include identical data, mismatch, phase cancellation, and owner/reset changes.

**Context.** a hardware-owned two-write transaction. Module-body alternatives.
Each accepted full-word `write_event_i` carries a trusted, stable 4-bit initiator
identity and known 32-bit data. Read side effects are excluded from this profile;
`cancel_i` is the authorized explicit phase-cancellation event. Cancellation wins
over a simultaneous write. IDs uniquely identify admitted owners for the phase
lifetime; each owner serializes its own logical two-write operations. A system
permitting interleaved updates within one owner needs a transaction identity or
another serialization mechanism. A second write by another owner must reject
and discard the staged operation; it is not reused as that owner's first write.
After a mismatch, software restarts the affected complete two-write sequence. Error pulses reach a
retaining status owner. The examples implement only functional ownership, not
physical fault resistance or the source of trusted identities.

**Counterexample.**

```systemverilog
logic phase_q;
logic [31:0] staged_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    phase_q <= 1'b0;
    staged_q <= '0;
    committed_value_o <= '0;
    update_error_o <= 1'b0;
  end else begin
    update_error_o <= 1'b0;
    if (cancel_i) phase_q <= 1'b0;
    else if (write_event_i) begin
      if (!phase_q) begin
        staged_q <= write_value_i;
        phase_q <= 1'b1;
      end else begin
        phase_q <= 1'b0;
        if (write_value_i == staged_q) committed_value_o <= write_value_i;
        else update_error_o <= 1'b1;
      end
    end
  end
end
```

**Why this is incorrect:** Owner A's first write of 7 followed by owner B's first
write of 7 causes an unintended commit, despite neither completing its own update.

**Example.**

```systemverilog
logic phase_q;
logic [31:0] staged_q;
logic [3:0] owner_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    phase_q <= 1'b0;
    staged_q <= '0;
    owner_q <= '0;
    committed_value_o <= '0;
    update_error_o <= 1'b0;
  end else begin
    update_error_o <= 1'b0;
    if (cancel_i) phase_q <= 1'b0;
    else if (write_event_i) begin
      if (!phase_q) begin
        staged_q <= write_value_i;
        owner_q <= writer_id_i;
        phase_q <= 1'b1;
      end else begin
        phase_q <= 1'b0;
        if ((writer_id_i == owner_q) && (write_value_i == staged_q))
          committed_value_o <= write_value_i;
        else update_error_o <= 1'b1;
      end
    end
  end
end
```

**Why this is correct:** The second write completes only the original owner's
matching transaction. Global serialization is another valid design choice. Owner
tracking does not prevent denial of service by authorized competing writers or
validate a forgeable ID; those remain separate architectural obligations.

**Technical basis:** [OpenTitan shadow-register programmer's model][ref-opentitan-shadow-register-programmer-s-model]
requires exclusive access for its two-write sequence. The owner-tagged alternative
here is an original integration pattern, not a claim that OpenTitan's primitive
contains this owner field or provides arbitration across all masters.

---

## Further cases: bus effects, arithmetic, and verification semantics

---

<a id="sv-pit-094"></a>

### SV-PIT-094: Accepted write-address and write-data halves disappear before assembly

**Condition/symptom:** A write works when address and data arrive together but
vanishes, uses a different address, or never responds when the channels are skewed.

**Cause:** Readiness independently acknowledges each half, while the effect depends
on both live VALID signals being high together. One acknowledged half is neither
retained nor included in a completed operation.

**Required correction:** Apply [SV-ARC-041](sv-module-architecture.md#sv-arc-041)
to every independently accepted component of the operation. Retain each accepted
half and its metadata, associate the intended pair, commit once, and retain the
response until accepted. A design may instead withhold acceptance according to its
protocol; it must not acknowledge data it cannot retain or consume.

**Acceptance evidence:** Address-first, data-first, same-cycle arrival, independent
stalls, response backpressure, and coordinated reset. Check exactly one commit
event and one response for each completed pair, with byte effects matching the
accepted strobes.

**Context.** Complete one-outstanding write-channel
collector illustrating the 32-bit AXI4-Lite AW/W/B subset. All admitted addresses
are supported and authorized, and the synchronous write sink accepts every
`commit_o` event and applies `commit_strb_o`. The sink therefore requires no stall
or error input. The collector carries address, protection, data, and byte strobes;
read channels and the register bank are outside this example. Reset is released
synchronously and coordinated with both channel owners and the sink; the chosen
reset contract discards uncommitted halves. There is intentionally a bubble before
another write pair is admitted.

**Counterexample.**

```systemverilog
module write_pair_collector (
  input  logic clk_i, rst_ni,
  input  logic aw_valid_i, w_valid_i, b_ready_i,
  input  logic [31:0] aw_address_i, w_data_i,
  input  logic [2:0] aw_protection_i,
  input  logic [3:0] w_strb_i,
  output logic aw_ready_o, w_ready_o, b_valid_o,
  output logic [1:0] b_response_o,
  output logic commit_o,
  output logic [31:0] commit_address_o, commit_data_o,
  output logic [2:0] commit_protection_o,
  output logic [3:0] commit_strb_o
);
  logic b_valid_q;
  assign aw_ready_o = rst_ni && !b_valid_q;
  assign w_ready_o = rst_ni && !b_valid_q;
  assign commit_o = aw_valid_i && aw_ready_o && w_valid_i && w_ready_o;
  assign commit_address_o = aw_address_i;
  assign commit_protection_o = aw_protection_i;
  assign commit_data_o = w_data_i;
  assign commit_strb_o = w_strb_i;
  assign b_valid_o = b_valid_q;
  assign b_response_o = 2'b00;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) b_valid_q <= 1'b0;
    else if (commit_o) b_valid_q <= 1'b1;
    else if (b_valid_q && b_ready_i) b_valid_q <= 1'b0;
  end
endmodule : write_pair_collector
```

**Example.**

```systemverilog
module write_pair_collector (
  input  logic clk_i, rst_ni,
  input  logic aw_valid_i, w_valid_i, b_ready_i,
  input  logic [31:0] aw_address_i, w_data_i,
  input  logic [2:0] aw_protection_i,
  input  logic [3:0] w_strb_i,
  output logic aw_ready_o, w_ready_o, b_valid_o,
  output logic [1:0] b_response_o,
  output logic commit_o,
  output logic [31:0] commit_address_o, commit_data_o,
  output logic [2:0] commit_protection_o,
  output logic [3:0] commit_strb_o
);
  logic aw_pending_q, w_pending_q, b_valid_q;
  logic [31:0] address_q, data_q;
  logic [2:0] protection_q;
  logic [3:0] strb_q;
  assign aw_ready_o = rst_ni && !aw_pending_q && !b_valid_q;
  assign w_ready_o = rst_ni && !w_pending_q && !b_valid_q;
  assign commit_o = rst_ni && aw_pending_q && w_pending_q && !b_valid_q;
  assign commit_address_o = address_q;
  assign commit_protection_o = protection_q;
  assign commit_data_o = data_q;
  assign commit_strb_o = strb_q;
  assign b_valid_o = b_valid_q;
  assign b_response_o = 2'b00;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      aw_pending_q <= 1'b0;
      w_pending_q <= 1'b0;
      b_valid_q <= 1'b0;
      address_q <= '0;
      protection_q <= '0;
      data_q <= '0;
      strb_q <= '0;
    end else begin
      if (aw_valid_i && aw_ready_o) begin
        aw_pending_q <= 1'b1;
        address_q <= aw_address_i;
        protection_q <= aw_protection_i;
      end
      if (w_valid_i && w_ready_o) begin
        w_pending_q <= 1'b1;
        data_q <= w_data_i;
        strb_q <= w_strb_i;
      end
      if (commit_o) begin
        aw_pending_q <= 1'b0;
        w_pending_q <= 1'b0;
        b_valid_q <= 1'b1;
      end else if (b_valid_q && b_ready_i) begin
        b_valid_q <= 1'b0;
      end
    end
  end
endmodule : write_pair_collector
```

**Why the correction works.** After address-only acceptance, the corrected
collector retains that address and accepts the matching data later. The symmetric
case also works. Both pending flags remain set until one commit consumes them;
the response then blocks further admission until it is accepted. The decision to
accept each half early is an implementation choice, not an AXI requirement.

**Technical basis:** Arm [IHI 0022D](https://documentation-service.arm.com/static/67ab5a186dbc975ccea91734),
A3.3.1 AXI4 write-response dependencies and B1.1 AXI4-Lite definition, and independent AW/W accounting in an
atomic-operation filter. The example is an original restricted write collector, not a verified copy of
either implementation or a complete AXI4-Lite peripheral.

---

<a id="sv-pit-095"></a>

### SV-PIT-095: Width conversion sends the right bits to the wrong byte lanes

**Condition/symptom:** Transfers at one bus-word offset work, while another offset
writes old, zero, or unrelated bytes despite otherwise valid handshakes.

**Cause:** A width adapter takes a fixed data slice or changes data slicing without
the corresponding strobe and byte-address mapping. Equal data widths after slicing
do not establish equivalent memory effects.

**Required correction:** Apply
[SV-ARC-045](sv-module-architecture.md#sv-arc-045) using a canonical byte address
and an explicit mapping of each enabled source byte to its destination address.
Data, byte enables, size, and address MUST describe the same transfer. Packed
SystemVerilog ordering MUST NOT be used as an implicit memory-endianness policy.

**Acceptance evidence:** Walking-byte patterns, every permitted strobe mask, all
supported offsets, and distinct neighboring values. If unaligned or crossing
transfers are supported, qualify those cases separately instead of extrapolating
from an aligned lane selector.

**Context.** Complete combinational lane selector for
a single aligned four-byte transfer carried on a 64-bit byte-invariant source bus
and sent to a 32-bit bus. Addresses are byte addresses; `byte_address_i[1:0]` is
zero. The source has strobes only within the selected four-byte half, and a zero
mask is a permitted no-byte update. No operation spans two destination words.
The surrounding owner holds address/data/strobes together, handles acceptance and
completion, and has validated this restricted transfer profile. This selector
does not perform an endian conversion or implement the read-response mapping.

**Counterexample.**

```systemverilog
module write_lane_selector (
  input  logic [31:0] byte_address_i,
  input  logic [63:0] data_i,
  input  logic [7:0] strb_i,
  output logic [31:0] target_byte_address_o, target_data_o,
  output logic [3:0] target_strb_o
);
  assign target_byte_address_o = byte_address_i;
  assign target_data_o = data_i[31:0];
  assign target_strb_o = strb_i[3:0];
endmodule : write_lane_selector
```

**Example.**

```systemverilog
module write_lane_selector (
  input  logic [31:0] byte_address_i,
  input  logic [63:0] data_i,
  input  logic [7:0] strb_i,
  output logic [31:0] target_byte_address_o, target_data_o,
  output logic [3:0] target_strb_o
);
  assign target_byte_address_o = byte_address_i;
  assign target_data_o = byte_address_i[2] ? data_i[63:32] : data_i[31:0];
  assign target_strb_o = byte_address_i[2] ? strb_i[7:4] : strb_i[3:0];
endmodule : write_lane_selector
```

**Why the correction works.** At byte offset four, the incoming data and enables
belong to the upper source lanes. Selecting both together places those bytes in
the destination lanes without changing their byte addresses. This differs from
[SV-PIT-040](#sv-pit-040), which concerns packed field reinterpretation.

**Technical basis:** Arm [IHI 0022 Issue K](https://documentation-service.arm.com/static/651c285c15583d1bff972f94),
A4.2.1–A4.2.4, particularly narrow transfers and byte invariance. The restricted
selector and its acceptance evidence are this guide's original illustration.

---

<a id="sv-pit-096"></a>

### SV-PIT-096: A split-operation response forgets earlier errors and effects

**Condition/symptom:** A split operation reports success after one child failed,
or a failed parent is replayed as though its earlier child had produced no effect.

**Cause:** The parent status describes only the latest child. Another form assumes
that an error response rolls back effects already committed by separate accesses.

**Required correction:** Under
[SV-ARC-014](sv-module-architecture.md#sv-arc-014), retain every relevant child
outcome until the parent completes, apply an explicit aggregate-error rule, and
preserve the required partial-progress information. Account for all accepted
children after an error. Any retry MUST respect the operation's idempotency and
fault-atomicity contract; see
[SV-ARC-036](sv-module-architecture.md#sv-arc-036). An aggregate error flag MUST
NOT imply that previously visible effects were undone.

**Acceptance evidence:** Error in the first or second child, both erroneous, a
visible first effect followed by error, and response backpressure. Check downstream
effects as well as parent status. Distinguish transport completion from rollback.

**Context.** Complete completion reducer for exactly
two child operations belonging to one parent. The surrounding dispatcher supplies
one `parent_valid_i`/`parent_ready_o` handshake before either child response and
ensures that both owned child operations require completion. Their two responses
arrive in order through one channel and are retained while stalled; there are no
other response sources. `child_effect_seen_i` is a truthful child result indicating
that the child produced an architecturally visible effect. It is independent of
the error flag. A parent cannot be admitted until its predecessor's response is
accepted. The reset policy is coordinated with the dispatcher; this reducer does
not cancel children or implement rollback. The example's Boolean effect report
is sufficient only for its stated interface; other contracts need a finer progress
map, an explicit unknown-outcome status, or precedence among different error codes.

**Counterexample.**

```systemverilog
module split_completion_reducer (
  input  logic clk_i, rst_ni, parent_valid_i,
  output logic parent_ready_o,
  input  logic child_response_valid_i, child_error_i, child_effect_seen_i,
  output logic child_response_ready_o,
  input  logic response_ready_i,
  output logic response_valid_o, response_error_o, response_effect_seen_o
);
  logic active_q, first_seen_q, response_valid_q;
  logic error_q, effect_seen_q;
  assign parent_ready_o = rst_ni && !active_q && !response_valid_q;
  assign child_response_ready_o = rst_ni && active_q;
  assign response_valid_o = response_valid_q;
  assign response_error_o = error_q;
  assign response_effect_seen_o = effect_seen_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      first_seen_q <= 1'b0;
      response_valid_q <= 1'b0;
      error_q <= 1'b0;
      effect_seen_q <= 1'b0;
    end else begin
      if (response_valid_q && response_ready_i) response_valid_q <= 1'b0;
      if (parent_valid_i && parent_ready_o) begin
        active_q <= 1'b1;
        first_seen_q <= 1'b0;
        error_q <= 1'b0;
        effect_seen_q <= 1'b0;
      end
      if (child_response_valid_i && child_response_ready_o) begin
        error_q <= child_error_i;
        effect_seen_q <= child_effect_seen_i;
        if (first_seen_q) begin
          active_q <= 1'b0;
          response_valid_q <= 1'b1;
        end else first_seen_q <= 1'b1;
      end
    end
  end
endmodule : split_completion_reducer
```

**Example.**

```systemverilog
module split_completion_reducer (
  input  logic clk_i, rst_ni, parent_valid_i,
  output logic parent_ready_o,
  input  logic child_response_valid_i, child_error_i, child_effect_seen_i,
  output logic child_response_ready_o,
  input  logic response_ready_i,
  output logic response_valid_o, response_error_o, response_effect_seen_o
);
  logic active_q, first_seen_q, response_valid_q;
  logic error_q, effect_seen_q;
  assign parent_ready_o = rst_ni && !active_q && !response_valid_q;
  assign child_response_ready_o = rst_ni && active_q;
  assign response_valid_o = response_valid_q;
  assign response_error_o = error_q;
  assign response_effect_seen_o = effect_seen_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      first_seen_q <= 1'b0;
      response_valid_q <= 1'b0;
      error_q <= 1'b0;
      effect_seen_q <= 1'b0;
    end else begin
      if (response_valid_q && response_ready_i) response_valid_q <= 1'b0;
      if (parent_valid_i && parent_ready_o) begin
        active_q <= 1'b1;
        first_seen_q <= 1'b0;
        error_q <= 1'b0;
        effect_seen_q <= 1'b0;
      end
      if (child_response_valid_i && child_response_ready_o) begin
        error_q <= error_q || child_error_i;
        effect_seen_q <= effect_seen_q || child_effect_seen_i;
        if (first_seen_q) begin
          active_q <= 1'b0;
          response_valid_q <= 1'b1;
        end else first_seen_q <= 1'b1;
      end
    end
  end
endmodule : split_completion_reducer
```

**Why the correction works.** A successful second child cannot erase a first
error, and an effect-free second child cannot erase the fact that the first child
changed state. Both aggregates remain stable while the completed parent response
is stalled. Neither version supplies rollback; only the corrected result retains
the information its surrounding recovery policy needs.

**Technical basis:** Arm [IHI 0022D](https://documentation-service.arm.com/static/67ab5a186dbc975ccea91734),
B1.3.1 response combination; the [Ibex LSU Misaligned Accesses and Protocol
sections][ref-ibex-lsu-misaligned-accesses-and-protocol-sections],
read as documentation `0.1.dev50+g743aa1ac5`, and the RISC-V
[v20260120 Machine-Level ISA PMP discussion](https://docs.riscv.org/reference/isa/v20260120/priv/machine.html).
Their described decompositions show why parent failure and complete absence of
effects are separate guarantees. The decision to issue work not yet accepted
after an earlier error remains protocol-specific; this example already owns two
child completions.

---

<a id="sv-pit-097"></a>

### SV-PIT-097: An early error response truncates the remaining burst

**Condition/symptom:** An unmapped or failing burst returns one error beat, then
the requester waits forever for the remaining beats or misassigns a later response.

**Cause:** Error recognition is treated as transaction retirement even though the
protocol still requires a complete beat sequence. Counting cycles of VALID rather
than accepted beats creates a related truncation under backpressure.

**Required correction:** Apply
[SV-ARC-014](sv-module-architecture.md#sv-arc-014) separately to transaction
descriptors, accepted data beats, and terminal responses. Retain the descriptor
and response identity until the adopted protocol's terminal transfer. Generate
the required error responses without exposing a rejected request to the target.

**Acceptance evidence:** One and maximum-length bursts, first/middle/last error,
every response beat stalled, last beat stalled, and another request offered while
the failing burst drains. Count accepted beats and check the terminal marker.

**Context.** Complete response-generator slice for a
one-outstanding 32-bit AXI4 INCR read error endpoint, with four-bit IDs. A surrounding
decoder selects only requests to reject, before any target effect. All omitted AR
attributes satisfy the adopted profile; `ar_length_i` is the AXI beats-minus-one
field and admits 1–256 beats. The slice captures the ID and returns zero data with
DECERR. It does not serve AXI atomics or normal memory reads. Reset is coordinated
with the requester and released synchronously. A new AR is accepted only after
the preceding final R transfer has completed.

**Counterexample.**

```systemverilog
module read_error_responder (
  input  logic clk_i, rst_ni, ar_valid_i,
  input  logic [3:0] ar_id_i,
  input  logic [7:0] ar_length_i,
  output logic ar_ready_o,
  input  logic r_ready_i,
  output logic r_valid_o, r_last_o,
  output logic [3:0] r_id_o,
  output logic [31:0] r_data_o,
  output logic [1:0] r_response_o
);
  logic active_q;
  logic [3:0] id_q;
  assign ar_ready_o = rst_ni && !active_q;
  assign r_valid_o = active_q;
  assign r_last_o = 1'b1;
  assign r_id_o = id_q;
  assign r_data_o = '0;
  assign r_response_o = 2'b11;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      id_q <= '0;
    end else if (ar_valid_i && ar_ready_o) begin
      active_q <= 1'b1;
      id_q <= ar_id_i;
    end else if (r_valid_o && r_ready_i) begin
      active_q <= 1'b0;
    end
  end
endmodule : read_error_responder
```

**Example.**

```systemverilog
module read_error_responder (
  input  logic clk_i, rst_ni, ar_valid_i,
  input  logic [3:0] ar_id_i,
  input  logic [7:0] ar_length_i,
  output logic ar_ready_o,
  input  logic r_ready_i,
  output logic r_valid_o, r_last_o,
  output logic [3:0] r_id_o,
  output logic [31:0] r_data_o,
  output logic [1:0] r_response_o
);
  logic active_q;
  logic [3:0] id_q;
  logic [8:0] remaining_beats_q;
  assign ar_ready_o = rst_ni && !active_q;
  assign r_valid_o = active_q;
  assign r_last_o = (remaining_beats_q == 9'd1);
  assign r_id_o = id_q;
  assign r_data_o = '0;
  assign r_response_o = 2'b11;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      id_q <= '0;
      remaining_beats_q <= '0;
    end else if (ar_valid_i && ar_ready_o) begin
      active_q <= 1'b1;
      id_q <= ar_id_i;
      remaining_beats_q <= {1'b0, ar_length_i} + 9'd1;
    end else if (r_valid_o && r_ready_i) begin
      remaining_beats_q <= remaining_beats_q - 9'd1;
      if (remaining_beats_q == 9'd1) active_q <= 1'b0;
    end
  end
endmodule : read_error_responder
```

**Why the correction works.** The extended count represents all 256 legal beats.
Only accepted R transfers consume it, and the ID, status, data, and last indication
remain stable during a stall. The endpoint releases ownership only after the final
required error beat. A decode failure changes the result, not the number of
protocol obligations.

**Technical basis:** Arm [IHI 0022D](https://documentation-service.arm.com/static/67ab5a186dbc975ccea91734),
A3.4.1 and A3.4.4, and [IHI 0022 Issue K](https://documentation-service.arm.com/static/651c285c15583d1bff972f94),
A4.3.2. These editions require complete read-transfer counts despite errors for
their applicable profiles. The original slice is an illustrative endpoint and
has not undergone an external protocol-certification campaign.

---

<a id="sv-pit-098"></a>

### SV-PIT-098: Adding half implements the wrong midpoint rounding policy

**Condition/symptom:** a quantizer disagrees with its nearest-even specification at
halfway values, including negative inputs.
**Cause:** adding half a unit before shifting implements a directional tie policy;
it does not inspect the retained result's parity.
**Prevention:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019) and
[SV-ARC-022](sv-module-architecture.md#sv-arc-022).
**Detection:** exact positive/negative halfway vectors, adjacent values, both input
extrema, and an independent model of the selected rounding mode.

**Context.** Module-body fragments. `sample_i` is signed
eight-bit raw data representing `sample_i/4`; `rounded_o` is a signed nine-bit integer.
The contract rounds to the nearest integer with ties to even. Both examples widen the
input so an unrelated narrow-add overflow does not explain the difference.

**Counterexample.**

```systemverilog
logic signed [8:0] extended_sample;
assign extended_sample = $signed({sample_i[7], sample_i});
assign rounded_o = (extended_sample + 9'sd2) >>> 2;
```

**Example.**

```systemverilog
logic signed [8:0] extended_sample;
logic signed [8:0] floor_sample;
logic round_up;

assign extended_sample = $signed({sample_i[7], sample_i});
assign floor_sample = extended_sample >>> 2;
assign round_up = (sample_i[1:0] > 2'd2) ||
    ((sample_i[1:0] == 2'd2) && floor_sample[0]);
assign rounded_o = floor_sample + (round_up ? 9'sd1 : 9'sd0);
```

**Why the correction works.** The low two bits encode a nonnegative remainder relative
to the floor quotient, including for negative two's-complement values. At a midpoint,
an odd floor quotient advances to the adjacent even integer. Raw `10` represents
`2.5`: the incorrect result is `3`, while the correction returns `2`. Raw `-6`
represents `-1.5`: the incorrect result is `-1`, while the correction returns `-2`.
This output width represents every rounded result. Another width or saturation policy
requires a new endpoint analysis; a statistical bias claim also needs an input model.

**Technical basis:** [AMD PG149, Convergent Rounding, version 7.2][ref-amd-pg149-convergent-rounding-version-7-2]
describes midpoint parity as part of the selected rounding mode. The example is an
original arithmetic implementation, not an assertion about DSP resource inference.

---

<a id="sv-pit-099"></a>

### SV-PIT-099: An arithmetic shift changes truncating signed division

**Condition/symptom:** replacing division by a power of two changes results for
negative inputs that have a nonzero remainder.
**Cause:** a signed arithmetic right shift and integer division toward zero use
different rounding for those inputs, even when signedness is otherwise correct.
**Prevention:** [SV-RTL-017](sv-code-standard.md#sv-rtl-017) and
[SV-RTL-018](sv-code-standard.md#sv-rtl-018).
**Detection:** both signs, all remainder classes, values immediately around zero,
and endpoints, compared against the stated quotient convention.

**Context.** `sample_i` and `quotient_o` are signed
eight-bit values. The contract is `sample_i / 4`, truncated toward zero. The divisor
is the positive constant four; this example does not implement variable division or
the exceptional minimum-negative divided by minus-one case.

**Counterexample.**

```systemverilog
assign quotient_o = sample_i >>> 2;
```

**Example.**

```systemverilog
logic signed [8:0] extended_sample;
logic signed [8:0] biased_sample;
logic signed [8:0] shifted_sample;

assign extended_sample = $signed({sample_i[7], sample_i});
assign biased_sample = extended_sample + (sample_i[7] ? 9'sd3 : 9'sd0);
assign shifted_sample = biased_sample >>> 2;
assign quotient_o = $signed(shifted_sample[7:0]);
```

**Why the correction works.** Adding three to a negative dividend before the shift
adjusts floor rounding into truncation toward zero. For input `-1`, the incorrect
result is `-1` and the correction returns zero. The intermediate is widened before
addition, and the result range `-32..31` justifies the explicit output slice.
Writing division by a correctly typed constant is also valid. Choosing an explicit
shift form does not establish a resource or timing improvement over synthesis of `/`.

**Technical basis:** [YosysHQ 0.66, Binary operators][ref-yosyshq-0-66-binary-operators]
documents truncating Verilog division separately from floored division. The correction
is derived for this declared constant-divisor contract.

---

<a id="sv-pit-100"></a>

### SV-PIT-100: Absolute value leaves the minimum negative input negative

**Condition/symptom:** a magnitude limiter or threshold path receives a negative
result from an absolute-value operation.
**Cause:** a same-width signed result cannot represent the positive magnitude of
the most-negative two's-complement input.
**Prevention:** [SV-RTL-015](sv-code-standard.md#sv-rtl-015),
[SV-RTL-019](sv-code-standard.md#sv-rtl-019), and
[SV-ARC-022](sv-module-architecture.md#sv-arc-022).
**Detection:** the most-negative input, its neighbor, zero, and the most-positive
input, checked against the selected exact, saturating, or error contract.

**Context.** `sample_i` and `magnitude_o` are signed
eight-bit values. This block promises `min(abs(sample_i),127)` for every known input
encoding. Saturation is the chosen interface contract for this example.

**Counterexample.**

```systemverilog
assign magnitude_o = sample_i[7] ? -sample_i : sample_i;
```

**Example.**

```systemverilog
always_comb begin
  if (sample_i == 8'sh80) begin
    magnitude_o = 8'sh7f;
  end else if (sample_i[7]) begin
    magnitude_o = -sample_i;
  end else begin
    magnitude_o = sample_i;
  end
end
```

**Why the correction works.** Negating `-128` in eight signed bits preserves the
`8'h80` encoding. The correction handles that endpoint before applying ordinary
negation. A block promising exact magnitude can instead expose an unsigned eight-bit
or signed nine-bit result with a correctly widened calculation. Saturation must not
silently replace an exact-result or error-reporting contract.

**Technical basis:** [Arm CMSIS-DSP v1.17.1, Vector Absolute Value][ref-arm-cmsis-dsp-v1-17-1-vector-absolute-value]
provides an explicit saturating endpoint policy for Q7/Q15/Q31 formats. This original
SV fragment illustrates that numeric policy without claiming an Arm implementation.

---

<a id="sv-pit-101"></a>

### SV-PIT-101: A clock source stops before a glitchless handoff completes

**Condition/symptom:** requesting a new clock leaves the mux output stopped or on the
old source, although the replacement source is running.
**Cause:** stopping a source removes the edges required by the selected mux's normal
switching sequence. A clock primitive's name does not discharge its operating conditions.
**Prevention:** [SV-RTL-039](sv-code-standard.md#sv-rtl-039),
[SV-ARC-021](sv-module-architecture.md#sv-arc-021), and
[SV-ARC-039](sv-module-architecture.md#sv-arc-039).
**Detection:** handoffs across admitted source phases/frequencies and clock-stop
positions, plus primitive-specific waveform and constraint review.

**Context.** Management-controller fragments for one
handoff from A to B. `clk_i` is an independent live management clock; `run_a_o` and
`run_b_o` request clock generation from reviewed wrappers. `select_b_o` selects B at
a qualified clock mux. The requester holds `switch_request_i` until selection starts;
`both_running_i` is qualified in this management domain. Reset is the coordinated
system-startup reset before functional use, not an arbitrary live switch back to A.

`handoff_done_i` is a fresh completion indication for the current selection, supplied
by a separately qualified wrapper/monitor or a validated wait bound under the admitted
source frequencies. It is not an echo of `select_b_o` or an acknowledgement port claimed
to exist on the Altera macro. The wrapper must tolerate the controller keeping both
run requests asserted until that completion is sampled. In this profile both sources
are required to keep toggling throughout normal handoff.

**Counterexample.**

```systemverilog
logic select_b_q;
logic retired_a_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    select_b_q <= 1'b0;
    retired_a_q <= 1'b0;
  end else if (switch_request_i && both_running_i) begin
    select_b_q <= 1'b1;
    retired_a_q <= 1'b1;
  end
end

assign select_b_o = select_b_q;
assign run_a_o = !retired_a_q;
assign run_b_o = 1'b1;
```

**Example.**

```systemverilog
logic select_b_q;
logic retired_a_q;

always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    select_b_q <= 1'b0;
    retired_a_q <= 1'b0;
  end else begin
    if (switch_request_i && both_running_i) begin
      select_b_q <= 1'b1;
    end
    if (select_b_q && handoff_done_i) begin
      retired_a_q <= 1'b1;
    end
  end
end

assign select_b_o = select_b_q;
assign run_a_o = !retired_a_q;
assign run_b_o = 1'b1;
```

**Why the correction works.** Selection begins with both sources running, and A remains
requested while the mux performs its required edge sequence. A is retired only after
qualified completion. This is the control protocol around a clock primitive, not a
fabric clock-mux implementation or proof of physical pulse widths. A dead source
requires a separately specified recovery mode; normal handoff provides no such guarantee.
The selected primitive's relation setting and select/enable/bypass controls still need
their own timing qualification.

**Technical basis:** [Altera parameterizable macros v24.3, glitchless clock
mux][ref-altera-parameterizable-macros-v24-3-glitchless-clock]
requires source activity across switching. [AMD UG572 revision 1.11, BUFGCTRL][ref-amd-ug572-revision-1-11-bufgctrl]
describes the relevant edge sequence and different CE/S/IGNORE behavior. These are
specific primitive profiles, not one universal clock-mux circuit or timing bound.

---

<a id="sv-pit-102"></a>

### SV-PIT-102: A narrow divider invariant accepts a modular alias

**Condition/symptom:** a quotient/remainder checker passes an incorrect result even
though it checks a valid mathematical identity and the remainder bound.
**Cause:** finite-width reconstruction tests an identity modulo the original width
instead of the intended exact integer identity.
**Prevention:** [SV-RTL-016](sv-code-standard.md#sv-rtl-016),
[SV-FV-016](test/sv-tests-formal.md#sv-fv-016), and
[SV-VER-006](sv-compliance.md#sv-ver-006).
**Detection:** mutate the quotient to produce a wraparound alias; check the arithmetic
widths of properties and reference calculations as carefully as the DUT's widths.

**Context.** Checker-body fragments for unsigned eight-bit
`expected_dividend_i`, `expected_divisor_i`, `quotient_i`, and `remainder_i`.
`rsp_valid_i` qualifies a normal response for a nonzero divisor; exception responses
are checked separately. The expected operands are retained/matched to this response,
not read from a later request. The surrounding profile checks response qualifiers
and fields for known values and verifies request/result association and completion.

**Counterexample.**

```systemverilog
logic [7:0] reconstructed_dividend;
assign reconstructed_dividend = expected_divisor_i * quotient_i + remainder_i;

ap_divisor_nonzero: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> expected_divisor_i != 8'd0
);
ap_division_identity: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> reconstructed_dividend == expected_dividend_i
);
ap_remainder_bound: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> remainder_i < expected_divisor_i
);
```

**Example.**

```systemverilog
logic [15:0] reconstructed_dividend;
assign reconstructed_dividend =
    ({8'd0, expected_divisor_i} * {8'd0, quotient_i}) + {8'd0, remainder_i};

ap_divisor_nonzero: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> expected_divisor_i != 8'd0
);
ap_division_identity: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> reconstructed_dividend == {8'd0, expected_dividend_i}
);
ap_remainder_bound: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  rsp_valid_i |-> remainder_i < expected_divisor_i
);
```

**Why the correction works.** The invalid tuple dividend `0`, divisor `16`, quotient
`16`, remainder `0` passes the narrow identity because `256` wraps to zero; its
remainder is also below the divisor. The widened reconstruction retains `256` and
rejects the tuple. Sixteen bits cover even `255*255+255`, so every admitted
reconstruction is exact. Together with a positive divisor and the remainder bound,
this identity determines the unsigned quotient/remainder. It does not by itself
verify a divider's latency, result association, or exceptional-response contract.

**Technical basis:** [RISC-V M extension version 2.0, snapshot
v20260120][ref-risc-v-m-extension-version-2-0-snapshot-v20260120]
is a primary example of an architectural quotient/remainder identity. This checker's
unsigned domain, width bound, counterexample, and exception separation are original
derivations; it is not a complete RISC-V instruction checker.

---

<a id="sv-pit-103"></a>

### SV-PIT-103: Overlapping assertions overwrite one shared expected value

**Condition/symptom:** A checker works for isolated requests but reports
incorrect payload mismatches, or misses corruption, during consecutive traffic.

**Cause:** All active attempts read one module-level expected register. A later
accepted request replaces the value needed by an earlier attempt.

**Prevention:** [SV-VER-032](sv-compliance.md#sv-ver-032),
[SV-VER-014](sv-compliance.md#sv-ver-014), and
[SV-FV-011](test/sv-tests-formal.md#sv-fv-011).

**Detection:** Accept consecutive requests carrying different data; deliberately
swap or corrupt one corresponding response. Check both the rejection of the
defect and acceptance of legal overlapping traffic.

**Context.** a fixed two-sample pipeline. Module-body alternatives with 8-bit
request/response payloads. `request_fire` denotes acceptance; exactly one
response per accepted request appears two sampled clock edges later, with no
backpressure. Reset cancels pending requests. Qualified values are known.
Unsolicited-response and valid-pipeline checks exist separately.

**Counterexample.**

```systemverilog
logic [7:0] expected_q;
always_ff @(posedge clk_i) begin
  if (request_fire) expected_q <= request_data;
end
ap_payload: assert property (@(posedge clk_i) disable iff (!rst_ni)
  request_fire |-> ##2 (response_valid && response_data == expected_q));
```

**Example.**

```systemverilog
property p_payload;
  logic [7:0] expected;
  @(posedge clk_i) disable iff (!rst_ni)
    (request_fire, expected = request_data) |->
      ##2 (response_valid && response_data == expected);
endproperty
ap_payload: assert property (p_payload);
```

**Why the correction works.** Each active attempt owns its captured request
data. Later requests do not update that local value. This fixed-latency relation
does not provide arbitrary-ID matching or a complete protocol checker.

**Technical basis:** Dave Rich's
[per-attempt state explanation](https://verificationacademy.com/forums/t/assertion-to-check-valid-8-clks-rsp/38735/2).
The example applies that language behavior to a declared pipeline contract;
frontend support and temporal execution require separate qualification.

---

<a id="sv-pit-104"></a>

### SV-PIT-104: A ranged antecedent checks more endpoints than the contract

**Condition/symptom:** Legal traffic fails after a second grant, or a supposedly
equivalent `first_match` optimization removes required checks.

**Cause:** A range permits several sequence matches. Each matching antecedent
can create its own consequent obligation. Selecting the first endpoint changes
that meaning; it does not merely reduce execution cost.

**Prevention:** [SV-VER-032](sv-compliance.md#sv-ver-032) and
[SV-VER-015](sv-compliance.md#sv-ver-015).

**Detection:** In the example, grant at offsets one and three and assert `commit`
only at offset two. The first-grant contract accepts that trace. Also inspect
the opposite requirement: if every matching grant needs a commit, applying
`first_match` would suppress a required obligation.

**Context.** the first grant has the specified effect. Module-body alternatives.
One request's first grant in the next three samples requires `commit` at the
following sample. Later grants have no additional obligation for that request.
Request identity, overlap constraints, and grant progress are checked separately.
Reset cancels the obligation. No grant leaves this antecedent unmatched, so
neither version independently establishes a grant deadline.

**Counterexample.**

```systemverilog
ap_first_grant_commit: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  (request_fire ##[1:3] grant) |=> commit);
```

**Example.**

```systemverilog
ap_first_grant_commit: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  first_match(request_fire ##[1:3] grant) |=> commit);
```

**Why the correction works.** Only the earliest matching endpoint of this
attempt activates the specified consequent. A later clock can still begin
another attempt. Choose the version that represents the actual requirement;
there is no universal preference for `first_match`.

**Technical basis:** Ben Cohen's
[`first_match` explanation](https://verificationacademy.com/forums/t/how-to-use-first-match-in-assertion/35557/4).
This example uses a finite range and a first-grant specification; the source
does not justify changing an every-grant requirement or claim tool portability.

---

<a id="sv-pit-105"></a>

### SV-PIT-105: Simulation finishes with an unresolved weak consequent

**Condition/symptom:** A test is reported as successful although an accepted
operation never produced its required response before simulation ended.

**Cause:** A weak unbounded consequent can remain incomplete at the end of a
finite simulation. A response-authorization assertion also cannot establish
that a response eventually occurs.

**Prevention:** [SV-VER-011](sv-compliance.md#sv-ver-011) and
[SV-FV-005](test/sv-tests-formal.md#sv-fv-005).

**Detection:** Accept a request, suppress its response, and end the qualified
simulation normally. Confirm that the unfinished obligation reaches failure
accounting and a failing regression status. Keep a separate watchdog to stop
tests that would otherwise run indefinitely.

**Context.** successful completion requires all accepted work to finish.
Module-body alternatives for one outstanding operation. `response_fire` is the
matching completion, and reset cancels in-flight work. This contract has no
fixed cycle deadline, but a successful test may not end with work pending.
When a genuine cycle deadline exists, check that deadline separately.

**Counterexample.**

```systemverilog
ap_complete: assert property (@(posedge clk_i) disable iff (!rst_ni)
  request_fire |-> ##[1:$] response_fire);
```

**Example.**

```systemverilog
ap_complete: assert property (@(posedge clk_i) disable iff (!rst_ni)
  request_fire |-> strong(##[1:$] response_fire));
```

**Why the correction works.** `strong` requires a successful sequence match;
under qualified end-of-simulation handling, an unresolved obligation fails.
This does not invent a deadline, prove infinite-time formal progress, or match
several outstanding requests to distinct responses. An external kill or a
simulator crash is not normal end-of-run assertion evaluation. Do not impose
this completion policy on a test that explicitly permits outstanding work.

**Technical basis:** Dave Rich and Ben Cohen on
[strong completion and transaction multiplicity][ref-strong-completion-and-transaction-multiplicity].
The recommendation is conditional on the stated simulation completion contract,
and its failure propagation must be qualified in the actual tool.

---

<a id="sv-pit-106"></a>

### SV-PIT-106: Assertion diagnostics print values different from those checked

**Condition/symptom:** An assertion reports an equality failure but prints two
equal values, obscuring the failing observation.

**Cause:** The concurrent assertion tested sampled values. Its action block
reads current values after same-edge updates unless sampled values are requested.

**Prevention:** [SV-VER-015](sv-compliance.md#sv-ver-015) and
[SV-FV-011](test/sv-tests-formal.md#sv-fv-011).

**Detection:** Arrange unequal pre-edge values and update both to equality by
nonblocking assignment on the edge. The failure message must show the unequal
sampled pair.

**Context.** diagnostics for a concurrent equality check. Module-body
alternatives. The design may update `actual_q` and `expected_q` in the same
edge's NBA region. The property intentionally checks the pre-edge sample.
Unknown-value policy is specified independently. Diagnostics have no functional
testbench side effects.

**Counterexample.**

```systemverilog
ap_equal: assert property (@(posedge clk_i) actual_q == expected_q)
  else $error("Mismatch: actual=%h expected=%h", actual_q, expected_q);
```

**Example.**

```systemverilog
ap_equal: assert property (@(posedge clk_i) actual_q == expected_q)
  else $error("Mismatch: actual=%h expected=%h",
              $sampled(actual_q), $sampled(expected_q));
```

**Why the correction works.** The message uses the samples that determined the
property's result. This does not change the equality being checked. Simple
immediate assertions evaluate at their procedural execution point and require
a separate scheduling analysis.

**Technical basis:** Dave Rich's explanation of
[property operands versus action-block operands][ref-property-operands-versus-action-block-operands].
The source describes language scheduling; this example derives a diagnostic
policy and makes no claim about an untested simulator's reporting behavior.

---

<a id="sv-pit-107"></a>

### SV-PIT-107: An assertion helper reads live state instead of sampled operands

**Condition/symptom:** A checker captures the value written on the current edge
instead of the request-time sample, or coverage records fields from a different
observation than the property that triggered it.

**Cause:** A helper function or coverage method reads external variables when
it executes. Calling it from a property does not automatically make those
hidden reads use the property's samples.

**Prevention:** [SV-VER-015](sv-compliance.md#sv-ver-015),
[SV-VER-013](sv-compliance.md#sv-ver-013), and
[SV-VER-008](sv-compliance.md#sv-ver-008).

**Detection:** Change `data_q` by NBA on the request edge. The property must
retain the request-time sample. Check coverage callbacks with the same kind
of edge-sensitive data change when they derive events from properties.

**Context.** explicitly pass the sampled input. Module-body alternatives.
The checker captures an eight-bit `data_q` on request acceptance and compares
it with a response one sampled edge later. `data_q` can change in the request
edge's NBA region. Reset cancels pending work; response validity and identity
have separate checks. The intentionally trivial helper isolates the call
boundary; production transformations follow the same explicit-input rule.

**Counterexample.**

```systemverilog
function automatic logic [7:0] capture_data();
  return data_q;
endfunction
property p_sampled_payload;
  logic [7:0] captured;
  @(posedge clk_i) disable iff (!rst_ni)
    (request_fire, captured = capture_data()) |=> response_data == captured;
endproperty
ap_sampled_payload: assert property (p_sampled_payload);
```

**Example.**

```systemverilog
function automatic logic [7:0] capture_data(input logic [7:0] data);
  return data;
endfunction
property p_sampled_payload;
  logic [7:0] captured;
  @(posedge clk_i) disable iff (!rst_ni)
    (request_fire, captured = capture_data(data_q)) |=>
      response_data == captured;
endproperty
ap_sampled_payload: assert property (p_sampled_payload);
```

**Why the correction works.** `data_q` is now an explicit operand within the
property; the pure helper receives that sampled value. Coverage sampling can
likewise take explicit sampled transaction arguments. Explicit arguments do
not make an otherwise impure helper safe, and required state updates must not
depend on assertion enablement. Qualify sequence-match-item calls in the actual
frontend.

**Technical basis:** Ben Cohen's
[observed-region helper example](https://verificationacademy.com/forums/t/sva-evaluation/33470/2)
and Dave Rich's explanation of
[coverage sample arguments](https://verificationacademy.com/forums/t/coverage-sampling-race-condition/30154/2).
These authored language examples support the sampling boundary; they do not
qualify this checker in a particular simulator or formal engine.

---

<a id="sv-pit-108"></a>

### SV-PIT-108: Forked loop workers observe the final loop index

**Condition/symptom:** Parallel testbench workers all target the same channel,
or receive an index beyond the intended range.

**Cause:** `join_none` lets the parent continue. Children can begin after the
parent has advanced the shared loop index. An automatic loop variable is not
automatically a separate captured value for every child.

**Prevention:** [SV-VER-025](sv-compliance.md#sv-ver-025) and
[SV-VER-011](sv-compliance.md#sv-ver-011).

**Detection:** Record each child's channel and require one call for each of
0, 1, 2, and 3. Do not constrain the execution order of those children.

**Context.** capture before launch. Module-body alternatives. `send_channel`
is an automatic testbench task with an unsigned integer input. This named
launch process has no unrelated children; its `wait fork` owns only these
workers. Any shared channel resources have a separate synchronization contract.

**Counterexample.**

```systemverilog
initial begin : launch_channels
  for (int unsigned channel = 0; channel < 4; channel++)
    fork
      send_channel(channel);
    join_none
  wait fork;
end
```

**Example.**

```systemverilog
initial begin : launch_channels
  for (int unsigned channel = 0; channel < 4; channel++)
    fork
      automatic int unsigned captured_channel = channel;
      send_channel(captured_channel);
    join_none
  wait fork;
end
```

**Why the correction works.** The fork-scope declaration captures each
iteration's value before its child process is spawned. Placing a copy only
inside a subsequently executing child can be too late. A captured index does
not clone referenced objects, protect shared queues, or define cancellation
cleanup.

**Technical basis:** Dave Rich on
[fork-scope initialization and automatic lifetime][ref-fork-scope-initialization-and-automatic-lifetime].
The source establishes the scheduling/lifetime distinction; it is not a
recommendation to add parallelism without a process-ownership contract.

---

<a id="sv-pit-109"></a>

### SV-PIT-109: Reusing a transaction object changes retained observations

**Condition/symptom:** A scoreboard queue contains several entries but all
appear to hold the most recently observed payload.

**Cause:** Publishing a class handle copies the reference, not the object.
Later producer mutation changes the object still referenced by earlier entries.

**Prevention:** [SV-VER-007](sv-compliance.md#sv-ver-007) and
[SV-VER-025](sv-compliance.md#sv-ver-025).

**Detection:** Publish two different payloads and confirm that the first
retained observation stays unchanged after the second publication. Extend the
check to nested objects when transactions contain owned class handles.

**Context.** one producer publishes immutable snapshots. Module-body
alternatives. `sample_t` is an ordinary SV class with one eight-bit `payload`
member and no nested handles. One producer calls `record`; consumers retain
the queued handles and do not mutate their objects. A production transaction
with nested objects needs an explicit deep-copy or immutable-sharing policy.

**Counterexample.**

```systemverilog
sample_t observations[$];
sample_t reused_sample = new();
task automatic record(input logic [7:0] payload);
  reused_sample.payload = payload;
  observations.push_back(reused_sample);
endtask
```

**Example.**

```systemverilog
sample_t observations[$];
task automatic record(input logic [7:0] payload);
  sample_t snapshot = new();
  snapshot.payload = payload;
  observations.push_back(snapshot);
endtask
```

**Why the correction works.** Each publication owns a new object, so later
producer activity cannot change an earlier observation. A copy at a documented
ownership boundary can also work; redundant cloning at every connection is
unnecessary. A shallow copy does not separate nested object state.

**Technical basis:** Dave Rich on
[analysis-FIFO object ownership][ref-analysis-fifo-object-ownership].
The original discussion uses UVM, but this example deliberately demonstrates
ordinary SV object identity. Parsing or running it does not qualify a UVM
library, transaction implementation, or complete scoreboard.

---

<a id="sv-pit-110"></a>

### SV-PIT-110: A late result repopulates a zeroized secret

**Failure:** A wipe pulse clears storage and reports completion, but an operation
accepted earlier later writes a secret result into the same storage. A correct
erase value at one clock edge does not establish continued disposal or safe reuse.

**Example, terminal deactivation of one key register.** Module-body alternatives
use one clock and an asynchronous active-low reset. The 128-bit key is the only
disposal target in this deliberately small example. `wipe_req_i` initiates terminal
deactivation until the next qualified power-on reset; there is no rearm command.
`key_result_fire_i` is an already accepted result delivery that must be drained
even when its contents are discarded. `writers_idle_i` means all earlier writer
obligations have completed and no later result from them can arrive; admission of
new operations is blocked externally from the wipe event onward. A result can
coincide with the wipe. Full designs also acknowledge every other secret copy.

**Counterexample.**

```systemverilog
logic wipe_seen_q;
logic [127:0] key_q;
logic key_valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    wipe_seen_q <= 1'b0;
    key_q <= '0;
    key_valid_q <= 1'b0;
  end else begin
    if (wipe_req_i) wipe_seen_q <= 1'b1;
    if (wipe_req_i) begin
      key_q <= '0;
      key_valid_q <= 1'b0;
    end else if (key_result_fire_i) begin
      key_q <= key_result_i;
      key_valid_q <= 1'b1;
    end
  end
end
assign wipe_done_o = wipe_seen_q;
```

**Why this is incorrect:** The one-cycle wipe has priority only on its own edge.
A later result restores the key while the completion output remains asserted.
The completion also ignores outstanding writer obligations.

**Example.**

```systemverilog
logic wipe_seen_q;
logic [127:0] key_q;
logic key_valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    wipe_seen_q <= 1'b0;
    key_q <= '0;
    key_valid_q <= 1'b0;
  end else begin
    if (wipe_req_i) wipe_seen_q <= 1'b1;
    if (wipe_req_i || wipe_seen_q) begin
      key_q <= '0;
      key_valid_q <= 1'b0;
    end else if (key_result_fire_i) begin
      key_q <= key_result_i;
      key_valid_q <= 1'b1;
    end
  end
end
assign wipe_done_o = wipe_seen_q && writers_idle_i &&
                     !key_valid_q && (key_q == '0);
```

**Why this is correct:** Deactivation continues to block writes after the initiating
pulse, and same-edge results lose to the wipe. Completion requires drained writers
and the specified local storage state. Transport draining remains necessary even
though its results no longer update the key.

**Detection and limits:** Deliver a nonzero result on the wipe edge and several
cycles later; hold a writer outstanding after the key becomes zero. Check both
non-repopulation and completion timing. A reusable context needs an additional
rearm/epoch protocol that excludes old results before accepting new owners. Reset,
other copies, erasure deadlines, and physical remanence remain separate obligations.

**Controlling rules:** [SV-SEC-011](sv-compliance.md#sv-sec-011),
[SV-SEC-012](sv-compliance.md#sv-sec-012), and
[SV-ARC-015](sv-module-architecture.md#sv-arc-015).

**Basis:** [OpenTitan key manager, Invalid Entry Wiping][ref-opentitan-key-manager-invalid-entry-wiping]
documents continuing the wipe while an ongoing operation finishes. Its
[OTBN secure-wipe interface behavior](https://opentitan.org/book/hw/ip/otbn/doc/theory_of_operation.html)
also distinguishes disposal from unfinished session termination. This original
zero-filled register example illustrates the temporal policy; it does not reproduce
OpenTitan's entropy overwrite mechanism or establish a product vulnerability.

---

<a id="sv-pit-111"></a>

### SV-PIT-111: DMA success is published when a write is only accepted

**Failure:** A DMA engine announces success after its final write enters a queue.
Software then reads old payload bytes, or an error arrives after success has already
been published. Counting accepted writes is useful for transport accounting but
does not define consumer visibility.

**Example, one-write job completion owner.** Module-body alternatives use an
accepted `start_fire_i` only when `start_ready_o` is high. A separate request owner
retains the address/data and issues exactly one write after job admission.
`data_write_fire_i` records acceptance of that write. Later, exactly one
`data_terminal_i` arrives for it; on success this event is qualified by the selected
fabric to mean that the payload has reached the required consumer visibility point.
`data_error_i` is meaningful on that event. It is not automatically any bus's generic
write response. No new job can arrive while completion is held. Reset must quiesce
or distinguish old responses before reuse, as required by SV-ARC-015.

**Counterexample.**

```systemverilog
logic active_q, done_q, done_error_q;
assign start_ready_o = rst_ni && !active_q && !done_q;
assign done_valid_o = done_q;
assign done_error_o = done_error_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    active_q <= 1'b0;
    done_q <= 1'b0;
    done_error_q <= 1'b0;
  end else begin
    if (start_fire_i) active_q <= 1'b1;
    if (active_q && data_write_fire_i) begin
      active_q <= 1'b0;
      done_q <= 1'b1;
      done_error_q <= 1'b0;
    end
    if (done_q && done_ready_i) done_q <= 1'b0;
  end
end
```

**Why this is incorrect:** A queued write immediately becomes successful completion.
The later memory outcome has no owner in this fragment, and a failed write can no
longer change the success that was already observed.

**Example.**

```systemverilog
logic active_q, done_q, done_error_q;
assign start_ready_o = rst_ni && !active_q && !done_q;
assign done_valid_o = done_q;
assign done_error_o = done_error_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    active_q <= 1'b0;
    done_q <= 1'b0;
    done_error_q <= 1'b0;
  end else begin
    if (start_fire_i) active_q <= 1'b1;
    if (active_q && data_terminal_i) begin
      active_q <= 1'b0;
      done_q <= 1'b1;
      done_error_q <= data_error_i;
    end
    if (done_q && done_ready_i) done_q <= 1'b0;
  end
end
```

**Why this is correct:** The completion owner remains occupied until the qualified
terminal outcome. It then retains success or failure until the consumer accepts
the result. A real descriptor-ring implementation must additionally publish its
completion record before the corresponding notification.

**Detection and limits:** Accept a write, delay its visibility, and attempt to
observe success during that delay. Also inject a terminal error and stall completion
consumption. This single-write example does not aggregate bursts, implement cache
maintenance, or establish the fabric's completion semantics. Those dependencies
must be exercised at integration level; adding a register delay does not solve them.

**Controlling rules:** [SV-ARC-047](sv-module-architecture.md#sv-arc-047),
[SV-ARC-014](sv-module-architecture.md#sv-arc-014), and
[SV-ARC-036](sv-module-architecture.md#sv-arc-036).

**Basis:** [AMD AM026, Programming the Controller, Receiving
Frames][ref-amd-am026-programming-the-controller-receiving-frame]
orders payload writing, ownership publication, and interrupt generation in that
product. The [Linux DMA API guide](https://docs.kernel.org/core-api/dma-api-howto.html)
and [Linux memory-barrier guide](https://docs.kernel.org/6.18/core-api/wrappers/memory-barriers.html)
explain the matching software-side ownership and visibility obligations. The
generic completion-owner pattern is an original integration-policy example.

---

## Further cases: vendor integration and verification code

---

<a id="sv-pit-112"></a>

### SV-PIT-112: An outer cast preserves an already wrapped array sum

**Failure.** An array reduction is calculated in the element or `with` expression's
type. Widening the completed `.sum()` result does not widen that calculation.
The same error can let a constraint solver satisfy a modular sum when the intended
constraint concerns a mathematical total.

**Required response.** Establish the admitted element count, signedness, and value
range, then widen each item inside the reduction. For a fixed nonempty array of
`N` unsigned `W`-bit elements, `W + $clog2(N)` is a sufficient sum width; a tighter
bound may follow from a separately checked element range. Treat empty arrays,
unbounded sizes, and signed totals explicitly. Qualify array-method support in
each target frontend; a constant-bound, explicitly widened loop is an alternative.

**Detection.** Check all-maximum items, a carry across the original element width,
and values that differ by a whole modulus. Compare with an independent wide or
unbounded reference. A successful `randomize()` reports constraint satisfaction,
not correctness of the arithmetic written into the constraint.

**Context.** four unsigned byte values, total range 0–1020. These are standalone
module alternatives. Inputs are known during valid observation; ten result bits
preserve the full admitted sum. Simulation/type acceptance of this example does
not establish array-method synthesis or a desired adder-tree implementation.

**Counterexample.**

```systemverilog
`default_nettype none
module sample_total (
  input logic [7:0] sample_i [4],
  output logic [9:0] total_o
);
  typedef logic [9:0] sample_sum_t;
  always_comb total_o = sample_sum_t'(sample_i.sum());
endmodule : sample_total
`default_nettype wire
```

**Why this is incorrect:** The byte-wide reduction has already lost carries before
the cast. For `{255, 255, 255, 255}`, the visible result is 252 instead of 1020.

**Example.**

```systemverilog
`default_nettype none
module sample_total (
  input logic [7:0] sample_i [4],
  output logic [9:0] total_o
);
  typedef logic [9:0] sample_sum_t;
  always_comb total_o = sample_i.sum() with (sample_sum_t'(item));
endmodule : sample_total
`default_nettype wire
```

**Why this is correct:** The reduction operates on ten-bit unsigned item values.
Every admitted total fits that type. Width qualification and sign interpretation
still need to be revisited if the element type or number of elements changes.

**Related controls:** [SV-RTL-016](sv-code-standard.md#sv-rtl-016),
[SV-VER-006](sv-compliance.md#sv-ver-006), and
[SV-VER-008](sv-compliance.md#sv-ver-008).

**Technical basis:** Dave Rich's authored explanations of
[array-reduction overflow][ref-array-reduction-overflow]
and [expression context versus a reduction's internal type][ref-expression-context-versus-a-reduction-s-internal-typ].
The selected width and module are this guide's adaptation, not a vendor template.

---

<a id="sv-pit-113"></a>

### SV-PIT-113: Timeout cleanup terminates an unrelated monitor

**Failure.** `disable fork` operates on descendants of the calling process; its
effect is not limited to the closest textual `fork`. A watchdog helper invoked
by a process that already owns background children can terminate those children.
Likewise, an unisolated `wait fork` can wait for unrelated work indefinitely.

**Required response.** Give a race and its cleanup a dedicated child process, or
use explicitly owned process handles under a qualified cancellation policy.
Keep join/cancellation ownership visible. A named block alone is not a dynamic
ownership boundary; the isolation pattern needs a real additional process.
Specify how cancellation releases resources and how surviving monitors terminate.

**Detection.** Start an independent long-lived observer before the timeout race.
Verify that it still publishes after the race's losing branch is cancelled.
Exercise normal completion and timeout separately. Qualify fork scheduling and
cancellation on the simulator actually used; frontend parsing is insufficient.

**Context.** deterministic DV process-lifetime witness. Each complete test module
starts a delayed observer, races two distinct delays, then checks that the observer
survived. The delays make the ordering unambiguous for this witness; they are not
a proposed protocol-timeout implementation or synthesizable RTL.

**Counterexample.**

```systemverilog
`default_nettype none
module fork_cleanup_example;
  timeunit 1ns;
  timeprecision 1ps;
  bit observation_received;
  initial begin
    observation_received = 1'b0;
    fork
      begin
        #20ns;
        observation_received = 1'b1;
      end
    join_none
    fork
      #2ns;
      #10ns;
    join_any
    disable fork;
    #25ns;
    if (!observation_received) $fatal(1, "Observer was cancelled");
    $finish;
  end
endmodule : fork_cleanup_example
`default_nettype wire
```

**Why this is incorrect:** The process that cancels the losing ten-nanosecond branch
also owns the twenty-nanosecond observer. Both are still live at cancellation.

**Example.**

```systemverilog
`default_nettype none
module fork_cleanup_example;
  timeunit 1ns;
  timeprecision 1ps;
  bit observation_received;
  initial begin
    observation_received = 1'b0;
    fork
      begin
        #20ns;
        observation_received = 1'b1;
      end
    join_none
    fork
      begin : timeout_scope
        fork
          #2ns;
          #10ns;
        join_any
        disable fork;
      end : timeout_scope
    join
    #25ns;
    if (!observation_received) $fatal(1, "Observer was cancelled");
    $finish;
  end
endmodule : fork_cleanup_example
`default_nettype wire
```

**Why this is correct:** The additional child owns only the race's branches.
Its cleanup cannot cancel the sibling observer owned by the initial process.
The observer finishes before the final check, so this small test leaves no
background process requiring further cleanup.

**Related controls:** [SV-VER-011](sv-compliance.md#sv-ver-011) and
[SV-VER-025](sv-compliance.md#sv-ver-025).

**Technical basis:** [Google's public wait/fork guidance][ref-google-s-public-wait-fork-guidance]
and [Dave Rich's authored isolation explanation][ref-dave-rich-s-authored-isolation-explanation].
The explicit deterministic witness is this guide's original example.

---

<a id="sv-pit-114"></a>

### SV-PIT-114: A propagation-delay chain becomes a pulse-width contract

**Applicability:** Portable synchronous RTL; dedicated delay, pulse, and analog macros
require their own qualified implementation contract.

**Failure.** A pair of inversions, a retained buffer chain, or feedback into a register's
asynchronous clear is treated as a reproducible pulse generator. Optimization may remove
the chain, and physical pulse width otherwise depends on implementation and operating
conditions. Keeping the gates does not establish a minimum or maximum pulse width.

**Required correction.** Express the pulse in clocked state when the requirement is a
whole clock interval. Qualify a dedicated primitive when the requirement actually needs
subcycle timing. See [SV-RTL-036](sv-code-standard.md#sv-rtl-036) and
[SV-RTL-039](sv-code-standard.md#sv-rtl-039).

**Detection and evidence.** Inspect the elaborated clock/control topology and synthesis
diagnostics. Test rising transitions, a held-high trigger, reset, and retriggering. Use
the target timing flow for physical pulse-width obligations; a zero-delay simulation is
not a measurement of the discarded or retained delay chain.

**Examples.**

**Context for the correct pattern.** Each alternative is a complete module. `trigger_i`
is a known, same-domain level meeting `clk_i` setup/hold. Reset is synchronous, active
low, and asserted for a sampled edge. After reset, each sampled low-to-high transition
produces a registered high interval ending at the next rising edge. A high level on the
first released sample is treated as a transition from reset's zero history. Asynchronous
pulse capture, metastability, and minimum source-pulse width are separate CDC obligations.

**Counterexample.**

```systemverilog
`default_nettype none
module pulse_from_delay (
  input  logic trigger_i,
  output logic pulse_o
);
  logic inverted_trigger;
  logic delayed_trigger;

  assign inverted_trigger = ~trigger_i;
  assign delayed_trigger = ~inverted_trigger;
  assign pulse_o = trigger_i & ~delayed_trigger;
endmodule : pulse_from_delay
`default_nettype wire
```

**Why it is incorrect.** Boolean simplification makes this output zero. Depending on
event ordering, simulation may also expose a transient that has no qualified hardware
duration. Even if a target-specific preservation attribute retains the chain, it does
not turn propagation delay into the required one-cycle pulse contract.

**Example.**

```systemverilog
`default_nettype none
module pulse_from_sample (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic trigger_i,
  output logic pulse_o
);
  logic trigger_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      trigger_q <= 1'b0;
      pulse_o <= 1'b0;
    end else begin
      trigger_q <= trigger_i;
      pulse_o <= trigger_i && !trigger_q;
    end
  end
endmodule : pulse_from_sample
`default_nettype wire
```

**Limits.** The registered example describes logical pulse timing under its sampling
contract. It does not qualify physical clock quality, output-pin timing, asynchronous
event capture, or a subcycle pulse macro.

**Technical basis:** [Altera Quartus Prime Pro Edition Design Recommendations 25.1,
Use Synchronous Pulse
Generators](https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/use-synchronous-pulse-generators),
body reviewed 2026-12-04. The normative correction is this guide's scoped policy.

---

<a id="sv-pit-115"></a>

### SV-PIT-115: A throughput denominator silently excludes stalled cycles

**Failure.** A monitor increments both its transferred-work count and its elapsed
cycle count only on a successful transfer. It can therefore report one beat per
counted cycle even when most observation cycles were blocked or idle.

**Avoidance.** Advance the elapsed counter on every clock edge in the declared
window. Count completed work only on its actual acceptance event. Report both
counts, retain the window's completion/cancellation status, and reject a zero or
otherwise invalid denominator. A separately named active-cycle utilization metric
may be useful, but it does not replace elapsed throughput.

**Detection.** Use a fixed window containing a hand-countable mix of transfers,
stalls and idle cycles. For two accepted beats in eight observed edges, the
elapsed throughput is two/eight. Also check zero traffic, full rate, the last edge,
reset cancellation and repeated windows. Governing control:
[SV-VER-033](sv-compliance.md#sv-ver-033).

**Context.** eight-edge observation. Complete single-clock monitor alternatives.
A start is accepted when `start_i && start_ready_o` is sampled. The window contains
the **next eight** rising edges; traffic on the start edge is excluded. Inputs are
known when sampled. The synchronous active-low reset cancels the window and clears
the outputs. `window_done_o` pulses after the eighth sample, with the final counts;
counts then remain available until another window completes or reset is sampled.
Four bits represent all counts from zero through eight, so these fixed windows
cannot wrap. The surrounding harness records the profile and completion pulse.

**Counterexample.**

```systemverilog
`default_nettype none
module throughput_window (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       start_i,
  input  logic       valid_i,
  input  logic       ready_i,
  output logic       start_ready_o,
  output logic       window_done_o,
  output logic [3:0] elapsed_cycles_o,
  output logic [3:0] completed_beats_o
);
  logic active_q;
  logic [3:0] samples_q, elapsed_q, completed_q;
  logic fire;
  assign fire = valid_i && ready_i;
  assign start_ready_o = rst_ni && !active_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      samples_q <= '0;
      elapsed_q <= '0;
      completed_q <= '0;
      window_done_o <= 1'b0;
      elapsed_cycles_o <= '0;
      completed_beats_o <= '0;
    end else begin
      window_done_o <= 1'b0;
      if (start_i && start_ready_o) begin
        active_q <= 1'b1;
        samples_q <= '0;
        elapsed_q <= '0;
        completed_q <= '0;
      end else if (active_q) begin
        samples_q <= samples_q + 4'd1;
        if (fire) begin
          elapsed_q <= elapsed_q + 4'd1;
          completed_q <= completed_q + 4'd1;
        end
        if (samples_q == 4'd7) begin
          active_q <= 1'b0;
          window_done_o <= 1'b1;
          elapsed_cycles_o <= elapsed_q + (fire ? 4'd1 : 4'd0);
          completed_beats_o <= completed_q + (fire ? 4'd1 : 4'd0);
        end
      end
    end
  end
endmodule : throughput_window
`default_nettype wire
```

**Why this is incorrect:** `samples_q` ends the window on time, but the published
elapsed count advances only when a beat transfers. Stalls disappear from the
denominator; zero traffic produces a zero denominator for a real eight-edge span.

**Example.**

```systemverilog
`default_nettype none
module throughput_window (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       start_i,
  input  logic       valid_i,
  input  logic       ready_i,
  output logic       start_ready_o,
  output logic       window_done_o,
  output logic [3:0] elapsed_cycles_o,
  output logic [3:0] completed_beats_o
);
  logic active_q;
  logic [3:0] samples_q, elapsed_q, completed_q;
  logic fire;
  assign fire = valid_i && ready_i;
  assign start_ready_o = rst_ni && !active_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      active_q <= 1'b0;
      samples_q <= '0;
      elapsed_q <= '0;
      completed_q <= '0;
      window_done_o <= 1'b0;
      elapsed_cycles_o <= '0;
      completed_beats_o <= '0;
    end else begin
      window_done_o <= 1'b0;
      if (start_i && start_ready_o) begin
        active_q <= 1'b1;
        samples_q <= '0;
        elapsed_q <= '0;
        completed_q <= '0;
      end else if (active_q) begin
        samples_q <= samples_q + 4'd1;
        elapsed_q <= elapsed_q + 4'd1;
        if (fire) completed_q <= completed_q + 4'd1;
        if (samples_q == 4'd7) begin
          active_q <= 1'b0;
          window_done_o <= 1'b1;
          elapsed_cycles_o <= elapsed_q + 4'd1;
          completed_beats_o <= completed_q + (fire ? 4'd1 : 4'd0);
        end
      end
    end
  end
endmodule : throughput_window
`default_nettype wire
```

**Why this is correct:** Every observed edge contributes to elapsed time, while
only a handshake contributes a beat. Explicit final-sample additions include a
transfer on the last edge without reading a nonblocking update prematurely.
The counters are original measurement examples, not copied vendor RTL.

**Technical basis:** This is a direct accounting consequence of the measurement
contract in [SV-VER-033](sv-compliance.md#sv-ver-033). NVIDIA's
[NVDLA performance-debug definitions](https://nvdla.org/hw/v1/ias/programming_guide.html#performance-debug)
also distinguish stall observations from data-work events; the example does not
claim to implement those device-specific counters.

---

<a id="sv-pit-116"></a>

### SV-PIT-116: A downstream alarm test is reported as detector coverage

**Condition/symptom:** A diagnostic reports success even when the upstream parity,
ECC, or comparison detector is disconnected. Repeated tests can also reuse an old
pending indication instead of causing a new event.

**Cause:** The test checks an injection command or drives the alarm after the
detector, then attributes the downstream response to the detector itself.

**Prevention:** Name the injection point and prove the relevant activation and
observation sequence. Separate detector tests from collection/transport/reaction
tests; establish a clean baseline and the required re-arm conditions for each
independent attempt. See [SV-VER-023](sv-compliance.md#sv-ver-023) and
[SV-SEC-031](sv-compliance.md#sv-sec-031).

**Detection:** Deliberately disconnect the modeled detector while retaining the
reaction path. A detector test must fail; a downstream reaction test can still
pass and must retain that narrower description.

**Context.** Complete **DV-only** fixtures for a
nine-bit even-parity word and a combinational stop signal. `codeword[7:0]` carries
data and `codeword[8]` carries parity. `detector_connected_i` is a harness-only
mutation selector, stable before time 1 ns; it is not an RTL bypass recommendation.
The test harness starts it at one for the normal variant and zero for a deliberately
disconnected detector. `injected_alarm` is a separate downstream diagnostic input.
There is no memory, ECC decoder, analog fault model, or product safety coverage in
this fixture. The harness owns test termination and timeout.

**Counterexample.**

```systemverilog
`default_nettype none
module parity_diagnostic_fixture (
  input  logic detector_connected_i,
  output logic diagnostic_passed_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [8:0] codeword;
  logic injected_alarm, detector_error, safe_stop;
  assign detector_error = detector_connected_i && (^codeword);
  assign safe_stop = injected_alarm || detector_error;

  initial begin
    diagnostic_passed_o = 1'b0;
    codeword = {^8'ha6, 8'ha6};
    injected_alarm = 1'b0;
    #1;
    injected_alarm = 1'b1;
    #1;
    if (!safe_stop) $fatal(1, "Reaction path did not respond");
    diagnostic_passed_o = 1'b1;  // Incorrectly counted as detector coverage.
  end
endmodule : parity_diagnostic_fixture
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module parity_diagnostic_fixture (
  input  logic detector_connected_i,
  output logic diagnostic_passed_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [8:0] codeword;
  logic injected_alarm, detector_error, safe_stop;
  assign detector_error = detector_connected_i && (^codeword);
  assign safe_stop = injected_alarm || detector_error;

  initial begin
    diagnostic_passed_o = 1'b0;
    codeword = {^8'ha6, 8'ha6};
    injected_alarm = 1'b0;
    #1;
    if (detector_error || safe_stop) $fatal(1, "Baseline was not clean");
    codeword = codeword ^ 9'b000000001;  // Corrupt data after encoding.
    #1;
    if (!detector_error || !safe_stop)
      $fatal(1, "CHECKER_PATH_WITNESS_MISSING");
    codeword = {^8'ha6, 8'ha6};
    #1;
    if (detector_error || safe_stop) $fatal(1, "Re-arm baseline failed");
    diagnostic_passed_o = 1'b1;
  end
endmodule : parity_diagnostic_fixture
`default_nettype wire
```

**Why the correction works.** The corrupted codeword must pass through the
modeled detector before the observed response appears. Disconnecting the detector
therefore defeats the corrected test while leaving the bad downstream test green.
The return to a clean state checks this fixture's re-arm condition; an actual IP
can need functional accesses, acknowledgments, or reset as specified by its contract.

**Source and limits:** [TI J784S4 SDL, ECC sections 2.2.1–2.2.3][ref-ti-j784s4-sdl-ecc-sections-2-2-1-2-2-3]
distinguishes injection from the memory access that activates it and describes
endpoint-specific re-arm needs. [NXP AN5284 Rev. 0, section 5][ref-nxp-an5284]
also distinguishes a latched fault from an enabled reaction. This example is an
original logical teaching fixture, not code from either vendor.

---

<a id="sv-pit-117"></a>

### SV-PIT-117: Repeated faults extend the first-fault response deadline

**Condition/symptom:** A continuous or repeated fault stream prevents escalation,
although every isolated fault reaches the expected timeout.

**Cause:** Every fault reloads a timer that is supposed to bound the response to
the first unhandled fault.

**Prevention:** Associate the deadline with its outstanding obligation. Only the
contracted reaction, reset/recovery boundary, or explicitly authorized new episode
can retire or restart it. Recording another event must not silently extend an
existing bound. See [SV-SEC-031](sv-compliance.md#sv-sec-031).

**Detection:** Apply another fault on every cycle before the deadline; check the
original deadline. Also cover acknowledgment at the deadline, coincident new fault
and acknowledgment, no acknowledgment, and reset during an episode.

**Context.** Complete local-domain monitors. A first
sampled fault starts a four-cycle response interval: absent a qualified response,
`escalate_o` asserts just after the fourth subsequent rising edge. A response on
that fourth edge satisfies the deadline. `reaction_ack_i` means that the required
reaction has actually been observed for the outstanding episode; it is not a
status-clear request and must not be asserted without an owner. If a new fault
coincides with acknowledgment, it starts a new episode. Escalation is sticky until
reset. Fault and acknowledgment inputs are synchronous and known. `rst_ni` is
active low with asynchronous assertion; its deassertion must use the qualified
local-domain reset-release scheme. The example does not supply independent
clock/power paths or a fault-qualified physical supervisor.

**Counterexample.**

```systemverilog
`default_nettype none
module fault_response_deadline (
  input  logic clk_i, rst_ni, fault_event_i, reaction_ack_i,
  output logic pending_o, escalate_o
);
  logic pending_q, escalate_q;
  logic [2:0] remaining_cycles_q;
  localparam logic [2:0] ReactionDeadlineCycles = 3'd4;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
      escalate_q <= 1'b0;
      remaining_cycles_q <= '0;
    end else if (!escalate_q) begin
      if (reaction_ack_i) begin
        pending_q <= fault_event_i;
        remaining_cycles_q <= fault_event_i ? ReactionDeadlineCycles : '0;
      end else if (fault_event_i) begin
        pending_q <= 1'b1;
        remaining_cycles_q <= ReactionDeadlineCycles;
      end else if (pending_q) begin
        if (remaining_cycles_q == 3'd1) begin
          pending_q <= 1'b0;
          escalate_q <= 1'b1;
          remaining_cycles_q <= '0;
        end else begin
          remaining_cycles_q <= remaining_cycles_q - 3'd1;
        end
      end
    end
  end
  assign pending_o = pending_q;
  assign escalate_o = escalate_q;
endmodule : fault_response_deadline
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module fault_response_deadline (
  input  logic clk_i, rst_ni, fault_event_i, reaction_ack_i,
  output logic pending_o, escalate_o
);
  logic pending_q, escalate_q;
  logic [2:0] remaining_cycles_q;
  localparam logic [2:0] ReactionDeadlineCycles = 3'd4;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
      escalate_q <= 1'b0;
      remaining_cycles_q <= '0;
    end else if (!escalate_q) begin
      if (reaction_ack_i) begin
        pending_q <= fault_event_i;
        remaining_cycles_q <= fault_event_i ? ReactionDeadlineCycles : '0;
      end else if (!pending_q && fault_event_i) begin
        pending_q <= 1'b1;
        remaining_cycles_q <= ReactionDeadlineCycles;
      end else if (pending_q) begin
        if (remaining_cycles_q == 3'd1) begin
          pending_q <= 1'b0;
          escalate_q <= 1'b1;
          remaining_cycles_q <= '0;
        end else begin
          remaining_cycles_q <= remaining_cycles_q - 3'd1;
        end
      end
    end
  end
  assign pending_o = pending_q;
  assign escalate_o = escalate_q;
endmodule : fault_response_deadline
`default_nettype wire
```

**Why the correction works.** A fault starts the timer only when no prior
obligation is pending. Later faults leave the countdown running, while a qualified
reaction can retire the episode. Counts or individual fault causes can require a
separate queue; this monitor only coalesces the reaction obligation.

**Source and limits:** [ST TN1222 Rev. 1, section 1, printed page 8][ref-st-tn1222-rev-1-section-1-printed-page-8]
provides a product example of a fault supervisor whose active timeout is not
restarted by later faults. The four-cycle circuit above is this guide's original
illustration, not the ST FCCU/FOSU implementation or its qualified timing.

---

<a id="sv-pit-118"></a>

### SV-PIT-118: Releasing SCL is mistaken for observing a high bus level

**Condition/symptom:** An I2C controller completes its high phase while an admitted
target still holds SCL low, or produces an insufficient externally observed high
interval after a stretched cycle.

**Cause:** The sequencer times its local output-enable intent instead of the
qualified input from the shared line.

**Prevention:** Use the observed line when the declared bus mode admits clock
stretching, clock synchronization, or arbitration. Account for input synchronization,
filtering, output delay, and rise/fall time in the timing budget. The top-level pad
and board contract must implement the selected electrical mode. See
[SV-ARC-017](sv-module-architecture.md#sv-arc-017) and
[SV-RTL-045](sv-code-standard.md#sv-rtl-045).

**Detection:** Hold observed SCL low after release, vary the delay to its first
high observation, and interrupt the qualified high interval. Measure timing at the
interface boundary, not just the requested divider value.

**Context.** Complete **high-phase helpers**, not
complete I2C controllers. The surrounding single-controller sequencer admits
clock-stretching targets, starts this helper from a legal low phase, and owns the
other protocol phases, SDA, low-period timing, and a bounded abort/recovery policy.
The surrounding sequencer masks the helper's drive-low request whenever the helper
does not own the line, including the system reset policy; its idle/reset request
is not a recommendation to hold the shared bus low throughout system reset.
`rst_ni` is active low with asynchronous assertion and requires qualified release
in the local clock domain. `start_i` is a synchronous, known request.
`scl_high_i` is the known, synchronized and filtered observation from a separately
qualified pad path. `scl_drive_low_o` requests low when idle and release while the
helper is active. A target has no further low assertion after releasing its stretch
in the normal profile; unexpected filtered lows restart high qualification.
After the first observed high edge, the helper requires four complete local clock
intervals before requesting low and pulsing `high_done_o`. The chosen four-cycle
value is illustrative and must be replaced by a justified timing configuration.

**Counterexample.**

```systemverilog
`default_nettype none
module scl_high_phase (
  input  logic clk_i, rst_ni, start_i, scl_high_i,
  output logic start_ready_o, scl_drive_low_o, high_done_o
);
  typedef enum logic [1:0] {Idle, WaitHigh, HoldHigh} phase_t;
  phase_t phase_q;
  logic [1:0] high_cycles_q;

  assign start_ready_o = rst_ni && (phase_q == Idle);
  assign scl_drive_low_o = (phase_q == Idle);
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      phase_q <= Idle;
      high_cycles_q <= '0;
      high_done_o <= 1'b0;
    end else begin
      high_done_o <= 1'b0;
      case (phase_q)
        Idle: if (start_i) phase_q <= WaitHigh;
        WaitHigh: if (!scl_drive_low_o) begin
          phase_q <= HoldHigh;
          high_cycles_q <= '0;
        end
        HoldHigh: begin
          if (scl_drive_low_o) begin
            phase_q <= WaitHigh;
            high_cycles_q <= '0;
          end else if (high_cycles_q == 2'd3) begin
            phase_q <= Idle;
            high_done_o <= 1'b1;
          end else begin
            high_cycles_q <= high_cycles_q + 2'd1;
          end
        end
        default: begin
          phase_q <= Idle;
          high_cycles_q <= '0;
        end
      endcase
    end
  end
endmodule : scl_high_phase
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module scl_high_phase (
  input  logic clk_i, rst_ni, start_i, scl_high_i,
  output logic start_ready_o, scl_drive_low_o, high_done_o
);
  typedef enum logic [1:0] {Idle, WaitHigh, HoldHigh} phase_t;
  phase_t phase_q;
  logic [1:0] high_cycles_q;

  assign start_ready_o = rst_ni && (phase_q == Idle);
  assign scl_drive_low_o = (phase_q == Idle);
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      phase_q <= Idle;
      high_cycles_q <= '0;
      high_done_o <= 1'b0;
    end else begin
      high_done_o <= 1'b0;
      case (phase_q)
        Idle: if (start_i) phase_q <= WaitHigh;
        WaitHigh: if (scl_high_i) begin
          phase_q <= HoldHigh;
          high_cycles_q <= '0;
        end
        HoldHigh: begin
          if (!scl_high_i) begin
            phase_q <= WaitHigh;
            high_cycles_q <= '0;
          end else if (high_cycles_q == 2'd3) begin
            phase_q <= Idle;
            high_done_o <= 1'b1;
          end else begin
            high_cycles_q <= high_cycles_q + 2'd1;
          end
        end
        default: begin
          phase_q <= Idle;
          high_cycles_q <= '0;
        end
      endcase
    end
  end
endmodule : scl_high_phase
`default_nettype wire
```

**Why the correction works.** Release allows another participant to keep the
shared line low. The corrected helper starts and retains its timing qualification
from the supplied observation. It cannot establish electrical timing by itself:
the input path, pad, clock rate, and permitted peer behavior remain separate
integration obligations.

**Source and limits:** [NXP UM10204 Rev. 7.0, sections 3.1.7–3.1.9][ref-nxp-um10204-revision-7-0]
defines the relevant line-sharing behavior. [TI SCPA069, sections 1, 2 and
6](https://www.ti.com/lit/an/scpa069/scpa069.pdf)
adds input-filter disagreement and recovery considerations. This profile is not a
universal electrical rule for every I2C speed mode, I3C, or SMBus implementation.
No analog timing or complete bus compliance follows from these logical examples.

---

<a id="sv-pit-119"></a>

### SV-PIT-119: Low write enable is mistaken for memory timing safety

**Applicability:** A target memory primitive whose specification constrains clock or
address/control timing even when no write is requested; AMD UltraScale block RAM is
one documented case. This is not a claim about every inferred memory implementation.

**Failure.** A review accepts a memory's startup or clock-restart sequence solely because
its write-enable pin is low. That Boolean condition does not discharge the primitive's
clock pulse-width and input timing requirements. Timing violations can affect stored
contents, not only the current read result.

**Required correction.** Review the exact primitive, mode, clock and control topology,
and startup/shutdown sequence. Select and qualify the target's supported protection
method. A permitted clock-buffer holdoff or memory-enable sequence must meet its own
requirements; this entry does not assert universal immunity whenever `EN` is low.
See [SV-RTL-044](sv-code-standard.md#sv-rtl-044) and
[SV-RTL-047](sv-code-standard.md#sv-rtl-047).

**Detection and evidence.** Inspect the primitive's operating restrictions and the
actual implementation reports, including clock pulse width, input setup/hold, control
reset behavior, and release order. Verify that report status refers to the delivered
target/configuration/netlist. Zero-delay RTL simulation cannot establish those timings.

**Examples.**

**Context for the correct pattern.** Python release-gate fragments consume a normalized
evidence record produced by independent timing and integration review. `implementation_id`
identifies the target, primitive configuration, netlist, and constraints under review.
Each `PASS` must be backed by the corresponding retained report or review; these functions
do not create that evidence. Missing, failed, waived, and not-run checks are not `PASS`.

**Counterexample.**

```python
def allow_memory_release(evidence: dict, implementation_id: str) -> bool:
    return evidence["checks"].get("startup_write_enable_held_low") == "PASS"
```

**Why it is incorrect.** The check accepts a record that says nothing about primitive
clock quality, other input timing, or its relation to the delivered implementation.
Holding write enable low alone is not the selected primitive's safety argument.

**Example.**

```python
def allow_memory_release(evidence: dict, implementation_id: str) -> bool:
    if evidence.get("implementation_id") != implementation_id:
        return False
    required_checks = (
        "clock_frequency_and_pulse_width",
        "address_setup_hold",
        "enable_and_write_enable_timing",
        "reset_and_output_register_timing",
        "startup_shutdown_sequence",
        "complete_port_constraints",
    )
    checks = evidence.get("checks", {})
    return all(checks.get(name) == "PASS" for name in required_checks)
```

**Limits.** This is a project evidence policy, not a vendor command or a timing model.
The check names describe obligations to qualify for the actual primitive. No FPGA
timing analysis, clock-disturbance experiment, or memory-corruption measurement is
performed by this example.

**Technical basis:** [AMD UltraScale Architecture Memory Resources User Guide UG573,
Block RAM Summary, usage rules](https://docs.amd.com/r/en-US/ug573-ultrascale-memory-resources/Block-RAM-Summary),
body reviewed 2026-12-04, describes the write-enable-low caveat and target-specific
clock/control protection options. The release policy is this guide's synthesis of
those obligations.

---

## Further cases: specialist forum discussions

---

<a id="sv-pit-120"></a>

### SV-PIT-120: A timed task output hides its intermediate signal changes

**Applicability:** DV.

**Failure mode.** A timed task raises and lowers an `output` formal, but the
caller receives only its final value when the task returns. The intended pulse
never appears on the caller's signal.

**Corrective rule.** Select argument direction according to when the caller must
observe changes. An explicit `ref` can provide live access to a variable, with
compatible types, automatic subroutine lifetime, a valid caller-owned object,
and one agreed writer. Clocked DUT stimulus still follows the qualified
clocking-interface convention. See [SV-VER-025](sv-compliance.md#sv-ver-025).

**Evidence.** Observe the caller during the task and after its return. Checking
only the final value cannot distinguish the two alternatives.

**Context.** a deliberately asynchronous DV pulse. Complete alternative
modules. The sole call uses a positive four-nanosecond width, exactly representable
at the declared resolution. The module variable outlives the call. This is a
language-semantics fixture, not an RTL pulse generator or a synchronous DUT driver.

**Counterexample.**

```systemverilog
`default_nettype none
module pulse_argument_example (output logic pulse_o);
  timeunit 1ns;
  timeprecision 1ps;

  task automatic drive_pulse(
    input time pulse_width_ns,
    output logic pulse
  );
    pulse = 1'b1;
    #(pulse_width_ns);
    pulse = 1'b0;
  endtask : drive_pulse

  initial begin
    pulse_o = 1'b0;
    #2ns;
    drive_pulse(4ns, pulse_o);
  end
endmodule : pulse_argument_example
`default_nettype wire
```

**Why this is incorrect:** Both changes affect the output formal; the copy back
to `pulse_o` carries only the final low value.

**Example.**

```systemverilog
`default_nettype none
module pulse_argument_example (output logic pulse_o);
  timeunit 1ns;
  timeprecision 1ps;

  task automatic drive_pulse(
    input time pulse_width_ns,
    ref logic pulse
  );
    pulse = 1'b1;
    #(pulse_width_ns);
    pulse = 1'b0;
  endtask : drive_pulse

  initial begin
    pulse_o = 1'b0;
    #2ns;
    drive_pulse(4ns, pulse_o);
  end
endmodule : pulse_argument_example
`default_nettype wire
```

**Why this is correct:** The formal aliases the live module variable, exposing
the high interval as well as the final low. Reference passing does not provide
synchronization or permission for another process to drive that variable.

**Technical basis:** StephenH's authored
[task-output and automatic-reference explanation][ref-task-output-and-automatic-reference-explanation].
The code and observation contract above are original adaptations.

---

<a id="sv-pit-121"></a>

### SV-PIT-121: A triggered event is mistaken for counted completion storage

**Applicability:** DV.

**Failure mode.** A consumer counts repeated successful tests of
`event.triggered` as separate completions. The condition persists during its
time slot, so one trigger can be counted twice; a consumer arriving in a later
time slot can miss all previous triggers.

**Corrective rule.** Specify whether notification means broadcast, a persistent
state condition, or ownership of one queued item. For the last case, preserve
each item's identity in a typed mailbox or another qualified counted channel.
Do not replace a broadcast contract with a consuming queue. See
[SV-VER-011](sv-compliance.md#sv-ver-011).

**Evidence.** Exercise both an already-waiting consumer and a consumer that starts
after several completions. Check count, identity, ordering, and pending work at
termination; retain an independent watchdog.

**Context.** two completions, one producer, one consumer. Complete alternative
DV modules. Producer IDs are 11 and 12 at 2 ns and 3 ns. `consumer_start_i` is
initially low and rises once. The witness starts separate instances at 1 ns and
4 ns. This finite demonstration uses an unbounded mailbox containing at most two
value tokens; a reusable service must separately define capacity, cancellation,
and test termination. No broadcast or object-cloning behavior is implied.

**Counterexample.**

```systemverilog
`default_nettype none
module completion_storage_example (
  input bit consumer_start_i,
  output int unsigned consumed_o,
  output int unsigned first_id_o,
  output int unsigned last_id_o
);
  timeunit 1ns;
  timeprecision 1ps;
  event completion;
  int unsigned latest_id;

  initial begin
    #2ns;
    latest_id = 11;
    -> completion;
    #1ns;
    latest_id = 12;
    -> completion;
  end

  initial begin
    int unsigned received_id;
    consumed_o = 0;
    first_id_o = 0;
    last_id_o = 0;
    wait (consumer_start_i);
    repeat (2) begin
      wait (completion.triggered);
      received_id = latest_id;
      if (consumed_o == 0) first_id_o = received_id;
      last_id_o = received_id;
      consumed_o++;
    end
  end
endmodule : completion_storage_example
`default_nettype wire
```

**Why this is incorrect:** The early consumer can read ID 11 twice without a
second trigger. The late consumer waits for a future trigger that never arrives.
The latest-ID variable also cannot retain a history of pending identities.

**Example.**

```systemverilog
`default_nettype none
module completion_storage_example (
  input bit consumer_start_i,
  output int unsigned consumed_o,
  output int unsigned first_id_o,
  output int unsigned last_id_o
);
  timeunit 1ns;
  timeprecision 1ps;
  mailbox #(int unsigned) completions = new();

  initial begin
    #2ns;
    completions.put(11);
    #1ns;
    completions.put(12);
  end

  initial begin
    int unsigned received_id;
    consumed_o = 0;
    first_id_o = 0;
    last_id_o = 0;
    wait (consumer_start_i);
    repeat (2) begin
      completions.get(received_id);
      if (consumed_o == 0) first_id_o = received_id;
      last_id_o = received_id;
      consumed_o++;
    end
  end
endmodule : completion_storage_example
`default_nettype wire
```

**Why this is correct:** Each `put` stores a value token and each `get` removes
one. Pending values survive the producer's time slot, and the consumer receives
the two identities in insertion order. This single-consumer fixture does not
claim fairness between multiple consumers.

**Technical basis:** Dave Rich's authored
[event versus current-slot triggered-state explanation][ref-event-versus-current-slot-triggered-state-explanatio].
The [SV-EC event-proposal discussion](https://www.accellera.org/images/eda/sv-ec/0951.html)
provides historical context for event-ordering races; its draft proposals are
not treated as the current language standard.

---

<a id="sv-pit-122"></a>

### SV-PIT-122: A nonempty registered-read FIFO is mistaken for a valid output

**Condition/symptom:** the consumer accepts stale data on the first read, or the
last fetched word disappears when the underlying FIFO becomes empty.
**Cause:** a normal FIFO read command is treated as a show-ahead consumption
acknowledgment. Internal occupancy and output-register validity describe different
storage locations and different events.
**Prevention:** [SV-RTL-043](sv-code-standard.md#sv-rtl-043),
[SV-RTL-044](sv-code-standard.md#sv-rtl-044), and
[SV-ARC-010](sv-module-architecture.md#sv-arc-010). Define the selected read mode,
request-to-data latency, output validity, and ownership of a fetched word.
**Detection:** begin with a poisoned output register and one queued word; then
exercise consumer stalls, back-to-back queued words, empty/refill, and reset
during a pending read. Check order, exactly-once delivery, and stable stalled data.

**Context.** one pending read and one retained output. Independent complete
modules for one clock domain. The external FIFO accepts `fifo_read_o` on a rising
edge when nonempty, updates `fifo_data_i` after that edge, and holds that result
until the next read. The adapter captures it at the following rising edge. FIFO
flags are already qualified for this clock. This is a conservative normal-read
adapter, with deliberate bubbles; it makes no one-word-per-cycle throughput claim.
Both sides share a synchronous reset that cancels pending and buffered words.
The producer-side FIFO implementation and CDC, if any, are outside this example.

**Counterexample.**

```systemverilog
`default_nettype none
module fifo_read_adapter (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       fifo_empty_i,
  input  logic [7:0] fifo_data_i,
  output logic       fifo_read_o,
  output logic       out_valid_o,
  output logic [7:0] out_data_o,
  input  logic       out_ready_i
);
  assign out_valid_o = rst_ni && !fifo_empty_i;
  assign out_data_o = fifo_data_i;
  assign fifo_read_o = out_valid_o && out_ready_i;
endmodule : fifo_read_adapter
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module fifo_read_adapter (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       fifo_empty_i,
  input  logic [7:0] fifo_data_i,
  output logic       fifo_read_o,
  output logic       out_valid_o,
  output logic [7:0] out_data_o,
  input  logic       out_ready_i
);
  logic pending_q;
  logic valid_q;
  logic [7:0] data_q;

  assign fifo_read_o = rst_ni && !fifo_empty_i && !pending_q && !valid_q;
  assign out_valid_o = rst_ni && valid_q;
  assign out_data_o = data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
      valid_q <= 1'b0;
      data_q <= '0;
    end else begin
      pending_q <= fifo_read_o;
      if (pending_q) begin
        data_q <= fifo_data_i;
        valid_q <= 1'b1;
      end else if (valid_q && out_ready_i) begin
        valid_q <= 1'b0;
      end
    end
  end
endmodule : fifo_read_adapter
`default_nettype wire
```

**Why the correction works.** A fetch reserves the otherwise empty adapter.
`pending_q` identifies the following capture edge; `valid_q` subsequently owns
the captured word until consumer acceptance. The FIFO can be empty while this
word remains valid. A different read latency, response-valid interface, reset
policy, or throughput requirement needs a correspondingly different adapter.

**Primary discussion basis:** Philip Freidin's 2003-09-21 explanation of memory
occupancy versus output validity in [show-ahead FIFOs][ref-show-ahead-fifos],
and John_H/Peter Alfke's 2007-06-02 discussion of [prefetching synchronous
FIFO reads](https://www.fpgarelated.com/showthread/comp.arch.fpga/63526-1.php).
These are historical authored explanations. The code and its conservative
timing contract above are original examples, not vendor FIFO implementations.

---

<a id="sv-pit-123"></a>

### SV-PIT-123: An added pipeline register changes a feedback recurrence

**Condition/symptom:** a pipelined accumulator returns alternating partial sums,
loses earlier contributions, or produces a result assembled from different cycles.
**Cause:** an extra delay is inserted into the feedback recurrence as if it were
an ordinary feed-forward datapath. Splitting arithmetic also creates alignment
obligations for carry, operand fragments, and result fragments.
**Prevention:** [SV-ARC-012](sv-module-architecture.md#sv-arc-012),
[SV-ARC-022](sv-module-architecture.md#sv-arc-022), and
[SV-ARC-026](sv-module-architecture.md#sv-arc-026). Derive the transformed
recurrence and identify the output's exact input prefix before changing registers.
**Detection:** compare against an independent prefix sum with the documented
delay; use consecutive valid inputs, bubbles, low-part carries, complete wrap,
and reset with an operation between stages.

**Context.** modulo-256 prefix sums with one extra output cycle. Both complete
modules sample each valid eight-bit input on a rising edge. After edge `k+1`, the
output equals the modulo-256 sum of valid inputs through edge `k`, and
`valid_o` identifies whether edge `k` supplied a valid input. Invalid input cycles
contribute zero. There is no output backpressure. Synchronous reset clears the
sum and cancels the pipeline. The split implementation illustrates a correct
recurrence; any timing or area benefit requires measurement on the selected target.

**Counterexample.**

```systemverilog
`default_nettype none
module pipelined_accumulator (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       valid_i,
  input  logic [7:0] data_i,
  output logic       valid_o,
  output logic [7:0] sum_o
);
  logic [7:0] stage_q, sum_q;
  logic valid_q;
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      stage_q <= '0;
      sum_q <= '0;
      valid_q <= 1'b0;
      valid_o <= 1'b0;
    end else begin
      stage_q <= sum_q + (valid_i ? data_i : 8'h00);
      sum_q <= stage_q;
      valid_q <= valid_i;
      valid_o <= valid_q;
    end
  end
  assign sum_o = sum_q;
endmodule : pipelined_accumulator
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module pipelined_accumulator (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       valid_i,
  input  logic [7:0] data_i,
  output logic       valid_o,
  output logic [7:0] sum_o
);
  logic [7:0] addend;
  logic [4:0] low_sum;
  logic [3:0] low_q, high_q, high_input_q, low_delay_q;
  logic carry_q, valid_q;

  assign addend = valid_i ? data_i : 8'h00;
  assign low_sum = {1'b0, low_q} + {1'b0, addend[3:0]};
  assign sum_o = {high_q, low_delay_q};

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      low_q <= '0;
      high_q <= '0;
      high_input_q <= '0;
      low_delay_q <= '0;
      carry_q <= 1'b0;
      valid_q <= 1'b0;
      valid_o <= 1'b0;
    end else begin
      low_q <= low_sum[3:0];
      carry_q <= low_sum[4];
      high_input_q <= addend[7:4];
      high_q <= high_q + high_input_q + {3'b000, carry_q};
      low_delay_q <= low_q;
      valid_q <= valid_i;
      valid_o <= valid_q;
    end
  end
endmodule : pipelined_accumulator
`default_nettype wire
```

**Why the correction works.** The low accumulator advances on the current input,
while the high accumulator consumes the preceding input's high fragment and
carry. Delaying the low result by the same cycle makes both output fragments
describe the same prefix. Each half has its own one-cycle feedback recurrence.
The discarded high carry implements the stated modulo policy. Signed formats,
saturation, clear/load controls, or clock enables need a new alignment derivation.

**Primary discussion basis:** Ray Andraka, 2001-03-25, [comp.arch.fpga article
30137, Accumulator, Core in XC4K](https://www.fpga-faq.org/archives/30125.html).
His staged-carry explanation motivates this independently written example;
historical placement and device-performance advice is not a current-target claim.

---

<a id="sv-pit-124"></a>

### SV-PIT-124: A sampling guard is mistaken for a coverage-model exclusion

**Condition/symptom:** A campaign exercises every operation supported by its frozen
configuration, yet an inapplicable feature leaves bins permanently uncovered.
Alternatively, changing a runtime signal appears to change which bins should exist.

**Cause:** `iff` controls whether an observation contributes to a coverpoint or bin;
it does not remove that bin from the coverage model. Bin construction and sample
qualification occur at different times. A `with` expression used in bin construction
also does not continuously rebuild the model when a referenced signal changes.

**Prevention:** [SV-COMP-009](sv-compliance.md#sv-comp-009) and
[SV-VER-013](sv-compliance.md#sv-ver-013). Determine applicable bins from the frozen
configuration at construction, and qualify runtime observations independently.
Model a changing mode explicitly when the plan requires coverage across modes.
Do not change weights, exclusions, or observations merely to raise a percentage.

**Detection:** Inspect the bin denominator for each supported profile. Run a small
campaign that samples all applicable values, and separately verify that unsupported
operations still fail their functional checker when coverage is disabled.

**Context.** two frozen instruction profiles. These complete DV alternatives use
`HasExtended=0` for opcodes 0 and 1, and `HasExtended=1` for opcodes 0 through 3.
The parameter never changes after elaboration. Each array bin represents one opcode;
there are no automatic bins or additional coverpoints. A qualified coverage engine
is required: accepting this syntax does not establish coverage reporting semantics.
This fixture only demonstrates the denominator and does not check DUT legality.

**Counterexample.**

```systemverilog
`default_nettype none
module configured_coverage_demo #(
  parameter bit HasExtended = 1'b0
);
  covergroup opcode_cg with function sample(input bit [1:0] opcode);
    option.per_instance = 1;
    option.get_inst_coverage = 1;
    cp_opcode: coverpoint opcode {
      bins base_opcode[] = {2'd0, 2'd1};
      bins extended_opcode[] = {2'd2, 2'd3} iff (HasExtended);
    }
  endgroup : opcode_cg
  opcode_cg observed;

  initial begin
    observed = new();
    observed.sample(2'd0);
    observed.sample(2'd1);
    if (HasExtended) begin
      observed.sample(2'd2);
      observed.sample(2'd3);
    end
    $display("PROFILE_COMPLETE=%0b SCORE=%0.2f",
             observed.get_inst_coverage() == 100.0,
             observed.get_inst_coverage());
    $finish;
  end
endmodule : configured_coverage_demo
`default_nettype wire
```

**Why this is incorrect:** In the base profile, the two extended bins still exist
but cannot be hit through the false sampling guard. Sampling both supported opcodes
therefore covers only half of this four-bin model.

**Example.**

```systemverilog
`default_nettype none
module configured_coverage_demo #(
  parameter bit HasExtended = 1'b0
);
  covergroup opcode_cg with function sample(input bit [1:0] opcode);
    option.per_instance = 1;
    option.get_inst_coverage = 1;
    cp_opcode: coverpoint opcode {
      bins supported_opcode[] = {[2'd0:2'd3]}
        with (int'(item) < (HasExtended ? 4 : 2));
    }
  endgroup : opcode_cg
  opcode_cg observed;

  initial begin
    observed = new();
    observed.sample(2'd0);
    observed.sample(2'd1);
    if (HasExtended) begin
      observed.sample(2'd2);
      observed.sample(2'd3);
    end
    $display("PROFILE_COMPLETE=%0b SCORE=%0.2f",
             observed.get_inst_coverage() == 100.0,
             observed.get_inst_coverage());
    $finish;
  end
endmodule : configured_coverage_demo
`default_nettype wire
```

**Why this is correct:** Construction selects exactly the opcode values applicable
to the frozen profile. The same sampling sequence covers both bins in the base
profile or all four bins in the extended profile. Runtime mode changes would require
a different, explicitly reviewed coverage model.

**Technical basis:** Dave Rich's explanations of
[bin construction versus sampling](https://verificationacademy.com/forums/t/writing-coverpoints-using-with-clause/38816)
and [why `iff` does not exclude a bin][ref-why-iff-does-not-exclude-a-bin].
The requirement to preserve and review the denominator is this guide's policy.

---

<a id="sv-pit-125"></a>

### SV-PIT-125: Merged coverage hides an unexercised requirement in each instance

**Condition/symptom:** A report reaches 100 percent even though each replicated
channel has exercised only one of its required behaviors.

**Cause:** The acceptance gate uses the union of bins reached by different instances
for a requirement that applies independently to every instance. Enabling saved
per-instance data does not by itself make a type-coverage query instance-specific.

**Prevention:** [SV-COMP-009](sv-compliance.md#sv-comp-009) and
[SV-VER-013](sv-compliance.md#sv-ver-013). Define whether each obligation is per
instance, per type, per configuration, or over an explicitly justified aggregate.
Preserve the instance data and query that scope in the qualified reporting flow.

**Detection:** Use complementary holes: one instance observes receive only and
another observes transmit only. A per-instance completion gate must remain false
even when merged type coverage reaches 100 percent. Also check that completing both
behaviors on both instances makes the gate true. Qualify simulator coverage options,
report extraction, and any database merge along with the SystemVerilog source.

**Context.** both directions are required on both channels. These complete DV
alternatives intentionally enable merged type coverage for a separate summary view.
`per_instance` retains instance information, and `get_inst_coverage` enables the
instance query behavior when merging is selected. The samples leave one hole per
instance. The standard method names are retained. This is a reporting fixture,
not evidence of DUT functionality or a blanket prohibition on aggregation.

**Counterexample.**

```systemverilog
`default_nettype none
module instance_coverage_demo;
  covergroup channel_cg with function sample(input bit direction);
    option.per_instance = 1;
    option.get_inst_coverage = 1;
    type_option.merge_instances = 1;
    cp_direction: coverpoint direction {
      bins receive = {1'b0};
      bins transmit = {1'b1};
    }
  endgroup : channel_cg
  channel_cg channel_a;
  channel_cg channel_b;
  bit all_channels_complete;

  initial begin
    channel_a = new();
    channel_b = new();
    channel_a.set_inst_name("channel_a");
    channel_b.set_inst_name("channel_b");
    channel_a.sample(1'b0);
    channel_b.sample(1'b1);
    all_channels_complete = channel_a.get_coverage() == 100.0;
    $display("ALL_CHANNELS_COMPLETE=%0b", all_channels_complete);
    $finish;
  end
endmodule : instance_coverage_demo
`default_nettype wire
```

**Why this is incorrect:** `get_coverage()` asks for the covergroup type's coverage.
The selected merge policy combines receive on channel A with transmit on channel B,
so this gate incorrectly declares both channels complete.

**Example.**

```systemverilog
`default_nettype none
module instance_coverage_demo;
  covergroup channel_cg with function sample(input bit direction);
    option.per_instance = 1;
    option.get_inst_coverage = 1;
    type_option.merge_instances = 1;
    cp_direction: coverpoint direction {
      bins receive = {1'b0};
      bins transmit = {1'b1};
    }
  endgroup : channel_cg
  channel_cg channel_a;
  channel_cg channel_b;
  bit all_channels_complete;

  initial begin
    channel_a = new();
    channel_b = new();
    channel_a.set_inst_name("channel_a");
    channel_b.set_inst_name("channel_b");
    channel_a.sample(1'b0);
    channel_b.sample(1'b1);
    all_channels_complete =
        (channel_a.get_inst_coverage() == 100.0) &&
        (channel_b.get_inst_coverage() == 100.0);
    $display("ALL_CHANNELS_COMPLETE=%0b", all_channels_complete);
    $finish;
  end
endmodule : instance_coverage_demo
`default_nettype wire
```

**Why this is correct:** Each required instance has its own completion condition.
Both remain at 50 percent for the demonstrated samples, so the gate stays false.
The merged view remains useful for its separately stated, type-level purpose.

**Technical basis:** StephenH's
[Cadence discussion of merged and instance coverage][ref-cadence-discussion-of-merged-and-instance-coverage]
and [Accellera UCIS 1.0, section 6.4.3.12 and CGINST_OPTIONS][ref-accellera-ucis-1-0-section-6-4-3-12-and-cginst-options].
A historical [Accellera wrapper-object discussion][ref-accellera-wrapper-object-discussion]
illustrates why the selected tool and reporting switches require qualification;
its reported differences are not generalized to current tool versions.

---

<a id="sv-pit-126"></a>

### SV-PIT-126: Callback arrival order changes the reference model configuration

**Condition/symptom:** The same accepted configuration update and data word produce
different expected results when independent monitor callbacks arrive in a different
order within one simulation time slot.

**Cause:** The predictor immediately consumes shared mutable configuration in each
callback. The testbench's callback schedule silently becomes the reference model's
architectural ordering rule.

**Prevention:** [SV-VER-007](sv-compliance.md#sv-ver-007) and
[SV-VER-010](sv-compliance.md#sv-ver-010). Define the same-boundary priority, and
collect enough identity and presence information to apply that priority. A complete
epoch snapshot, or a bounded correlation stage with explicit completion, can provide
that information. A FIFO alone cannot establish that an optional update is absent.

**Detection:** Preserve the same observations while permuting callback arrival.
Compare predictions with the architectural rule; include configuration-only,
data-only, simultaneous, and idle boundaries. Independently qualify monitor sampling
and collection completeness, including absent or duplicated observations.

**Context.** configuration commits before data accepted at the same boundary.
These independent package alternatives model a small XOR transform. Initially the
configuration mask is zero. Each accepted data word produces one predicted word.
The corrected predictor is called once with a complete, known-value snapshot from
one agreed sampling boundary. A single monitor may construct that snapshot, or a
separate collector must establish its completeness and handle missing observations.
These declarations do not implement that collector, UVM callbacks, or clock sampling.
For protocols with a different priority, the model must implement that contract.

**Counterexample.**

```systemverilog
`default_nettype none
package callback_order_example_pkg;
  class stream_predictor;
    bit [7:0] config_mask = 8'h00;
    bit [7:0] expected[$];

    function void write_configuration(input bit [7:0] observed_mask);
      config_mask = observed_mask;
    endfunction : write_configuration

    function void write_data(input bit [7:0] observed_data);
      expected.push_back(observed_data ^ config_mask);
    endfunction : write_data
  endclass : stream_predictor
endpackage : callback_order_example_pkg
`default_nettype wire
```

**Why this is incorrect:** Calling `write_data` first uses the old mask, while
calling `write_configuration` first uses the new mask. The accepted hardware events
are identical, but the predicted payload depends on callback scheduling.

**Example.**

```systemverilog
`default_nettype none
package callback_order_example_pkg;
  typedef struct packed {
    bit configuration_accepted;
    bit data_accepted;
    bit [7:0] configuration_mask;
    bit [7:0] data;
  } epoch_observation_t;

  class stream_predictor;
    bit [7:0] config_mask = 8'h00;
    bit [7:0] expected[$];

    function void write_epoch(input epoch_observation_t observed);
      if (observed.configuration_accepted) begin
        config_mask = observed.configuration_mask;
      end
      if (observed.data_accepted) begin
        expected.push_back(observed.data ^ config_mask);
      end
    endfunction : write_epoch
  endclass : stream_predictor
endpackage : callback_order_example_pkg
`default_nettype wire
```

**Why this is correct:** A complete epoch is applied in the declared architectural
order. Absence is represented explicitly, so an optional configuration update does
not cause an unbounded wait. Collection still needs its own sampling, identity,
completeness, timeout, and reset contract; a later arbitrary delay is not a substitute.

**Technical basis:** The authored discussion of
[analysis callback ordering][ref-analysis-callback-ordering],
especially Dave Rich's conditional collection advice, and the firsthand
[configuration/data ordering report][ref-configuration-data-ordering-report].
The complete-epoch implementation is this guide's original, scoped design choice.

---

## Further cases: deeper community design discussions

---

<a id="sv-pit-127"></a>

### SV-PIT-127: A partial serial frame survives deselection while the serial clock is idle

**Condition/symptom:** the first word of a new frame contains bits from an aborted
frame, or the receiver reports a word before eight new bits have arrived.
**Cause:** clearing the partial-word state is conditional on a serial-edge
strobe. A frame boundary can occur while the serial clock is idle, so the abort
is never processed before the next selected edge.
**Prevention:** [SV-ARC-015](sv-module-architecture.md#sv-arc-015) and
[SV-ARC-017](sv-module-architecture.md#sv-arc-017). Specify the selected protocol's
frame boundary, partial-word cancellation, and coincident-event priority.
Recognize the boundary through a mechanism that remains operative when the
serial clock stops.
**Detection:** abort after each partial length, provide no serial edges during
deselection, and then send a full word. Also check idle selected cycles,
continuous complete words, reset during a partial word, and a coincident abort
and sample strobe.

**Context.** qualified observations in a free-running parser clock. These are
independent complete modules for an eight-bit, most-significant-bit-first
receiver. `selected_i`, `sample_bit_i`, and `serial_data_i` are already coherent,
timing-qualified observations in `clk_i`; `sample_bit_i` means exactly one bit
is available on that edge. Every frame-ending deselection MUST be visible low
at a parser-clock edge before a new frame's first sample. The parser clock
continues running while the serial clock is idle. Deselection cancels a partial
word and takes priority over a simultaneous sample. A complete word produces
one cycle of `word_valid_o` for an always-ready consumer; it is not retracted
by a later deselection. Synchronous reset clears partial state and the output
indication. Input
synchronization, pulse qualification, CPOL/CPHA handling, and electrical timing
are outside this example; independent two-flop samplers alone do not establish
the stated coherent-observation contract.

**Counterexample.**

```systemverilog
`default_nettype none
module serial_word_receiver (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       selected_i,
  input  logic       sample_bit_i,
  input  logic       serial_data_i,
  output logic       word_valid_o,
  output logic [7:0] word_data_o
);
  logic [2:0] received_bits_q;
  logic [7:0] shift_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      received_bits_q <= '0;
      shift_q <= '0;
      word_valid_o <= 1'b0;
      word_data_o <= '0;
    end else begin
      word_valid_o <= 1'b0;
      if (sample_bit_i) begin
        if (!selected_i) begin
          received_bits_q <= '0;
          shift_q <= '0;
        end else begin
          shift_q <= {shift_q[6:0], serial_data_i};
          if (received_bits_q == 3'd7) begin
            received_bits_q <= '0;
            word_valid_o <= 1'b1;
            word_data_o <= {shift_q[6:0], serial_data_i};
          end else begin
            received_bits_q <= received_bits_q + 3'd1;
          end
        end
      end
    end
  end
endmodule : serial_word_receiver
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module serial_word_receiver (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       selected_i,
  input  logic       sample_bit_i,
  input  logic       serial_data_i,
  output logic       word_valid_o,
  output logic [7:0] word_data_o
);
  logic [2:0] received_bits_q;
  logic [7:0] shift_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      received_bits_q <= '0;
      shift_q <= '0;
      word_valid_o <= 1'b0;
      word_data_o <= '0;
    end else begin
      word_valid_o <= 1'b0;
      if (!selected_i) begin
        received_bits_q <= '0;
        shift_q <= '0;
      end else if (sample_bit_i) begin
        shift_q <= {shift_q[6:0], serial_data_i};
        if (received_bits_q == 3'd7) begin
          received_bits_q <= '0;
          word_valid_o <= 1'b1;
          word_data_o <= {shift_q[6:0], serial_data_i};
        end else begin
          received_bits_q <= received_bits_q + 3'd1;
        end
      end
    end
  end
endmodule : serial_word_receiver
`default_nettype wire
```

**Why the correction works.** Deselection clears the partial state on the
free-running clock independently of sample strobes. Therefore a later selected
edge always starts the next word from zero received bits. Other interfaces may
preserve partial words or allow a continuously selected stream; those profiles
need their own boundary and recovery policy. If the parser clock can also stop,
the visibility assumption must be implemented by a different qualified mechanism.

**Primary discussion basis:** Lothar M.'s 2024-10-05/06 replies in
[Mikrocontroller.net's SPI-slave discussion](https://web.archive.org/web/20241012074636/https://www.mikrocontroller.net/topic/571566)
explain resynchronization at frame boundaries. Olin Lathrop's 2016-07-29
[select-sequencing answer](https://web.archive.org/web/20251103171503/https://electronics.stackexchange.com/questions/248609/spi-chip-select-optimisation)
and D@n's 2019-07-28 reply in Digilent forum topic 18613
describe transaction boundaries and idle serial clocks. The particular abort
bug, synchronous contract, and code above are original deductions from that
interface distinction, not claims that those threads implement this receiver.

---

<a id="sv-pit-128"></a>

### SV-PIT-128: Absolute timestamp comparisons fail when a counter wraps

**Condition/symptom:** a timeout fires immediately near rollover, misses its
deadline, or a newer timestamp appears older because its numeric value is lower.
**Cause:** ordinary integer ordering is applied to a cyclic timestamp space,
or a widened subtraction is compared without reduction to the timestamp width. The design also
fails if it silently forgets one or more complete counter revolutions.
**Prevention:** [SV-RTL-016](sv-code-standard.md#sv-rtl-016) and
[SV-RTL-043](sv-code-standard.md#sv-rtl-043). Specify the timestamp epoch, width,
units, counter continuity, and maximum observation interval. For a known-later
sample, form the unsigned difference in the declared timestamp width and
interpret it as elapsed time only within a proven horizon shorter than a full
wrap. Use a wider epoch/count or another bounded mechanism when that horizon
cannot be maintained.
**Detection:** exercise every start phase around rollover, intervals immediately
below/at/above the deadline, inactivity, rearming, and the maximum admitted
interval. Check the horizon separately: matching low timestamp bits cannot
detect that a complete revolution was missed.

**Context.** an eight-bit elapsed-time predicate. Independent complete
combinational modules. While `active_i` is high, `start_cycles_i` is a held
snapshot from the same continuously increasing modulo-256 cycle counter as
`now_cycles_i`, and `timeout_cycles_i` is a held value in 1 through 255. The true
elapsed interval MUST be in 0 through 255 cycles whenever the predicate is
used; the timer cannot reset, pause unexpectedly, change units, or be rearmed
without updating that contract. This output is a level predicate, not a
one-shot pulse or a sticky completion record. The owner must consume/latch the
deadline or retire the active interval before the horizon is lost.

**Counterexample.**

```systemverilog
`default_nettype none
module elapsed_timeout (
  input  logic       active_i,
  input  logic [7:0] now_cycles_i,
  input  logic [7:0] start_cycles_i,
  input  logic [7:0] timeout_cycles_i,
  output logic       expired_o
);
  logic [7:0] deadline_cycles;

  assign deadline_cycles = start_cycles_i + timeout_cycles_i;
  assign expired_o = active_i && (now_cycles_i >= deadline_cycles);
endmodule : elapsed_timeout
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module elapsed_timeout (
  input  logic       active_i,
  input  logic [7:0] now_cycles_i,
  input  logic [7:0] start_cycles_i,
  input  logic [7:0] timeout_cycles_i,
  output logic       expired_o
);
  logic [7:0] elapsed_cycles;

  // The eight-bit result deliberately retains the modulo-256 difference.
  assign elapsed_cycles = now_cycles_i - start_cycles_i;
  assign expired_o = active_i && (elapsed_cycles >= timeout_cycles_i);
endmodule : elapsed_timeout
`default_nettype wire
```

**Why the correction works.** With start 250 and timeout 10, the wrapped
deadline is 4, so the incorrect predicate already fires at time 250. The
correct predicate forms elapsed 0 there and elapsed 10 at time 4. The explicit
eight-bit intermediate retains the intended modular arithmetic. It cannot
distinguish elapsed 0 from elapsed 256; the horizon is an independent obligation.

**Elapsed duration is distinct from ordering arbitrary timestamps.** A
known-later elapsed interval can use the full unsigned range below one wrap.
Inferring which of two timestamps is later requires a justified absolute
separation strictly smaller than half the range, or additional epoch information.
For eight bits, with `delta = (a - b)` retained in eight bits, values 1 through
127 indicate that `a` is later under that assumption; zero means the same
represented tick, and exactly 128 is ambiguous. A sign-bit test does not remove
that ambiguity or reconstruct missed revolutions. A counter reset starts a new
epoch and is not ordinary rollover.

**Primary discussion basis:** Matthew Slattery's 2010-01-14 answer, edited
2012-02-11, and JimYuill's 2022 clarification in the
[unsigned-difference discussion][ref-unsigned-difference-discussion]
distinguish bounded elapsed differences from ordering. Lundin's 2023-01-30
[captured-timer answer][ref-captured-timer-answer]
applies unsigned subtraction to timer snapshots. These are C/embedded
discussions; the SystemVerilog sizing above is an explicit adaptation.
[RFC 1982 sections 3.2 and 5.2](https://www.rfc-editor.org/rfc/rfc1982.html#section-3.2)
corroborate half-range ordering ambiguity. This guide does not import DNS
protocol requirements into an RTL timer.

---

<a id="sv-pit-129"></a>

### SV-PIT-129: An inline constraint binds both operands to the randomized object

**Condition/symptom:** An item randomizes successfully but ignores the value requested
by its caller. Renaming a field or adding `this` appears to change the failure.

**Cause:** Unqualified names in an object `randomize() with` constraint are searched
in the randomized object's scope before the calling scope. An equality intended to
connect a member to a same-named caller argument can therefore become self-equality.
In that constraint, `this` also identifies the randomized object; it does not select
the caller's argument.

**Prevention:** [SV-VER-008](sv-compliance.md#sv-ver-008). Use `local::` when a binding
must come from the lexical calling scope. Review inline constraints after member or
argument renaming, and retain a specification-derived check of the requested value.
Treat an expected negative feasibility test separately from a stimulus-generation
failure; never dispatch a failed or mismatched request.

**Detection:** Exercise a supported request and a request outside the item's legal
set. The former must return the requested value; the latter must be rejected. A
successful solve alone does not establish either condition.

**Context.** a request may be rejected but must never be silently substituted.
These complete DV alternatives deliberately request address 2 from an item whose
legal addresses are 0 and 1. `prepare_request` returns false and a null handle for
an infeasible request. The negative feasibility result is expected in this fixture;
production callers must handle it before dispatch. Compile each alternative alone.

**Counterexample.**

```systemverilog
`default_nettype none
module inline_binding_demo;
  class address_item;
    rand bit [1:0] address;
    constraint supported_address_c {
      address inside {2'd0, 2'd1};
    }
  endclass : address_item

  function automatic bit prepare_request(
    input bit [1:0] address,
    output address_item item
  );
    item = new();
    if (!item.randomize() with { address == address; }) begin
      item = null;
      return 1'b0;
    end
    return 1'b1;
  endfunction : prepare_request

  initial begin
    address_item item;
    bit accepted;
    accepted = prepare_request(2'd2, item);
    if (accepted) $display("ACCEPTED_ADDRESS=%0d", item.address);
    else $display("REQUEST_REJECTED");
    $finish;
  end
endmodule : inline_binding_demo
`default_nettype wire
```

**Why this is incorrect:** Both operands denote `item.address`. Any legal item
address satisfies that tautology, so the function can accept the unsupported request
and return a different address. The return-value check does not repair the binding.

**Example.**

```systemverilog
`default_nettype none
module inline_binding_demo;
  class address_item;
    rand bit [1:0] address;
    constraint supported_address_c {
      address inside {2'd0, 2'd1};
    }
  endclass : address_item

  function automatic bit prepare_request(
    input bit [1:0] address,
    output address_item item
  );
    item = new();
    if (!item.randomize() with { this.address == local::address; }) begin
      item = null;
      return 1'b0;
    end
    return 1'b1;
  endfunction : prepare_request

  initial begin
    address_item item;
    bit accepted;
    accepted = prepare_request(2'd2, item);
    if (accepted) $display("ACCEPTED_ADDRESS=%0d", item.address);
    else $display("REQUEST_REJECTED");
    $finish;
  end
endmodule : inline_binding_demo
`default_nettype wire
```

**Why this is correct:** `local::address` names the function argument. Its value
conflicts with the supported-address constraint, so this controlled negative case
returns false without a dispatchable item. A supported argument instead constrains
the generated address to the exact requested value.

**Technical basis:** Dave Rich's explanation of
[inline-constraint lookup][ref-inline-constraint-lookup]
and the Rich/Ajeetha discussion of
[scope and `local::`](https://web.archive.org/web/20250806000310/https://forums.accellera.org/topic/1235-stdrandomize-vs-randomize-vs-thisrandomize-and-scope/).
The paired feasibility checks are this guide's verification policy.

---

<a id="sv-pit-130"></a>

### SV-PIT-130: Scope randomization bypasses an object invariant

**Condition/symptom:** A selected-member randomization fails, but replacing it with
`std::randomize` reports success while another field still violates the object's
constraints.

**Cause:** Object randomization with a selected variable list retains the active
object constraints and treats unselected members as fixed state. Scope randomization
of a scalar member does not automatically import those class constraints. Changing
the entry point changes the solved contract, not merely the solver's strategy.

**Prevention:** [SV-VER-008](sv-compliance.md#sv-ver-008). State which members may
change and which invariants must hold. Randomize related members together when that
operation owns them. If a fixed member makes the operation infeasible, reject it or
repair the configuration through its authorized owner. Do not silently discard an
invariant by switching entry points or disabling a constraint.

**Detection:** Start from a deliberately invalid unselected member and confirm that
the narrow object operation fails. Then exercise the intended recovery contract and
check the complete object invariant independently of the randomize return value.

**Context.** rebuilding owns both interval bounds. These complete DV alternatives
start from a stale upper bound of 15. The rebuild operation is authorized to replace
both bounds and must produce `lower_bound <= upper_bound <= 8`. A different API that
must preserve the upper bound would need rejection instead of the corrected repair.
Compile each alternative alone.

**Counterexample.**

```systemverilog
`default_nettype none
module randomization_scope_demo;
  class interval_item;
    rand bit [3:0] lower_bound;
    rand bit [3:0] upper_bound;
    constraint legal_interval_c {
      lower_bound <= upper_bound;
      upper_bound <= 4'd8;
    }

    function new();
      lower_bound = 4'd0;
      upper_bound = 4'd15;
    endfunction : new

    function bit rebuild();
      if (randomize(lower_bound)) return 1'b1;
      return std::randomize(lower_bound);
    endfunction : rebuild
  endclass : interval_item

  initial begin
    interval_item item;
    bit legal;
    item = new();
    if (!item.rebuild()) $fatal(1, "Interval rebuild failed");
    legal = item.lower_bound <= item.upper_bound && item.upper_bound <= 4'd8;
    $display("LEGAL=%0b LOWER=%0d UPPER=%0d",
             legal, item.lower_bound, item.upper_bound);
    $finish;
  end
endmodule : randomization_scope_demo
`default_nettype wire
```

**Why this is incorrect:** The first call cannot satisfy the active upper-bound
constraint while holding 15 fixed. The fallback randomizes only the scalar lower
bound without importing that constraint, and success leaves the object invalid.

**Example.**

```systemverilog
`default_nettype none
module randomization_scope_demo;
  class interval_item;
    rand bit [3:0] lower_bound;
    rand bit [3:0] upper_bound;
    constraint legal_interval_c {
      lower_bound <= upper_bound;
      upper_bound <= 4'd8;
    }

    function new();
      lower_bound = 4'd0;
      upper_bound = 4'd15;
    endfunction : new

    function bit rebuild();
      return randomize();
    endfunction : rebuild
  endclass : interval_item

  initial begin
    interval_item item;
    bit legal;
    item = new();
    if (!item.rebuild()) $fatal(1, "Interval rebuild failed");
    legal = item.lower_bound <= item.upper_bound && item.upper_bound <= 4'd8;
    $display("LEGAL=%0b LOWER=%0d UPPER=%0d",
             legal, item.lower_bound, item.upper_bound);
    $finish;
  end
endmodule : randomization_scope_demo
`default_nettype wire
```

**Why this is correct:** Both owned random members participate in one object solve,
and the active interval constraints remain binding. The resulting object satisfies
the stated rebuild contract. This does not make unconstrained scope randomization
inherently wrong; it must be chosen for an explicitly different contract.

**Technical basis:** TAM1's explanation of
[selected-member randomization and active constraints][ref-selected-member-randomization-and-active-constraints]
and Dave Rich's distinction between
[object and scope randomization][ref-object-and-scope-randomization].
The documented ownership and recovery requirement is this guide's policy.

---

<a id="sv-pit-131"></a>

### SV-PIT-131: A procedural constraint helper is assumed to solve backward

**Condition/symptom:** A small mathematically satisfiable mapping intermittently
fails randomization, or its success depends on a simulator's function handling.

**Cause:** A user function called from a constraint can establish an input-first
solution boundary. The solver chooses argument values before using the function
result in the remaining constraints; a downstream result restriction cannot be
assumed to narrow those argument choices as a joint declarative relation would.
This is stronger than merely changing solution probabilities with `solve before`.

**Prevention:** [SV-VER-008](sv-compliance.md#sv-ver-008). Express a required joint
relation directly using supported constraint expressions. When a user function is
intentional, keep its inputs explicit, satisfy the language's purity restrictions,
and justify the input-first solve contract. Do not rely on undocumented retry,
inlining, hidden member reads, or seed selection to repair a missing relation.

**Detection:** For a small domain, identify all legal argument/result pairs and the
argument choices that cannot satisfy the downstream restriction. Qualify the actual
solver on directed seeds and preserve failures. A run in which a tool retries or
inlines the helper does not establish portable backward solving.

**Context.** select a two-bit encoding with a known inverse. These complete DV
alternatives require `encoded_code == 2` under the mapping `encoded_code = ~raw_code`.
Every quantity has exactly two bits, so the unique joint solution is `raw_code == 1`.
No arithmetic overflow is involved. The helper in the negative example is pure and
has an explicit input; the issue is the solution boundary. Compile alternatives
separately and retain the simulator/solver version with the result.

**Counterexample.**

```systemverilog
`default_nettype none
module constraint_mapping_demo;
  typedef bit [1:0] code_t;
  class mapped_item;
    rand code_t raw_code;
    rand code_t encoded_code;

    function automatic code_t invert_code(input code_t code);
      return ~code;
    endfunction : invert_code

    constraint encoding_c {
      encoded_code == invert_code(raw_code);
      encoded_code == 2'd2;
    }
  endclass : mapped_item

  initial begin
    mapped_item item;
    item = new();
    if (!item.randomize()) $fatal(1, "Mapping randomization failed");
    if (item.raw_code != 2'd1 || item.encoded_code != 2'd2) begin
      $fatal(1, "Mapping postcondition failed");
    end
    $display("RAW=%0d ENCODED=%0d", item.raw_code, item.encoded_code);
    $finish;
  end
endmodule : constraint_mapping_demo
`default_nettype wire
```

**Why this is incorrect:** Choosing raw code 0, 2, or 3 before evaluating the helper
leaves an incompatible result even though the joint relation has a solution. Some
tools can retry or transform this example and report success; that behavior does
not supply a portable contract that the function is solved backward.

**Example.**

```systemverilog
`default_nettype none
module constraint_mapping_demo;
  typedef bit [1:0] code_t;
  class mapped_item;
    rand code_t raw_code;
    rand code_t encoded_code;
    constraint encoding_c {
      encoded_code == ~raw_code;
      encoded_code == 2'd2;
    }
  endclass : mapped_item

  initial begin
    mapped_item item;
    item = new();
    if (!item.randomize()) $fatal(1, "Mapping randomization failed");
    if (item.raw_code != 2'd1 || item.encoded_code != 2'd2) begin
      $fatal(1, "Mapping postcondition failed");
    end
    $display("RAW=%0d ENCODED=%0d", item.raw_code, item.encoded_code);
    $finish;
  end
endmodule : constraint_mapping_demo
`default_nettype wire
```

**Why this is correct:** Both equalities belong to the same supported two-bit
constraint relation. The solver can satisfy them together by choosing raw code 1,
and the independent postcondition checks the specification's unique solution.
Special solver semantics for supported built-in functions must not be generalized
to arbitrary user functions.

**Technical basis:** Dave Rich and Tudor Timi's discussion of
[function boundaries versus ordinary solve ordering][ref-function-boundaries-versus-ordinary-solve-ordering]
and Dave Rich's explanation of
[functions inside constraints](https://verificationacademy.com/forums/t/using-functions-inside-constraints/45996).
Neither discussion establishes an unavoidable failure on every simulator or seed.

---

<a id="sv-pit-132"></a>

### SV-PIT-132: Opposite unpacked-array directions silently exchange lane identities

**Applicability:** RTL and DV.

**Failure mode.** A whole-array assignment is assumed to preserve each element's
numeric index. Assignment-compatible unpacked arrays instead align elements by
their left-to-right positions. Opposite declared directions can therefore swap
the meaning of lanes while passing type and width checks.

**Corrective rule.** Specify whether an adapter preserves position or numeric
index identity. Prefer a common array convention internally. At an external
boundary whose directions differ, use an explicit index map when equal numeric
indices denote the same lane. See
[SV-RTL-012](sv-code-standard.md#sv-rtl-012).

**Evidence.** Use distinct, asymmetric values for the lanes and check each
semantic lane independently. An all-zero pattern or a whole-array comparison
using the same positional convention can hide the mistake.

**Context.** preserve numeric lane identity across a fixed boundary. Complete
alternative adapters. Both sides contain four eight-bit elements, but an existing
source interface declares `[3:0]` and the destination declares `[0:3]`. The
contract is `dst_o[i] == src_i[i]` for every numeric index from 0 through 3.
There is no requested byte reversal or positional remapping.

**Counterexample.**

```systemverilog
`default_nettype none
module lane_identity_example (
  input logic [7:0] src_i [3:0],
  output logic [7:0] dst_o [0:3]
);
  assign dst_o = src_i;
endmodule : lane_identity_example
`default_nettype wire
```

**Why this is incorrect:** The leftmost destination element, `dst_o[0]`, receives
the leftmost source element, `src_i[3]`; the remaining elements follow the same
positional correspondence. The assignment is legal but violates this adapter's
numeric-index contract.

**Example.**

```systemverilog
`default_nettype none
module lane_identity_example (
  input logic [7:0] src_i [3:0],
  output logic [7:0] dst_o [0:3]
);
  for (genvar lane = 0; lane < 4; lane++) begin : gen_lane
    assign dst_o[lane] = src_i[lane];
  end
endmodule : lane_identity_example
`default_nettype wire
```

**Why this is correct:** Every connection names the same numeric lane on both
sides. A positional copy would remain appropriate for a different, explicitly
positional contract; array direction alone does not define protocol endianness.

**Technical basis:** Dave Rich's authored explanation of
[opposite-direction unpacked-array assignments][ref-opposite-direction-unpacked-array-assignments].
The historical [Accellera issue 2380 proposal](https://accellera.org/images/eda/sv-bc/att-9676/2380-proposal-v2A.pdf)
records the positional correspondence discussion; it is not substituted for the
project's selected IEEE language edition.

---

<a id="sv-pit-133"></a>

### SV-PIT-133: Short-circuit aggregation suppresses later required checks

**Applicability:** DV.

**Failure mode.** A pass/fail accumulator uses `&&` with a checking function on
its right. Once the accumulator is definitely false, later calls do not run.
The final failure status can look correct while diagnostics, error identities,
coverage samples, or mandatory state updates are missing.

**Corrective rule.** Execute each required check or effect in a separate
statement, capture its result, and then combine result values. Keep intentional
short-circuit guards, such as checking a handle before dereferencing it. This
rule does not require evaluation of a call that the contract deliberately guards.
RTL functions remain subject to the separate purity requirement in
[SV-RTL-034](sv-code-standard.md#sv-rtl-034); see also
[SV-VER-025](sv-compliance.md#sv-ver-025).

**Evidence.** Put a failure before additional checks, then verify both the final
result and the number and identity of completed checks. A final Boolean alone
cannot establish that the checking work happened.

**Context.** collect every failure in one finite DV batch. Complete alternative
modules. `PassMask[i]` is a known, two-state result for check `i`; bit zero is
visited first. One initial process owns the counters and failure mask. Every one
of the four calls must execute exactly once. The default batch fails checks 0
and 2. These deliberately stateful DV functions are not RTL combinational helpers.

**Counterexample.**

```systemverilog
`default_nettype none
module batch_check_example #(
  parameter bit [3:0] PassMask = 4'b1010
) (
  output bit all_ok_o,
  output int unsigned checked_entries_o,
  output bit [3:0] failed_mask_o
);
  function automatic bit record_check(
    input int unsigned check_index,
    input bit passed
  );
    checked_entries_o++;
    if (!passed) failed_mask_o[check_index] = 1'b1;
    return passed;
  endfunction : record_check

  initial begin
    all_ok_o = 1'b1;
    checked_entries_o = 0;
    failed_mask_o = '0;
    for (int unsigned check_index = 0; check_index < 4; check_index++) begin
      all_ok_o = all_ok_o && record_check(check_index, PassMask[check_index]);
    end
  end
endmodule : batch_check_example
`default_nettype wire
```

**Why this is incorrect:** In the default batch, check 0 clears `all_ok_o`.
Checks 1, 2, and 3 are skipped, so only one entry is checked and the second
failure is never recorded. This explanation relies on a definite two-state
false operand; an unknown logical operand has different evaluation requirements.

**Example.**

```systemverilog
`default_nettype none
module batch_check_example #(
  parameter bit [3:0] PassMask = 4'b1010
) (
  output bit all_ok_o,
  output int unsigned checked_entries_o,
  output bit [3:0] failed_mask_o
);
  function automatic bit record_check(
    input int unsigned check_index,
    input bit passed
  );
    checked_entries_o++;
    if (!passed) failed_mask_o[check_index] = 1'b1;
    return passed;
  endfunction : record_check

  initial begin
    bit item_ok;
    all_ok_o = 1'b1;
    checked_entries_o = 0;
    failed_mask_o = '0;
    for (int unsigned check_index = 0; check_index < 4; check_index++) begin
      item_ok = record_check(check_index, PassMask[check_index]);
      all_ok_o = all_ok_o && item_ok;
    end
  end
endmodule : batch_check_example
`default_nettype wire
```

**Why this is correct:** Every call runs before aggregation can skip an operand.
The default batch checks four entries, records mask `4'b0101`, and reports a
false final result. Explicit sequencing also makes required effects reviewable;
replacing logical operators with bitwise operators is not a general substitute.

**Technical basis:** Steven Sharp's
[SV-BC explanation of guaranteed short-circuiting and four-state
qualifications][ref-sv-bc-explanation-of-guaranteed-short-circuiting-and]
and the [follow-up context on definite false versus unknown](https://www.accellera.org/images/eda/sv-bc/11108.html).
Verilator's authored output-argument optimization correction
illustrates why exact tool versions and observable side-effect checks also matter;
it does not establish a defect in every release or in the examples above.

---

<a id="sv-pit-134"></a>

### SV-PIT-134: An unknown expected value becomes an inside wildcard pattern

**Applicability:** DV and four-state simulation observers.

**Condition/symptom:** An exact-value checker accepts data even though its runtime
expected value is uninitialized or corrupted.

**Cause:** Integral `inside` membership uses X/Z bits in a right-hand set element
as wildcards. An unknown expected value can therefore turn an intended exact
comparison into permissive pattern matching.

**Prevention:** Define whether a comparison requires exact known values or
intentional wildcard matching. For an exact known-value check, reject unknowns in
both operands and compare their values without wildcard equality. Do not use
`===` alone to accept matching unknown symbols. Deliberate static masks remain
valid when the mask, admitted inputs, and overlap behavior are documented. See
[SV-RTL-031](sv-code-standard.md#sv-rtl-031) and
[SV-RTL-033](sv-code-standard.md#sv-rtl-033).

**Detection:** In a qualified four-state environment, test unknowns separately on
each side and on both sides, plus known matches and mismatches. A two-state
runtime cannot establish the X/Z behavior. Frontend constant evaluation of
four-state expressions is useful corroboration, but is not a runtime test of
the observer's changing inputs.

**Context.** exact known-value match indication. Complete alternative DV
observer modules. Both operands are eight-bit runtime values. The contract is
`match_o == 1` exactly when both inputs contain only 0/1 and their values are
equal; all other inputs must produce zero. This is an observation policy, not a
synthesizable circuit for detecting physical metastability.

**Counterexample.**

```systemverilog
`default_nettype none
module exact_match_example (
  input logic [7:0] actual_i,
  input logic [7:0] expected_i,
  output logic match_o
);
  assign match_o = actual_i inside {expected_i};
endmodule : exact_match_example
`default_nettype wire
```

**Why this is incorrect:** With `actual_i = 8'ha6` and
`expected_i = 8'b1010_x110`, membership can return one because the expected X
position is ignored. An all-X expected value is an especially permissive mask.
The matching is asymmetric; changing which operand is unknown changes the
result, and a left-side unknown is not itself a wildcard.

**Example.**

```systemverilog
`default_nettype none
module exact_match_example (
  input logic [7:0] actual_i,
  input logic [7:0] expected_i,
  output logic match_o
);
  assign match_o = !$isunknown({actual_i, expected_i}) &&
                   (actual_i == expected_i);
endmodule : exact_match_example
`default_nettype wire
```

**Why this is correct:** Unknowns force the knownness condition to zero; known
inputs are compared exactly. X/Z bits on the right no longer change the checker
into a pattern matcher. A right-side wildcard in the incorrect form can also
mask an unknown at the corresponding left-side position, which is another
reason to test both sides rather than assuming all left-side unknowns fail.

**Technical basis:** Shalom Bresticker's authored
[SV-BC correction of the inside-operator interpretation](https://www.accellera.org/images/eda/sv-bc/10476.html)
and Dave Rich's explanation of
[intentional wildcard comparisons and constant synthesis
patterns][ref-intentional-wildcard-comparisons-and-constant-synthe].
The examples impose the explicit known-value contract above; they do not ban
specified wildcard decoding.

---

<a id="sv-pit-135"></a>

### SV-PIT-135: A held classic request is accepted repeatedly by a pipelined target

**Condition/symptom:** one upstream write produces several downstream writes,
FIFO pushes, or other effects before the upstream initiator sees completion.
The address and data can be correct on every duplicated transfer.

**Cause:** a classic request qualifier, held until termination, is wired directly
to a pipelined request qualifier, which admits a new request on every unstalled
clock edge. The names of the signals do not establish identical event semantics.

**Prevention:** [SV-ARC-002](sv-module-architecture.md#sv-arc-002) and
[SV-ARC-045](sv-module-architecture.md#sv-arc-045). State the precise interface
profile, request-acceptance event, response event, and outstanding limit on both
sides. An adapter must remember an accepted request and suppress resubmission
until the corresponding completion permits another operation. WISHBONE B4
supports classic and pipelined traffic; a revision label alone is not a mode.

**Detection:** count accepted downstream effects per upstream operation under
stalls and delayed responses. Compare addresses, data, and multiplicity. Test
the shared-reset policy and the boundary at which a following request may start.
A response-value scoreboard alone can miss repeated side effects.

**Context.** a deliberately narrow, single-outstanding write adapter. Each
alternative is a complete module in one clock domain. The upstream classic
initiator holds `cyc`, `stb`, address, and write data until the edge observing
`classic_ack_o`. It may present the next operation after that edge without an
idle cycle. The downstream target accepts one write at each edge with
`pipe_cyc_o && pipe_stb_o && !pipe_stall_i`; it returns exactly one in-order
acknowledgment per accepted write, no earlier than a following clock edge.
Both sides sample the same synchronous active-low reset, which cancels pending
work. The example supports no read data, errors, retries, bursts, clock crossing,
zero-cycle responses, or abort other than shared reset. Those features require
additional contracts and implementation. This is not a complete WISHBONE bridge.

**Counterexample.**

```systemverilog
`default_nettype none
module classic_write_adapter (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       classic_cyc_i,
  input  logic       classic_stb_i,
  input  logic [7:0] classic_addr_i,
  input  logic [7:0] classic_wdata_i,
  output logic       classic_ack_o,
  output logic       pipe_cyc_o,
  output logic       pipe_stb_o,
  output logic [7:0] pipe_addr_o,
  output logic [7:0] pipe_wdata_o,
  input  logic       pipe_stall_i,
  input  logic       pipe_ack_i
);
  assign pipe_cyc_o = rst_ni && classic_cyc_i;
  assign pipe_stb_o = pipe_cyc_o && classic_stb_i;
  assign pipe_addr_o = classic_addr_i;
  assign pipe_wdata_o = classic_wdata_i;
  assign classic_ack_o = rst_ni && classic_cyc_i && pipe_ack_i;
endmodule : classic_write_adapter
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module classic_write_adapter (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       classic_cyc_i,
  input  logic       classic_stb_i,
  input  logic [7:0] classic_addr_i,
  input  logic [7:0] classic_wdata_i,
  output logic       classic_ack_o,
  output logic       pipe_cyc_o,
  output logic       pipe_stb_o,
  output logic [7:0] pipe_addr_o,
  output logic [7:0] pipe_wdata_o,
  input  logic       pipe_stall_i,
  input  logic       pipe_ack_i
);
  logic pending_q;

  assign pipe_cyc_o = rst_ni && classic_cyc_i;
  assign pipe_stb_o = pipe_cyc_o && classic_stb_i && !pending_q;
  assign pipe_addr_o = classic_addr_i;
  assign pipe_wdata_o = classic_wdata_i;
  assign classic_ack_o = rst_ni && classic_cyc_i && pending_q && pipe_ack_i;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
    end else if (pipe_stb_o && !pipe_stall_i) begin
      pending_q <= 1'b1;
    end else if (classic_ack_o) begin
      pending_q <= 1'b0;
    end
  end
endmodule : classic_write_adapter
`default_nettype wire
```

**Why the correction works.** The first accepted request sets `pending_q`.
The adapter then removes the downstream request qualifier while retaining the
cycle until completion. After acknowledgment it can accept the next upstream
operation. The admission and completion cases are mutually exclusive under the
stated response-latency contract. A zero-cycle target would require a different
implementation; silently using it here would lose its acknowledgment.

**Interface contract.** In a classic bus cycle the qualifier persists until acknowledgement. In a pipelined
cycle, count accepted requests separately from responses. A single-pending bridge must retain its acceptance
state across stalls.

---

<a id="sv-pit-136"></a>

### SV-PIT-136: Rounding a small negative value to zero is mistaken for overflow

**Condition/symptom:** a quantizer produces a large negative spike or raises its
saturation flag for an input close to zero, even though its midpoint rounding
calculation is correct.
**Cause:** the input sign is compared with the narrowed result sign as a general
overflow test. A valid rounding from a negative fraction to zero changes that
sign without exceeding the destination range. Narrowing also discards information
needed to recognize other out-of-range values in a more general conversion.
**Prevention:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019),
[SV-RTL-021](sv-code-standard.md#sv-rtl-021), and
[SV-ARC-022](sv-module-architecture.md#sv-arc-022). Retain sufficient signed width
through rescaling and rounding, compare the rounded value against the destination
limits, and narrow only after selecting the specified saturation result. Define
whether a status flag means discarded fractional precision, range overflow, or
actual clipping; these are different events.
**Detection:** include negative values that round to zero, both sides of zero,
positive/negative ties, destination limits, and a rounding increment that crosses
the upper limit. Compare the numeric result and its status flag independently.

**Context.** nearest-even conversion followed by saturation. Each alternative
is a complete combinational module. `sample_f2_i` is a signed eight-bit integer
encoding a real value divided by four (`W=8`, `F=2`). The output is a signed
six-bit integer (`W=6`, `F=0`). The contract is nearest-integer rounding, ties to
even, followed by clipping to `[-32,31]`. `saturated_o` is one exactly when that
rounded integer lies outside the output range. All 256 known input encodings
are admitted. X/Z behavior, physical timing, and target DSP inference are outside
this example. Both alternatives deliberately use the same correct midpoint rule.

**Counterexample.**

```systemverilog
`default_nettype none
module quantize_s8f2_to_s6 (
  input  logic signed [7:0] sample_f2_i,
  output logic signed [5:0] integer_o,
  output logic              saturated_o
);
  logic signed [8:0] extended_sample;
  logic signed [8:0] floor_value;
  logic signed [8:0] rounded_value;
  logic [5:0] narrowed_value;
  logic round_up;

  assign extended_sample = $signed({sample_f2_i[7], sample_f2_i});
  assign floor_value = extended_sample >>> 2;
  assign round_up = (sample_f2_i[1:0] > 2'd2) ||
                   ((sample_f2_i[1:0] == 2'd2) && floor_value[0]);
  assign rounded_value = floor_value + (round_up ? 9'sd1 : 9'sd0);
  assign narrowed_value = rounded_value[5:0];
  assign saturated_o = sample_f2_i[7] != narrowed_value[5];
  assign integer_o = saturated_o ?
                     (sample_f2_i[7] ? 6'sh20 : 6'sd31) :
                     $signed(narrowed_value);
endmodule : quantize_s8f2_to_s6
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module quantize_s8f2_to_s6 (
  input  logic signed [7:0] sample_f2_i,
  output logic signed [5:0] integer_o,
  output logic              saturated_o
);
  logic signed [8:0] extended_sample;
  logic signed [8:0] floor_value;
  logic signed [8:0] rounded_value;
  logic round_up;

  assign extended_sample = $signed({sample_f2_i[7], sample_f2_i});
  assign floor_value = extended_sample >>> 2;
  assign round_up = (sample_f2_i[1:0] > 2'd2) ||
                   ((sample_f2_i[1:0] == 2'd2) && floor_value[0]);
  assign rounded_value = floor_value + (round_up ? 9'sd1 : 9'sd0);

  always_comb begin
    saturated_o = 1'b0;
    if (rounded_value > 9'sd31) begin
      integer_o = 6'sd31;
      saturated_o = 1'b1;
    end else if (rounded_value < -9'sd32) begin
      integer_o = 6'sh20;
      saturated_o = 1'b1;
    end else begin
      integer_o = $signed(rounded_value[5:0]);
    end
  end
endmodule : quantize_s8f2_to_s6
`default_nettype wire
```

**Why the correction works.** Raw `-1` represents `-0.25` and rounds to zero.
The incorrect sign test reports overflow and returns `-32`; the corrected range
comparison returns zero without saturation. Raw `126` represents `31.5`, rounds
to `32`, and therefore clips to `31` with saturation asserted. Checking the floor
value before rounding would miss that upper-bound crossing. The lower saturation
branch is unreachable for this exact input format, but states the full destination
policy explicitly; a wider input format needs its own width and range analysis.

**Primary technical basis:** Dan Gisselquist's
[downsampling-filter implementation account](https://zipcpu.com/dsp/2020/07/28/down-sampler.html),
2020-07-28, describes the negative-to-zero sign-change defect and explicitly notes
that its proposed sign-only repair is incomplete for general shifted overflow.
This guide does not adopt that partial repair. Charles Eric LaForest's
[saturating adder design](https://fpgacpu.ca/fpga/Adder_Subtractor_Binary_Saturating.html)
illustrates comparisons in an extended signed range. The restricted converter,
complete range check, and witness here are original. This case is distinct from
the midpoint-policy failure in SV-PIT-098: both alternatives above round ties
correctly before the incorrect one misclassifies the result.

---

<a id="sv-pit-137"></a>

### SV-PIT-137: An all-input join waits for an unselected alternative

**Condition/symptom:** An operation has its command and required operand, yet no
result is offered. The unused path is idle or can only produce after this result,
so adding storage or keeping the sink ready does not release the wait.

**Cause:** A shared wrapper treats alternative producers as mandatory participants
of one join. Data selection uses the chosen path, but validity or readiness still
requires an unrelated path. Local handshake stability does not detect this false
dependency.

**Prevention:** Derive the consumed input set from the operation's actual contract.
A true join waits for every required participant; a selected merge waits for its
selected participant and consumes no unselected item. Retain selection, identity,
and ordering throughout a stalled offer. A selection change that permits reordered
completion needs explicit correlation and ordering support. Do not replace a true
join with a merge when both operands are needed.

**Detection:** Keep the unselected input invalid indefinitely while supplying the
command and selected operand. Require the documented result offer and accepted
transfer. Exercise both selections, command/operand arrival orders, and downstream
stalls; verify that only the selected operand and command transfer. Include false
dependencies in the system progress review of
[SV-ARC-042](sv-module-architecture.md#sv-arc-042).

**Context.** command-selected internal merge. Complete combinational alternatives.
All surrounding endpoints sample the same clock. Each command consumes one item
from A when `select_b_i=0`, or one from B when it is one. For each path, selected
commands correspond to its operands in FIFO order. The unselected path need not
produce an item for that command and may remain invalid indefinitely.

The command producer holds valid and selection until its handshake. Each data
producer holds valid and data while stalled and offers valid without waiting for
ready. Qualified controls are known. Command, selected operand, and result transfer
on the same edge; no input is stored here. The surrounding owner coordinates reset
or cancellation across these channels. The integration has no combinational
handshake loop. This internal interface is not an AXI endpoint template.

**Counterexample.**

```systemverilog
`default_nettype none
module selected_operand_merge (
  input  logic command_valid_i, select_b_i,
  output logic command_ready_o,
  input  logic a_valid_i, b_valid_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o,
  output logic result_valid_o,
  output logic [7:0] result_data_o,
  input  logic result_ready_i
);
  logic operands_present;
  assign operands_present = a_valid_i && b_valid_i;
  assign result_valid_o = command_valid_i && operands_present;
  assign result_data_o = select_b_i ? b_data_i : a_data_i;
  assign command_ready_o = result_ready_i && operands_present;
  assign a_ready_o = command_valid_i && !select_b_i
                   && result_ready_i && b_valid_i;
  assign b_ready_o = command_valid_i && select_b_i
                   && result_ready_i && a_valid_i;
endmodule : selected_operand_merge
`default_nettype wire
```

**Why it is incorrect:** With an A command, A valid, B invalid, and the result
sink ready, `operands_present` remains false. No input or output transfers even
though the operation requires no B item. The same defect occurs symmetrically for
a B command. The wait can become permanent under this permitted environment.

**Example.**

```systemverilog
`default_nettype none
module selected_operand_merge (
  input  logic command_valid_i, select_b_i,
  output logic command_ready_o,
  input  logic a_valid_i, b_valid_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o,
  output logic result_valid_o,
  output logic [7:0] result_data_o,
  input  logic result_ready_i
);
  logic selected_valid;
  assign selected_valid = select_b_i ? b_valid_i : a_valid_i;
  assign result_valid_o = command_valid_i && selected_valid;
  assign result_data_o = select_b_i ? b_data_i : a_data_i;
  assign command_ready_o = result_ready_i && selected_valid;
  assign a_ready_o = command_valid_i && !select_b_i && result_ready_i;
  assign b_ready_o = command_valid_i && select_b_i && result_ready_i;
endmodule : selected_operand_merge
`default_nettype wire
```

**Why the correction works:** Result validity follows the command and the selected
operand. Only the selected ready output can assert. Under the stated hold
contracts, the offered result remains stable during a stall, and its handshake
consumes exactly the command and chosen operand. No claim of general system
progress follows without the selected producer and sink availability contracts.

**Technical basis:** Possignolo, Ebrahimi, Skinner, and Renau, [Fluid Pipelines: Elastic Circuitry meets
Out-of-Order Execution][fluid-pipelines-paper], ICCD 2016, sections III–IV,
distinguishes merge/join semantics and shows an output blocked by an unrelated input. A configurable join
can limit its handshake to the selected participants. The command channel and examples here are original,
restricted illustrations; neither source is a proof of their composition. See the ownership obligations in
[SV-ARC-041](sv-module-architecture.md#sv-arc-041).

---

<a id="sv-pit-138"></a>

### SV-PIT-138: A child output assumption suppresses the parent's input violation

**Condition/symptom:** A hierarchical proof reports success even though the
parent can violate a child's required input contract.

**Cause:** A conditional child guarantee becomes an unconditional assumption
while the child's concrete input-to-output relation remains in the parent
model. That assumption can remove the very input valuation the parent must
exclude by design.

**Prevention:** [SV-FV-007](test/sv-tests-formal.md#sv-fv-007),
[SV-FV-012](test/sv-tests-formal.md#sv-fv-012), and
[SV-PIT-043](#sv-pit-043).

**Detection:** Retain a parent-input witness outside the child's accepted
domain. For the examples, `request_i == 2'b11` must remain a possible
counterexample to the parent-input obligation. A legal-input cover alone does
not establish this.

**Context.** preserve the input obligation at an abstraction boundary.
Complete, separately compiled formal alternatives. A separate combinational
leaf proof establishes only: when `selector_i != 2'b11`, `fault_o` is zero.
The parent must establish that input condition. Its unrestricted `request_i`
currently passes through unchanged, so a correctly scoped parent proof must
find a violation. Values are two-state formal values; no clock or reset is
needed for this combinational example.

**Counterexample.**

```systemverilog
`default_nettype none
module selector_leaf_incorrect (
  input  logic [1:0] selector_i,
  output logic       fault_o
);
  assign fault_o = (selector_i == 2'b11);
endmodule

module parent_input_checker_incorrect (
  input  logic [1:0] request_i,
  output logic       fault_o
);
  logic [1:0] child_selector;
  assign child_selector = request_i;

  selector_leaf_incorrect u_leaf (
    .selector_i (child_selector),
    .fault_o    (fault_o)
  );

  always_comb begin
    // This filters request_i through the retained decoder relation.
    assume (!fault_o);
    assert (child_selector != 2'b11);
  end
endmodule
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module parent_input_checker_correct (
  input  logic [1:0] request_i,
  output logic       fault_o
);
  logic [1:0] child_selector;
  (* anyseq *) logic abstract_fault;
  assign child_selector = request_i;

  // The concrete child driver is absent from this abstraction task.
  assign fault_o = abstract_fault;
  always_comb begin
    // The proved guarantee applies only inside its proved input domain.
    assume ((child_selector == 2'b11) || !fault_o);
    assert (child_selector != 2'b11);
  end
endmodule
`default_nettype wire
```

**Why the correction works.** The abstract response has no concrete decoder
driver, and the conditional guarantee permits either output for selector
`2'b11`. Thus the unsupported request still violates the parent obligation.
This failing result is the expected detection of the unfixed parent. The
abstraction neither promises safe behavior on invalid inputs nor proves that
the actual parent rejects them. Another sound option is to keep the concrete
child, assert the parent input obligation, and leave child guarantees asserted.
For sequential contracts, separately justify state, initialization, and
temporal composition; this combinational pattern does not establish them.

**Technical basis:** Dan Gisselquist's
[2018 correction of assertion/assumption swapping](https://zipcpu.com/formal/2018/12/18/skynet.html)
identifies the retained-logic restriction. Ocan Sankur's
[acyclic assume-guarantee example](https://osankur.github.io/formal-verification-blog/sby-acyclic.html)
explains explicitly removed output drivers. The conditional abstraction and
two-bit example here are this guide's adaptation. `anyseq` and the transformed
proof model require qualification in the selected frontend.

---

<a id="sv-pit-139"></a>

### SV-PIT-139: Nested implication makes a required intermediate event optional

**Condition/symptom:** A request starts, its mandatory intermediate event never
occurs, and the response assertion does not fail.

**Cause:** The intermediate event is the antecedent of another implication.
Its absence can make that inner implication vacuously true; implication does
not request or generate the event.

**Prevention:** [SV-VER-014](sv-compliance.md#sv-ver-014),
[SV-VER-015](sv-compliance.md#sv-ver-015), and
[SV-FV-003](test/sv-tests-formal.md#sv-fv-003).

**Detection:** After a sampled `start_i`, independently suppress the next
sample's `send_i` and the following sample's `ack_i`. Both missing-event
mutations must be detected under the stated contract. Cover the complete
required path as well as its starting event.

**Context.** two required events after an accepted start. Complete checker
alternatives. Every `start_i` at sample N requires `send_i` at N+1 and `ack_i`
at N+2. Reset cancels the attempt. All active sampled control values are known.
The contract permits overlapping starts and imposes no prohibition on extra
events; identity, authorization, and uniqueness have independent checks.

**Counterexample.**

```systemverilog
`default_nettype none
module required_events_checker_incorrect (
  input logic clk_i,
  input logic rst_ni,
  input logic start_i,
  input logic send_i,
  input logic ack_i
);
  ap_required_events: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    start_i |=> (send_i |=> ack_i)
  );
endmodule
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module required_events_checker_correct (
  input logic clk_i,
  input logic rst_ni,
  input logic start_i,
  input logic send_i,
  input logic ack_i
);
  ap_required_events: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    start_i |=> (send_i ##1 ack_i)
  );
endmodule
`default_nettype wire
```

**Why the correction works.** After a start, the consequent must match a
sequence containing both required events. The incorrect property only
requires the acknowledgement if the next-sample send occurs. Moving both
`start_i` and `send_i` into a combined antecedent would still leave a missing
send unchecked. Nested implications remain valid for intentionally conditional
contracts; choose the form from the requirement. Qualify sequence support and
failure accounting in the actual simulator or formal engine.

**Technical basis:** Ben Cohen's
[nested-implication explanation, 16 August 2015](https://verificationacademy.com/forums/t/nested-implication/30950)
and his
[2021 state-sequence discussion][ref-2021-state-sequence-discussion].
The fixed two-step requirement and original code here avoid the separate
issues of unbounded completion and choosing among ranged antecedent matches.

---

<a id="sv-pit-140"></a>

### SV-PIT-140: A batch threshold withholds a token needed for further input

**Condition/symptom:** A coalescer contains valid work and the consumer is ready,
but no work becomes visible. The producer waits for the result of an earlier item
before generating enough new items to reach the publication threshold.

**Cause:** The architecture treats a performance batch size as an unconditional
progress prerequisite. Buffered items consume capacity but do not yet appear on
the consumer's interface. A feedback path can therefore retain every circulating
token below a flush threshold without a full FIFO or a protocol stall at the sink.

**Prevention:** Define when a nonempty partial batch becomes visible. Use an explicit
end/flush event, a qualified finite-age policy, or a demonstrated token-population
and threshold bound that ensures progress. A pulse requesting publication MUST
remain effective until the resulting offer is accepted. Distinguish storage
capacity from publication eligibility in dependency and throughput analysis.

Partial publication is permitted only if the receiving contract represents and
accepts the partial unit. An RTL block MUST NOT invent a short fixed-length packet,
shorten a promised bus burst, or discard buffered items to satisfy this rule. Where
partial units are illegal, change admission, threshold, or upstream scheduling
under the actual protocol contract.

**Detection:** Supply fewer items than the preferred batch size, then withhold more
input until the consumer receives those items. Exercise the specified flush or age
trigger, stalled publication, exact-full publication, empty flush, and restart.
Check data/count stability and conservation through the partial-batch boundary.
An always-busy producer test does not exercise this failure.

**Context.** internal variable-length microbatch. Complete alternatives. The
output format explicitly permits one through four bytes, with `batch_count_o`
identifying valid lanes starting at lane zero in arrival order. Other lanes are
ignored. One output handshake consumes the entire batch. The preferred size is four;
a synchronous `flush_i` event closes a nonempty shorter batch. An empty flush has
no effect. The owner issues a flush when further production depends on consuming
its current partial batch; eventual sink acceptance is an integration assumption.

Input acceptance is disabled during a flush event and while a batch is closed or
full. A producer holds a stalled valid item until it is accepted; that item belongs
to the next batch if a flush precedes its acceptance. A flush remains pending
through arbitrary output stalls. Output acceptance and new input acceptance do not
occur together in this deliberately conservative implementation. Active-low
synchronous reset cancels local contents under a coordinated cancellation contract;
outputs are invalid during reset. All controls are known when sampled. This is not
a fixed-length wire packet or AXI burst converter.

**Counterexample.**

```systemverilog
`default_nettype none
module partial_batch_publisher (
  input  logic clk_i, rst_ni,
  input  logic item_valid_i,
  input  logic [7:0] item_data_i,
  output logic item_ready_o,
  input  logic flush_i,
  output logic batch_valid_o,
  output logic [2:0] batch_count_o,
  output logic [3:0][7:0] batch_data_o,
  input  logic batch_ready_i
);
  logic [2:0] count_q;
  logic [3:0][7:0] data_q;
  logic closed_q, item_fire, batch_fire;

  assign batch_valid_o = rst_ni && (count_q == 3'd4);
  assign batch_count_o = count_q;
  assign batch_data_o = data_q;
  assign item_ready_o = rst_ni && !flush_i && !closed_q
                      && (count_q < 3'd4);
  assign item_fire = item_valid_i && item_ready_o;
  assign batch_fire = batch_valid_o && batch_ready_i;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      count_q <= '0;
      data_q <= '0;
      closed_q <= 1'b0;
    end else if (batch_fire) begin
      count_q <= '0;
      closed_q <= 1'b0;
    end else begin
      if (item_fire) begin
        data_q[count_q[1:0]] <= item_data_i;
        count_q <= count_q + 3'd1;
      end
      if (flush_i && (count_q != 3'd0)) closed_q <= 1'b1;
    end
  end
endmodule : partial_batch_publisher
`default_nettype wire
```

**Why it is incorrect:** After one item and a flush, `closed_q` prevents further
input, yet the threshold-only output remains invalid. The consumer cannot return
the result that would permit further production. The recorded closure never
makes the stored item visible.

**Example.**

```systemverilog
`default_nettype none
module partial_batch_publisher (
  input  logic clk_i, rst_ni,
  input  logic item_valid_i,
  input  logic [7:0] item_data_i,
  output logic item_ready_o,
  input  logic flush_i,
  output logic batch_valid_o,
  output logic [2:0] batch_count_o,
  output logic [3:0][7:0] batch_data_o,
  input  logic batch_ready_i
);
  logic [2:0] count_q;
  logic [3:0][7:0] data_q;
  logic closed_q, item_fire, batch_fire;

  assign batch_valid_o = rst_ni && (count_q != 3'd0)
                       && ((count_q == 3'd4) || closed_q);
  assign batch_count_o = count_q;
  assign batch_data_o = data_q;
  assign item_ready_o = rst_ni && !flush_i && !closed_q
                      && (count_q < 3'd4);
  assign item_fire = item_valid_i && item_ready_o;
  assign batch_fire = batch_valid_o && batch_ready_i;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      count_q <= '0;
      data_q <= '0;
      closed_q <= 1'b0;
    end else if (batch_fire) begin
      count_q <= '0;
      closed_q <= 1'b0;
    end else begin
      if (item_fire) begin
        data_q[count_q[1:0]] <= item_data_i;
        count_q <= count_q + 3'd1;
      end
      if (flush_i && (count_q != 3'd0)) closed_q <= 1'b1;
    end
  end
endmodule : partial_batch_publisher
`default_nettype wire
```

**Why the correction works:** Full batches are offered automatically; a retained
closure also offers a nonempty partial batch with its actual count. Input stays
blocked during that offer, preserving data and count until acceptance. Empty
flushes cannot create an output, and acceptance releases the batch exactly once.
This removes the illustrated publication dependency; it does not prove arbitrary
networks deadlock-free or establish a performance optimum.

**Technical basis:** Li, Beard, and Buhler,
[Deadlock-free buffer configuration for stream computing](https://api.crossref.org/works/10.1177/1094342016675679),
first published online 2016-12-20, 2017 journal issue, sections 2, 3.2.2, and 4.2,
separates stored tokens from receiver-visible tokens and analyzes subthreshold
output buffering. Its theorems use a restricted unit-rate FIFO dataflow model;
they are not universal guarantees for arbitrary RTL. The explicit-flush interface
and implementation here are original applications of that mechanism. See
[SV-ARC-016](sv-module-architecture.md#sv-arc-016) and
[SV-ARC-042](sv-module-architecture.md#sv-arc-042).

---

<a id="sv-pit-141"></a>

### SV-PIT-141: A word-level bank selector loses untouched bytes after a masked write

**Condition/symptom:** a partial write changes bytes outside its byte-enable mask,
or two simultaneous writes to different bytes lose one another's data.
**Cause:** a memory implemented with one private bank per writer tracks the newest
bank for an entire word. A masked write updates only some bytes in that bank, then
changes the whole-word selector. Untouched bytes in the newly selected bank can
be older than their counterparts in another bank. Correct physical byte enables
alone do not preserve the logical word.
**Prevention:** [SV-ARC-018](sv-module-architecture.md#sv-arc-018) and
[SV-RTL-044](sv-code-standard.md#sv-rtl-044): make ownership granularity match the
smallest independently updated unit, or construct an owned, coherent full-granule
replacement before changing coarse ownership. Define same-byte conflict priority,
read latency, metadata/data alignment, and reset/initialization together. A
full-word live-value table must not silently acquire byte-write support through
changes to the data banks alone.
**Detection:** write a full word through one port, update one byte through another,
and check every untouched byte. Alternate writers, exercise zero masks, combine
disjoint masks on the same edge, and overlap masks according to the declared
priority. Exercise each address independently in a multi-entry implementation.

**Context.** one logical word with two private writer banks. These complete,
independent teaching modules implement one 16-bit logical word, with two 8-bit
write lanes. They use registers and make no block-RAM inference claim. All inputs
are synchronous and known. Each asserted `write0_i` or `write1_i` commits its
enabled bytes on the next rising edge; there is no request queue or backpressure.
An all-zero byte mask does nothing. Simultaneous writes to different bytes both
take effect; port 1 wins where both ports enable the same byte. The read output is
combinational from the registered state and exposes the post-edge value after
settling. Active-low synchronous reset sets both banks and ownership metadata to
zero and takes priority over writes. This initialization is logical initialization,
not a secure-erasure claim. Larger memories need a separately qualified storage
implementation with the same observable contract.

**Counterexample.**

```systemverilog
`default_nettype none
module pit141_bad (
  input  logic        clk_i,
  input  logic        rst_ni,
  input  logic        write0_i,
  input  logic [1:0]  byte_enable0_i,
  input  logic [15:0] write_data0_i,
  input  logic        write1_i,
  input  logic [1:0]  byte_enable1_i,
  input  logic [15:0] write_data1_i,
  output logic [15:0] read_data_o
);
  logic [15:0] bank0_q;
  logic [15:0] bank1_q;
  logic        word_owner_q;

  assign read_data_o = word_owner_q ? bank1_q : bank0_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      bank0_q      <= '0;
      bank1_q      <= '0;
      word_owner_q <= 1'b0;
    end else begin
      for (int unsigned lane = 0; lane < 2; lane++) begin
        if (write0_i && byte_enable0_i[lane])
          bank0_q[8*lane +: 8] <= write_data0_i[8*lane +: 8];
        if (write1_i && byte_enable1_i[lane])
          bank1_q[8*lane +: 8] <= write_data1_i[8*lane +: 8];
      end
      // Fault: the unmodified bytes need not belong to the latest writer.
      if (write0_i && (|byte_enable0_i)) word_owner_q <= 1'b0;
      if (write1_i && (|byte_enable1_i)) word_owner_q <= 1'b1;
    end
  end
endmodule
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module pit141_good (
  input  logic        clk_i,
  input  logic        rst_ni,
  input  logic        write0_i,
  input  logic [1:0]  byte_enable0_i,
  input  logic [15:0] write_data0_i,
  input  logic        write1_i,
  input  logic [1:0]  byte_enable1_i,
  input  logic [15:0] write_data1_i,
  output logic [15:0] read_data_o
);
  logic [15:0] bank0_q;
  logic [15:0] bank1_q;
  logic [1:0]  byte_owner_q;

  always_comb begin
    for (int unsigned lane = 0; lane < 2; lane++) begin
      read_data_o[8*lane +: 8] = byte_owner_q[lane]
          ? bank1_q[8*lane +: 8] : bank0_q[8*lane +: 8];
    end
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      bank0_q      <= '0;
      bank1_q      <= '0;
      byte_owner_q <= '0;
    end else begin
      for (int unsigned lane = 0; lane < 2; lane++) begin
        if (write0_i && byte_enable0_i[lane])
          bank0_q[8*lane +: 8] <= write_data0_i[8*lane +: 8];
        if (write1_i && byte_enable1_i[lane])
          bank1_q[8*lane +: 8] <= write_data1_i[8*lane +: 8];

        if (write1_i && byte_enable1_i[lane])
          byte_owner_q[lane] <= 1'b1;
        else if (write0_i && byte_enable0_i[lane])
          byte_owner_q[lane] <= 1'b0;
      end
    end
  end
endmodule
`default_nettype wire
```

**Why the correction works.** Each byte selects the bank containing that byte's
last winning write. A write to another byte cannot change its selector. For
example, port 0 writes `16'hA1B2` and port 1 subsequently writes only the low byte
with `8'hC3`: the incorrect module returns `16'h00C3` after reset, while the
correct module returns `16'hA1C3`. Per-byte ownership consumes more metadata than
word-level ownership; an implementation may instead merge and serialize complete
words, provided it protects the merge through commitment. ECC codeword ownership
and error handling remain separate obligations under SV-ARC-043.

**Technical basis:** LaForest et al.,
[Composing Multi-Ported Memories on FPGAs](https://fpgacpu.ca/multiport/TRETS2014-LaForest-Article.pdf),
sections 2 and 4, describe bank selection by the most recent writer and explicitly
exclude simultaneous same-address writes in their evaluated profile. Choi et al.,
[Impact of Cache Architecture and Interface on Performance and Area of FPGA-Based Processor/Parallel-Accelerator
Systems][ref-impact-of-cache-architecture-and-interface-on-performance],
section IV-A, explain that a cache-line-granularity LVT creates conflicts even for
writes to distinct bytes and serialize those writes. The per-byte teaching
implementation, conflict policy, and failure witness above are original design
choices derived from that granularity issue; they are not an implementation or
performance result copied from either paper.

---

<a id="sv-pit-142"></a>

### SV-PIT-142: A delayed read response clears events it never reported

**Condition/symptom:** an event that occurs while a read response is stalled is
absent both from that response and from the next read.
**Cause:** the register value is sampled when a read is serviced, but its read
side effect is applied later, when the response is consumed. A clear at that
later edge destroys events accumulated after the response snapshot. Retaining
the response correctly does not fix the independently timed state modification.
**Prevention:** [SV-SEC-007](sv-compliance.md#sv-sec-007),
[SV-ARC-032](sv-module-architecture.md#sv-arc-032), and
[SV-ARC-034](sv-module-architecture.md#sv-arc-034): specify one architectural
commit event coupling the sampled return value to its associated side effect.
Reserve response storage before that event. Preserve later events separately from
the captured response. If the interface instead commits at response delivery,
provide an equally precise mechanism that excludes subsequent state from the
clear; a delayed unconditional clear is insufficient.
**Detection:** capture a nonzero status value, hold response backpressure, inject
a different event and a repeated event on an already reported bit, consume the
old response, and read again. Also test an event on the commit edge, denied
requests, reset, and a request held while awaiting acceptance. Check effects as
well as response data; continuously asserted valid can represent another read
when a subsequent valid/ready transfer occurs.

**Context.** one read-and-clear status register. These complete modules expose
a dedicated read operation after upstream address and permission checks. This
profile has no writes, errors, or speculative reads. Requests are valid/ready
transfers; a commit occurs on `read_valid_i && read_ready_o`. One response is held
until `response_valid_o && response_ready_i`; accepting a replacement on its
delivery edge is deliberately unsupported. At commit, the pre-edge pending
bitmap is returned and removed. Events on the commit edge belong to the next
interval and remain pending, including a repeat on a just-reported bit. Repeated
events between reads coalesce into one bit; this register does not count events.
All inputs are synchronous and known. Active-low synchronous reset discards the
pending bitmap and buffered response, with the surrounding bus participating in
that cancellation. An event during reset is discarded. The example illustrates a
specified compatibility interface, not a recommendation to make every new status
register clear on read.

**Counterexample.**

```systemverilog
`default_nettype none
module pit142_bad (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic [7:0] event_set_i,
  input  logic       read_valid_i,
  output logic       read_ready_o,
  output logic       response_valid_o,
  input  logic       response_ready_i,
  output logic [7:0] response_data_o
);
  logic [7:0] pending_q;
  logic [7:0] response_data_q;
  logic       response_valid_q;
  logic       read_commit;
  logic       response_take;

  assign read_ready_o = rst_ni && !response_valid_q;
  assign read_commit = read_valid_i && read_ready_o;
  assign response_valid_o = rst_ni && response_valid_q;
  assign response_take = response_valid_o && response_ready_i;
  assign response_data_o = response_data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q        <= '0;
      response_data_q  <= '0;
      response_valid_q <= 1'b0;
    end else begin
      pending_q <= pending_q | event_set_i;
      // Fault: this clears events that arrived after the saved snapshot.
      if (response_take) pending_q <= event_set_i;
      if (read_commit) begin
        response_data_q  <= pending_q;
        response_valid_q <= 1'b1;
      end else if (response_take) begin
        response_valid_q <= 1'b0;
      end
    end
  end
endmodule
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module pit142_good (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic [7:0] event_set_i,
  input  logic       read_valid_i,
  output logic       read_ready_o,
  output logic       response_valid_o,
  input  logic       response_ready_i,
  output logic [7:0] response_data_o
);
  logic [7:0] pending_q;
  logic [7:0] response_data_q;
  logic       response_valid_q;
  logic       read_commit;
  logic       response_take;

  assign read_ready_o = rst_ni && !response_valid_q;
  assign read_commit = read_valid_i && read_ready_o;
  assign response_valid_o = rst_ni && response_valid_q;
  assign response_take = response_valid_o && response_ready_i;
  assign response_data_o = response_data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q        <= '0;
      response_data_q  <= '0;
      response_valid_q <= 1'b0;
    end else begin
      if (read_commit) pending_q <= event_set_i;
      else pending_q <= pending_q | event_set_i;

      if (read_commit) begin
        response_data_q  <= pending_q;
        response_valid_q <= 1'b1;
      end else if (response_take) begin
        response_valid_q <= 1'b0;
      end
    end
  end
endmodule
`default_nettype wire
```

**Why the correction works.** The sampled bitmap and its removal describe the
same interval boundary. Newly arriving events accumulate in `pending_q` while the
old bitmap remains stable in `response_data_q`. Response delivery releases only
the response slot. Clearing only bits present in the old response at delivery
would still lose a new occurrence on one of those same bits; a bitmap cannot
distinguish those occurrences without a separate interval, counter, or ownership
mechanism. Denied requests must never reach `read_commit`.

**Technical basis:** [OpenTitan reggen, Type RC](https://opentitan.org/book/util/reggen/)
connects read-clear behavior to a decoded read event and discourages RC for new
register interfaces. [PeakRDL-regblock field properties][ref-peakrdl-regblock-field-properties]
distinguish field sampling (`swacc`) from state modification (`swmod`).
[RISC-V PLIC v1.0.0, section 7.1](https://docs.riscv.org/reference/plic/v1.0.0/plic-claims.html)
provides a related atomic sample/effect example: selecting an interrupt ID and
clearing its pending bit are coupled before returning that ID. PLIC claim behavior
is not the bitmap-register specification implemented here. The event priority,
single-slot transport, and reset contract above are original scoped choices.

---

<a id="sv-pit-143"></a>

### SV-PIT-143: A shared protocol ID overwrites an earlier request context

**Condition/symptom:** a response has the expected protocol ID and data but is
associated with a later request's destination, cookie, length, or other context.
An outstanding-count check can still pass.

**Cause:** treating an ordering-class identifier as a unique outstanding-operation
identifier. A single `context[id]` register is overwritten when another legal
request with the same ID arrives. An allocator can make a related error by using
an incrementing ID suffix as proof that the selected downstream slot is free.

**Prevention:** [SV-ARC-014](sv-module-architecture.md#sv-arc-014) and
[SV-ARC-045](sv-module-architecture.md#sv-arc-045). Define each identifier's
namespace, permitted live multiplicity, response ordering, and reuse event.
Retain one context per operation, using a queue per ordering class, distinct
allocated slots plus ordering metadata, or an explicitly limited admission
profile. A bridge that permits downstream response reordering also needs an
upstream-order restoration mechanism when the upstream contract requires it.

**Detection:** issue distinct contexts with the same ID before either completes;
stall the first response and continue legal admissions. Check the identity of
every returned context, including queue wrap, full backpressure, simultaneous
admission/retirement, and different-ID response interleaving. Counts alone do
not distinguish the accepted sequence A/B from the corrupted sequence B/B.

**Context.** complete, bounded context stages. Each alternative supports two
one-bit ordering IDs and two live operations per ID in one clock domain. An
`issue_valid_i && issue_ready_o` edge accepts a context and coincides with the
corresponding request's acceptance in the surrounding owner. Responses are
single-beat, arrive no earlier than the following edge, and are ordered within
each ID; the two IDs may complete in either order. There are no unsolicited or
duplicate responses. Both producers hold their valid payloads while stalled.
IDs and payloads are known at sampled valid events.

The completion consumer accepts the response and its restored context together.
A full per-ID queue admits no replacement until the cycle after retirement;
simultaneous admission/retirement is supported when that queue already has space.
Synchronous active-low reset cancels both local contexts and the corresponding
transport traffic through the surrounding coordinated reset contract. The modules
do not implement AXI channels, bursts, a downstream reorder buffer, cancellation,
or a general protocol bridge. A burst-capable adaptation must retire the relevant
context at its specified terminal event, not at every data beat.

**Counterexample.**

```systemverilog
`default_nettype none
module ordered_id_context (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       issue_valid_i,
  output logic       issue_ready_o,
  input  logic       issue_id_i,
  input  logic [7:0] issue_cookie_i,
  input  logic       response_valid_i,
  output logic       response_ready_o,
  input  logic       response_id_i,
  input  logic [7:0] response_data_i,
  output logic       completion_valid_o,
  input  logic       completion_ready_i,
  output logic       completion_id_o,
  output logic [7:0] completion_cookie_o,
  output logic [7:0] completion_data_o
);
  logic [1:0] count_q [0:1];
  logic issue_fire, response_fire;
  logic [7:0] latest_cookie_q [0:1];

  assign issue_ready_o = rst_ni && (count_q[issue_id_i] < 2'd2);
  assign issue_fire = issue_valid_i && issue_ready_o;
  assign completion_valid_o = rst_ni && response_valid_i &&
                              (count_q[response_id_i] != 2'd0);
  assign response_ready_o = rst_ni && completion_ready_i &&
                            (count_q[response_id_i] != 2'd0);
  assign response_fire = response_valid_i && response_ready_o;
  assign completion_id_o = response_id_i;
  assign completion_data_o = response_data_i;
  assign completion_cookie_o = latest_cookie_q[response_id_i];

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      for (int unsigned stream = 0; stream < 2; stream++) begin
        count_q[stream] <= 2'd0;
        latest_cookie_q[stream] <= 8'd0;
      end
    end else begin
      for (int unsigned stream = 0; stream < 2; stream++) begin
        case ({issue_fire && (issue_id_i == stream[0]),
               response_fire && (response_id_i == stream[0])})
          2'b10: count_q[stream] <= count_q[stream] + 2'd1;
          2'b01: count_q[stream] <= count_q[stream] - 2'd1;
          default: begin end
        endcase
      end
      if (issue_fire) begin
        // A later request overwrites the context of an earlier live request.
        latest_cookie_q[issue_id_i] <= issue_cookie_i;
      end
    end
  end
endmodule : ordered_id_context
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module ordered_id_context (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       issue_valid_i,
  output logic       issue_ready_o,
  input  logic       issue_id_i,
  input  logic [7:0] issue_cookie_i,
  input  logic       response_valid_i,
  output logic       response_ready_o,
  input  logic       response_id_i,
  input  logic [7:0] response_data_i,
  output logic       completion_valid_o,
  input  logic       completion_ready_i,
  output logic       completion_id_o,
  output logic [7:0] completion_cookie_o,
  output logic [7:0] completion_data_o
);
  logic [1:0] count_q [0:1];
  logic issue_fire, response_fire;
  logic head_q [0:1], tail_q [0:1];
  logic [7:0] cookie_q [0:1][0:1];

  assign issue_ready_o = rst_ni && (count_q[issue_id_i] < 2'd2);
  assign issue_fire = issue_valid_i && issue_ready_o;
  assign completion_valid_o = rst_ni && response_valid_i &&
                              (count_q[response_id_i] != 2'd0);
  assign response_ready_o = rst_ni && completion_ready_i &&
                            (count_q[response_id_i] != 2'd0);
  assign response_fire = response_valid_i && response_ready_o;
  assign completion_id_o = response_id_i;
  assign completion_data_o = response_data_i;
  assign completion_cookie_o = cookie_q[response_id_i][head_q[response_id_i]];

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      for (int unsigned stream = 0; stream < 2; stream++) begin
        count_q[stream] <= 2'd0;
        head_q[stream] <= 1'b0;
        tail_q[stream] <= 1'b0;
        for (int unsigned slot = 0; slot < 2; slot++) begin
          cookie_q[stream][slot] <= 8'd0;
        end
      end
    end else begin
      for (int unsigned stream = 0; stream < 2; stream++) begin
        case ({issue_fire && (issue_id_i == stream[0]),
               response_fire && (response_id_i == stream[0])})
          2'b10: count_q[stream] <= count_q[stream] + 2'd1;
          2'b01: count_q[stream] <= count_q[stream] - 2'd1;
          default: begin end
        endcase
      end
      if (issue_fire) begin
        cookie_q[issue_id_i][tail_q[issue_id_i]] <= issue_cookie_i;
        tail_q[issue_id_i] <= ~tail_q[issue_id_i];
      end
      if (response_fire) begin
        head_q[response_id_i] <= ~head_q[response_id_i];
      end
    end
  end
endmodule : ordered_id_context
`default_nettype wire
```

**Why the correction works.** After admitting cookies `8'h11` and `8'h22` with
ID zero, the incorrect stage returns `8'h22` for the first response. Its count
can still report two accepted requests and two eventual completions. The corrected
stage retains both cookies and selects the oldest unretired context for that ID.
The head advances only when the completion is accepted. A stalled response
therefore retains its cookie even if another context is admitted. The two-slot
head/tail scheme handles wrap and simultaneous updates without confusing the
new tail with the old head.

**Evidence and limits:** the original directed witness checks seven accepted and
retired contexts, same-ID multiplicity, full backpressure, response stalls, wrap,
different-ID completion order, and simultaneous admission/retirement with space.
The incorrect literal fails on the first returned cookie. This is a fixed-size
simulation witness, not a proof of an AXI implementation or arbitrary queue sizes.

**Technical basis:** Arm's [AXI introduction, version 3.0, page
53][ref-axi-introduction-version-3-0-page-53] and AMD [PG313 v1.1, AXI ID: Single or Multiple
IDs?][ref-pg313-v1-1-axi-id-single-or-multiple-ids] describe multiple live transactions sharing an AXI ID. A
remapping table can count multiple pending transactions per ID. A cookie queue also preserves their order.
Tynan McAuley and Howard Mao's authored [2020 Chipyard
discussion](https://groups.google.com/g/chipyard/c/dGCYZZB12is) analyzes the distinct allocation and
reordering obligations of an AXI-to-TileLink path. That historical discussion is evidence for the design
failure mechanism, not a claim that a current upstream revision retains the reported defect.

---

<a id="sv-pit-144"></a>

### SV-PIT-144: A legal same-cycle response has no recorded request owner

**Condition/symptom:** an immediate response is reported as unsolicited, disappears
without a completion, or leaves a pending bit set forever. A design tested only
with registered responders appears correct.

**Cause:** testing only the previous cycle's pending state when the adopted
interface permits request acceptance and its response on the same clock edge.
Setting pending state after the response has already been consumed creates a
phantom obligation. Gating response readiness until that state is set can instead
create a forbidden dependency on request progress.

**Prevention:** [SV-ARC-002](sv-module-architecture.md#sv-arc-002) and
[SV-ARC-014](sv-module-architecture.md#sv-arc-014). State the minimum response
latency and qualify the actual simultaneous events. Correlate a response with a
stored owner or with the matching request accepted on that edge, using the current
request's metadata for the latter. Define the net pending-state update once.
Alternatively, use response storage that accepts the permitted immediate response
and presents it later. Its readiness must respect the adopted protocol's
cross-channel dependency rules.

**Detection:** include a combinational or same-edge responder, a delayed responder,
request stalls, completion stalls, and an injected unsolicited response. Check
completion identity, exactly one completion per accepted request, and absence of
residual pending ownership after an immediate completion. A response matched merely
to a current `valid` level, without the required acceptance, is insufficient.

**Context.** complete clients for a narrow internal interface. One request is
outstanding at a time, and each has exactly one single-beat response. Eight-bit
addresses/data and an eight-bit local command cookie are used. There are no wire
tags: the sole outstanding operation identifies a delayed response. A response
may be accepted on the request-acceptance edge or later; it may not precede
acceptance. The command producer retains valid/address/cookie while stalled. The
response producer retains valid/data while stalled. All sampled control and
payload values are known.

A one-entry completion register holds the returned value and cookie until the
consumer accepts them. Admission resumes after that register is drained; the
example intentionally includes admission bubbles. Response readiness depends only
on storage capacity, independently of current request acceptance. An injected
orphan response is consumed without a completion and sets a sticky diagnostic
for the surrounding recovery owner; that is not a complete fault-recovery policy.
Synchronous active-low reset cancels both interface traffic and local state under
the surrounding shared-reset contract. This is not an AXI or TileLink channel
implementation; it isolates a timing case permitted by contracts such as TileLink.

**Counterexample.**

```systemverilog
`default_nettype none
module immediate_response_client (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       command_valid_i,
  output logic       command_ready_o,
  input  logic [7:0] command_addr_i,
  input  logic [7:0] command_cookie_i,
  output logic       request_valid_o,
  input  logic       request_ready_i,
  output logic [7:0] request_addr_o,
  input  logic       response_valid_i,
  output logic       response_ready_o,
  input  logic [7:0] response_data_i,
  output logic       completion_valid_o,
  input  logic       completion_ready_i,
  output logic [7:0] completion_cookie_o,
  output logic [7:0] completion_data_o,
  output logic       unexpected_response_o
);
  logic pending_q, pending_d, completion_valid_q;
  logic [7:0] pending_cookie_q, completion_cookie_q, completion_data_q;
  logic request_fire, response_fire, matched_response;
  logic unexpected_response_q;

  assign request_valid_o = rst_ni && !pending_q && !completion_valid_q &&
                           command_valid_i;
  assign command_ready_o = rst_ni && !pending_q && !completion_valid_q &&
                           request_ready_i;
  assign request_addr_o = command_addr_i;
  assign request_fire = request_valid_o && request_ready_i;
  // Capacity, rather than request acceptance, controls response readiness.
  assign response_ready_o = rst_ni && !completion_valid_q;
  assign response_fire = response_valid_i && response_ready_o;
  // Old state cannot identify a response to this cycle's new request.
  assign matched_response = response_fire && pending_q;

  assign completion_valid_o = rst_ni && completion_valid_q;
  assign completion_cookie_o = completion_cookie_q;
  assign completion_data_o = completion_data_q;
  assign unexpected_response_o = unexpected_response_q;

  always_comb begin
    pending_d = pending_q;
    if (request_fire) pending_d = 1'b1;
    if (matched_response) pending_d = 1'b0;
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
      pending_cookie_q <= 8'd0;
      completion_valid_q <= 1'b0;
      completion_cookie_q <= 8'd0;
      completion_data_q <= 8'd0;
      unexpected_response_q <= 1'b0;
    end else begin
      pending_q <= pending_d;
      if (request_fire) pending_cookie_q <= command_cookie_i;
      if (completion_valid_q && completion_ready_i) begin
        completion_valid_q <= 1'b0;
      end
      if (matched_response) begin
        completion_valid_q <= 1'b1;
        completion_data_q <= response_data_i;
        completion_cookie_q <= pending_cookie_q;
      end
      if (response_fire && !matched_response) begin
        unexpected_response_q <= 1'b1;
      end
    end
  end
endmodule : immediate_response_client
`default_nettype wire
```

**Example.**

```systemverilog
`default_nettype none
module immediate_response_client (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       command_valid_i,
  output logic       command_ready_o,
  input  logic [7:0] command_addr_i,
  input  logic [7:0] command_cookie_i,
  output logic       request_valid_o,
  input  logic       request_ready_i,
  output logic [7:0] request_addr_o,
  input  logic       response_valid_i,
  output logic       response_ready_o,
  input  logic [7:0] response_data_i,
  output logic       completion_valid_o,
  input  logic       completion_ready_i,
  output logic [7:0] completion_cookie_o,
  output logic [7:0] completion_data_o,
  output logic       unexpected_response_o
);
  logic pending_q, pending_d, completion_valid_q;
  logic [7:0] pending_cookie_q, completion_cookie_q, completion_data_q;
  logic request_fire, response_fire, matched_response;
  logic unexpected_response_q;

  assign request_valid_o = rst_ni && !pending_q && !completion_valid_q &&
                           command_valid_i;
  assign command_ready_o = rst_ni && !pending_q && !completion_valid_q &&
                           request_ready_i;
  assign request_addr_o = command_addr_i;
  assign request_fire = request_valid_o && request_ready_i;
  // Capacity, rather than request acceptance, controls response readiness.
  assign response_ready_o = rst_ni && !completion_valid_q;
  assign response_fire = response_valid_i && response_ready_o;
  assign matched_response = response_fire && (pending_q || request_fire);

  assign completion_valid_o = rst_ni && completion_valid_q;
  assign completion_cookie_o = completion_cookie_q;
  assign completion_data_o = completion_data_q;
  assign unexpected_response_o = unexpected_response_q;

  always_comb begin
    pending_d = pending_q;
    if (request_fire) pending_d = 1'b1;
    if (matched_response) pending_d = 1'b0;
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      pending_q <= 1'b0;
      pending_cookie_q <= 8'd0;
      completion_valid_q <= 1'b0;
      completion_cookie_q <= 8'd0;
      completion_data_q <= 8'd0;
      unexpected_response_q <= 1'b0;
    end else begin
      pending_q <= pending_d;
      if (request_fire) pending_cookie_q <= command_cookie_i;
      if (completion_valid_q && completion_ready_i) begin
        completion_valid_q <= 1'b0;
      end
      if (matched_response) begin
        completion_valid_q <= 1'b1;
        completion_data_q <= response_data_i;
        completion_cookie_q <= pending_q ? pending_cookie_q : command_cookie_i;
      end
      if (response_fire && !matched_response) begin
        unexpected_response_q <= 1'b1;
      end
    end
  end
endmodule : immediate_response_client
`default_nettype wire
```

**Why the correction works.** With no old request pending, an accepted request
and its response can occur together. The incorrect stage consumes that response
while refusing to match it, sets its diagnostic, and records a request whose
response has already gone. The corrected match includes current acceptance and
selects the current cookie. Its next-state computation first records acceptance
and then retires the matched response, leaving no pending transport obligation
while the completed value remains safely stored. A delayed response instead uses
the retained cookie.

**Evidence and limits:** both literals were compiled and exercised by the same
directed bench. The corrected literal handles immediate and delayed responses,
request and completion stalls, metadata selection, an orphan diagnostic, and reset.
The incorrect literal fails at the first immediate-response observation. The
evidence uses known-input simulation and does not establish protocol conformance,
unbounded progress, four-state runtime behavior, or production recovery.

**Technical basis:** SiFive [TileLink Specification 1.9.3][ref-tilelink-specification-1-9-3],
section 4.2, permits a response concurrent with its request and explains the
readiness dependency and response-buffer alternatives. OpenTitan's
[TL-UL checker documentation](https://opentitan.org/book/hw/ip/tlul/doc/TlulProtocolChecker.html)
and pinned `tlul_assert.sv`
explicitly handle a current accepted request when checking a combinational
response. The client above is an original teaching example, not that checker.

---

<a id="sv-pit-145"></a>

### SV-PIT-145: A clock-failure watchdog stops with the clock it must monitor

**Condition/symptom:** Clock activity disappears, but the timeout and fault output remain frozen at their previous
values.
**Cause:** The detector measures elapsed time using the failing clock, or uses a differently named reference
derived from the same failed oscillator or disabled clock tree.
**Prevention:** [SV-SEC-031](sv-compliance.md#sv-sec-031), [SV-RTL-040](sv-code-standard.md#sv-rtl-040), and
[SV-ARC-039](sv-module-architecture.md#sv-arc-039).
**Detection:** Stop the monitored clock while the reference remains live; vary the stop position, admitted
frequency ratios, startup timing, and heartbeat observation phase. Check fault retention after clock recovery and
that the protective response can execute without the failed clock.

**Context.** sustained clock-loss detection. Complete alternatives generate one heartbeat transition per eight
monitored-clock rising edges. The healthy operating profile requires `f_mon / f_ref` between 1 and 2, so the
heartbeat level lasts four to eight reference periods. The illustrative digital CDC budget allows a
one-reference-cycle variation in observation latency; sixteen consecutive reference samples without a new
heartbeat exceed the healthy gap, including startup. An implementation must qualify its actual synchronizer,
latency margin, oscillator tolerance, and failure model. A source that toggles faster than the receiving
observation contract can alias into a constant; merely adding a synchronizer does not remove this limit.

The two resets belong to coordinated startup, with locally qualified deassertion; neither domain independently
resets while monitoring. The monitored clock is already running, and the heartbeat/source reset `rst_mon_ni` is
released no later than the reference-monitor reset `rst_ref_ni`. This startup ordering is required for the stated
sixteen-sample budget; clock activity while the heartbeat generator remains reset is not an observed heartbeat.
Unexpected source reset and intentional clock gating require a separate, authorized monitor-control protocol.
`clk_ref_i` and the consumer of `clock_fault_o` remain available under the clock-loss fault being detected.
Independence is a clock/supply architecture property, not a signal name. The fault is sticky until the monitor's
reset. Loss of the reference clock itself is outside the detection guarantee. This circuit detects sustained
missing activity; it is not a frequency-range, duty-cycle, short-glitch, or oscillator-common-cause detector.

**Counterexample.**

```systemverilog
`default_nettype none
module clock_health_monitor (
  input  logic clk_mon_i,
  input  logic clk_ref_i,
  input  logic rst_mon_ni,
  input  logic rst_ref_ni,
  output logic clock_fault_o
);
  logic [2:0] beat_div_cycles_q;
  logic beat_q;

  // One heartbeat transition per eight monitored-clock rising edges.
  always_ff @(posedge clk_mon_i or negedge rst_mon_ni) begin
    if (!rst_mon_ni) begin
      beat_div_cycles_q <= 3'd0;
      beat_q <= 1'b0;
    end else begin
      beat_div_cycles_q <= beat_div_cycles_q + 3'd1;
      if (beat_div_cycles_q == 3'd7) beat_q <= !beat_q;
    end
  end

  logic beat_seen_q;
  logic [3:0] quiet_age_cycles_q;
  // This timer stops together with the clock whose absence it must detect.
  always_ff @(posedge clk_mon_i or negedge rst_mon_ni) begin
    if (!rst_mon_ni) begin
      beat_seen_q <= 1'b0;
      quiet_age_cycles_q <= 4'd0;
      clock_fault_o <= 1'b0;
    end else begin
      beat_seen_q <= beat_q;
      if (beat_q != beat_seen_q) quiet_age_cycles_q <= 4'd0;
      else if (quiet_age_cycles_q == 4'd15) clock_fault_o <= 1'b1;
      else quiet_age_cycles_q <= quiet_age_cycles_q + 4'd1;
    end
  end
endmodule
`default_nettype wire
```

**Why it is incorrect.** Heartbeat generation and timeout aging both require `clk_mon_i`. Once that clock stops,
neither block executes another update. A longer timeout or a wider counter cannot provide the missing clock edges.

**Example.**

```systemverilog
`default_nettype none
module clock_health_monitor (
  input  logic clk_mon_i,
  input  logic clk_ref_i,
  input  logic rst_mon_ni,
  input  logic rst_ref_ni,
  output logic clock_fault_o
);
  logic [2:0] beat_div_cycles_q;
  logic beat_q;

  // One heartbeat transition per eight monitored-clock rising edges.
  always_ff @(posedge clk_mon_i or negedge rst_mon_ni) begin
    if (!rst_mon_ni) begin
      beat_div_cycles_q <= 3'd0;
      beat_q <= 1'b0;
    end else begin
      beat_div_cycles_q <= beat_div_cycles_q + 3'd1;
      if (beat_div_cycles_q == 3'd7) beat_q <= !beat_q;
    end
  end

  // Illustrative topology: qualify cells, placement, constraints, and MTBF.
  (* async_reg = "true" *) logic beat_meta_q, beat_sync_q;
  logic beat_seen_q;
  logic [3:0] quiet_age_cycles_q;

  always_ff @(posedge clk_ref_i or negedge rst_ref_ni) begin
    if (!rst_ref_ni) begin
      beat_meta_q <= 1'b0;
      beat_sync_q <= 1'b0;
      beat_seen_q <= 1'b0;
      quiet_age_cycles_q <= 4'd0;
      clock_fault_o <= 1'b0;
    end else begin
      beat_meta_q <= beat_q;
      beat_sync_q <= beat_meta_q;
      beat_seen_q <= beat_sync_q;
      if (beat_sync_q != beat_seen_q) quiet_age_cycles_q <= 4'd0;
      else if (quiet_age_cycles_q == 4'd15) clock_fault_o <= 1'b1;
      else quiet_age_cycles_q <= quiet_age_cycles_q + 4'd1;
    end
  end
endmodule
`default_nettype wire
```

**Why the correction works.** The reference-domain counter keeps aging after the last synchronized heartbeat. A
transition already in the crossing may arrive after the source stops; the response budget must include that
latency as well as the sixteen quiet samples. Restarting the source does not erase the recorded fault. The
example's two-register topology and attribute are illustrative: target-qualified cells, placement, constraints,
metastability assessment, and a live response path remain required. Digital simulation can demonstrate the
frozen-counter failure and reference-domain response; it does not prove CDC reliability, MTBF, analog detection
resolution, or protection against a shared oscillator/supply failure.

**Technical basis:** [Microchip AVR1003 section 2.7, External Oscillator Failure
Detector][ref-microchip-avr1003-section-2-7-external-oscillator-fa] uses the separate ULP oscillator for
source-failure detection. Its thresholds and recovery behavior are device-specific. OpenTitan clock-manager
theory, Clock Frequency / Time-out Measurements
describes reference-based measurements and a bounded handshake for stopped-clock detection; it distinguishes
detection resolution, timeout windows, and calibration validity. The heartbeat divider, timer, and numerical
operating profile above are original teaching choices, not either source's implementation.

---

<a id="sv-pit-146"></a>

### SV-PIT-146: One completion satisfies several overlapping assertion attempts

**Condition/symptom:** Two accepted requests receive only one acknowledgement,
yet every request-to-acknowledgement property succeeds. Matching payloads or a
`first_match` wrapper can leave the false pass unchanged.

**Cause:** Concurrent assertion attempts observe events independently. A sequence
match does not consume its acknowledgement for the other attempts. Per-attempt
local data prevents overwritten expectations, but does not establish a one-to-one
relationship between accepted requests and completions. Selecting the first match
within each attempt does not establish ownership across attempts.

**Prevention:** Apply [SV-VER-032](sv-compliance.md#sv-ver-032),
[SV-VER-007](sv-compliance.md#sv-ver-007), and
[SV-ARC-014](sv-module-architecture.md#sv-arc-014). Give each completion one owner
in an independent ledger. For an in-order untagged interface, retire exactly the
oldest request. For a tagged interface, validate an outstanding identity and
consume that identity once. Retain progress checks for every request that remains
unretired. A global nonzero-activity check does not detect a missing second completion.

**Detection:** Accept requests on consecutive samples, then provide one
acknowledgement while both response windows are open. The incorrect property
accepts that trace. The corrected checker fails when the unretired request reaches
its deadline. Also test two legitimate acknowledgements, a completion on the last
allowed edge, simultaneous new acceptance and completion of an older request,
unsolicited acknowledgements, and reset cancellation.

**Context.** an untagged in-order channel with a four-cycle response bound.
Each complete alternative is a DV checker, not synthesizable RTL. Every sampled
high `request_fire_i` is a distinct accepted request, including consecutive highs.
Every sampled high `ack_i` retires exactly one older request. Latency is one through
four rising edges after acceptance, inclusive. At most four requests can be live.
The environment presents known inputs stable at the sample; it supplies a reset
sample before traffic and keeps the clock running through all response deadlines.
Reset cancels outstanding work. Completion of an older request and acceptance of
a new request on one edge are legal; an acknowledgement cannot retire a request
first accepted on that same edge. The queue and ages are checker-owned state,
derived only from observed interface events, with no assumptions about DUT success.

**Counterexample.**

```systemverilog
`default_nettype none
module request_ack_checker (
  input logic clk_i,
  input logic rst_ni,
  input logic request_fire_i,
  input logic ack_i
);
  timeunit 1ns;
  timeprecision 1ps;
  always @(posedge clk_i) begin
    if (rst_ni && $isunknown({request_fire_i, ack_i})) begin
      $fatal(1, "Unknown qualified handshake input");
    end
  end

  ap_request_has_ack: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    request_fire_i |-> ##[1:4] ack_i
  ) else $fatal(1, "Request missed its acknowledgement window");
endmodule : request_ack_checker
`default_nettype wire
```

**Why this is incorrect:** The requests accepted at edges zero and one can both
match the single acknowledgement at edge two. Their respective one-to-four-edge
windows overlap. Neither successful assertion records that the acknowledgement
was already allocated to the other request.

**Example.**

```systemverilog
`default_nettype none
module request_ack_checker (
  input logic clk_i,
  input logic rst_ni,
  input logic request_fire_i,
  input logic ack_i
);
  timeunit 1ns;
  timeprecision 1ps;
  int unsigned age_cycles[$];

  always @(posedge clk_i) begin
    if (!rst_ni) begin
      age_cycles.delete();
    end else begin
      if ($isunknown({request_fire_i, ack_i})) begin
        $fatal(1, "Unknown qualified handshake input");
      end
      foreach (age_cycles[index]) begin
        age_cycles[index]++;
      end

      // Retire one older request before testing this edge's deadlines.
      if (ack_i) begin
        if (age_cycles.size() == 0) begin
          $fatal(1, "Acknowledgement has no older accepted request");
        end
        if (age_cycles[0] > 4) begin
          $fatal(1, "Acknowledgement arrived after its deadline");
        end
        void'(age_cycles.pop_front());
      end
      foreach (age_cycles[index]) begin
        if (age_cycles[index] >= 4) begin
          $fatal(1, "An accepted request is still unretired at its deadline");
        end
      end

      // New work cannot consume the acknowledgement sampled above.
      if (request_fire_i) begin
        if (age_cycles.size() >= 4) begin
          $fatal(1, "Outstanding-request contract exceeded");
        end
        age_cycles.push_back(0);
      end
    end
  end
endmodule : request_ack_checker
`default_nettype wire
```

**Why the correction works:** Each acknowledgement removes one queue entry. The
other entries keep their own ages and therefore retain their deadline obligations.
Retirement precedes the deadline test, making a response at age four legal; the
new request is appended afterward, enforcing the minimum one-edge latency. This
checker checks acknowledgement ownership and progress under the stated contract.
It does not check payload integrity, tagged reordering, or a protocol whose
acknowledgement intentionally completes a batch of requests.

**Technical basis:** Ben Cohen's authored explanation of
[one consequent satisfying multiple request attempts][ref-one-consequent-satisfying-multiple-request-attempts]
and his [FIFO uniqueness discussion](https://systemverilog.us/vf/Uniqueness_v2.pdf).
The bounded age-queue observer above is this guide's original adaptation; it does
not copy assertion-action side effects from the sources. Temporal-operator support
and the checker execution must be qualified on the actual verification backend.

---

<a id="sv-pit-147"></a>

### SV-PIT-147: An empty search result aliases a valid resource index

**Symptom:** a resource allocator grants an occupied entry when its free bitmap is
empty, although its encoded index is in range and its ordinary priority tests pass.

**Cause:** an encoder discards its "found" result and returns zero both for entry
zero and for no matching entry. Bounds checking the index cannot distinguish the
two meanings. Choosing a different in-range default merely moves the alias.

**Prevention:** carry search success with the encoded index, and qualify every
effect with that success. A packed result type makes the association explicit.
Specify the empty-input result separately for priority encoders, address lookups,
normalizers, and leading/trailing-zero counters. A count with the mathematical
domain 0 through N needs a representation for N; an index for N entries covers
only 0 through N-1. A saturating count plus an empty flag is a different contract.

**Detection:** exhaust all masks for small widths; include empty, bit zero only,
highest bit only, and several simultaneous candidates. Check that a grant selects
exactly one currently free entry, while an empty mask cannot grant. Exercise width
one, non-powers of two, and powers of two. A check of index bounds alone is weak.

**Context.** complete stateless selectors. `NumEntries >= 1`; known inputs are
sampled by the resource owner, and bit zero has highest priority. A request grants
the first free entry in that sample or grants nothing. The index is meaningful
only with `grant_o`; `selected_entries_o` is zero without a grant. The surrounding
owner updates its authoritative free bitmap on each granted allocation, handles
release, and prevents competing allocators from spending the same entry. Neither
selector stores or reserves a resource. The two examples isolate missing result
validity, rather than allocator arbitration or four-state input policy.

**Counterexample.**

```systemverilog
`default_nettype none
module pit147_bad #(
  parameter int unsigned NumEntries = 3,
  localparam int unsigned IndexWidthBits =
      (NumEntries > 1) ? $clog2(NumEntries) : 1
) (
  input  logic request_i,
  input  logic [NumEntries-1:0] free_entries_i,
  output logic grant_o,
  output logic [IndexWidthBits-1:0] index_o,
  output logic [NumEntries-1:0] selected_entries_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef logic [IndexWidthBits-1:0] entry_index_t;

  function automatic entry_index_t find_first_free(
      input logic [NumEntries-1:0] free_entries);
    entry_index_t result;
    logic found;
    result = '0;
    found = 1'b0;
    for (int unsigned entry_idx = 0; entry_idx < NumEntries; entry_idx++) begin
      if (!found && free_entries[entry_idx]) begin
        result = entry_index_t'(entry_idx);
        found = 1'b1;
      end
    end
    return result;  // The empty result aliases entry zero.
  endfunction : find_first_free

  always_comb begin
    index_o = find_first_free(free_entries_i);
    grant_o = request_i;
    selected_entries_o = '0;
    if (grant_o) selected_entries_o[index_o] = 1'b1;
  end

  initial begin : p_parameter_guard
    if (NumEntries < 1) $fatal(1, "NumEntries must be positive");
  end
endmodule : pit147_bad
`default_nettype wire
```

**Why it is incorrect.** With `request_i = 1` and an empty free bitmap, this
returns index zero, asserts a grant, and selects entry zero. That index passes a
range check even though the resource is unavailable.

**Example.**

```systemverilog
`default_nettype none
module pit147_good #(
  parameter int unsigned NumEntries = 3,
  localparam int unsigned IndexWidthBits =
      (NumEntries > 1) ? $clog2(NumEntries) : 1
) (
  input  logic request_i,
  input  logic [NumEntries-1:0] free_entries_i,
  output logic grant_o,
  output logic [IndexWidthBits-1:0] index_o,
  output logic [NumEntries-1:0] selected_entries_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef logic [IndexWidthBits-1:0] entry_index_t;
  typedef struct packed {
    logic valid;
    entry_index_t index;
  } selection_t;

  function automatic selection_t find_first_free(
      input logic [NumEntries-1:0] free_entries);
    selection_t result;
    result = '0;
    for (int unsigned entry_idx = 0; entry_idx < NumEntries; entry_idx++) begin
      if (!result.valid && free_entries[entry_idx]) begin
        result.valid = 1'b1;
        result.index = entry_index_t'(entry_idx);
      end
    end
    return result;
  endfunction : find_first_free

  selection_t selection;
  always_comb begin
    selection = find_first_free(free_entries_i);
    index_o = selection.index;
    grant_o = request_i && selection.valid;
    selected_entries_o = '0;
    if (grant_o) selected_entries_o[selection.index] = 1'b1;
  end

  initial begin : p_parameter_guard
    if (NumEntries < 1) $fatal(1, "NumEntries must be positive");
  end
endmodule : pit147_good
`default_nettype wire
```

**Evidence and scope:** the bundled witness exhausts all masks with both request
values for widths 1, 2, 3, 7, 8, and 9. It checks the corrected selector against
an independent numeric reference and observes the empty-mask failure in each
incorrect configuration. Those elaborations do not prove arbitrary widths,
four-state behavior, optimal priority-network topology, or target timing/PPA. The passing
runtime result is limited to the recorded Verilator `-O0` profile; the initial
default-profile harness failure remains in the
qualification record (`tools/rtl-reliability-review/evidence/root/qualification.md`).

**Related controls:** [SV-RTL-017](sv-code-standard.md#sv-rtl-017),
[SV-RTL-034](sv-code-standard.md#sv-rtl-034),
[SV-ARC-003](sv-module-architecture.md#sv-arc-003), and
[SV-VER-004](sv-compliance.md#sv-ver-004).

**Technical basis:** Charles Eric LaForest's authored [Priority
Encoder](https://fpgacpu.ca/fpga/Priority_Encoder.html) keeps a separate valid output for the empty case,
while his [Number of Trailing Zeros](https://fpgacpu.ca/fpga/Number_of_Trailing_Zeros.html) chooses an exact
word-width result on all-zero input. These are different useful contracts. For a non-power-of-two width,
test the empty-input result separately from a valid encoded index.

---

<a id="sv-pit-148"></a>

### SV-PIT-148: Synchronizer skew turns an ordinary data transition into a control symbol

**Condition/symptom:** An I2C receiver reports START or STOP during an ordinary data/acknowledge transition,
despite both input wires having synchronization chains.
**Cause:** Near a legal SCL falling edge, the receiver observes the new SDA level before the new SCL level.
Independent synchronization and filtering can change the observed order of two physical transitions. An immediate
SDA-edge/SCL-high decoder commits the apparent control symbol before that ambiguity is resolved.
**Prevention:** [SV-RTL-040](sv-code-standard.md#sv-rtl-040), [SV-RTL-047](sv-code-standard.md#sv-rtl-047), and
[SV-ARC-002](sv-module-architecture.md#sv-arc-002).
**Detection:** Exercise both SDA polarities with SCL observed zero, one, and two samples later; retain valid
START/STOP scenarios at the minimum admitted timing margins. Check detection latency and absence of repeated
pulses while both lines remain unchanged.

**Context.** a bounded decoder after input synchronization. These complete modules receive already qualified,
known `scl_sync_i` and `sda_sync_i` samples in `clk_i`; they do not implement the pad, spike filter,
synchronizers, data shifter, or complete I2C target. In this deliberately narrow profile, a data-associated SCL
fall can appear no later than two samples after its SDA transition. A valid control edge has SCL observed high in
both the preceding sample and the sample containing the SDA transition, then keeps SCL high and the new SDA level
stable through at least three subsequent samples. The preceding-high observation is an acquisition condition of
this decoder; qualify repeated-START and STOP setup margins, input/filter/CDC delays, and sampling phase to
establish it. The corrected decoder therefore commits on the third further sample and rejects an intervening SCL
fall or SDA change. These cycle counts are example integration assumptions, not universal I2C constants.

For a real timing profile, derive the window from the worst differential input/filter/CDC delay, then prove that
it fits within START hold time and STOP-to-next-START bus-free time after accounting for all observation and
decoder latency. It must also leave time for subsequent protocol actions. NXP UM10204 revision 7.0 Table 11
specifies zero nominal data hold time for these I2C modes, together with a physical falling-edge ordering
condition; zero does not waive that condition. The START hold and bus-free intervals are distinct, positive
budgets. Do not call the latter a universal STOP hold-time parameter. If no qualifying window remains, change the
receiver architecture, sampling clock, or supported profile. Extra filtering cannot repair unconstrained timing or
guarantee analog metastability resolution.

Reset acquisition occurs while the bus is idle with both inputs high. Aborted or malformed control sequences
within the qualification window are discarded; recovery from an independently reset controller is outside this
decoder's contract.

**Counterexample.**

```systemverilog
`default_nettype none
module i2c_control_decoder (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic scl_sync_i,
  input  logic sda_sync_i,
  output logic start_o,
  output logic stop_o
);
  logic scl_prev_q, sda_prev_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      scl_prev_q <= 1'b1;
      sda_prev_q <= 1'b1;
      start_o <= 1'b0;
      stop_o <= 1'b0;
    end else begin
      scl_prev_q <= scl_sync_i;
      sda_prev_q <= sda_sync_i;
      start_o <= scl_prev_q && scl_sync_i && sda_prev_q && !sda_sync_i;
      stop_o <= scl_prev_q && scl_sync_i && !sda_prev_q && sda_sync_i;
    end
  end
endmodule
`default_nettype wire
```

**Why it is incorrect.** At the sample where SDA changes but the delayed SCL observation is still high, the
decoder emits START or STOP immediately. The later SCL fall cannot retract an already consumed symbol.

**Example.**

```systemverilog
`default_nettype none
module i2c_control_decoder (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic scl_sync_i,
  input  logic sda_sync_i,
  output logic start_o,
  output logic stop_o
);
  logic scl_prev_q, sda_prev_q;

  logic candidate_q, candidate_sda_q;
  logic [1:0] remaining_cycles_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      scl_prev_q <= 1'b1;
      sda_prev_q <= 1'b1;
      candidate_q <= 1'b0;
      candidate_sda_q <= 1'b1;
      remaining_cycles_q <= 2'd0;
      start_o <= 1'b0;
      stop_o <= 1'b0;
    end else begin
      scl_prev_q <= scl_sync_i;
      sda_prev_q <= sda_sync_i;
      start_o <= 1'b0;
      stop_o <= 1'b0;
      if (candidate_q) begin
        if (!scl_sync_i || (sda_sync_i != candidate_sda_q)) begin
          candidate_q <= 1'b0;
          remaining_cycles_q <= 2'd0;
        end else if (remaining_cycles_q == 2'd1) begin
          start_o <= !candidate_sda_q;
          stop_o <= candidate_sda_q;
          candidate_q <= 1'b0;
          remaining_cycles_q <= 2'd0;
        end else begin
          remaining_cycles_q <= remaining_cycles_q - 2'd1;
        end
      end else if (scl_prev_q && scl_sync_i &&
                   (sda_prev_q != sda_sync_i)) begin
        candidate_q <= 1'b1;
        candidate_sda_q <= sda_sync_i;
        // Observe three further samples before committing the symbol.
        remaining_cycles_q <= 2'd3;
      end
    end
  end
endmodule
`default_nettype wire
```

**Why the correction works.** A candidate retains the edge's meaning without immediately changing protocol state.
Within the declared two-sample ambiguity, an ordinary data-associated SCL fall cancels that candidate. A genuine
control symbol survives all three later observations and produces exactly one pulse. This is a bounded
temporal-decoding argument. It does not guarantee behavior for larger skew, illegal input timing, clock loss, or
analog metastability. The directed witness supplies deterministic post-synchronizer samples; it does not claim to
simulate metastability or qualify a complete I2C implementation.

**Technical basis:** Qualify START and STOP after the input filters have met the allowed observation delay.
[NXP UM10204 revision 7.0][ref-nxp-um10204-revision-7-0], section 3.1.4, Table 11 and its notes, and Figure
38 define the relevant symbols and physical timing. The source fix and the finite example are not claims of
complete product or standards compliance.

---

<a id="sv-pit-149"></a>

### SV-PIT-149: Cancelling a worker strands a resource it acquired

**Condition/symptom:** A timeout or reset stops the intended worker, but the next
verification operation cannot obtain its semaphore or other shared resource.
There may be no unrelated process cancellation and no incorrect semaphore count
before the timeout.

**Cause:** Terminating a process does not execute statements it has not reached.
If that process acquired a permit, its later release is skipped. Process-scope
isolation alone prevents the distinct failure in
[SV-PIT-113](#sv-pit-113); it does not supply resource cleanup. Cleanup callbacks
also depend on the adopted API: a raw process kill and a framework's documented
transaction-cancellation method need not execute the same cleanup path.

**Prevention:** Apply [SV-VER-011](sv-compliance.md#sv-ver-011),
[SV-VER-025](sv-compliance.md#sv-ver-025), and
[SV-VER-028](sv-compliance.md#sv-ver-028). Keep resource ownership with a controller
that survives the cancellation, or use a demonstrated cooperative abort protocol
that lets the owner unwind and release. Declare acquisition, cancellation,
completion, and exactly-once release responsibilities. For a UVM register access,
coordinate sequence, driver, register-model, and DUT reset semantics; model reset
alone is not evidence that all active operations released their resources.

**Detection:** Cancel after acquisition and before normal release, then have the
next user acquire the permit. Check that a second simultaneous acquisition fails,
so recovery has not duplicated the permit. Exercise normal completion separately.
For framework-managed resources, qualify the pinned implementation's actual abort
and recovery path rather than assuming a post-operation callback will execute.

**Context.** an isolated timed DV worker and one private semaphore. Each complete
module is a deterministic simulation witness. Both already isolate `disable fork`
in a real child process. Positive, unequal worker and timeout delays avoid a
same-time winner race. The module's initial process owns the test lifetime and
is never cancelled; no external user owns the private semaphore. The worker has
no external side effects, spawned descendants, or delayed assignments. The next
user's `try_get(1)` is an actual acquisition with an immediate diagnostic, avoiding
a second unbounded wait. These assumptions do not apply automatically to a bus
driver or UVM RAL operation.

**Counterexample.**

```systemverilog
`default_nettype none
module cancellation_resource_example #(
  parameter time WorkerDelay = 10ns,
  parameter time TimeoutDelay = 3ns
);
  timeunit 1ns;
  timeprecision 1ps;
  semaphore access_lock;
  bit work_completed;

  initial begin
    if (WorkerDelay <= 0 || TimeoutDelay <= 0 ||
        WorkerDelay == TimeoutDelay) begin
      $fatal(1, "Use positive, distinct delays for this witness");
    end
    access_lock = new(1);
    work_completed = 1'b0;
    fork
      begin : race_owner
        fork
          begin
            access_lock.get(1);
            #WorkerDelay;
            work_completed = 1'b1;
            access_lock.put(1);
          end
          #TimeoutDelay;
        join_any
        disable fork;
      end : race_owner
    join

    if (access_lock.try_get(1) == 0) begin
      $fatal(1, "Next user cannot acquire the stranded permit");
    end
    if (access_lock.try_get(1) != 0) begin
      $fatal(1, "More than one permit was returned");
    end
    access_lock.put(1);
    if (work_completed != (WorkerDelay < TimeoutDelay)) begin
      $fatal(1, "Unexpected race outcome");
    end
    $finish;
  end
endmodule : cancellation_resource_example
`default_nettype wire
```

**Why this is incorrect:** At the default three-nanosecond timeout, the worker
already owns the only permit and is suspended before its release. The isolated
cancellation correctly stops that worker, leaving the semaphore empty. Recreating
the semaphore would conceal the lost owner unless all users and pending waiters
participated in a defined recovery protocol.

**Example.**

```systemverilog
`default_nettype none
module cancellation_resource_example #(
  parameter time WorkerDelay = 10ns,
  parameter time TimeoutDelay = 3ns
);
  timeunit 1ns;
  timeprecision 1ps;
  semaphore access_lock;
  bit work_completed;

  initial begin
    if (WorkerDelay <= 0 || TimeoutDelay <= 0 ||
        WorkerDelay == TimeoutDelay) begin
      $fatal(1, "Use positive, distinct delays for this witness");
    end
    access_lock = new(1);
    work_completed = 1'b0;
    access_lock.get(1);
    fork
      begin : race_owner
        fork
          begin
            #WorkerDelay;
            work_completed = 1'b1;
          end
          #TimeoutDelay;
        join_any
        disable fork;
      end : race_owner
    join
    // The surviving owner releases only after both child paths are stopped.
    access_lock.put(1);

    if (access_lock.try_get(1) == 0) begin
      $fatal(1, "Next user cannot acquire the returned permit");
    end
    if (access_lock.try_get(1) != 0) begin
      $fatal(1, "More than one permit was returned");
    end
    access_lock.put(1);
    if (work_completed != (WorkerDelay < TimeoutDelay)) begin
      $fatal(1, "Unexpected race outcome");
    end
    $finish;
  end
endmodule : cancellation_resource_example
`default_nettype wire
```

**Why the correction works:** The surviving controller owns the permit across
the whole race. Neither child releases it. The controller waits for the isolated
race to finish cancelling its loser, then executes one release in normal control
flow. The subsequent acquisitions check availability and uniqueness. Stopping a
simulation worker does not withdraw an already accepted DUT transaction, undo a
hardware side effect, or restore a register mirror; those require an independently
specified completion/abort/reconciliation protocol.

**Technical basis:** Forum author `rswarbrick`'s
[reported reset-interrupted UVM register-access investigation][ref-reported-reset-interrupted-uvm-register-access-inves]
motivates explicit abort ownership; it is a reported environment case, not evidence
that every UVM release has the same defect. The pinned Accellera reference
implementation documents
process guards
and sequence kill/cleanup paths.
Its process-guard API is marked `@uvm-contrib`; do not present it as a universally
available IEEE 1800.2 requirement. The original semaphore witness does not execute
or qualify UVM.

---

<a id="sv-pit-150"></a>

### SV-PIT-150: Real-number stability does not establish finite-word-length settling

**Classification:** Recurring numerical-design failure; informative scenario.

**Symptom:** A feedback state remains at a nonzero value after the excitation is removed,
although the corresponding real-number recurrence is stable.

**Cause:** Quantization is inside the feedback loop. The implemented state transition is
nonlinear and can contain nonzero fixed points or cycles. Real-valued pole locations,
absence of overflow, and a small one-step error bound do not establish eventual zero.
This is distinct from moving a rounding boundary (SV-PIT-084) or inserting a register
into a recurrence (SV-PIT-123): the intended architecture can already exhibit the problem.

**Prevention:** Specify the permitted zero-input behavior, quantizer, initial-state domain,
coefficient encoding, and enable event. If exact finite settling is required, establish
it for the implemented transition relation. A deadband, truncation policy, fraction-saving
scheme, dither, or extra precision changes other numerical properties and needs its own
contract. None is a universal repair for arbitrary IIR structures.

**Detection:** Exercise the smallest positive and negative states, all reachable feedback
states where feasible, and long zero-input tails. For a finite state space, a decreasing
nonnegative rank is useful evidence; for a larger system, distinguish a bounded search
that finds no cycle from a proof that no admitted cycle exists.

**Examples.** Complete, original eight-bit zero-input decay blocks. Reset clears state;
`load_i` has priority over `advance_i`; a disabled advance holds state. The coefficient is
exactly `3/4`. This example's declared policy requires exact zero after finitely many
advance events. Both implementations widen the magnitude before taking the absolute
value, including the `-128` endpoint, and avoid arithmetic overflow. The incorrect block
rounds to nearest with ties away from zero. The correct block intentionally chooses
truncation toward zero to meet this example's settling policy.

**Counterexample.**

```systemverilog
`default_nettype none
module pit150_bad (
  input  logic              clk_i,
  input  logic              rst_ni,
  input  logic              load_i,
  input  logic              advance_i,
  input  logic signed [7:0] seed_i,
  output logic signed [7:0] state_o
);
  logic signed [7:0] state_q;
  logic signed [8:0] state_ext;
  logic        [8:0] magnitude;
  logic        [9:0] scaled_magnitude;
  logic        [7:0] next_magnitude;
  logic signed [8:0] next_state_ext;

  always_comb begin
    state_ext = $signed({state_q[7], state_q});
    magnitude = state_ext[8] ? $unsigned(-state_ext) : $unsigned(state_ext);
    // Nearest rounding, ties away from zero, can retain +/-1 or +/-2.
    scaled_magnitude = ({1'b0, magnitude} * 10'd3) + 10'd2;
    next_magnitude = scaled_magnitude[9:2];
    next_state_ext = state_ext[8] ? -$signed({1'b0, next_magnitude})
                                :  $signed({1'b0, next_magnitude});
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= '0;
    end else if (load_i) begin
      state_q <= seed_i;
    end else if (advance_i) begin
      state_q <= $signed(next_state_ext[7:0]);
    end
  end

  assign state_o = state_q;
endmodule
`default_nettype wire
```

**Why it is incorrect.** With seed `1`, the rounded magnitude is `(3 + 2) >> 2 = 1`;
seed `-1` similarly remains `-1`. At magnitude two the tie also retains two. The
real-number factor is less than one, but the implemented transition has nonzero fixed
points. This rounding mode is not inherently illegal; it violates the stated settling
requirement.

**Example.**

```systemverilog
`default_nettype none
module pit150_good (
  input  logic              clk_i,
  input  logic              rst_ni,
  input  logic              load_i,
  input  logic              advance_i,
  input  logic signed [7:0] seed_i,
  output logic signed [7:0] state_o
);
  logic signed [7:0] state_q;
  logic signed [8:0] state_ext;
  logic        [8:0] magnitude;
  logic        [9:0] scaled_magnitude;
  logic        [7:0] next_magnitude;
  logic signed [8:0] next_state_ext;

  always_comb begin
    state_ext = $signed({state_q[7], state_q});
    magnitude = state_ext[8] ? $unsigned(-state_ext) : $unsigned(state_ext);
    // For this finite-settling contract, truncate magnitude toward zero.
    scaled_magnitude = ({1'b0, magnitude} * 10'd3);
    next_magnitude = scaled_magnitude[9:2];
    next_state_ext = state_ext[8] ? -$signed({1'b0, next_magnitude})
                                :  $signed({1'b0, next_magnitude});
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= '0;
    end else if (load_i) begin
      state_q <= seed_i;
    end else if (advance_i) begin
      state_q <= $signed(next_state_ext[7:0]);
    end
  end

  assign state_o = state_q;
endmodule
`default_nettype wire
```

**Why the correction meets this contract.** For any admitted integer magnitude `m > 0`,
`floor(3*m/4) < m`; zero maps to zero. The widened sign restoration preserves that rank.
Therefore repeated advance events reach zero. A paused clock enable makes no progress
promise, and a new load starts a new trajectory. Truncation introduces a different bias
and distortion profile from nearest rounding; this pair does not prescribe truncation
for audio filters or general control loops.

**Recorded evidence:** The exact literal pair passes pyslang 12.2.0 without diagnostics.
The recorded Verilator `-O0` run checks all 256 seeds for 32 advance events and four hold
events per seed, using signed integer division as an independent oracle. All 255 nonzero
seeds expose the incorrect design's failure to settle. This is finite simulation plus the
stated rank argument, not a solver proof of an arbitrary filter.

**Primary basis:** [Mark Wickert, ECE 5650/4650, section 6.9][ref-mark-wickert-ece-5650-4650-section-6-9]
explains finite-register zero-input cycles; the Analog Devices EngineerZone FAQ
“My IIR filter is outputting a value even when the input goes to zero. Is this a bug?”
describes the practical idle-value/tone symptom. The authored [comp.dsp discussion,
December 2007](https://www.dsprelated.com/showthread/comp.dsp/88966-1.php) discusses
quantizer, distortion, and fraction-saving tradeoffs. This guide does not adopt the
thread's broad claim that one quantizer eliminates all possible IIR limit cycles.

**Related controls:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019),
[SV-ARC-022](sv-module-architecture.md#sv-arc-022), and
[SV-FV-016](test/sv-tests-formal.md#sv-fv-016).

---

<a id="sv-pit-151"></a>

### SV-PIT-151: Saturating a CIC integrator destroys the intended modular cancellation

**Classification:** Recurring arithmetic-contract failure; informative scenario.

**Symptom:** A decimator initially produces the correct DC output, then its result
collapses or changes after the integrator reaches a numeric endpoint.

**Cause:** A saturating integrator replaces arithmetic in a modular ring with clipping.
The later comb subtraction can cancel wraparound shared by consecutive accumulator
values; it cannot reconstruct increments that clipping discarded. A blanket instruction
to saturate every overflow changes this algorithm.

**Prevention:** State where wraparound is intentional, keep the required modular widths
and arithmetic consistent, and prove that the true observed result fits its decoded
output range. Treat internal register pruning, output conversion, multistage growth,
reset alignment, and interpolation separately. An IP core's saturating output option
does not imply that saturating an internal feedback integrator is correct.

**Detection:** Compare against an exact arithmetic oracle across repeated wraps, long
positive/negative DC runs, enable gaps, and reset during a partial group. Checking only
the first output after reset often misses the defect.

**Examples.** Complete, original first-order CIC decimators with rate four and differential
delay one. Each accepted signed four-bit sample lies in `[-8, 7]`. A result represents the
sum of four accepted samples and therefore lies in `[-32, 28]`, which fits six signed
bits. Integrator and previous-sample storage are both six bits. `sample_ce_i` is the
acceptance event, result-valid is a one-cycle strobe without backpressure, and reset
cancels an incomplete group. Both versions include the current accepted sample before
taking the comb difference; the only intentional arithmetic-policy difference is clipping
versus modulo-64 integrator state.

**Counterexample.**

```systemverilog
`default_nettype none
module pit151_bad (
  input  logic              clk_i,
  input  logic              rst_ni,
  input  logic              sample_ce_i,
  input  logic signed [3:0] sample_i,
  output logic              result_valid_o,
  output logic signed [5:0] result_o
);
  logic signed [5:0] integrator_q, integrator_d;
  logic signed [5:0] previous_q;
  logic signed [6:0] sum_ext, difference_ext;
  logic        [1:0] phase_idx_q;

  always_comb begin
    sum_ext = $signed({integrator_q[5], integrator_q})
            + $signed({{3{sample_i[3]}}, sample_i});
    // Clipping destroys the modular difference used by the comb.
    if (sum_ext > 7'sd31) begin
      integrator_d = 6'sd31;
    end else if (sum_ext < -7'sd32) begin
      integrator_d = -6'sd32;
    end else begin
      integrator_d = $signed(sum_ext[5:0]);
    end
    difference_ext = $signed({integrator_d[5], integrator_d})
                   - $signed({previous_q[5], previous_q});
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      integrator_q <= '0;
      previous_q <= '0;
      phase_idx_q <= '0;
      result_valid_o <= 1'b0;
      result_o <= '0;
    end else begin
      result_valid_o <= 1'b0;
      if (sample_ce_i) begin
        integrator_q <= integrator_d;
        phase_idx_q <= phase_idx_q + 2'd1;
        if (phase_idx_q == 2'd3) begin
          // Include the current accepted sample before taking the comb difference.
          previous_q <= integrator_d;
          result_o <= $signed(difference_ext[5:0]);
          result_valid_o <= 1'b1;
        end
      end
    end
  end
endmodule
`default_nettype wire
```

**Why it is incorrect.** For continuous input seven, the first output is 28. The next
four-sample block clips the integrator at 31, producing only `31 - 28 = 3`; later outputs
become zero. The input block sum remains 28. Clipping has erased information needed by
the comb, despite a sufficient output width.

**Example.**

```systemverilog
`default_nettype none
module pit151_good (
  input  logic              clk_i,
  input  logic              rst_ni,
  input  logic              sample_ce_i,
  input  logic signed [3:0] sample_i,
  output logic              result_valid_o,
  output logic signed [5:0] result_o
);
  logic signed [5:0] integrator_q, integrator_d;
  logic signed [5:0] previous_q;
  logic signed [6:0] sum_ext, difference_ext;
  logic        [1:0] phase_idx_q;

  always_comb begin
    sum_ext = $signed({integrator_q[5], integrator_q})
            + $signed({{3{sample_i[3]}}, sample_i});
    // Deliberate modulo-64 state; each four-sample true sum fits six bits.
    integrator_d = $signed(sum_ext[5:0]);
    difference_ext = $signed({integrator_d[5], integrator_d})
                   - $signed({previous_q[5], previous_q});
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      integrator_q <= '0;
      previous_q <= '0;
      phase_idx_q <= '0;
      result_valid_o <= 1'b0;
      result_o <= '0;
    end else begin
      result_valid_o <= 1'b0;
      if (sample_ce_i) begin
        integrator_q <= integrator_d;
        phase_idx_q <= phase_idx_q + 2'd1;
        if (phase_idx_q == 2'd3) begin
          // Include the current accepted sample before taking the comb difference.
          previous_q <= integrator_d;
          result_o <= $signed(difference_ext[5:0]);
          result_valid_o <= 1'b1;
        end
      end
    end
  end
endmodule
`default_nettype wire
```

**Why the correction meets this contract.** Let the mathematical cumulative sum be `S`.
The stored integrator is `S mod 64`. Subtracting its value from four accepted samples
earlier gives the new four-sample sum modulo 64. Because that true sum is in `[-32, 28]`,
its six-bit two's-complement decoding is exact. Internal wraparound is required behavior
here; it is not an unreviewed overflow. Other CIC orders, rates, pruning schemes, or
output formats need their own growth and quantization analysis.

**Recorded evidence:** Both exact literal units have zero pyslang diagnostics. The
recorded Verilator `-O0` stream checks all 65,536 ordered four-sample vectors, plus
positive/negative DC, enable gaps, and cancellation of a partial group. An independent
integer block-sum oracle checks 65,556 output events; the saturated negative control
mismatches on 45,919 of them. This enumerates all current four-sample values in one
recorded history, not all possible histories or arbitrary CIC parameter sets.

**Primary basis:** [Rick Lyons, A Beginner's Guide to CIC Filters, Register Word
Widths](https://www.dsprelated.com/showarticle/1337.php)
states the non-saturating two's-complement and register-width conditions. The cancellation
derivation and six-bit RTL pair above are original to this guide.

**Related controls:** [SV-RTL-019](sv-code-standard.md#sv-rtl-019),
[SV-ARC-022](sv-module-architecture.md#sv-arc-022), and
[SV-PIT-084](#sv-pit-084).

---

<a id="sv-pit-152"></a>

### SV-PIT-152: Rounding every interval discards fractional phase and accumulates drift

**Classification:** Recurring timing-generation failure; informative scenario.

**Symptom:** A periodic enable has a plausible individual spacing but the number of events
drifts from the required rational average rate over a longer interval.

**Cause:** An integer divider discards the fractional remainder at every period. This
repeated loss changes the mean rate. Correct unit suffixes and a correctly rounded
single timeout conversion do not preserve phase across a series of events.

**Prevention:** Specify whether the contract concerns mean rate, each interval's minimum
or maximum, phase origin, accumulated event count, and restart behavior. Preserve the
fractional remainder when the rate contract requires it. Keep the output as a synchronous
enable when that is the intended interface; a rate accumulator does not implement a
qualified generated clock, a 50% duty cycle, or a jitter-free physical waveform.

**Detection:** Compare the event count at every prefix against a closed-form reference,
including noninteger ratios, zero rate, full rate, and non-coprime ratios. Separately
check any permitted jitter or minimum spacing. A correct average does not discharge a
peripheral's pulse-width requirements.

**Examples.** Complete, original synchronous event generators with static dimensionless
ratio `RateNumerator / RateDenominator`. The legal range is
`1 <= RateDenominator <= 1024` and `0 <= RateNumerator <= RateDenominator`.
Reset sets phase and output to zero. At the end of the first `K` active clock edges,
the required number of asserted tick events is `floor(K * RateNumerator /
RateDenominator)`. A consumer samples the registered enable on its following clock
edge; this interface latency must be included in its own contract. Runtime rate changes
are outside this example. Numerator zero is guarded in both versions, so division by
zero is not the demonstrated failure.

**Counterexample.**

```systemverilog
`default_nettype none
module pit152_bad #(
  parameter int unsigned RateNumerator = 3,
  parameter int unsigned RateDenominator = 10
) (
  input  logic clk_i,
  input  logic rst_ni,
  output logic tick_o
);
  // Static contract: 1 <= denominator <= 1024, 0 <= numerator <= denominator.
  initial begin : check_parameters
    if ((RateDenominator < 1) || (RateDenominator > 1024) ||
        (RateNumerator > RateDenominator)) begin
      $fatal(1, "Unsupported rate ratio");
    end
  end

  localparam int unsigned PeriodCycles =
      (RateNumerator == 0) ? 1 : (RateDenominator / RateNumerator);
  localparam int unsigned CounterBits =
      (PeriodCycles <= 1) ? 1 : $clog2(PeriodCycles);
  logic [CounterBits-1:0] cycles_count_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      cycles_count_q <= '0;
      tick_o <= 1'b0;
    end else begin
      tick_o <= 1'b0;
      if (RateNumerator != 0) begin
        // Reusing the rounded period discards the fractional remainder forever.
        if (cycles_count_q == CounterBits'(PeriodCycles - 1)) begin
          cycles_count_q <= '0;
          tick_o <= 1'b1;
        end else begin
          cycles_count_q <= cycles_count_q + CounterBits'(1'b1);
        end
      end
    end
  end
endmodule
`default_nettype wire
```

**Why it is incorrect.** With a ratio of `3/10`, reloading a period of `10/3 = 3` emits
33 events in 100 active edges instead of the contracted 30. Rounding the period upward
would create a different persistent error; repeatedly discarding the fraction is the
underlying problem.

**Example.**

```systemverilog
`default_nettype none
module pit152_good #(
  parameter int unsigned RateNumerator = 3,
  parameter int unsigned RateDenominator = 10
) (
  input  logic clk_i,
  input  logic rst_ni,
  output logic tick_o
);
  // Static contract: 1 <= denominator <= 1024, 0 <= numerator <= denominator.
  initial begin : check_parameters
    if ((RateDenominator < 1) || (RateDenominator > 1024) ||
        (RateNumerator > RateDenominator)) begin
      $fatal(1, "Unsupported rate ratio");
    end
  end

  localparam int unsigned PhaseBits =
      (RateDenominator <= 1) ? 1 : $clog2(RateDenominator);
  logic [PhaseBits-1:0] phase_idx_q;
  logic [PhaseBits:0] phase_sum, phase_reduced;

  always_comb begin
    phase_sum = {1'b0, phase_idx_q} + (PhaseBits + 1)'(RateNumerator);
    phase_reduced = phase_sum - (PhaseBits + 1)'(RateDenominator);
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      phase_idx_q <= '0;
      tick_o <= 1'b0;
    end else if (phase_sum >= (PhaseBits + 1)'(RateDenominator)) begin
      phase_idx_q <= phase_reduced[PhaseBits-1:0];
      tick_o <= 1'b1;
    end else begin
      phase_idx_q <= phase_sum[PhaseBits-1:0];
      tick_o <= 1'b0;
    end
  end
endmodule
`default_nettype wire
```

**Why the correction meets this contract.** The phase remains in `[0, denominator-1]`.
After `K` edges, `K * numerator = event_count * denominator + phase`. Retaining the
remainder therefore gives the required prefix count. With the stated ratio bounds,
at most one event is due per edge and the widened sum fits. For a noninteger period,
adjacent event spacings generally alternate between integer cycle counts; there is
no claim of equal physical intervals. A consumer requiring an isolated pulse must also
restrict the maximum ratio, since full rate keeps `tick_o` asserted on consecutive edges.

**Recorded evidence:** The two exact literals pass pyslang without diagnostics. The
recorded Verilator `-O0` run checks every prefix through 4,096 edges for ratios `0/10`,
`1/10`, `3/10`, `5/12`, `7/7`, `9/10`, `10/10`, and `1/1`. The independent oracle uses
the closed-form event count. Three noninteger-period configurations expose the bad
divider. This does not qualify every legal parameter combination or a clock tree.

**Primary basis:** Microchip's [NCO operation][ref-nco-operation]
and [adder description][ref-adder-description]
describe repeated accumulation and discrete period variation that produces an average
frequency. The rational-denominator RTL and conservation argument here are original;
they do not reproduce that device's particular 20-bit implementation.

**Related controls:** [SV-RTL-051](sv-code-standard.md#sv-rtl-051),
[SV-ARC-022](sv-module-architecture.md#sv-arc-022), and
[SV-RTL-039](sv-code-standard.md#sv-rtl-039).

---

<a id="sv-pit-153"></a>

### SV-PIT-153: A failed writeback releases the last authoritative dirty copy

**Condition/symptom:** A completed store disappears after a dirty eviction or clean
operation encounters a downstream write error. An error indicator may be visible,
yet the only retained address/data has already been reused for another eviction.

**Cause:** The controller treats terminal transport completion as successful
transfer of data ownership. It clears a dirty indication, frees a writeback entry,
or permits replacement without assigning the failed data to a recovery owner. A
sticky error flag records an event; it does not preserve the data needed to resolve it.

**Prevention:** Apply [SV-ARC-018](sv-module-architecture.md#sv-arc-018),
[SV-ARC-014](sv-module-architecture.md#sv-arc-014), and
[SV-ARC-036](sv-module-architecture.md#sv-arc-036). Define who owns each dirty value
before issue, while the write is outstanding, and after success or failure. Retain
the authoritative copy or explicitly transfer it to a recovery/quarantine owner.
An alternative terminal-loss policy must be specified and observable; silent
replacement is not such a policy. A terminal error can leave some or all physical
effects uncertain. Retention does not establish rollback or make automatic retry
safe, especially for device memory or concurrent modifications.

**Detection:** Inject a terminal error after accepting a dirty write, then offer a
second dirty eviction. Check the retained address/data and ownership, not only an
alarm or response code. Also exercise stalled request acceptance, a successful
write, and successful reuse, so a controller that never releases anything cannot
pass. Test error recovery separately from ordinary reset.

**Context.** one quarantinable writeback entry. These complete modules own one
32-bit dirty word at a 16-bit byte address. `evict_valid_i && evict_ready_o` transfers
the last authoritative copy from an upstream owner into this entry; the upstream
owner may then reuse its storage. `write_valid_o && write_ready_i` issues one
combined address/data request. Exactly one known terminal response arrives on a
later cycle, after that request handshake. This is an abstract memory contract,
not an implementation of AXI's separate channels. A successful response means
that the lower subsystem has assumed responsibility for the data under the chosen
memory contract; neither acceptance alone nor an arbitrary bus acknowledgement
establishes that meaning.

On an error, the corrected profile enters a terminal quarantine: it issues no
retry, accepts no replacement, and exposes the retained word through the
`recovery_*` observation ports. Reading those ports does not transfer ownership.
An enclosing recovery controller must resolve or explicitly abandon the value
under the system's fault policy. This example implements that policy boundary,
not the recovery procedure. Reset is a cold initialization boundary that has
already quiesced old transactions and invalidated the associated architectural
context; resetting this entry alone during normal operation is not recovery.
Inputs are known values, and there are no competing writers or additional entries.

**Counterexample.**

```systemverilog
`default_nettype none
module dirty_writeback_owner_bad (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic evict_valid_i,
  output logic evict_ready_o,
  input  logic [15:0] evict_addr_i,
  input  logic [31:0] evict_data_i,
  output logic write_valid_o,
  input  logic write_ready_i,
  output logic [15:0] write_addr_o,
  output logic [31:0] write_data_o,
  input  logic response_valid_i,
  input  logic response_error_i,
  output logic recovery_valid_o,
  output logic [15:0] recovery_addr_o,
  output logic [31:0] recovery_data_o,
  output logic fault_o
);
  typedef enum logic [1:0] {Empty, Send, WaitResponse, Quarantine} state_t;
  state_t state_q;
  logic [15:0] addr_q;
  logic [31:0] data_q;

  assign evict_ready_o = rst_ni && (state_q == Empty);
  assign write_valid_o = rst_ni && (state_q == Send);
  assign write_addr_o = addr_q;
  assign write_data_o = data_q;
  assign recovery_valid_o = rst_ni && (state_q == Quarantine);
  assign recovery_addr_o = addr_q;
  assign recovery_data_o = data_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= Empty;
      addr_q <= '0;
      data_q <= '0;
      fault_o <= 1'b0;
    end else begin
      case (state_q)
        Empty: begin
          if (evict_valid_i) begin
            addr_q <= evict_addr_i;
            data_q <= evict_data_i;
            state_q <= Send;
          end
        end
        Send: begin
          if (write_ready_i) begin
            state_q <= WaitResponse;
          end
        end
        WaitResponse: begin
          if (response_valid_i) begin
            fault_o <= fault_o || response_error_i;
            state_q <= Empty;
          end
        end
        Quarantine: begin
          state_q <= Quarantine;
        end
        default: begin
          fault_o <= 1'b1;
          state_q <= Quarantine;
        end
      endcase
    end
  end
endmodule : dirty_writeback_owner_bad
`default_nettype wire
```

**Why it is incorrect.** Both successful and failed responses return the entry to
`Empty`. The error remains sticky, but the next eviction can overwrite the saved
word. No component is then responsible for the lost dirty value. This differs
from [SV-PIT-111](#sv-pit-111): the controller did wait for a terminal outcome; it
released data ownership on the failed outcome.

**Example.**

```systemverilog
`default_nettype none
module dirty_writeback_owner_good (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic evict_valid_i,
  output logic evict_ready_o,
  input  logic [15:0] evict_addr_i,
  input  logic [31:0] evict_data_i,
  output logic write_valid_o,
  input  logic write_ready_i,
  output logic [15:0] write_addr_o,
  output logic [31:0] write_data_o,
  input  logic response_valid_i,
  input  logic response_error_i,
  output logic recovery_valid_o,
  output logic [15:0] recovery_addr_o,
  output logic [31:0] recovery_data_o,
  output logic fault_o
);
  typedef enum logic [1:0] {Empty, Send, WaitResponse, Quarantine} state_t;
  state_t state_q;
  logic [15:0] addr_q;
  logic [31:0] data_q;

  assign evict_ready_o = rst_ni && (state_q == Empty);
  assign write_valid_o = rst_ni && (state_q == Send);
  assign write_addr_o = addr_q;
  assign write_data_o = data_q;
  assign recovery_valid_o = rst_ni && (state_q == Quarantine);
  assign recovery_addr_o = addr_q;
  assign recovery_data_o = data_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= Empty;
      addr_q <= '0;
      data_q <= '0;
      fault_o <= 1'b0;
    end else begin
      case (state_q)
        Empty: begin
          if (evict_valid_i) begin
            addr_q <= evict_addr_i;
            data_q <= evict_data_i;
            state_q <= Send;
          end
        end
        Send: begin
          if (write_ready_i) begin
            state_q <= WaitResponse;
          end
        end
        WaitResponse: begin
          if (response_valid_i) begin
            if (response_error_i) begin
              fault_o <= 1'b1;
              state_q <= Quarantine;
            end else begin
              state_q <= Empty;
            end
          end
        end
        Quarantine: begin
          state_q <= Quarantine;
        end
        default: begin
          fault_o <= 1'b1;
          state_q <= Quarantine;
        end
      endcase
    end
  end
endmodule : dirty_writeback_owner_good
`default_nettype wire
```

**Why the correction works.** A successful handoff releases the entry normally.
A failed handoff enters a distinct state that preserves address/data and blocks
both replacement and a speculative retry. The failure remains observable while
the recovery owner decides what to do. Quarantine deliberately stops progress for
this one-entry profile; it is not an unbounded-retry algorithm or a liveness proof.
A larger design must specify capacity, escalation, reset, and recovery handoff
without losing the same ownership obligation.

**Witness scope:** The independent directed witness compares the saved word with
the word admitted by the producer, stalls request acceptance, injects one terminal
error, and attempts replacement. The incorrect example overwrites the failed
value; the corrected example retains it. Separate successful transfers verify
release and reuse. This finite simulation does not execute the upstream cache,
model partial memory effects, qualify recovery firmware, or prove cache coherence.

**Technical basis:** A dirty line remains owned until the writeback response confirms the required effect.
Review flush acknowledgement, entry validity, dirty state and the memory response together. Retry and trap
behavior depend on the interface contract.

---

<a id="sv-pit-154"></a>

### SV-PIT-154: A hazard comparator covers less than the operation's footprint

**Condition/symptom:** A younger memory access proceeds while an older conflicting
maintenance operation remains pending. An access to the exact same word stalls,
but an access to another word affected by that same operation does not.

**Cause:** A hazard detector reuses the address granule of an ordinary load/store
for an operation that affects a larger set of bytes. Canonicalizing both addresses
to the same word is insufficient when one operation owns a complete block, row,
or other larger region. A similar omission occurs when a corrected comparison is
used in one queue but not in an insertion/bypass or another pending-owner path.

**Prevention:** Apply [SV-ARC-019](sv-module-architecture.md#sv-arc-019),
[SV-ARC-018](sv-module-architecture.md#sv-arc-018), and
[SV-ARC-043](sv-module-architecture.md#sv-arc-043). Define the address set affected
by each operation class and use the overlap relation required by the ordering
contract. Apply it wherever an older owner can reside, including a same-cycle
insertion path when that path participates in ordering. Retain ownership until
the operation's specified terminal event. Conservative over-stalling may be an
allowed implementation choice; it does not justify a missed overlap.

**Detection:** Cross operation kind, owner location, and address relationship:
same word, another word in the same block, neighboring block, and a different
high-address region with equal low bits. Check an ordinary operation separately
to detect an accidentally widened footprint. Use an independently enumerated
byte-set or interval oracle instead of copying the RTL slice comparison.

**Context.** three older owners and one candidate byte load. These complete
combinational modules use full 16-bit translated byte addresses. Kind `0` is an
aligned 8-byte store; kinds `1`, `2`, and `3` are respectively clean, flush, and
invalidate operations on the containing aligned 16-byte block. All four kind
encodings are legal in this restricted profile. A block operation may name any
byte within its block. The younger candidate is a one-byte load. An entry can
represent an insertion path, speculative queue, or committed queue; its valid
bit means it is older and still holds the ordering obligation. The caller supplies
all such owners and prevents the candidate load from committing while
`load_hazard_o` is asserted.

This profile uses a precise full-address comparison and fixed geometries. It
does not model virtual aliases, partial byte masks, load ranges spanning blocks,
associative queue arbitration, or a complete cache. A real design must calculate
overlap for both complete operation footprints and use the actual cache geometry.

**Counterexample.**

```systemverilog
`default_nettype none
module operation_footprint_hazard_bad (
  input  logic [2:0] older_valid_i,
  input  logic [15:0] older_addr_i [3],
  input  logic [1:0] older_kind_i [3],
  input  logic load_valid_i,
  input  logic [15:0] load_addr_i,
  output logic load_hazard_o
);
  // kind 0: aligned 8-byte store; kinds 1/2/3: 16-byte block operations.
  always_comb begin
    load_hazard_o = 1'b0;
    for (int unsigned entry_idx = 0; entry_idx < 3; entry_idx++) begin
      if (load_valid_i && older_valid_i[entry_idx]) begin
        load_hazard_o |= (load_addr_i[15:3] == older_addr_i[entry_idx][15:3]);
      end
    end
  end
endmodule : operation_footprint_hazard_bad
`default_nettype wire
```

**Why it is incorrect.** With a pending block operation naming `16'h1200`, a
load at `16'h1208` belongs to the affected block but compares unequal after an
8-byte word shift. The operation kind is ignored. No amount of checking same-word
hazards discovers this omitted second half of the block.

**Example.**

```systemverilog
`default_nettype none
module operation_footprint_hazard_good (
  input  logic [2:0] older_valid_i,
  input  logic [15:0] older_addr_i [3],
  input  logic [1:0] older_kind_i [3],
  input  logic load_valid_i,
  input  logic [15:0] load_addr_i,
  output logic load_hazard_o
);
  // kind 0: aligned 8-byte store; kinds 1/2/3: 16-byte block operations.
  function automatic logic conflicts (
    input logic [15:0] load_addr,
    input logic [15:0] older_addr,
    input logic [1:0] older_kind
  );
    if (older_kind == 2'b00) begin
      return load_addr[15:3] == older_addr[15:3];
    end
    return load_addr[15:4] == older_addr[15:4];
  endfunction : conflicts

  always_comb begin
    load_hazard_o = 1'b0;
    for (int unsigned entry_idx = 0; entry_idx < 3; entry_idx++) begin
      if (load_valid_i && older_valid_i[entry_idx]) begin
        load_hazard_o |= conflicts(load_addr_i, older_addr_i[entry_idx],
                                   older_kind_i[entry_idx]);
      end
    end
  end
endmodule : operation_footprint_hazard_good
`default_nettype wire
```

**Why the correction works.** Each pending owner selects the granule associated
with its operation. All three owner locations use the same relation. The ordinary
store covers its eight bytes; block operations cover sixteen. This is the
operation-dependent extension of the same-granule address check in
[SV-PIT-090](#sv-pit-090), not a requirement to replace every hazard detector with
a cache-line comparison.

**Witness scope:** A byte-set oracle independently enumerates all affected bytes.
The finite campaign covers 98,304 vectors over a 256-byte window, four operation
kinds, and three owner locations. The incorrect comparator misses 2,304 of those
overlaps; the corrected comparator matches every vector. Seven additional vectors
exercise multiple owners, an unaligned block address, high-address identity, the
top address, and validity gating. This is finite simulation of the stated profile,
not a proof for every geometry, an upstream regression run, or a claim of ISA
compliance.

**Technical basis:** A word-address comparison can miss an overlapping cache-block operation. Apply
operation-aware matching to committed, speculative and incoming entries. The [RISC-V CMO extension version
1.0.0, 20240411 specification snapshot][ref-risc-v-cmo-extension-version-1-0-0-20240411-specific], sections
18.3.1–18.3.2 and 18.4.1.1, defines cache-block scope and the ordering of a later overlapping load after
invalidate, clean, or flush. The full-address, single-byte-load pair above is original and does not
reproduce the upstream page-offset optimization or establish its complete integration contract.

---

<a id="sv-pit-155"></a>

### SV-PIT-155: Asynchronous assertion abort erases a synchronous cancellation obligation

**Failure mode.** A checker cancels an in-flight obligation as soon as reset
changes, although the interface cancels work only when a clock edge samples
reset active. A reset pulse entirely between edges can therefore erase the
checker attempt without cancelling the DUT's obligation. The next missing
completion can escape detection.

**Required practice.** Match the property's abort event to the specified
cancellation event. Ordinary `disable iff` observes an unsampled, asynchronous
disable condition. For a cancellation contract defined by the assertion clock's
reset sample, use a qualified sampled condition or an explicitly clocked
obligation observer. An interface with a genuinely asynchronous cancellation
contract still needs asynchronous abort. Verify both a pulse between samples and
a reset that is sampled active; the reset wire's name does not establish its
semantics. See [SV-VER-015](sv-compliance.md#sv-ver-015) and
[SV-FV-011](test/sv-tests-formal.md#sv-fv-011).

**Example context.** Complete checker alternatives for one isolated accepted
operation. Unless a rising edge samples `rst_ni == 0`, an operation accepted at
one rising edge requires `completed_i` at the next rising edge. A low reset
pulse wholly between those edges is permitted and does not cancel the work.
All sampled control signals are known. Transaction identity and overlapping
operation ownership are separate obligations.

**Counterexample.**

```systemverilog
`default_nettype none
module synchronous_cancel_checker_incorrect (
  input logic clk_i,
  input logic rst_ni,
  input logic accepted_i,
  input logic completed_i
);
  // The interface cancels work only when reset is sampled low at a clock edge.
  ap_completion: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    accepted_i |=> completed_i
  );
endmodule
`default_nettype wire
```

**Why this is incorrect:** An unsampled reset pulse can abort the attempt between
the acceptance and completion edges. This admits a different cancellation event
from the one specified for the interface.

**Example.**

```systemverilog
`default_nettype none
module synchronous_cancel_checker_correct (
  input logic clk_i,
  input logic rst_ni,
  input logic accepted_i,
  input logic completed_i
);
  // Abort only when the assertion clock samples reset active.
  ap_completion: assert property (
    @(posedge clk_i) disable iff ($sampled(!rst_ni))
    accepted_i |=> completed_i
  );
endmodule
`default_nettype wire
```

**Why this is correct:** The disable decision uses the same reset sample as the
stated synchronous contract. The between-edge pulse does not excuse a missing
next-edge completion. A reset sampled active still cancels the outstanding
attempt. This does not initialize or clear sampled-value history.

**Technical basis:** [Ben Cohen's June 2025 explanation][ref-ben-cohen-s-june-2025-explanation]
and the [Doulos September 2024 SVA webinar Q&A][ref-doulos-september-2024-sva-webinar-q-a]
describe asynchronous unsampled disabling and the sampled reset alternative.
The one-cycle cancellation contract and examples here are original adaptations.

**Verification scope.** The retained local Verilator profile accepts both exact
modules. Its corrected checker distinguishes the four directed traces, but its
ordinary `disable iff` implementation does not cancel the between-edge pulse
attempt in this reproducer. That result is a qualification limitation, not
evidence that the two source expressions have identical standard semantics.
Separate procedural observers pass five directed cancellation cases; they do
not establish concurrent-SVA equivalence or repair that frontend behavior.

---

<a id="sv-pit-156"></a>

### SV-PIT-156: A watched-index assumption is mistaken for global input legality

**Failure mode.** A harness constrains only the lane selected by an arbitrary
symbolic index, then treats every lane as a legal input. Other lanes remain
unconstrained. The solver can return a counterexample that violates the
intended environment contract even when the datapath preserves legal inputs.

**Required practice.** State whether a constraint applies to one selected item
or to every item in the input domain. For a finite domain, generate the required
input assumptions for every item. A stable `anyconst` selector preserves identity
over time; it does not turn an indexed assumption into a universal input
constraint. Symbolic-index reasoning remains useful when its assumptions and
obligations have the matching scope. Yosys `allconst`/`allseq` have different,
tool-specific quantifier semantics that require separate backend qualification.
See [SV-FV-012](test/sv-tests-formal.md#sv-fv-012).

**Detection.** Review which input items each generated assumption constrains.
Inspect counterexample inputs against the complete environment contract before
classifying an output-assertion failure as a datapath defect.

**Example context.** Complete Yosys formal harness alternatives. Two independent
five-bit input codewords contain one even-parity bit and four data bits. The
specified environment supplies valid parity on both lanes; the combinational
datapath rotates the four data bits without changing the parity bit. The proof
checks parity preservation on both outputs. These input-only assumptions apply
to this valid-codeword contract; they do not verify behavior for corrupted
input codewords. The example uses two-state combinational formal semantics.

**Counterexample.**

```systemverilog
`default_nettype none
module lane_parity_harness_incorrect (
  input  logic [4:0] lane0_i,
  input  logic [4:0] lane1_i,
  output logic [4:0] lane0_o,
  output logic [4:0] lane1_o
);
  // Each input lane is an even-parity codeword: {parity, data[3:0]}.
  // This data-bit rotation preserves parity on each independent lane.
  assign lane0_o = {lane0_i[4], lane0_i[2:0], lane0_i[3]};
  assign lane1_o = {lane1_i[4], lane1_i[2:0], lane1_i[3]};

  (* anyconst *) logic watched_lane;
  logic [1:0] input_legal;
  assign input_legal = {~^lane1_i, ~^lane0_i};

  always_comb begin
    // This constrains one chosen lane; the other lane remains unconstrained.
    assume (input_legal[watched_lane]);
    assert (~^lane0_o);
    assert (~^lane1_o);
  end
endmodule
`default_nettype wire
```

**Why this is incorrect:** The solver may choose `watched_lane == 0`, legal
`lane0_i == 5'b00000`, and illegal `lane1_i == 5'b10000`. The assumption holds,
but the second output has odd parity. This is an underconstrained-environment
counterexample, not a discovered corruption in the rotation and not an
unsound successful proof.

**Example.**

```systemverilog
`default_nettype none
module lane_parity_harness_correct (
  input  logic [4:0] lane0_i,
  input  logic [4:0] lane1_i,
  output logic [4:0] lane0_o,
  output logic [4:0] lane1_o
);
  // The proof contract requires valid even parity on every input lane.
  assign lane0_o = {lane0_i[4], lane0_i[2:0], lane0_i[3]};
  assign lane1_o = {lane1_i[4], lane1_i[2:0], lane1_i[3]};

  logic [1:0] input_legal;
  assign input_legal = {~^lane1_i, ~^lane0_i};

  for (genvar lane_idx = 0; lane_idx < 2; lane_idx++) begin : gen_lane_contract
    always_comb assume (input_legal[lane_idx]);
  end

  always_comb begin
    assert (~^lane0_o);
    assert (~^lane1_o);
  end
endmodule
`default_nettype wire
```

**Why this is correct:** The two generated assumptions describe the specified
legal environment for both lanes. Output parity remains asserted, rather than
being assumed. Every legal codeword pair remains admissible.

**Technical basis:** The [SBY symbolic-value documentation][ref-sby-symbolic-value-documentation]
distinguishes arbitrary selected values from universally quantified assumption
values. The [Yosys 0.70 formal extensions][ref-yosys-0-70-formal-extensions]
state the existential/universal distinction explicitly. The two-lane example
is an original application of those semantics.

**Verification scope.** Yosys 0.71 SAT, with `chformal -lower` and
`sat -set-assumes -prove-asserts`, returns the concrete counterexample above for
the incorrect harness and no counterexample for the corrected combinational
harness. The successful result covers all two-state input assignments satisfying
both lane assumptions. It establishes neither temporal behavior nor
four-state behavior, and it does not qualify an `allconst`/`allseq` backend.

---

<a id="sv-pit-157"></a>

### SV-PIT-157: A valid data codeword comes from the wrong memory location

**Symptom:** a protected read returns the contents of a different location without
an integrity error. Ordinary bit-corruption tests pass because each stored data
word still has a valid protection code.

**Cause:** the address was checked before an adapter or memory-selection boundary,
but a later fault changes the selected location. Data-only parity or ECC establishes
membership in its code, not association with the requested address. Recomputing a
check from the already corrupted selection does not restore the original identity.

**Prevention:** map the protected fields and fault sites across each conversion.
Preserve independent request identity through the point of use and protect its
association with the returned data. Depending on the assessed fault model, use a
qualified address-bound code, independently protected address paths, or another
reviewed end-to-end mechanism. Define the error response before consuming data.
The protection of writes, byte enables, aliases, and decoder faults needs separate
coverage; protecting a read example does not establish those properties.

**Detection:** inject at the location-selection branch after upstream address
checking. Verify both that the wrong location is reached and that its contents
cannot be consumed as the requested result. Also test correct accesses and inactive
requests so that a permanently blocked interface cannot masquerade as protection.

**Context.** complete two-row combinational read models. Inputs are known binary
values. The fault model changes only the final row-select bit; `requested_row_i`
is the trusted retained request identity and remains unaffected. Data, stored
parity, and the checker remain intact. `row_select_fault_i` is a teaching injection
control, not a proposed production interface. A valid request produces a valid
response in the same combinational interval; the consumer accepts data only when
the response is valid and its error flag is clear. An error still completes the
response and carries zero data. The examples have no queue, clock, reset, or stall
state. A real pipelined adapter must retain the independent identity with its
transaction. Parity including one address bit is sufficient only for this declared
two-row, single-select-bit fault. It is not an authentication scheme or a general
memory-integrity design.

**Counterexample.**

```systemverilog
`default_nettype none
module pit157_bad (
  input  logic request_valid_i,
  input  logic requested_row_i,
  input  logic row_select_fault_i,
  output logic response_valid_o,
  output logic response_error_o,
  output logic [7:0] response_data_o
);
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic [7:0] Row0Data = 8'h35;
  localparam logic [7:0] Row1Data = 8'hc7;
  localparam logic [8:0] Row0Code = {^Row0Data, Row0Data};
  localparam logic [8:0] Row1Code = {^Row1Data, Row1Data};
  logic selected_row;
  logic [8:0] selected_code;
  logic integrity_error;

  assign selected_row = requested_row_i ^ row_select_fault_i;
  assign selected_code = selected_row ? Row1Code : Row0Code;
  assign integrity_error = ^selected_code;
  assign response_valid_o = request_valid_i;
  assign response_error_o = request_valid_i && integrity_error;
  assign response_data_o = (request_valid_i && !integrity_error) ?
                           selected_code[7:0] : 8'h00;
endmodule : pit157_bad
`default_nettype wire
```

**Why it is incorrect.** A request for row zero with an injected selection fault
reads row one's intact codeword. Its data parity is valid, so the response releases
`8'hc7` as though it came from the requested row.

**Example.**

```systemverilog
`default_nettype none
module pit157_good (
  input  logic request_valid_i,
  input  logic requested_row_i,
  input  logic row_select_fault_i,
  output logic response_valid_o,
  output logic response_error_o,
  output logic [7:0] response_data_o
);
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic [7:0] Row0Data = 8'h35;
  localparam logic [7:0] Row1Data = 8'hc7;
  localparam logic [8:0] Row0Code = {^{1'b0, Row0Data}, Row0Data};
  localparam logic [8:0] Row1Code = {^{1'b1, Row1Data}, Row1Data};
  logic selected_row;
  logic [8:0] selected_code;
  logic integrity_error;

  assign selected_row = requested_row_i ^ row_select_fault_i;
  assign selected_code = selected_row ? Row1Code : Row0Code;
  // Compare against the retained request identity, not the selected row.
  assign integrity_error = ^{requested_row_i, selected_code};
  assign response_valid_o = request_valid_i;
  assign response_error_o = request_valid_i && integrity_error;
  assign response_data_o = (request_valid_i && !integrity_error) ?
                           selected_code[7:0] : 8'h00;
endmodule : pit157_good
`default_nettype wire
```

**Why it is correct within this fault model.** The stored parity covers the actual
row identity. Checking it against the independent requested identity makes either
single row-select inversion inconsistent. The response reports the fault and does
not release the wrong data. A coordinated corruption of both identities, an even
number of parity contributions, or a fault in the checker is outside this model.

**Evidence and scope:** the finite witness exhausts all eight combinations of
request-valid, requested row, and selection fault. It observes two wrong-row reads
in the incorrect unit, rejects both in the corrected unit, and checks ordinary and
inactive accesses. Passing this binary simulation does not establish physical
independence, a memory macro's fault coverage, four-state safety, or an unbounded
integrity claim.

**Related controls:** [SV-SEC-005](sv-compliance.md#sv-sec-005),
[SV-SEC-019](sv-compliance.md#sv-sec-019), and
[SV-SEC-020](sv-compliance.md#sv-sec-020).

**Technical basis:** OpenTitan documents redundant address handling beyond a bus
integrity check in [ROM_CTRL.CTRL.REDUN](https://opentitan.org/book/hw/ip/rom_ctrl/doc/interfaces.html).
Its pinned ROM controller
uses separate address paths with address-dependent scrambling. The reduced parity
example here is original; it does not reproduce that implementation or claim its
fault coverage.

---

<a id="sv-pit-158"></a>

### SV-PIT-158: Shared replacement state leaks across partitioned tag stores

**Symptom:** a domain's later hit or miss depends on private activity in another
domain even though each domain reads and writes only its own data and tags.

**Cause:** a shared replacement cursor, recency tree, or adaptive policy state
changes which entry the observer's next fill evicts. Ownership checks protect
stored values while this policy metadata carries activity across the boundary.

**Prevention:** include victim selection and replacement-state updates in the
isolation contract. Partition or otherwise qualify them so that another domain's
private activity cannot affect the declared public observations. Treat shared
coherence, prefetch, occupancy, scheduling, and reallocation state as additional
review subjects. Cache capacity partitioning alone is not evidence of security
isolation, and a local replacement fix does not close every timing channel.

**Detection:** compare histories with identical public requests and different
private activity. Prime the public partition, vary private accesses, force a public
eviction, then probe which public entry remains. Merely checking that a private
access never writes a public tag misses this mechanism.

**Context.** complete two-domain, two-way tag-store witnesses. Domain zero is
private and domain one is public. Trusted routing supplies `fill_domain_i`; every
`fill_valid_i` event accepts one fill, whose tag is absent from that domain. A
separate controller is responsible for miss detection and request arbitration.
`public_hit_o` is the only modeled observation and is combinationally determined
by domain one's tags. Private fill activity is not itself an authorized public
observation. The code models round-robin replacement and valid/tag storage only;
there is no cache data array, coherence, refill latency, or shared-port timing
model. A reset invalidates both banks and resets their replacement state.

**Counterexample.**

```systemverilog
`default_nettype none
module pit158_bad (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic fill_valid_i,
  input  logic fill_domain_i,
  input  logic [3:0] fill_tag_i,
  input  logic [3:0] public_probe_tag_i,
  output logic public_hit_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [1:0][1:0][3:0] tags_q;
  logic [1:0][1:0] valid_q;
  logic next_victim_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      tags_q <= '0;
      valid_q <= '0;
      next_victim_q <= 1'b0;
    end else if (fill_valid_i) begin
      tags_q[fill_domain_i][next_victim_q] <= fill_tag_i;
      valid_q[fill_domain_i][next_victim_q] <= 1'b1;
      // Each domain owns its tags, but either domain changes this cursor.
      next_victim_q <= ~next_victim_q;
    end
  end

  assign public_hit_o =
      (valid_q[1][0] && tags_q[1][0] == public_probe_tag_i) ||
      (valid_q[1][1] && tags_q[1][1] == public_probe_tag_i);
endmodule : pit158_bad
`default_nettype wire
```

**Why it is incorrect.** Public fills of tags `2` and `7` leave the shared cursor
at zero. One intervening private fill flips it. A later public fill of tag `c`
therefore evicts tag `7` instead of tag `2`. Probing public tag `2` reveals whether
that private activity occurred, without reading a private tag or data word.

**Example.**

```systemverilog
`default_nettype none
module pit158_good (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic fill_valid_i,
  input  logic fill_domain_i,
  input  logic [3:0] fill_tag_i,
  input  logic [3:0] public_probe_tag_i,
  output logic public_hit_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [1:0][1:0][3:0] tags_q;
  logic [1:0][1:0] valid_q;
  logic [1:0] next_victim_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      tags_q <= '0;
      valid_q <= '0;
      next_victim_q <= '0;
    end else if (fill_valid_i) begin
      tags_q[fill_domain_i][next_victim_q[fill_domain_i]] <= fill_tag_i;
      valid_q[fill_domain_i][next_victim_q[fill_domain_i]] <= 1'b1;
      next_victim_q[fill_domain_i] <= ~next_victim_q[fill_domain_i];
    end
  end

  assign public_hit_o =
      (valid_q[1][0] && tags_q[1][0] == public_probe_tag_i) ||
      (valid_q[1][1] && tags_q[1][1] == public_probe_tag_i);
endmodule : pit158_good
`default_nettype wire
```

**Why it is correct within this model.** Each fill changes only its domain's
replacement cursor and tag bank. With the same public fill sequence, domain one's
remaining tags are independent of private fills. This statement concerns the
modeled hit observation; it does not establish isolation of arbitration latency,
shared resource occupancy, physical power, or a production cache hierarchy.

**Evidence and scope:** the witness holds the public timing schedule fixed while
varying zero through seven private fills. The incorrect design exposes their
parity through its next public eviction; the corrected design does not. A second
finite check runs all 256 eight-fill domain schedules, with distinct fill tags,
and probes all 16 tags after each event against an independent model of the latest
two public fills. Together these checks perform 32,776 public probes. This is
finite simulation of the stated two-by-two model, not an unbounded proof of cache
noninterference or of an arbitrary replacement policy.

**Related controls:** [SV-SEC-017](sv-compliance.md#sv-sec-017),
[SV-SEC-023](sv-compliance.md#sv-sec-023), and
[SV-FV-017](test/sv-tests-formal.md#sv-fv-017).

**Technical basis:** the primary [DAWG paper](https://commit.csail.mit.edu/papers/2018/kiriansky-micro18-dawg.pdf)
explains a replacement-metadata channel in way-partitioned caches (Section II-B2),
the required metadata isolation (III-E), and the resulting isolation scope and
limitations (V-A/V-C). Its authors' [NVIDIA Research publication page][ref-nvidia-research-publication-page]
identifies the research, rather than a company coding mandate. The round-robin
witness is original and is not a reproduction of DAWG's Tree-PLRU mechanism.

---

<a id="sv-pit-159"></a>

### SV-PIT-159: Recovery or debug mode is omitted from the key-derivation context

**Symptom:** a permitted debug or recovery configuration requests the same derived
key domain as production, despite a policy requiring those domains to be distinct.

**Cause:** access authorization is checked, but the deterministic derivation input
omits the active lifecycle, debug mode, or defense-bypass state. With the same root
key and the same other derivation inputs, that omission leaves the same key
derivation request. A caller-supplied label claiming "production" is not evidence
of the active device configuration.

**Prevention:** specify which operating configurations may share a key domain and
which require separation. Bind the required authoritative state, purpose, and
format/version into an unambiguous derivation input. Fixed-width fields avoid
concatenation ambiguity. Validate and capture the active state at derivation
acceptance, preserve it through the operation, and define invalidation or clearing
of prior keys when policy changes. Context binding complements authorization; it
does not authorize debug access or remove an already exposed production key.

**Detection:** hold the root-key selection, purpose, and other derivation inputs
fixed while varying each state field that must separate domains. Check the exact
context presented to the real KDF, including its association with a stalled
request. Check invalid state and mode-transition handling in the integrating
controller. Do not equate a distinct serialized input with cryptographic proof
about the KDF's outputs.

**Context.** complete combinational derivation-context encoders. The fields
named `trusted_*` come from the authoritative, validated controller, not from the
requester. The caller issues a KDF operation only when that controller authorizes
it, and captures the whole context atomically with the operation. This reduced
encoder has no handshake or key storage. Its policy requires distinct contexts
for distinct lifecycle/debug/bypass tuples at a fixed purpose. The 64-bit format
is 32-bit format tag, 16-bit purpose, 4-bit lifecycle, 1-bit debug enable, 8-bit
bypass vector, and 3 reserved zero bits, in declaration order. The format tag is
a public domain label, not a secret or authentication token. These fields are one
part of a full derivation message; root key selection, device measurements, and
the approved KDF are outside this example. No cryptographic algorithm is replaced
by XOR, parity, a checksum, or the context encoder.

**Counterexample.**

```systemverilog
`default_nettype none
module pit159_bad (
  input  logic [15:0] purpose_i,
  input  logic [3:0] trusted_lifecycle_i,
  input  logic trusted_debug_enabled_i,
  input  logic [7:0] trusted_defense_bypass_i,
  output logic [63:0] derivation_context_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef struct packed {
    logic [31:0] format_tag;
    logic [15:0] purpose;
    logic [3:0] lifecycle;
    logic debug_enabled;
    logic [7:0] defense_bypass;
    logic [2:0] reserved;
  } key_context_t;
  key_context_t context_value;

  always_comb begin
    context_value = '0;
    context_value.format_tag = 32'h4b44_4631;
    context_value.purpose = purpose_i;
    // Debug/recovery access is authorized elsewhere, but its mode is omitted.
    derivation_context_o = context_value;
  end
endmodule : pit159_bad
`default_nettype wire
```

**Why it is incorrect.** The trusted state ports do not contribute to the message.
At a fixed purpose, production and a configuration with debugging or a bypass
enabled serialize identically, so the required pre-KDF domain separation is absent.

**Example.**

```systemverilog
`default_nettype none
module pit159_good (
  input  logic [15:0] purpose_i,
  input  logic [3:0] trusted_lifecycle_i,
  input  logic trusted_debug_enabled_i,
  input  logic [7:0] trusted_defense_bypass_i,
  output logic [63:0] derivation_context_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef struct packed {
    logic [31:0] format_tag;
    logic [15:0] purpose;
    logic [3:0] lifecycle;
    logic debug_enabled;
    logic [7:0] defense_bypass;
    logic [2:0] reserved;
  } key_context_t;
  key_context_t context_value;

  always_comb begin
    context_value = '0;
    context_value.format_tag = 32'h4b44_4631;
    context_value.purpose = purpose_i;
    context_value.lifecycle = trusted_lifecycle_i;
    context_value.debug_enabled = trusted_debug_enabled_i;
    context_value.defense_bypass = trusted_defense_bypass_i;
    derivation_context_o = context_value;
  end
endmodule : pit159_good
`default_nettype wire
```

**Why it is correct within this scope.** The declared fixed-width serialization
retains each required state field. Distinct binary state tuples produce distinct
contexts before the KDF. The real system still needs an approved derivation
construction, protected state provenance, correct key lifetime, authorization,
and implementation evidence; a different input is not a mathematical guarantee
that finite-length derived keys can never collide.

**Evidence and scope:** the witness enumerates all 8,192 binary lifecycle/debug/
bypass tuples for each of two purposes, checks the exact lifecycle, debug, and
bypass field positions as well as format, purpose, and reserved bits, and finds
no duplicate corrected encoding within either purpose. It observes that every
state change is erased by the incorrect encoder. This tests 16,384 serialized
contexts. It neither declares every binary lifecycle code legal nor tests the
external controller's authorization, atomic capture, four-state handling, key
transition policy, or a KDF's cryptographic strength.

**Related controls:** [SV-SEC-005](sv-compliance.md#sv-sec-005),
[SV-SEC-009](sv-compliance.md#sv-sec-009),
[SV-SEC-012](sv-compliance.md#sv-sec-012), and
[SV-SEC-024](sv-compliance.md#sv-sec-024).

**Technical basis:** OpenTitan's [Identities and Root Keys][ref-identities-and-root-keys]
binds lifecycle and debug state into CreatorRootKey derivation and requires
injective input concatenation. Its [secure hardware recommendations][ref-secure-hardware-recommendations],
Recommendation 4.4, also consider operating modes and defense-bypass settings.
The pinned identity specification
records the reviewed source. The encoder and its format here are original teaching
artifacts, not OpenTitan's KDF message format.

---

<a id="sv-pit-160"></a>

### SV-PIT-160: A free-list snapshot loses a resource freed and reallocated after the checkpoint

**Condition/symptom:** Recovery cancels speculative work, but the allocator does
not regain all resources held by that work. Repeated recovery can reduce usable
capacity even though every release is legitimate and each local update is counted.

**Cause:** The recovery algorithm combines availability at the checkpoint with
availability at recovery. Those endpoint values cannot distinguish a resource
that remained owned throughout from one whose older owner released it before a
younger owner acquired it. The latter ownership must be undone.

**Prevention:** Apply [SV-ARC-015](sv-module-architecture.md#sv-arc-015) and the
ownership accounting of [SV-ARC-038](sv-module-architecture.md#sv-arc-038).
Choose recovery metadata that records the ownership changes needing reversal.
Check releases and reuse between the checkpoint and its resolution, not only
resources that were free when the checkpoint was taken. Distinguish resolution
of a checkpoint from retirement or release of each resource owner.

**Detection:** Allocate a resource before a checkpoint, release that older
ownership while the checkpoint remains active, allocate the same resource to
younger work, then abort. Independently classify every resource by its current
owner and require the aborted younger ownership to become free. Include surviving
older owners, simultaneous allocation/release, a stalled allocation to a busy
resource, successful checkpoint resolution, and repeated checkpoints.

**Context.** one checkpoint and four resource identities. The complete modules
manage IDs zero through three; these are generic resources, not architectural
register numbers. An allocation is accepted on `allocate_valid_i &&
allocate_ready_o`. A release is a one-cycle event supplied only for a currently
owned resource that predates the active checkpoint. Younger owners cannot release
or commit individually while that checkpoint remains unresolved. There are no
duplicate releases or stale return messages in this profile.

`checkpoint_i` occurs only while no checkpoint is active. `commit_i` or `abort_i`
occurs only while one is active. These three boundary events are mutually
exclusive and cannot coincide with allocation or release. Commit keeps the current
owners and removes their speculative classification; it does not free them.
Abort frees all owners allocated after the checkpoint and preserves older owners
that have not been released. The caller establishes that cancelled users can no
longer access any resource before it is reused; this allocator does not stop
external writers.

Allocation and an older release may coincide on ordinary cycles. Readiness uses
the pre-edge free set: releasing a busy ID does not permit its allocation on that
same edge. Synchronous active-low reset cancels every local owner under a
coordinated system reset and restores all four resources to free. Qualified inputs
are known. Nested checkpoints, individual younger retirement, partial aborts,
and generation-tag validation require additional ownership logic.

**Counterexample.**

```systemverilog
`default_nettype none
module checkpoint_free_list_bad (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic checkpoint_i,
  input  logic commit_i,
  input  logic abort_i,
  input  logic allocate_valid_i,
  input  logic [1:0] allocate_index_i,
  output logic allocate_ready_o,
  input  logic release_valid_i,
  input  logic [1:0] release_index_i,
  output logic [3:0] free_o,
  output logic checkpoint_active_o
);
  logic [3:0] free_q, free_d, saved_free_q;
  logic active_q;
  logic boundary_event, allocate_fire;

  assign boundary_event = checkpoint_i || commit_i || abort_i;
  assign allocate_ready_o = rst_ni && !boundary_event
                          && free_q[allocate_index_i];
  assign allocate_fire = allocate_valid_i && allocate_ready_o;
  assign free_o = free_q;
  assign checkpoint_active_o = rst_ni && active_q;

  always_comb begin
    free_d = free_q;
    if (!boundary_event) begin
      if (release_valid_i) free_d[release_index_i] = 1'b1;
      if (allocate_fire) free_d[allocate_index_i] = 1'b0;
    end
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      free_q <= 4'b1111;
      saved_free_q <= '0;
      active_q <= 1'b0;
    end else if (checkpoint_i) begin
      saved_free_q <= free_q;
      active_q <= 1'b1;
    end else if (abort_i) begin
      // Both snapshots forget a release followed by a new allocation.
      free_q <= free_q | saved_free_q;
      active_q <= 1'b0;
    end else if (commit_i) begin
      active_q <= 1'b0;
    end else begin
      free_q <= free_d;
    end
  end
endmodule : checkpoint_free_list_bad
`default_nettype wire
```

**Why it is incorrect.** Allocate ID zero, take a checkpoint, release ID zero,
and allocate it again before aborting. Both `saved_free_q` and the current
`free_q` mark ID zero busy, so their union leaves it busy after its younger owner
has been cancelled. This failure requires neither an invalid release nor a
simultaneous-update bug. The information was lost by the choice of checkpoint
metadata.

**Example.**

```systemverilog
`default_nettype none
module checkpoint_free_list_good (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic checkpoint_i,
  input  logic commit_i,
  input  logic abort_i,
  input  logic allocate_valid_i,
  input  logic [1:0] allocate_index_i,
  output logic allocate_ready_o,
  input  logic release_valid_i,
  input  logic [1:0] release_index_i,
  output logic [3:0] free_o,
  output logic checkpoint_active_o
);
  logic [3:0] free_q, free_d, allocated_after_q;
  logic active_q;
  logic boundary_event, allocate_fire;

  assign boundary_event = checkpoint_i || commit_i || abort_i;
  assign allocate_ready_o = rst_ni && !boundary_event
                          && free_q[allocate_index_i];
  assign allocate_fire = allocate_valid_i && allocate_ready_o;
  assign free_o = free_q;
  assign checkpoint_active_o = rst_ni && active_q;

  always_comb begin
    free_d = free_q;
    if (!boundary_event) begin
      if (release_valid_i) free_d[release_index_i] = 1'b1;
      if (allocate_fire) free_d[allocate_index_i] = 1'b0;
    end
  end

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      free_q <= 4'b1111;
      allocated_after_q <= '0;
      active_q <= 1'b0;
    end else if (checkpoint_i) begin
      allocated_after_q <= '0;
      active_q <= 1'b1;
    end else if (abort_i) begin
      free_q <= free_q | allocated_after_q;
      allocated_after_q <= '0;
      active_q <= 1'b0;
    end else if (commit_i) begin
      allocated_after_q <= '0;
      active_q <= 1'b0;
    end else begin
      free_q <= free_d;
      if (active_q && allocate_fire) begin
        allocated_after_q[allocate_index_i] <= 1'b1;
      end
    end
  end
endmodule : checkpoint_free_list_good
`default_nettype wire
```

**Why the correction works.** `allocated_after_q` records each accepted younger
allocation, including reuse of a resource that was busy at the checkpoint. Abort
returns exactly those speculative allocations to the current free set. Older
releases already reflected in `free_q` remain effective, and surviving older
owners are absent from the allocation mask. This reasoning depends on the stated
restriction against younger retirement before resolution. For a different
lifetime contract, the mask would need corresponding update or version rules.

**Witness scope:** The independent model classifies each of four resources as
free, older-owned, or younger-owned. The finite campaign covers 97 reachable
reference states and 1,363 permitted reference transitions, plus 1,250 release/
reuse histories spanning all five per-resource history classes and both resolution
outcomes. Together with the directed failure and reset observations, it checks
18,314 sampled rows. The incorrect alternative disagrees on 370 state observations;
the corrected alternative matches the model. These counts describe finite
simulation of this profile, not arbitrary RTL-state exploration, a nested-checkpoint
proof, or an upstream processor regression.

**Technical basis:** The BOOM maintainers' [Rename Stage, Free List and footnote
5][ref-rename-stage-free-list-and-footnote-5],
also preserved in the pinned documentation source,
describe this recovery failure and allocation-history remedy, including the original
author's first-person implementation account. This is a maintainer design lesson,
not a new defect claim. The four-resource controller, contract, and witness are
original; no BOOM implementation was executed here.

---

<a id="sv-pit-161"></a>

### SV-PIT-161: Restoring a stack pointer leaves speculative overwrites below the saved top

**Condition/symptom:** After rollback, a stack has the expected depth and top
value, yet a later pop reveals a value written by the discarded path.

**Cause:** A speculative pop makes storage below the checkpoint's top available
for a subsequent push. Restoring the saved pointer and one top entry cannot undo
an overwrite of another entry that becomes live again after rollback. Correct
metadata at the recovery edge therefore does not imply correct recovered contents.

**Prevention:** Under [SV-ARC-015](sv-module-architecture.md#sv-arc-015), identify
every value that must survive recovery and every speculative write that can reach
it. Preserve those values with an adequate snapshot, undo information, or a versioned
structure whose retained nodes cannot be overwritten. Define capacity and
reclamation for the chosen mechanism. A pointer checkpoint alone is sufficient
only when the data lifetime invariant actually makes it so.

**Detection:** Save a stack of at least three distinct values, pop below its
saved top, push a replacement, then abort. Pop again after recovery to expose the
interior value. Check the whole recovered live sequence, empty/full boundaries,
successful resolution, and repeated checkpoints. Testing only the immediate top
or depth after abort misses the failure.

**Context.** four-entry byte stack with one checkpoint. The complete modules
accept a push on `push_valid_i && push_ready_o` and a pop on `pop_valid_i &&
pop_ready_o`. Push and pop requests are mutually exclusive. A full stack rejects
a push; an empty stack rejects a pop. The caller may retry a rejected operation.
`top_data_o` reports the current top when `top_valid_o` is one and otherwise zero.
A pop removes the value observed before its acceptance edge.

Checkpoint creation is allowed only while no checkpoint is active. Commit or
abort is allowed only while one is active. These boundary events are mutually
exclusive and do not coincide with push/pop requests. Commit retains the current
stack and releases the saved version. Abort restores the complete sequence present
at checkpoint creation. Synchronous active-low reset empties the stack and cancels
the checkpoint; all sampled controls and qualified data are known.

The correction deliberately copies all four entries to make the recovery contract
visible. It is a bounded explanatory reference, not an efficient implementation
recommendation for a large return-address predictor. A persistent-node design or
undo log needs its own node lifetime, reclamation, capacity, and rollback proof.

**Counterexample.**

```systemverilog
`default_nettype none
module checkpoint_stack_bad (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic checkpoint_i,
  input  logic commit_i,
  input  logic abort_i,
  input  logic push_valid_i,
  input  logic [7:0] push_data_i,
  output logic push_ready_o,
  input  logic pop_valid_i,
  output logic pop_ready_o,
  output logic top_valid_o,
  output logic [7:0] top_data_o,
  output logic [2:0] depth_o,
  output logic checkpoint_active_o
);
  logic [3:0][7:0] data_q;
  logic [2:0] depth_q, saved_depth_q;
  logic [7:0] saved_top_q;
  logic [1:0] top_index, saved_top_index;
  logic active_q, boundary_event;

  assign boundary_event = checkpoint_i || commit_i || abort_i;
  assign push_ready_o = rst_ni && !boundary_event && (depth_q < 3'd4);
  assign pop_ready_o = rst_ni && !boundary_event && (depth_q != 3'd0);
  assign top_valid_o = rst_ni && (depth_q != 3'd0);
  assign top_index = depth_q[1:0] - 2'd1;
  assign saved_top_index = saved_depth_q[1:0] - 2'd1;
  assign top_data_o = top_valid_o ? data_q[top_index] : 8'd0;
  assign depth_o = depth_q;
  assign checkpoint_active_o = rst_ni && active_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      data_q <= '0;
      depth_q <= '0;
      saved_depth_q <= '0;
      saved_top_q <= '0;
      active_q <= 1'b0;
    end else if (checkpoint_i) begin
      saved_depth_q <= depth_q;
      saved_top_q <= top_data_o;
      active_q <= 1'b1;
    end else if (abort_i) begin
      depth_q <= saved_depth_q;
      if (saved_depth_q != 3'd0) data_q[saved_top_index] <= saved_top_q;
      active_q <= 1'b0;
    end else if (commit_i) begin
      active_q <= 1'b0;
    end else if (push_valid_i && push_ready_o) begin
      data_q[depth_q[1:0]] <= push_data_i;
      depth_q <= depth_q + 3'd1;
    end else if (pop_valid_i && pop_ready_o) begin
      depth_q <= depth_q - 3'd1;
    end
  end
endmodule : checkpoint_stack_bad
`default_nettype wire
```

**Why it is incorrect.** Push `11`, `22`, and `33` (hexadecimal, bottom to top)
and take a checkpoint. Two pops expose `11`; pushing `99` overwrites the storage
that formerly held `22`. Abort restores depth three and top `33`, so an immediate
top check passes. The next pop exposes `99` where the saved stack requires `22`.
Neither stack underflow nor overflow is needed.

**Example.**

```systemverilog
`default_nettype none
module checkpoint_stack_good (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic checkpoint_i,
  input  logic commit_i,
  input  logic abort_i,
  input  logic push_valid_i,
  input  logic [7:0] push_data_i,
  output logic push_ready_o,
  input  logic pop_valid_i,
  output logic pop_ready_o,
  output logic top_valid_o,
  output logic [7:0] top_data_o,
  output logic [2:0] depth_o,
  output logic checkpoint_active_o
);
  logic [3:0][7:0] data_q, saved_data_q;
  logic [2:0] depth_q, saved_depth_q;
  logic [1:0] top_index;
  logic active_q, boundary_event;

  assign boundary_event = checkpoint_i || commit_i || abort_i;
  assign push_ready_o = rst_ni && !boundary_event && (depth_q < 3'd4);
  assign pop_ready_o = rst_ni && !boundary_event && (depth_q != 3'd0);
  assign top_valid_o = rst_ni && (depth_q != 3'd0);
  assign top_index = depth_q[1:0] - 2'd1;
  assign top_data_o = top_valid_o ? data_q[top_index] : 8'd0;
  assign depth_o = depth_q;
  assign checkpoint_active_o = rst_ni && active_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      data_q <= '0;
      saved_data_q <= '0;
      depth_q <= '0;
      saved_depth_q <= '0;
      active_q <= 1'b0;
    end else if (checkpoint_i) begin
      saved_depth_q <= depth_q;
      saved_data_q <= data_q;
      active_q <= 1'b1;
    end else if (abort_i) begin
      depth_q <= saved_depth_q;
      data_q <= saved_data_q;
      active_q <= 1'b0;
    end else if (commit_i) begin
      active_q <= 1'b0;
    end else if (push_valid_i && push_ready_o) begin
      data_q[depth_q[1:0]] <= push_data_i;
      depth_q <= depth_q + 3'd1;
    end else if (pop_valid_i && pop_ready_o) begin
      depth_q <= depth_q - 3'd1;
    end
  end
endmodule : checkpoint_stack_good
`default_nettype wire
```

**Why the correction works.** Checkpoint creation retains both the depth and all
values that can become live again. Speculative writes modify only `data_q`;
abort restores it from the retained version. Entries above the restored depth
remain unobservable. Copying unused entries is harmless in this small reference;
the required invariant concerns every live value in the saved sequence. Reset
and successful resolution have their separate stated effects.

**Witness scope:** An independent model uses immutable stack tuples and a saved
version, with no RTL array-index calculation. Its finite transition campaign
covers 992 reference states and 5,921 transitions for a two-value alphabet and
depths zero through four. Additional histories pop, overwrite, roll back, and
drain the recovered stack; a further 1,024 sequences cover all 256 byte values at
each saved top depth. The complete campaign checks 96,538 sampled rows. The
incorrect alternative disagrees on 1,261 observations; the corrected alternative
matches throughout. This is finite evidence for the four-entry contract, not
qualification of predictor accuracy, a persistent queue, or arbitrary speculation.

**Technical basis:** The XiangShan team's [Return Address Stack design document,
Kunminghu v2r2a](https://docs.xiangshan.cc/projects/design/en/kunminghu-v2r2a/frontend/BPU/RAS/),
with pinned English source,
explains the earlier top-entry/pointer recovery limitation and its persistent
queue design. That design documentation motivates the failure mechanism; the
complete-copy correction and byte-stack witness above are original. No XiangShan
RTL was executed, and its predictor overflow and pipeline timing behavior are
outside this example's contract.

---

<a id="sv-pit-162"></a>

### SV-PIT-162: Independent cyclic variables do not cover every combined tuple

**Condition/symptom:** A campaign makes four successful randomization calls for
two control bits and claims to have exercised every combination, but its observed
tuples omit one or more combinations.

**Cause:** Separately declared `randc` fields have separate cyclic histories;
unpacked `randc` array elements likewise have per-element histories. These do not
create one cyclic history for the combined Cartesian product. Each one-bit
field can complete a two-value cycle while the combined two-bit value repeats.
The permitted sequence `00, 11, 00, 11` exercises both values of each bit but never
exercises `01` or `10`. This is a possible language-level sequence, not a required
output for a particular seed or simulator.

**Prevention:** Apply [SV-VER-008](sv-compliance.md#sv-ver-008),
[SV-VER-013](sv-compliance.md#sv-ver-013), and
[SV-VER-027](sv-compliance.md#sv-ver-027). Identify the complete value whose
nonrepetition matters. For a small fixed integral tuple, one packed `randc`
variable can express that unit. Keep the object, active constraints, and
randomization variable set stable through its cycle. Check the required tuple
coverage independently. For a large or changing domain, use a reviewed explicit
schedule or coverage-directed strategy and qualify its actual guarantees.

**Detection:** Record joint tuples as well as individual field values. Include a
legal independent-element schedule that repeats a tuple across element-cycle
boundaries. Changing seeds can expose this error, but one run that happens to
cover every combination does not establish the incorrect declaration's guarantee.

**Context.** all four two-bit combinations in four calls. Complete, separately
compiled DV modules. The fixed domain consists of two unrestricted two-state bits.
One object is constructed, seeded once, and randomized four times without
constraints or intervening randomization. The optional decimal `stimulus_seed`
plusarg selects a 32-bit seed; all bit patterns are admitted. There is no DUT
traffic in this small generator qualification. Both versions check the same
independent coverage postcondition, so the incorrect campaign reports its missing
tuples instead of silently approving them.

**Counterexample.**

```systemverilog
`default_nettype none
module tuple_cycle_campaign_incorrect;
  class stimulus_t;
    randc bit lane0;
    randc bit lane1;
  endclass

  stimulus_t item;
  bit [3:0] seen;
  int unsigned stimulus_seed;

  initial begin
    if (!$value$plusargs("stimulus_seed=%d", stimulus_seed)) begin
      stimulus_seed = 32'd1;
    end
    item = new();
    item.srandom(int'(stimulus_seed));
    seen = '0;
    repeat (4) begin
      if (!item.randomize()) $fatal(1, "Randomization failed");
      seen[{item.lane1, item.lane0}] = 1'b1;
      $display("RANDC_TUPLE=%02b", {item.lane1, item.lane0});
    end
    $display("RANDC_SEEN=%04b SEED=%0d", seen, stimulus_seed);
    if (seen != 4'b1111) begin
      $fatal(1, "PIT162_MISSING_TUPLE: four calls did not cover four tuples");
    end
    $display("PIT162_CAMPAIGN_COMPLETE");
  end
endmodule : tuple_cycle_campaign_incorrect
`default_nettype wire
```

**Why this is incorrect:** The declaration cycles the two lane values separately.
Four successful calls therefore need not satisfy the four-tuple requirement. A
failure of the final postcondition identifies that mistaken campaign guarantee;
it does not, by itself, show a constraint-solver defect.

**Example.**

```systemverilog
`default_nettype none
module tuple_cycle_campaign_correct;
  class stimulus_t;
    randc bit [1:0] tuple;
  endclass

  stimulus_t item;
  bit [3:0] seen;
  int unsigned stimulus_seed;

  initial begin
    if (!$value$plusargs("stimulus_seed=%d", stimulus_seed)) begin
      stimulus_seed = 32'd1;
    end
    item = new();
    item.srandom(int'(stimulus_seed));
    seen = '0;
    repeat (4) begin
      if (!item.randomize()) $fatal(1, "Randomization failed");
      seen[item.tuple] = 1'b1;
      $display("RANDC_TUPLE=%02b", item.tuple);
    end
    $display("RANDC_SEEN=%04b SEED=%0d", seen, stimulus_seed);
    if (seen != 4'b1111) begin
      $fatal(1, "PIT162_MISSING_TUPLE: four calls did not cover four tuples");
    end
    $display("PIT162_CAMPAIGN_COMPLETE");
  end
endmodule : tuple_cycle_campaign_correct
`default_nettype wire
```

**Why the correction works:** The cyclic value now is the complete two-bit tuple.
With the stated unchanged object and unrestricted domain, its cycle contains four
values. The independent bitmap still verifies the campaign's requirement. This
does not make arrays spatially unique within one call, guarantee a particular
permutation, preserve cyclic history across new objects or changed constraints,
or remove implementation limits on `randc` width.

**Technical basis:** Dave Rich's
[2026-02-23 explanation of per-element cycles][ref-2026-02-23-explanation-of-per-element-cycles]
and his
[2016-06-29 packed-tuple answer][ref-2016-06-29-packed-tuple-answer].
These are original expert answers. The two-bit domain, independent bitmap, and
bounded enumeration are this guide's examples. Local frontend and runtime results
must retain their recorded tool profile and do not establish every solver's behavior.

---

<a id="sv-pit-163"></a>

### SV-PIT-163: A strong finite match is mistaken for a persistent invariant

**Condition/symptom:** A shutdown checker succeeds when activity first becomes
inactive, then misses activity returning later in the same reset epoch.

**Cause:** An unbounded upper repetition limit permits matches of several finite
lengths. It does not require the longest conceivable match or every future sample.
`strong` requires a successful nonempty sequence match; it does not turn that
existential match into a persistent invariant. Here a single inactive sample
already completes `!activity_i[*1:$]`.

**Prevention:** Apply [SV-VER-014](sv-compliance.md#sv-ver-014),
[SV-VER-032](sv-compliance.md#sv-ver-032), and
[SV-FV-005](test/sv-tests-formal.md#sv-fv-005). Separate eventual entry into a state
from continued residence in it. Use a qualified property `always` form or explicit
checker state that retains the obligation and checks every later sample. Define
the start sample, cancellation event, and reset epoch. Do not infer persistence
from an early success count.

**Detection:** Issue shutdown, provide the required first inactive sample, and
then reassert activity several samples later without another shutdown. Also check
an immediate violation, an entirely quiet interval, activity before shutdown, and
reset cancellation. The late violation distinguishes this mechanism from an
unresolved weak consequent at simulation end in [SV-PIT-105](#sv-pit-105).

**Context.** terminal inactivity until reset. Complete DV checker alternatives.
A sampled high `shutdown_i` requires `activity_i == 0` from the following rising
edge through every later rising edge in that reset epoch. Activity on the shutdown
sample itself is allowed. Shutdown is issued at most once per epoch. Reset is an
asynchronous cancellation and clears the observer; the environment provides an
initial reset and known sampled controls. These checkers do not establish a
physical glitch-free output, continued clock operation, or activity between samples.

**Counterexample.**

```systemverilog
`default_nettype none
module shutdown_persistence_checker_incorrect (
  input logic clk_i,
  input logic rst_ni,
  input logic shutdown_i,
  input logic activity_i
);
  ap_remain_inactive: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    shutdown_i |=> strong(!activity_i[*1:$])
  ) else $fatal(1, "PIT163_PERSISTENCE_VIOLATION");
endmodule : shutdown_persistence_checker_incorrect
`default_nettype wire
```

**Why this is incorrect:** With shutdown at sample zero, inactivity at sample one,
and activity at sample three, the consequent has already matched at sample one.
That nonvacuous success cannot be revoked by the later sample. The failure is the
meaning of the property, not insufficient run length or missing activation.

**Example.**

```systemverilog
`default_nettype none
module shutdown_persistence_checker_correct (
  input logic clk_i,
  input logic rst_ni,
  input logic shutdown_i,
  input logic activity_i
);
  logic shutdown_seen_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) shutdown_seen_q <= 1'b0;
    else if (shutdown_i) shutdown_seen_q <= 1'b1;
  end

  ap_remain_inactive: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    shutdown_seen_q |-> !activity_i
  ) else $fatal(1, "PIT163_PERSISTENCE_VIOLATION");
endmodule : shutdown_persistence_checker_correct
`default_nettype wire
```

**Why the correction works:** The observed shutdown leaves a sticky obligation.
Nonblocking update of that observer makes the first required sample the next
edge, matching the declared contract. Each later edge checks inactivity until
reset clears the observer. This state is derived only from interface events; it
does not assume that the DUT honors shutdown. A finite simulation checks its
observed interval, not all future time. Translating an unbounded property into
this observer still requires a reviewed temporal correspondence and backend
qualification; a separate mathematical trace witness is not that qualification.

**Technical basis:** Ben Cohen's corrected
[2022-08-17 and 2022-08-20 finite-match explanation][ref-2022-08-17-and-2022-08-20-finite-match-explanation].
The same discussion later corrects `s_always` syntax and range suggestions. This
guide adopts only the finite-match distinction; it does not adopt an unbounded
`s_always` or substitute a large arbitrary finite range for permanent inactivity.
The shutdown contract, sticky observer, and late-activity traces are original.

---

<a id="sv-pit-164"></a>

### SV-PIT-164: Nonconsecutive repetition moves a following check's endpoint

**Condition/symptom:** A checker accepts processing several clocks after an
acknowledgement although the contract requires processing on the next sample.

**Cause:** `ack_i[=1]` can match at the first acknowledgement and can also extend
through subsequent samples where `ack_i` is false. A following `##1 processed_i`
is measured from that selected sequence endpoint, not necessarily from the
acknowledgement sample. In contrast, `ack_i[->1]` ends at the counted occurrence.
Using `strong` does not remove the extra endpoints.

**Prevention:** Apply [SV-VER-015](sv-compliance.md#sv-ver-015) and
[SV-VER-032](sv-compliance.md#sv-ver-032). Write down which observed event starts
each latency measurement. Select a repetition operator whose endpoint is that
event, and test the following event both on time and late. Preserve separate
checks for progress, ownership, unsolicited events, and duplicate responses.

**Detection:** Accept a request at sample zero, acknowledge at sample one, leave
acknowledgement low afterward, and assert `processed_i` only at sample four.
The incorrect consequent can end its repetition at sample three and match
processing at sample four. The corrected consequent requires processing at
sample two. Also check an on-time response after a delayed acknowledgement, an
early processing pulse, and a missing processing pulse.

**Context.** one sample from acknowledgement to processing. Complete DV checker
alternatives. There is one outstanding request. Every sampled `request_i` starts
an operation; its first acknowledgement is at least one sample later, and
`processed_i` must hold exactly one sample after that acknowledgement. The
environment supplies known controls and an initial reset. Reset asynchronously
cancels work. Single acknowledgement, transaction identity, and any finite
request-to-acknowledgement deadline are checked independently. These properties
require completion of accepted work before a successful normal simulation end;
the selected frontend's `strong` and termination handling must be qualified.
They do not forbid unrelated extra processing pulses.

**Counterexample.**

```systemverilog
`default_nettype none
module acknowledgement_endpoint_checker_incorrect (
  input logic clk_i,
  input logic rst_ni,
  input logic request_i,
  input logic ack_i,
  input logic processed_i
);
  ap_process_after_ack: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    request_i |=> strong(ack_i[=1] ##1 processed_i)
  ) else $fatal(1, "PIT164_ACK_PROCESS_TIMING_VIOLATION");
endmodule : acknowledgement_endpoint_checker_incorrect
`default_nettype wire
```

**Why this is incorrect:** The nonconsecutive repetition can absorb a low-ack
interval after the counted event. The consequent therefore admits a later
processing sample instead of enforcing the declared one-sample latency. This is
a consequent endpoint error, distinct from the multiple antecedent obligations in
[SV-PIT-104](#sv-pit-104).

**Example.**

```systemverilog
`default_nettype none
module acknowledgement_endpoint_checker_correct (
  input logic clk_i,
  input logic rst_ni,
  input logic request_i,
  input logic ack_i,
  input logic processed_i
);
  ap_process_after_ack: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    request_i |=> strong(ack_i[->1] ##1 processed_i)
  ) else $fatal(1, "PIT164_ACK_PROCESS_TIMING_VIOLATION");
endmodule : acknowledgement_endpoint_checker_correct
`default_nettype wire
```

**Why the correction works:** The goto repetition's endpoint is the first
acknowledgement at or after the consequent begins. The following `##1` therefore
names the next sample after that acknowledgement. No fixed request-to-ack deadline
is introduced. Replacing every nonconsecutive repetition with goto is not a general
rule: trailing intervals may be intentional in another contract.

**Technical basis:** Ben Cohen's
[2022-01-19 comparison of nonconsecutive and goto repetition][ref-2022-01-19-comparison-of-nonconsecutive-and-goto-rep]
and the [Accellera 2016 SVA tutorial][ref-accellera-2016-sva-tutorial],
PDF pages 85–86. The fixed post-acknowledgement latency contract, complete modules,
and bounded traces here are original. A finite match-set calculation demonstrates
the endpoint distinction; it does not qualify a simulator's SVA implementation.

---

<a id="sv-pit-165"></a>

### SV-PIT-165: A fault detector leaks through the results it accepts

**Condition/symptom:** every released result is correct, but the probability of
release after an attempted fault depends on a secret. An attacker can learn from
which computations survive the check, without receiving an incorrect result.

**Cause:** a detector observes a fault only after data-dependent propagation through
nonlinear logic. Masked internal values and individually balanced discrepancy
flags do not establish that their joint distribution, the combined detector, or
the resulting release decision is independent of the secret.

**Prevention:** include fault-conditioned acceptance, rejection, retries, and other
admitted response observations in the security contract. Check the actual combined
decision under the declared fault and randomness models. A construction may need
checks before fault effects can disappear, or a justified propagation/correction
strategy. A local comparison is useful only for the cuts, reference paths, and
detector assumptions that its assessment covers. See
[SV-SEC-017](sv-compliance.md#sv-sec-017),
[SV-SEC-019](sv-compliance.md#sv-sec-019), and
[SV-SEC-020](sv-compliance.md#sv-sec-020).

**Detection:** preserve the intended randomness distribution while enumerating
secret assignments and admitted fault sites/operators. Compare distributions of
the combined public observation, not just each detector bit separately. Check the
complete accepted result against an independent functional reference as a separate
obligation. Include the fault-free case and request qualification. Increasing a
masking order or suppressing every wrong result is not, by itself, this test.

**Context.** an ideal Boolean fault-propagation fixture. These complete units
compute shares of the one-bit product `a & b`. They are not a cipher or a
glitch-resistant masking gadget. For each attempt, the environment supplies
`a_shares_i = {a ^ ma, ma}`, `b_shares_i = {b ^ mb, mb}`, and `output_mask_i = r`,
where `ma`, `mb`, and `r` are independent uniform bits. The only admitted fault
flips `a_shares_i[0]` in the trial branch before its fanout to two products.
`model_flip_i` describes that verification intervention; it is not an interface
to put in a product. All other inputs, the reference branch, comparisons, and
release logic are trusted and fault-free in this fixture. Inputs are stable known
binary values, and outputs are observed only after combinational settling.

The public projection is `accepted_o` and `error_o`. The result shares go to a
protected downstream consumer and are excluded from that public projection.
Both shares must reconstruct the specified product whenever accepted; denied
results are zero. No observation of power, glitches, comparator internals,
multiple faults, or other fault sites is admitted. Production analysis must
establish its own set of observations and fault sites.

**Counterexample.**

```systemverilog
`default_nettype none
module pit165_bad (
  input  logic request_valid_i,
  input  logic [1:0] a_shares_i,
  input  logic [1:0] b_shares_i,
  input  logic output_mask_i,
  input  logic model_flip_i,
  output logic accepted_o,
  output logic error_o,
  output logic [1:0] shared_result_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic trial_a0;
  logic [1:0] trial_result, reference_result, output_difference;

  function automatic logic [1:0] shared_product (
    input logic a0, a1, b0, b1, random_bit
  );
    logic [1:0] result;
    result[0] = (a0 & b0) ^ random_bit;
    result[1] = (a1 & b1) ^ (a0 & b1) ^ (a1 & b0) ^ random_bit;
    return result;
  endfunction : shared_product

  // This port is an explicit verification-model fault site, not a product API.
  assign trial_a0 = a_shares_i[0] ^ model_flip_i;
  assign trial_result = shared_product(trial_a0, a_shares_i[1],
      b_shares_i[0], b_shares_i[1], output_mask_i);
  assign reference_result = shared_product(a_shares_i[0], a_shares_i[1],
      b_shares_i[0], b_shares_i[1], output_mask_i);
  assign output_difference = trial_result ^ reference_result;
  assign error_o = request_valid_i && (|output_difference);
  assign accepted_o = request_valid_i && !error_o;
  assign shared_result_o = accepted_o ? trial_result : '0;
endmodule : pit165_bad
`default_nettype wire
```

**Why it is incorrect.** For the admitted flip, the two output discrepancies are
`b_shares_i[0]` and `b_shares_i[1]`. Each discrepancy is individually one with
probability one half for either value of native `b`. Their correlation differs:
when `b=0`, they are equal; when `b=1`, they are opposite. Their OR therefore rejects
half the attempts for `b=0` and every attempt for `b=1`. The accepted result is
nevertheless correct in every accepted case.

Fix native `a=0` to separate this extra observation from the intended unshared
function: the legitimate product is zero for both values of `b`, yet fault
acceptance still distinguishes them statistically. With `b=0`, `mb=0` makes the
flip disappear in both products and the result passes. With `b=1`, at least one
product changes, so the check always rejects. No timing difference or wrong
released product is needed for this witness.

**Example.**

```systemverilog
`default_nettype none
module pit165_good (
  input  logic request_valid_i,
  input  logic [1:0] a_shares_i,
  input  logic [1:0] b_shares_i,
  input  logic output_mask_i,
  input  logic model_flip_i,
  output logic accepted_o,
  output logic error_o,
  output logic [1:0] shared_result_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic trial_a0, cut_difference;
  logic [1:0] trial_result, reference_result, output_difference;

  function automatic logic [1:0] shared_product (
    input logic a0, a1, b0, b1, random_bit
  );
    logic [1:0] result;
    result[0] = (a0 & b0) ^ random_bit;
    result[1] = (a1 & b1) ^ (a0 & b1) ^ (a1 & b0) ^ random_bit;
    return result;
  endfunction : shared_product

  // The reference branch and the check are trusted in this bounded model.
  assign trial_a0 = a_shares_i[0] ^ model_flip_i;
  assign cut_difference = trial_a0 ^ a_shares_i[0];
  assign trial_result = shared_product(trial_a0, a_shares_i[1],
      b_shares_i[0], b_shares_i[1], output_mask_i);
  assign reference_result = shared_product(a_shares_i[0], a_shares_i[1],
      b_shares_i[0], b_shares_i[1], output_mask_i);
  assign output_difference = trial_result ^ reference_result;
  assign error_o = request_valid_i &&
      (cut_difference || (|output_difference));
  assign accepted_o = request_valid_i && !error_o;
  assign shared_result_o = accepted_o ? trial_result : '0;
endmodule : pit165_good
`default_nettype wire
```

**Why it is correct within this scope.** The added comparison observes the trial
share at the modeled cut before the products can attenuate its change.
`cut_difference` is one for every admitted flip, independent of `a`, `b`, and the
masks; all such attempts are rejected. Fault-free requests still produce the full
specified shared product. The fixture does not replace the detector assessment
with an assumed alarm: the comparison is present in the unit, while the reference
and its survival are explicit model assumptions.

**Evidence and limits:** the finite witness enumerates all 128 assignments of two
native input bits, three independent mask bits, fault on/off, and request on/off.
An independent reference checks both accepted output shares and reconstruction
against the four-entry native AND truth table, for 72 accepted-result checks across
the two units. Exact counting over eight equally likely mask assignments per
native input pair confirms the discrepancy marginals, their joint distributions,
and the acceptance probabilities above. The corrected detector rejects all 32
request-qualified flip cases. These are exhaustive results for this finite model,
not an unbounded proof, four-state qualification, a mapped implementation result,
or general SIFA resistance. In particular, the result does not extend to faults in
the reference, the checker, a different fanout branch, or a later gate. Synthesis
of this explicit fault model is not evidence that a physical cut remains separate.

**Technical basis:** Daemen et al.,
[Protecting against Statistical Ineffective Fault Attacks](https://doi.org/10.13154/tches.v2020.i3.508-543),
sections 2.4–2.7 and 5.1–5.2
([accessible original paper](https://d-nb.info/1221417460/34)), distinguish fault
effectiveness from its later propagation and study local checks under a defined
circuit model. Hadžić, Primas, and Bloem,
[Proving SIFA protection of masked redundant circuits](https://link.springer.com/article/10.1007/s11334-022-00448-4),
sections 3.1 and 3.4, analyze statistical dependence of the combined detector.
The authors' [SIFA explanation](https://sifa.isec.tugraz.at/) describes filtering
correct ciphertexts. The two modules and this finite fixture are original teaching
artifacts; they do not reproduce those papers' cipher implementations or full
security theorems.

---

<a id="sv-pit-166"></a>

### SV-PIT-166: Adjacent invocations join serialized shares in one register transition

**Condition/symptom:** a serializer inserts a clearing cycle between shares inside
each invocation, yet an immediately following invocation produces a transition
whose distribution depends on the secret. Functional share values and ordering
can remain entirely correct.

**Cause:** the implementation's temporal composition was not included in the
leakage model. The last share of one invocation and the first share of the next
can occupy the same register on adjacent cycles. Those sharings need not be
independent merely because the requests are distinct.

**Prevention:** specify which logical share role every reused register, wire,
buffer, and port can carry over time. Check invocation boundaries and the
correlations allowed between their input sharings. Where the selected construction
requires an intervening non-sensitive value, make that transition unavoidable
before accepting the next operation. Reassess this obligation after resource
sharing, retiming, or other implementation changes. See
[SV-SEC-018](sv-compliance.md#sv-sec-018),
[SV-SEC-020](sv-compliance.md#sv-sec-020), and
[SV-ARC-029](sv-module-architecture.md#sv-arc-029).

**Detection:** analyze the actual previous/current values of the modeled location;
invalidating its payload alone is not an overwrite. Exercise back-to-back requests,
idle gaps, repeated or related input sharings admitted by the algorithm, and reset
boundaries. Verify functional delivery independently from leakage observations.
A proof of one invocation or a per-cycle value distribution does not automatically
cover transitions between invocations.

**Context.** a serializer with one modeled data register. A request handshake
starts emission of `share0_i`, an invalid zero cycle, then `share1_i`. The requester
holds both input shares stable from acceptance through the second emission; this
interface does not capture the pair at acceptance. Emissions are one-cycle pulses
with no output backpressure. Synchronous active-low reset aborts work and clears
state at a rising edge. The corrected unit additionally performs an invalid zero
cycle after the second share before returning request readiness. Its throughput
therefore differs intentionally.

For this witness, the same already-held sharing `share0_i=m`, `share1_i=m ^ s` is
traversed twice, with one uniform mask bit `m`. Repeated traversal of a stored
masked operand is admitted here; this is not an allocator issuing supposedly
fresh randomness twice. Both input pins stay constant over the entire two-request
history. If a different contract supplies independent fresh masks on every
invocation, this particular boundary transition can be independent of the secret;
that is a different composition assumption and must be established explicitly.

The modeled secret-bearing storage is only `data_q`, also exposed as
`share_data_o`; `phase_q`, `valid_q`, and `index_q` contain public scheduling state.
There is no additional saved-share register. The selected leakage observation is
the ordered pair `(data_q before edge, data_q after edge)` at one publicly chosen
edge. The accompanying validity, share index, and request handshake are public
and included in the finite comparison. Separate edges are not observed jointly.
Input-pin leakage, combinational mux activity, clock/control power, routing,
glitches, and other registers are outside this projection. It is a deliberately
bounded register-transition model, not a claim of physical first-order masking
security for the module.

**Counterexample.**

```systemverilog
`default_nettype none
module pit166_bad (
  input  logic clk_i, rst_ni,
  input  logic request_valid_i,
  output logic request_ready_o,
  input  logic share0_i, share1_i,
  output logic share_valid_o,
  output logic share_index_o,
  output logic share_data_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef enum logic [1:0] {Ready, ClearBetween, EmitSecond} phase_t;
  phase_t phase_q;
  logic data_q, valid_q, index_q;

  assign request_ready_o = rst_ni && (phase_q == Ready);
  assign share_valid_o = valid_q;
  assign share_index_o = index_q;
  assign share_data_o = data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      phase_q <= Ready;
      data_q <= 1'b0;
      valid_q <= 1'b0;
      index_q <= 1'b0;
    end else begin
      valid_q <= 1'b0;
      case (phase_q)
        Ready: begin
          if (request_valid_i) begin
            data_q <= share0_i;
            valid_q <= 1'b1;
            index_q <= 1'b0;
            phase_q <= ClearBetween;
          end else begin
            data_q <= 1'b0;
          end
        end
        ClearBetween: begin
          data_q <= 1'b0;
          phase_q <= EmitSecond;
        end
        EmitSecond: begin
          data_q <= share1_i;
          valid_q <= 1'b1;
          index_q <= 1'b1;
          // An immediately accepted request bypasses the boundary overwrite.
          phase_q <= Ready;
        end
        default: begin
          data_q <= 1'b0;
          phase_q <= Ready;
        end
      endcase
    end
  end
endmodule : pit166_bad
`default_nettype wire
```

**Why it is incorrect.** The first invocation writes `m`, then zero, then `m ^ s`.
If the next request is accepted immediately, the next write is `m`. The single
boundary observation is consequently `(m ^ s, m)`, whose two components XOR to
`s`. A one-bit Hamming-distance observation also equals `s` at that boundary.
An idle cycle can hide the defect in testing because the `Ready` branch clears
the register when no request is presented.

The direct transition `m` to `m ^ s` within one invocation would have the same
problem. That is an explanatory comparison, not the defect in this literal:
this incorrect unit already has the internal `ClearBetween` phase.

**Example.**

```systemverilog
`default_nettype none
module pit166_good (
  input  logic clk_i, rst_ni,
  input  logic request_valid_i,
  output logic request_ready_o,
  input  logic share0_i, share1_i,
  output logic share_valid_o,
  output logic share_index_o,
  output logic share_data_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef enum logic [1:0] {
    Ready, ClearBetween, EmitSecond, ClearAfter
  } phase_t;
  phase_t phase_q;
  logic data_q, valid_q, index_q;

  assign request_ready_o = rst_ni && (phase_q == Ready);
  assign share_valid_o = valid_q;
  assign share_index_o = index_q;
  assign share_data_o = data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      phase_q <= Ready;
      data_q <= 1'b0;
      valid_q <= 1'b0;
      index_q <= 1'b0;
    end else begin
      valid_q <= 1'b0;
      case (phase_q)
        Ready: begin
          if (request_valid_i) begin
            data_q <= share0_i;
            valid_q <= 1'b1;
            index_q <= 1'b0;
            phase_q <= ClearBetween;
          end else begin
            data_q <= 1'b0;
          end
        end
        ClearBetween: begin
          data_q <= 1'b0;
          phase_q <= EmitSecond;
        end
        EmitSecond: begin
          data_q <= share1_i;
          valid_q <= 1'b1;
          index_q <= 1'b1;
          phase_q <= ClearAfter;
        end
        ClearAfter: begin
          data_q <= 1'b0;
          phase_q <= Ready;
        end
        default: begin
          data_q <= 1'b0;
          phase_q <= Ready;
        end
      endcase
    end
  end
endmodule : pit166_good
`default_nettype wire
```

**Why it is correct within this scope.** `ClearAfter` prevents a new handshake
until the register has actually held zero after the second share. Every selected
edge in the demonstrated histories now contains at most one of the two shares
together with a constant, or two constants. Each such single-edge distribution is
the same for both values of `s` when `m` is uniform. The reset state and request
schedule do not depend on `s`.

**Evidence and limits:** the finite witness runs two traversals for every binary
secret/mask pair with each of three public request gaps, giving 12 histories.
It observes 12 edges per history, or 144 paired records and 288 individual
register-edge observations. All 96 emitted shares are checked for data, role,
ordering, and accepted ownership. An independent counter compares exact
distributions for each of the 36 public edge positions in the corrected unit;
all agree between the two secret values. The incorrect unit has the distinguishing
observation on edge four of the immediate-request history. Sixteen additional
reset histories cover the four corrected phases for every secret/mask pair,
check cleared state and readiness, and verify restart at the first share.

These counts qualify the specified binary histories and single-edge projection.
They do not prove the independence of a whole trace: jointly observing transitions
that expose both shares can reveal the secret even in the corrected unit.
Nor does a constant overwrite automatically prevent leakage from combinational
logic or from a broader physical model. No entropy source, general masking gadget,
arbitrary caller behavior, gate netlist, or silicon measurement is qualified here.

**Technical basis:** Cassiers and Standaert,
[Provably Secure Hardware Masking in the Transition- and Glitch-Robust Probing Model: Better Safe than
Sorry](https://doi.org/10.46586/tches.v2021.i2.136-158),
section 3 and Figure 2, distinguish transitions inside an execution from those
between executions and discuss the independence assumptions at those boundaries.
Its joint glitch/transition model and composition conditions are broader than
this example's single-register observation. The
[institutional record](https://research.dial.uclouvain.be/entities/publication/f543eacb-6f46-4d78-8855-f41186b893b1)
identifies the original paper. The serializer, handshake, schedules, and finite
witness are original teaching artifacts, not a reproduction or qualification of
the paper's cryptographic gadgets.

---

<a id="sv-pit-167"></a>

### SV-PIT-167: A status flag tests carry-save components instead of their represented value

**Symptom.** The data result is correct, but a zero-dependent branch, completion
condition, or exception flag disagrees with that result at a normalization boundary.

**Cause.** A redundant representation stores several components for one value.
A predicate on the raw components need not be a predicate on their decoded value.
In the modulo-16 fixture below, `sum_bits=8` and `carry_bits=8` represent zero after
carry propagation and deliberate reduction modulo 16. Neither component is zero.
The defect is in the status path; widening the already correct modular data path
alone would not repair its predicate.

**Prevention.** Specify the decoding function and the exact result domain for every
control predicate. Normalize before testing, or establish an equivalent specialized
predicate over the redundant encoding. State whether zero means an exact integer
zero or a residue equal to zero. Do not infer that every redundant number system
has nonunique zero: nonnegative full-precision stored-carry components are zero
only when both are zero, and that different contract admits the simple test.

**Detection.** Compare status and data independently against the arithmetic contract.
Include noncanonical encodings, long carry propagation, wrap boundaries, and every
flag's advertised domain. The bounded witness exhausts all 4,096 triples of four-bit
known inputs; its integer-addition oracle is separate from the compressor equations.
The directed input `(4, 4, 8)` produces zero data and a false zero flag in the
incorrect design. This is a finite combinational check, not a proof of arbitrary
widths, four-state behavior, timing, or a target-specific fast zero detector.

**Examples.** Each block is a complete alternative module. Three unsigned four-bit
inputs produce their sum modulo 16; `zero_o` describes that four-bit result. Overflow
beyond bit 3 is intentionally discarded, not saturated. No signed, exact-wide-sum,
or overflow-flag contract is implied.

**Counterexample.**

```systemverilog
`default_nettype none
module pit167_bad (
  input  logic [3:0] a_i,
  input  logic [3:0] b_i,
  input  logic [3:0] c_i,
  output logic [3:0] result_o,
  output logic       zero_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [3:0] sum_bits;
  logic [3:0] carry_bits;

  // The contract is (a + b + c) modulo 16, including its zero flag.
  assign sum_bits = a_i ^ b_i ^ c_i;
  assign carry_bits = ((a_i & b_i) | (a_i & c_i) | (b_i & c_i)) << 1;
  assign result_o = sum_bits + carry_bits;
  // Wrong: the two stored components are not a canonical result encoding.
  assign zero_o = ~|(sum_bits | carry_bits);
endmodule
`default_nettype wire
```

The compressed representation is useful internally, but its physical all-zero test
is not the required modular-value test.

**Example.**

```systemverilog
`default_nettype none
module pit167_good (
  input  logic [3:0] a_i,
  input  logic [3:0] b_i,
  input  logic [3:0] c_i,
  output logic [3:0] result_o,
  output logic       zero_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [3:0] sum_bits;
  logic [3:0] carry_bits;

  // The contract is (a + b + c) modulo 16, including its zero flag.
  assign sum_bits = a_i ^ b_i ^ c_i;
  assign carry_bits = ((a_i & b_i) | (a_i & c_i) | (b_i & c_i)) << 1;
  assign result_o = sum_bits + carry_bits;
  // Test the represented modular value after carry propagation.
  assign zero_o = (result_o == 4'b0000);
endmodule
`default_nettype wire
```

The final carry-propagate result already exists in this fixture, so using it also
for the flag gives a simple reference implementation. A production datapath may
use an earlier equivalent predicate only with a representation-specific argument
and timing measurements. This example makes no optimal-area or optimal-delay claim.

**Source and adoption.** Behrooz Parhami's original 1988 Asilomar paper,
[Zero, Sign, and Overflow Detection Schemes for Generalized Signed-Digit
Arithmetic][ref-zero-sign-and-overflow-detection-schemes-for-general],
sections 2–4, develops detection procedures and states when all-zero digit tests
are sufficient. All four pages were read. The modular carry-save counterexample
and SV alternatives above are original deductions for this guide; they are not a
claim that the paper reports this exact implementation defect. This adds a
representation-decoding obligation to [SV-RTL-016](sv-code-standard.md#sv-rtl-016),
separate from the post-rounding overflow issue in [SV-PIT-136](#sv-pit-136).

---

<a id="sv-pit-168"></a>

### SV-PIT-168: Individually dispensable equations are removed together

**Condition/symptom:** each separate equation-removal experiment preserves a
property, but a model assembled by removing all those equations admits a violation.
A coverage report or reduction script has mistaken individual dispensability for
a jointly sufficient proof model.

**Cause:** a property may have several different sufficient cores. An equation
absent from one proof can be needed by another proof that omits a different
equation. The intersection of the cores records what every core needs; it is not
necessarily a sufficient core itself. This set-combination error can occur even
when every original proof and every individual deletion result was valid.

**Prevention:** keep the full set of equations used by one demonstrated sufficient
core, or recheck the property after every cumulative abstraction. Record which
nodes/equations were eligible for reduction and which remain fixed. Distinguish
one sufficient core, a minimal core, the union of alternative cores, and their
intersection; a smaller set and a lower coverage percentage are not interchangeable
claims. A mutation that the contract intentionally tolerates is not automatically
a verification defect. See [SV-FV-012](test/sv-tests-formal.md#sv-fv-012),
[SV-FV-014](test/sv-tests-formal.md#sv-fv-014), and
[SV-VER-022](sv-compliance.md#sv-ver-022).

**Detection:** exercise combined removals, including removals that erase all
alternative supporting paths. Require an actual proof result for the delivered
reduced model. Preserve a failing combined reduction as a counterexample to that
reduction claim; do not report it as a fault in the unchanged concrete circuit.

**Context.** three candidate equations and a fixed majority voter. These are
complete combinational formal models, not product fault-injection interfaces.
The concrete reference has three equations `channel[k] = predicate_i` and a
majority voter. Its obligation is `alarm_o == predicate_i` for every binary input.
Removing an equation replaces its channel value by an independent unconstrained
input. The voter equation, external predicate, and assertion stay fixed. There
are no clocks, reset assumptions, or four-state claims in this fixture.

Removing any one channel equation leaves two concrete channels, so that separate
experiment still proves the value obligation. The incorrect reduction combines
all three deletions. The corrected model retains channels 0 and 1, one sufficient
pair, while allowing channel 2 to remain unconstrained.

**Counterexample.**

```systemverilog
`default_nettype none
module proof_core_incorrect (
  input  logic predicate_i,
  input  logic [2:0] abstract_channel_i,
  output logic alarm_o
);
  logic [2:0] channel;

  // Each channel equation was individually removable from the full model.
  // Incorrect inference: remove all three equations at once.
  assign channel = abstract_channel_i;
  assign alarm_o = (channel[0] & channel[1]) |
                   (channel[0] & channel[2]) |
                   (channel[1] & channel[2]);

  always_comb begin
    ap_alarm_value: assert (alarm_o == predicate_i);
  end
endmodule : proof_core_incorrect
`default_nettype wire
```

**Why this is incorrect:** with `predicate_i=1` and `abstract_channel_i=3'b000`,
the reduced model produces zero and violates the assertion. It also admits false
positive alarms for other inputs. The concrete three-channel circuit did not have
these behaviors. Combining valid single-removal experiments did not establish
that the resulting model would preserve this proof.

**Example.**

```systemverilog
`default_nettype none
module proof_core_correct (
  input  logic predicate_i,
  input  logic [2:0] abstract_channel_i,
  output logic alarm_o
);
  logic [2:0] channel;

  // Retain one sufficient pair; recheck the property on this combined model.
  assign channel[0] = predicate_i;
  assign channel[1] = predicate_i;
  assign channel[2] = abstract_channel_i[2];
  assign alarm_o = (channel[0] & channel[1]) |
                   (channel[0] & channel[2]) |
                   (channel[1] & channel[2]);

  always_comb begin
    ap_alarm_value: assert (alarm_o == predicate_i);
  end
endmodule : proof_core_correct
`default_nettype wire
```

**Why the correction works:** two retained channels always equal the predicate,
so the arbitrary third input cannot change the majority. The pair is jointly
sufficient for this fixed equation universe and this one property. Either other
pair would also suffice. No one of the three channel equations belongs to every
minimal sufficient pair, but retaining none is insufficient. This does not
identify irrelevant equations in an arbitrary circuit or establish a physical
triple-modular-redundancy claim.

**Evidence and limits:** the independent model enumerates all eight retained-channel
subsets and all sixteen assignments of the predicate and three abstract inputs,
for 128 combinations. Exactly the subsets with at least two retained channels
satisfy the property on all assignments. The three minimal channel masks are
`011`, `101`, and `110`; their intersection is `000`. The majority equation and
assertion are outside this candidate-removal set and remain fixed throughout.

Actual direct two-state Yosys SAT on both complete alternatives and all eight
subset models agrees: the incorrect alternative has a counterexample; the correct
alternative proves the value property. This is combinational SAT, not automatic
sequential IVC extraction, SymbiYosys, temporal induction, a synthesized voter
assessment, or a fault-resilience certification.

**Technical basis:** Ghassabani, Gacek, Whalen, Heimdahl, and Wagner,
[Proof-Based Coverage Metrics for Formal Verification](https://loonwerks.com/publications/pdf/ghassabani2017ase.pdf),
ASE 2017, sections III–IV and the section V example, distinguish sufficient cores
from MUST/MAY coverage and establish that individual nondeterministic-mutation
coverage need not be proof-preserving. The three-channel fixture, complete SV
models, and finite campaign here are original teaching artifacts.

---

<a id="sv-pit-169"></a>

### SV-PIT-169: A representative-port proof assumes a symmetry the design does not have

**Condition/symptom:** a property proves for one request port and is reported as
covering every port, while a lower-priority port can violate the same requirement.
Repeated declarations, common widths, or a generate loop were treated as a proof
that port identities are interchangeable.

**Cause:** the proposed renaming does not preserve the actual transition/output
relation, relevant observations, assumptions, or starting-state correspondence.
Index-based priority, distinguished reset values, bank mappings, topology, or
port-specific configuration can break an otherwise plausible symmetry. A proof
for one selected index has its original scope until a valid reduction argument
connects the other instances.

**Prevention:** define the renaming of inputs, outputs, internal state and property
instances before using representative cases. Establish its preservation conditions
for the selected model and initial-state set; any required fairness assumptions
also belong to that argument. Check one representative per justified orbit, or
check every instance when no useful symmetry has been established. A parameterized
proof must retain that case coverage. See [SV-FV-008](test/sv-tests-formal.md#sv-fv-008),
[SV-FV-009](test/sv-tests-formal.md#sv-fv-009), and
[SV-ARC-037](sv-module-architecture.md#sv-arc-037).

**Detection:** include an intentionally asymmetric implementation or configuration
and verify that the full checker rejects its affected instance. Separately test
any proposed renaming against the transition and observation functions. Inspect
reset and environmental assumptions even if the transition equations appear
symmetric. A successful representative proof and a cover of contention do not
establish that the representative covers all ports.

**Context.** one complete two-slot service-window checker. The ports provide
settled known binary observations from two consecutive service slots of a two-client
arbiter. Each slot is an opportunity to serve at most one requesting client;
there is no downstream backpressure in this profile. The specified obligation is:
if a client's request is high in both slots, that client must receive a grant in
at least one of them. The integration must feed adjacent slots without reset
inside the window and apply the checker to every relevant window. Grant legality,
one-hotness, transaction ownership, and reset behavior are separate properties.

Both alternatives inspect the same supplied observations. They contain no arbiter
and do not alter its behavior. The incorrect checker inspects port 0 only and
claims port 1 by an unestablished symmetry. The corrected fixed two-port checker
expresses both obligations. Its two explicit labels also avoid the generated-label
limitation recorded for the selected local native-Yosys frontend.

**Counterexample.**

```systemverilog
`default_nettype none
module service_window_incorrect (
  input logic [1:0] request_first_i,
  input logic [1:0] request_second_i,
  input logic [1:0] grant_first_i,
  input logic [1:0] grant_second_i
);
  // Incorrect claim: port 0 represents both ports without a symmetry argument.
  always_comb begin
    if (request_first_i[0] && request_second_i[0]) begin
      ap_two_slot_service: assert (grant_first_i[0] || grant_second_i[0]);
    end
  end
endmodule : service_window_incorrect
`default_nettype wire
```

**Why this is incorrect:** a fixed-priority arbiter that always prefers port 0
satisfies the checked implication for port 0 on every window. With both requests
high in both slots, its grants are `01, 01`; port 1 violates the required bound.
Swapping the ports leaves the input `11` unchanged but swaps the observed winning
port, so that fixed-priority output relation does not preserve the proposed
renaming. Identical port widths did not make these clients symmetric.

**Example.**

```systemverilog
`default_nettype none
module service_window_correct (
  input logic [1:0] request_first_i,
  input logic [1:0] request_second_i,
  input logic [1:0] grant_first_i,
  input logic [1:0] grant_second_i
);
  // Both port obligations are explicit for this fixed two-port profile.
  always_comb begin
    if (request_first_i[0] && request_second_i[0]) begin
      ap_port0_service: assert (grant_first_i[0] || grant_second_i[0]);
    end
    if (request_first_i[1] && request_second_i[1]) begin
      ap_port1_service: assert (grant_first_i[1] || grant_second_i[1]);
    end
  end
endmodule : service_window_correct
`default_nettype wire
```

**Why the correction works:** every port in the fixed domain has its own checked
obligation. On the same fixed-priority trace, `ap_port1_service` fails as intended.
On the positive round-robin fixture, the turn state advances after an actual
grant; both obligations hold for either initial turn and every admitted two-slot
request sequence. The improved checker detecting the defective fixture is an
expected negative result, not a failure of the checker qualification.

**Evidence and limits:** one shared two-slot arbiter expansion drives the exact
same incorrect/correct checker pair. The campaign checks all sixteen request-pair
assignments and both initial turn values for each of four pairings: round robin or
fixed priority, each with the one-port or both-port checker. The independent
reference enumerates 128 contexts. It finds the two fixed-priority/both-port
violations corresponding to the two initial-turn encodings; the incomplete checker
misses both. Actual direct Yosys SAT proves the two round-robin pairings and the
incomplete-checker/fixed-priority pairing, and returns a counterexample for the
complete-checker/fixed-priority pairing.

The enumeration also checks all eight one-slot round-robin cases under a renaming
that swaps both ports and complements the turn state. A concrete reset fixed to
turn 0 would not be invariant under that renaming; this campaign admits both turn
values and makes no symmetry claim for such a reset. The fixed-priority function
fails the port-swap test when both requests are asserted. These finite models do
not establish an arbitrary-history liveness theorem, a reset implementation, a
quotient-construction tool, or a parameterized proof for more than two clients.

**Technical basis:** Clarke, Filkorn, and Jha,
[Exploiting Symmetry in Temporal Logic Model Checking][ref-exploiting-symmetry-in-temporal-logic-model-checking],
CAV 1993, sections 2–5, state transition-preservation and proposition-invariance
conditions and relate paths from a state to its quotient orbit. Clarke, Emerson,
Jha, and Sistla,
[Symmetry Reductions in Model Checking][ref-symmetry-reductions-in-model-checking],
CAV 1998, sections 2–3, derive structural symmetries under explicit restrictions.
The two-port checker, arbiter profiles, reset qualification, and practical
obligations here are this guide's application of those conditions, not an
execution of either paper's model checker.

---

<a id="sv-pit-170"></a>

### SV-PIT-170: An early result leaves a late unused operand for the next evaluation

**Condition/symptom:** a data-dependent operation produces the correct first
result without waiting for every operand, but a later operation consumes an old
unselected operand as its own. The selected data path and local ready/valid
handshakes can each look correct.

**Cause:** early evaluation retires output ownership before accounting for every
input token that belongs to that logical evaluation. An absent unused token is
still owed by its stream. Releasing the operation's state forgets that the late
token must be discarded rather than paired with a later selector.

**Prevention:** specify whether an unused operand is never produced, remains
available for another operation, or is produced and must be consumed/discarded.
For the last contract, retain a discard obligation until it is discharged, or
propagate a qualified cancellation that reconciles the producer's ownership.
Bound the number of such obligations, backpressure before overflowing their
storage, and define reset/cancellation for all affected streams. Early completion
does not authorize forgetting an input. See
[SV-ARC-041](sv-module-architecture.md#sv-arc-041),
[SV-ARC-014](sv-module-architecture.md#sv-arc-014), and
[SV-ARC-015](sv-module-architecture.md#sv-arc-015).

**Detection:** score results by their logical row, then independently reconcile
every input row. Delay an unselected token beyond result acceptance and change
the next selector to that stream. Also exercise an unused operand arriving first,
arrival on the result edge, output backpressure, and minimum obligation capacity.
A result-only scoreboard can miss a debt left on an unselected input.

**Context.** one outstanding early-evaluating mux. Complete alternatives with
three ordered input streams: selector, A, and B. Every logical row produces
exactly one selector, one A token, and one B token, even when one data value is
unused. Corresponding ordinal positions form a row; no tags or reordering are
supported. Selector zero chooses A; selector one chooses B. Each producer offers
its token independently of ready and holds valid and data until acceptance.
The sink may stall and accepts a result on valid-and-ready at a rising edge.
All sampled controls/data are known. These are internal synchronous channels.

The selector is captured before evaluation. The selected input supplies the held
output; the unused input can be consumed independently, at most once per row.
The corrected controller supports exactly one outstanding discard obligation.
It can deliver the result before the unused input arrives, but withholds the next
selector until that obligation drains. It therefore needs no unbounded counter
and deliberately trades initiation rate for a small state space. Progress requires
the promised input tokens and eventual sink acceptance. Synchronous active-low
reset cancels the local row and any discard debt only under a coordinated restart
that also cancels old tokens on all three producers and restarts their ordinals.

This contract differs from [SV-PIT-137](#sv-pit-137), where only the selected
alternative participates. Importing that selected-merge behavior into these
paired operand streams loses row alignment.

**Counterexample.**

```systemverilog
`default_nettype none
module pit170_bad (
  input  logic clk_i, rst_ni,
  input  logic choice_valid_i, choice_i,
  output logic choice_ready_o,
  input  logic a_valid_i, b_valid_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o,
  output logic result_valid_o,
  output logic [7:0] result_data_o,
  input  logic result_ready_i
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef enum logic [1:0] {Idle, Evaluate, DrainUnused} phase_t;
  phase_t phase_q;
  logic choice_q, unused_seen_q, unused_fire, result_fire;

  always_comb begin
    choice_ready_o = rst_ni && (phase_q == Idle);
    a_ready_o = 1'b0;
    b_ready_o = 1'b0;
    result_valid_o = 1'b0;
    result_data_o = choice_q ? b_data_i : a_data_i;
    if (rst_ni && (phase_q == Evaluate)) begin
      result_valid_o = choice_q ? b_valid_i : a_valid_i;
      a_ready_o = choice_q ? !unused_seen_q : result_ready_i;
      b_ready_o = choice_q ? result_ready_i : !unused_seen_q;
    end else if (rst_ni && (phase_q == DrainUnused)) begin
      a_ready_o = choice_q;
      b_ready_o = !choice_q;
    end
  end
  assign unused_fire = choice_q ? (a_valid_i && a_ready_o)
                               : (b_valid_i && b_ready_o);
  assign result_fire = result_valid_o && result_ready_i;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      phase_q <= Idle;
      choice_q <= 1'b0;
      unused_seen_q <= 1'b0;
    end else begin
      case (phase_q)
        Idle: begin
          if (choice_valid_i) begin
            choice_q <= choice_i;
            unused_seen_q <= 1'b0;
            phase_q <= Evaluate;
          end
        end
        Evaluate: begin
          if (unused_fire) unused_seen_q <= 1'b1;
          if (result_fire) begin
            // Wrong: an absent unselected token still belongs to this evaluation.
            phase_q <= Idle;
          end
        end
        DrainUnused: begin
          if (unused_fire) phase_q <= Idle;
        end
        default: phase_q <= Idle;
      endcase
    end
  end
endmodule : pit170_bad
`default_nettype wire
```

**Why it is incorrect.** After selecting A, the controller can deliver A0 while
B0 is absent and immediately accept the next selector. If that selector chooses
B, the arriving B0 is treated as row 1's selected operand although row 1 requires
B1. In the recorded trace, the second output is `8'hb0` instead of `8'hbd`.
The unused-token arrival neither creates a new logical row nor completes a new
selector by itself.

**Example.**

```systemverilog
`default_nettype none
module pit170_good (
  input  logic clk_i, rst_ni,
  input  logic choice_valid_i, choice_i,
  output logic choice_ready_o,
  input  logic a_valid_i, b_valid_i,
  input  logic [7:0] a_data_i, b_data_i,
  output logic a_ready_o, b_ready_o,
  output logic result_valid_o,
  output logic [7:0] result_data_o,
  input  logic result_ready_i
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef enum logic [1:0] {Idle, Evaluate, DrainUnused} phase_t;
  phase_t phase_q;
  logic choice_q, unused_seen_q, unused_fire, result_fire;

  always_comb begin
    choice_ready_o = rst_ni && (phase_q == Idle);
    a_ready_o = 1'b0;
    b_ready_o = 1'b0;
    result_valid_o = 1'b0;
    result_data_o = choice_q ? b_data_i : a_data_i;
    if (rst_ni && (phase_q == Evaluate)) begin
      result_valid_o = choice_q ? b_valid_i : a_valid_i;
      a_ready_o = choice_q ? !unused_seen_q : result_ready_i;
      b_ready_o = choice_q ? result_ready_i : !unused_seen_q;
    end else if (rst_ni && (phase_q == DrainUnused)) begin
      a_ready_o = choice_q;
      b_ready_o = !choice_q;
    end
  end
  assign unused_fire = choice_q ? (a_valid_i && a_ready_o)
                               : (b_valid_i && b_ready_o);
  assign result_fire = result_valid_o && result_ready_i;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      phase_q <= Idle;
      choice_q <= 1'b0;
      unused_seen_q <= 1'b0;
    end else begin
      case (phase_q)
        Idle: begin
          if (choice_valid_i) begin
            choice_q <= choice_i;
            unused_seen_q <= 1'b0;
            phase_q <= Evaluate;
          end
        end
        Evaluate: begin
          if (unused_fire) unused_seen_q <= 1'b1;
          if (result_fire) begin
            // The one-entry discard obligation outlives result delivery.
            phase_q <= (unused_seen_q || unused_fire) ? Idle : DrainUnused;
          end
        end
        DrainUnused: begin
          if (unused_fire) phase_q <= Idle;
        end
        default: phase_q <= Idle;
      endcase
    end
  end
endmodule : pit170_good
`default_nettype wire
```

**Why the correction works.** `unused_seen_q` remembers an unused input consumed
before the result. On result acceptance, the controller also counts an unused
input accepted on that same edge. If neither condition holds, `DrainUnused`
retains the old selector and accepts only the remaining old operand. No next
selector is admitted until both input streams have advanced exactly once for the
completed row. The output is still allowed to complete early.

**Evidence and limits:** 2,401 three-row sessions cover all eight selector patterns,
25 initial operand-delay pairs, four spacing choices, and three output-readiness
schedules, plus a directed late-token trace. An immutable logical-row scoreboard
checks 7,203 corrected outputs; separate input counters require every promised
operand to drain. The incorrect controller has 734 wrong output observations and
733 incomplete-drain sessions. The corrected controller produces 733 outputs
before the unused operand transfers, and 4,936 held-output observations are checked.
These finite binary histories do not prove arbitrary-length traffic, a cancellation
network, asynchronous operation, four-state runtime behavior, or an optimal
throughput implementation.

**Technical basis:** Cortadella and Kishinevsky,
[Synchronous Elastic Circuits with Early Evaluation and Token Counterflow](https://api.crossref.org/works/10.1145/1278480.1278587),
DAC 2007; the
[author-deposited extended report](https://upcommons.upc.edu/bitstreams/39b10af9-656f-47b7-9e53-12496c0db092/download),
sections 1 and 4.1–4.4, explains late-token cancellation and retained antitokens.
The controller here is an original, conservative one-row application, not a
reproduction of its latch controllers or formal verification campaign.

---

<a id="sv-pit-171"></a>

### SV-PIT-171: Injection consumes the last space required for ring movement

**Condition/symptom:** no storage overflow occurs, yet a ring reaches a full state
in which every packet waits for the next occupied slot. All destination sinks can
be ready and every packet can still be unable to reach its destination.

**Cause:** admission treats every empty slot as injectable capacity. Under a
registered movement rule that requires a previously empty destination, a transit
step moves a free slot backward, while injection consumes one. Admitting into the
last free slot removes the capacity needed to move existing work.

**Prevention:** distinguish injection from transit in the capacity model. Preserve
the free-space invariant required by the selected topology, packet granularity,
and movement rule; entry into an escape ring or a new dependency class may count
as injection too. Reconcile in-flight reservations when capacity information is
delayed. An implementation that permits atomic rotation through a full cycle has
a different movement contract and needs its own argument. See
[SV-ARC-042](sv-module-architecture.md#sv-arc-042),
[SV-ARC-038](sv-module-architecture.md#sv-arc-038), and
[SV-ARC-016](sv-module-architecture.md#sv-arc-016).

**Detection:** fill a dependency cycle with packets whose destinations lie beyond
their current slots. Check movement and delivery separately from capacity bounds.
Exercise concurrent injection and transit contention, the last permitted resident
packet, blocked destination sinks, and drain after arrivals stop. Prove or inspect
the progress invariant for the actual topology; increasing every FIFO depth alone
does not explain which space can safely be admitted.

**Context.** four one-packet ring slots. Complete alternatives. Each slot is at
one node numbered 0 through 3. A packet holds an eight-bit payload and a two-bit
destination. One injection request selects a node and holds all fields until its
valid-and-ready handshake. Packets move clockwise by one node on a rising edge
only if the next slot was empty before that edge. A packet at its destination
waits for that node's independent delivery handshake and does not continue around
the ring. Every payload is observable only while its delivery-valid bit is set.

An accepted injection has priority over transit into the same empty slot. All
other eligible movements and deliveries occur concurrently. The controller uses
an exact same-clock global occupancy; it does not borrow space from a delivery on
the current edge. The corrected unit admits at most three resident packets and
reserves one empty slot for transit. Its global reduction and one-slot buffering
are explanatory choices, not a proposed scalable physical router. Synchronous
active-low reset clears all four slots under coordinated cancellation by the owner.
All sampled inputs are known, injection fields remain stable while stalled, and
sinks hold no hidden resources needed by this ring.

The illustrated deadlock has destinations `[1, 2, 3, 0]` in slots 0 through 3.
Every packet must move, but none has an empty next slot. This is distinct from
[SV-PIT-140](#sv-pit-140): the present work is visible and publication is enabled;
movement is blocked by missing space, rather than a partial-batch threshold.

**Counterexample.**

```systemverilog
`default_nettype none
module pit171_bad (
  input  logic clk_i, rst_ni,
  input  logic inject_valid_i,
  input  logic [1:0] inject_node_i, inject_destination_i,
  input  logic [7:0] inject_data_i,
  output logic inject_ready_o,
  input  logic [3:0] delivery_ready_i,
  output logic [3:0] delivery_valid_o,
  output logic [3:0][7:0] delivery_data_o,
  output logic [3:0] occupied_o,
  output logic [3:0] move_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [3:0] valid_q, valid_d;
  logic [3:0][1:0] destination_q, destination_d;
  logic [3:0][7:0] data_q, data_d;
  logic [3:0] delivery_fire;
  logic [2:0] used_slots;
  logic inject_fire;

  assign occupied_o = valid_q;
  assign delivery_data_o = data_q;
  assign used_slots = {2'b00, valid_q[0]} + {2'b00, valid_q[1]}
                    + {2'b00, valid_q[2]} + {2'b00, valid_q[3]};
  // Wrong: a free target slot suffices for capacity safety, not ring progress.
  assign inject_ready_o = rst_ni && !valid_q[inject_node_i]
                        && (used_slots < 3'd4);
  assign inject_fire = inject_valid_i && inject_ready_o;

  always_comb begin
    delivery_valid_o = '0;
    move_o = '0;
    for (int unsigned node = 0; node < 4; node++) begin
      delivery_valid_o[node] = rst_ni && valid_q[node]
                            && (destination_q[node] == 2'(node));
      // Only a slot empty before this edge can receive transit traffic.
      move_o[node] = rst_ni && valid_q[node]
                   && (destination_q[node] != 2'(node))
                   && !valid_q[(node + 1) % 4]
                   && !(inject_fire && (inject_node_i == 2'((node + 1) % 4)));
    end
  end
  assign delivery_fire = delivery_valid_o & delivery_ready_i;

  always_comb begin
    valid_d = valid_q;
    destination_d = destination_q;
    data_d = data_q;
    for (int unsigned node = 0; node < 4; node++) begin
      if (delivery_fire[node] || move_o[node]) valid_d[node] = 1'b0;
    end
    for (int unsigned node = 0; node < 4; node++) begin
      if (move_o[node]) begin
        valid_d[(node + 1) % 4] = 1'b1;
        destination_d[(node + 1) % 4] = destination_q[node];
        data_d[(node + 1) % 4] = data_q[node];
      end
    end
    if (inject_fire) begin
      valid_d[inject_node_i] = 1'b1;
      destination_d[inject_node_i] = inject_destination_i;
      data_d[inject_node_i] = inject_data_i;
    end
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      valid_q <= '0;
      destination_q <= '0;
      data_q <= '0;
    end else begin
      valid_q <= valid_d;
      destination_q <= destination_d;
      data_q <= data_d;
    end
  end
endmodule : pit171_bad
`default_nettype wire
```

**Why it is incorrect.** Successive injections into slots 0, 1, 2, and 3 can each
win over the older packet trying to advance into that slot. The fourth admission
fills the ring without exceeding any local capacity. With the stated destinations,
no packet is locally deliverable, and no transfer can create an empty slot.

**Example.**

```systemverilog
`default_nettype none
module pit171_good (
  input  logic clk_i, rst_ni,
  input  logic inject_valid_i,
  input  logic [1:0] inject_node_i, inject_destination_i,
  input  logic [7:0] inject_data_i,
  output logic inject_ready_o,
  input  logic [3:0] delivery_ready_i,
  output logic [3:0] delivery_valid_o,
  output logic [3:0][7:0] delivery_data_o,
  output logic [3:0] occupied_o,
  output logic [3:0] move_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [3:0] valid_q, valid_d;
  logic [3:0][1:0] destination_q, destination_d;
  logic [3:0][7:0] data_q, data_d;
  logic [3:0] delivery_fire;
  logic [2:0] used_slots;
  logic inject_fire;

  assign occupied_o = valid_q;
  assign delivery_data_o = data_q;
  assign used_slots = {2'b00, valid_q[0]} + {2'b00, valid_q[1]}
                    + {2'b00, valid_q[2]} + {2'b00, valid_q[3]};
  // Injection leaves one globally reserved empty slot; transit may use it.
  assign inject_ready_o = rst_ni && !valid_q[inject_node_i]
                        && (used_slots < 3'd3);
  assign inject_fire = inject_valid_i && inject_ready_o;

  always_comb begin
    delivery_valid_o = '0;
    move_o = '0;
    for (int unsigned node = 0; node < 4; node++) begin
      delivery_valid_o[node] = rst_ni && valid_q[node]
                            && (destination_q[node] == 2'(node));
      // Only a slot empty before this edge can receive transit traffic.
      move_o[node] = rst_ni && valid_q[node]
                   && (destination_q[node] != 2'(node))
                   && !valid_q[(node + 1) % 4]
                   && !(inject_fire && (inject_node_i == 2'((node + 1) % 4)));
    end
  end
  assign delivery_fire = delivery_valid_o & delivery_ready_i;

  always_comb begin
    valid_d = valid_q;
    destination_d = destination_q;
    data_d = data_q;
    for (int unsigned node = 0; node < 4; node++) begin
      if (delivery_fire[node] || move_o[node]) valid_d[node] = 1'b0;
    end
    for (int unsigned node = 0; node < 4; node++) begin
      if (move_o[node]) begin
        valid_d[(node + 1) % 4] = 1'b1;
        destination_d[(node + 1) % 4] = destination_q[node];
        data_d[(node + 1) % 4] = data_q[node];
      end
    end
    if (inject_fire) begin
      valid_d[inject_node_i] = 1'b1;
      destination_d[inject_node_i] = inject_destination_i;
      data_d[inject_node_i] = inject_data_i;
    end
  end
  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      valid_q <= '0;
      destination_q <= '0;
      data_q <= '0;
    end else begin
      valid_q <= valid_d;
      destination_q <= destination_d;
      data_q <= data_d;
    end
  end
endmodule : pit171_good
`default_nettype wire
```

**Why the correction works within this scope.** Injection cannot consume the final
empty slot. Transit preserves the number of occupied slots and delivery reduces
it. With no new injection and all sinks ready, any nonempty state with at least one
empty slot has either a packet ready for local delivery or a packet immediately
before an empty slot that can advance. The sum of each resident packet's remaining
clockwise hops plus one delivery decreases on every such round. That argument is
for the stated ring, movement rule, and drain conditions. Deadlock freedom does
not establish starvation freedom under an unbounded stream of competing injections.

**Evidence and limits:** the RTL campaign exercises all 65,536 combinations of
four injection-node/destination pairs under three sink schedules, plus the directed
fill sequence: 196,609 sessions and 786,436 corrected deliveries. Independent
accepted-owner accounting checks payload identity, destination, exactly-once
delivery, and occupancy conservation. Corrected occupancy never exceeds three.
The incorrect unit ends in 9,685 full cyclic-wait states across those sessions.
All corrected sessions drain within the tested 40-cycle window; that observation
is not a universal timing bound for arbitrary backpressure.

A separate mathematical enumeration covers all 625 assignments of empty or one
of four destinations to four slots. All 369 bubble-admissible states, including
the empty state, drain under no injection and always-ready sinks; the enumeration
visits 1,688 drain transitions and observes a maximum of ten rounds. The simple
remaining-work rank is bounded by twelve for three packets. Eighty-one full
assignments have no local delivery and no enabled movement. This calculation is
not an exhaustive RTL reachability proof, a wormhole/flit theorem, a distributed
credit implementation, or a general NoC fairness result.

**Technical basis:** Puente, Izu, Beivide, Gregorio, Vallejo, and Prellezo,
[The Adaptive Bubble Router](https://doi.org/10.1006/jpdc.2001.1746),
Journal of Parallel and Distributed Computing 61(9), 1180–1208 (2001),
[author-hosted version](https://www.ce.unican.es/pdf/BUBBLE-JPDC-2001.pdf),
sections 2.1–2.3.1. Its flow-control derivation distinguishes circulation from
injection, includes a ring-wide free-space formulation, and treats starvation
separately. The four-slot RTL and finite campaigns are original teaching fixtures;
they do not reproduce its adaptive VCT router or performance results.

---

<a id="sv-pit-172"></a>

### SV-PIT-172: A partial ordinary store preserves a capability's provenance tag

**Condition/symptom:** an ordinary byte write changes a stored authority-bearing
value while its out-of-band validity tag remains set. A later consumer interprets
the changed fields as authentic capability authority. A same-value ordinary write
can also violate the promised provenance transition even though no data bit changes.

**Cause:** tag updates are treated as full-word replacement metadata or are keyed
only to data-value changes. A provenance tag describes how a value was established;
it is not a checksum that can be retained or recomputed from the resulting bytes.

**Prevention:** specify tag effects by accepted operation class and affected granule.
Every overlapping ordinary store must invalidate the old capability provenance,
including partial and same-value stores. A trusted full capability store may copy
a source tag together with its complete value. Keep data and tag updates atomic
at their observation boundary. Include every store path, such as DMA or debug,
and every affected granule of an unaligned or wide transaction. Such system paths
are integration obligations, not implemented by the single-granule fixture below.
See [SV-SEC-005](sv-compliance.md#sv-sec-005) and
[SV-ARC-008](sv-module-architecture.md#sv-arc-008).

**Detection:** compare byte contents and provenance independently against an
operation-level reference. Exercise each partial mask, no-op masks, same-value
writes, unaccepted requests, invalid partial capability stores, and both source
tag values. Verify that an ordinary write cannot manufacture or preserve authority
from a preexisting tagged granule. A data-only scoreboard cannot establish this.

**Context.** one toy capability-tagged two-byte granule. These complete units
have a synchronous active-low reset and a single accepted-write boundary: a
rising edge with `write_valid_i`, outside reset, unless `write_error_o` rejects it.
There is no backpressure or outstanding response. `authorized_cap_store_i` is a
trusted upstream classification, asserted only for an authorized capability-store
operation whose source payload and out-of-band `source_tag_i` have already been
validated together. It is not a software-writable permission bit. The fixture does
not establish that upstream authority or a CHERI instruction decoder.

A capability store requires both byte enables; a partial capability store is
rejected without changing state. A full capability store copies the complete data
and source tag, including a zero tag. An ordinary store updates enabled bytes,
ignores `source_tag_i`, and clears the granule tag when any byte is enabled. A zero
mask is an accepted no-op. Outputs expose the settled registered value and tag;
reset clears both. All inputs are stable known binary values at the sampling edge.
This 16-bit layout is an explanatory provenance fixture, not a CHERI encoding.

**Counterexample.**

```systemverilog
`default_nettype none
module pit172_bad (
  input  logic clk_i, rst_ni,
  input  logic write_valid_i,
  input  logic authorized_cap_store_i,
  input  logic source_tag_i,
  input  logic [1:0] byte_enable_i,
  input  logic [15:0] write_data_i,
  output logic [15:0] read_data_o,
  output logic tag_o,
  output logic write_error_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [15:0] data_q;
  logic tag_q;

  assign read_data_o = data_q;
  assign tag_o = tag_q;
  assign write_error_o = rst_ni && write_valid_i &&
      authorized_cap_store_i && (byte_enable_i != 2'b11);

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      data_q <= '0;
      tag_q <= 1'b0;
    end else if (write_valid_i && !write_error_o) begin
      if (authorized_cap_store_i) begin
        // The capability value, source tag, and store authority are trusted inputs.
        data_q <= write_data_i;
        tag_q <= source_tag_i;
      end else begin
        for (int unsigned lane = 0; lane < 2; lane++) begin
          if (byte_enable_i[lane]) begin
            data_q[8*lane +: 8] <= write_data_i[8*lane +: 8];
          end
        end
        // Wrong: a partial data overwrite retains capability provenance.
        if (&byte_enable_i) tag_q <= 1'b0;
      end
    end
  end
endmodule : pit172_bad
`default_nettype wire
```

**Why this is incorrect:** only an ordinary full-word overwrite clears `tag_q`.
Start with trusted tagged data `16'h0000`, and interpret bit zero as a toy write
permission. An ordinary low-byte store of `8'h01` produces tagged `16'h0001`:
the permission changed without a legitimate capability derivation. An ordinary
store of the same byte value still must clear the tag under the stated contract.

**Example.**

```systemverilog
`default_nettype none
module pit172_good (
  input  logic clk_i, rst_ni,
  input  logic write_valid_i,
  input  logic authorized_cap_store_i,
  input  logic source_tag_i,
  input  logic [1:0] byte_enable_i,
  input  logic [15:0] write_data_i,
  output logic [15:0] read_data_o,
  output logic tag_o,
  output logic write_error_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [15:0] data_q;
  logic tag_q;

  assign read_data_o = data_q;
  assign tag_o = tag_q;
  assign write_error_o = rst_ni && write_valid_i &&
      authorized_cap_store_i && (byte_enable_i != 2'b11);

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      data_q <= '0;
      tag_q <= 1'b0;
    end else if (write_valid_i && !write_error_o) begin
      if (authorized_cap_store_i) begin
        // The capability value, source tag, and store authority are trusted inputs.
        data_q <= write_data_i;
        tag_q <= source_tag_i;
      end else begin
        for (int unsigned lane = 0; lane < 2; lane++) begin
          if (byte_enable_i[lane]) begin
            data_q[8*lane +: 8] <= write_data_i[8*lane +: 8];
          end
        end
        // Every overlapping ordinary store destroys the old capability provenance.
        if (|byte_enable_i) tag_q <= 1'b0;
      end
    end
  end
endmodule : pit172_good
`default_nettype wire
```

**Why the correction works within this scope:** data and tag change at the same
clocked boundary. A nonempty ordinary mask always clears the tag, independently
of the values written. Only the trusted, complete capability-store path copies a
source tag. A rejected or nonaccepted write changes neither. This does not prove
bounds checking, permission derivation, physical tag storage, cache coherence,
alias handling, multi-granule atomicity, or protection against faults in the tag.

**Evidence and limits:** 16,464 finite histories yield 65,856 sampled state rows.
They cover eight initial words, both source-tag values, all four masks, and 256
paired new-byte values, plus explicit same-value and nonaccepted operations.
Every byte value is swept, but the complete old/new 32-bit cross-product and
arbitrary histories are not enumerated. An independent byte-array/provenance
reference agrees with the corrected unit; 8,224 incorrect tag-state observations
are exposed. Twenty-two sampled partial stores retain the same data while the
reference requires provenance invalidation. Both variants retain the same data
and rejected-operation behavior, isolating the tag defect.

**Technical basis:** Woodruff et al.,
[The CHERI capability model: Revisiting RISC in an age of
risk][ref-the-cheri-capability-model-revisiting-risc-in-an-age],
ISCA 2014, section 4.2, explains clearing a tag on non-capability stores. Watson
et al., [CHERI ISA Version 8](https://www.cl.cam.ac.uk/techreports/UCAM-CL-TR-951.pdf),
section 3.5.2, describes affected granules and atomic tag/data updates. These are
original research and architecture sources. The two-byte format, permission-bit
trace, modules, and finite histories here are original teaching artifacts; no
CHERI implementation or upstream vulnerability is claimed to have been reproduced.

---

<a id="sv-pit-173"></a>

### SV-PIT-173: An inner corrector amplifies errors beyond the outer decoder's assumption

**Condition/symptom:** individually plausible error-correcting layers compose into
a silent wrong response. The raw fault count satisfies the system's advertised
budget, but a preceding correction changes the positions and number of errors
seen by the next decoder.

**Cause:** the outer decoder is qualified against raw faults as though its input
were unmodified memory. An inner single-error corrector can miscorrect a
multiple-error word, adding a flip to a previously correct position. Correction
budgets cannot be added without analyzing the composed encoding and decoding maps.

**Prevention:** state the error model at each transformation boundary. Qualify the
outer scheme against all post-correction patterns admitted by the inner decoder
and original fault model. Select correction, detection-only, erasure signaling,
or other policies from that composition argument. Preserve the meaning of error
and response validity. An unreported inner correction or a valid final syndrome
is not a count of physical faults. See
[SV-ARC-043](sv-module-architecture.md#sv-arc-043),
[SV-VER-023](sv-compliance.md#sv-ver-023), and
[SV-SEC-019](sv-compliance.md#sv-sec-019).

**Detection:** inject at the declared raw codeword locations, including parity
positions. Independently enumerate the mathematical codebook and compare the
full decoder composition with the originally stored data. Check successful
single-error recovery separately from multiple-error rejection and silent
corruption. Injecting the same number of bits only after the inner decoder tests
a different model and can miss its amplification.

**Context.** a fixed concatenated repetition/Hamming code. The stored logical
bit `b` is first encoded as the four-bit outer word `{4{b}}`, then encoded with a
binary Hamming(7,4) code. Its one-based parity positions are 1, 2, and 4; data
positions 3, 5, 6, and 7 carry outer bits 0 through 3. Consequently the two complete
stored codewords are `7'b0000000` and `7'b1111111`. The raw received word may have
zero, one, or two bit flips before the inner SEC decoder. The decoder, request
qualifier, and output logic themselves are trusted and fault-free. Known binary
inputs settle combinationally; there is no sequential memory, timing fault, or
four-state contract in this fixture.

For a qualified request, the system contract requires the correct response for
zero or one raw flip, and an error response with no data validity for two raw
flips. `data_o` is zero when response validity is low. The incorrect outer policy
corrects a single flipped repetition bit by nearest-word decoding and rejects the
two-versus-two tie; the tie is explicitly an error, not an arbitrary winner. Its
mistake is applying that policy to a composition that can deliver three outer
errors. Neither unit estimates the original fault count from a syndrome.

**Counterexample.**

```systemverilog
`default_nettype none
module pit173_bad (
  input  logic request_valid_i,
  input  logic [6:0] raw_word_i,
  output logic response_valid_o,
  output logic data_o,
  output logic error_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [2:0] syndrome;
  logic [3:0] outer_word;
  int ones;

  // Hamming positions are one-based; raw_word_i[0] is position 1.
  assign syndrome[0] = raw_word_i[0] ^ raw_word_i[2] ^
      raw_word_i[4] ^ raw_word_i[6];
  assign syndrome[1] = raw_word_i[1] ^ raw_word_i[2] ^
      raw_word_i[5] ^ raw_word_i[6];
  assign syndrome[2] = raw_word_i[3] ^ raw_word_i[4] ^
      raw_word_i[5] ^ raw_word_i[6];
  // Extract the four data positions after the inner SEC correction.
  assign outer_word = {
    raw_word_i[6] ^ (syndrome == 3'd7),
    raw_word_i[5] ^ (syndrome == 3'd6),
    raw_word_i[4] ^ (syndrome == 3'd5),
    raw_word_i[2] ^ (syndrome == 3'd3)
  };

  // Wrong composition: assume at most one error remains in this four-bit word.
  assign ones = $countones(outer_word);
  assign response_valid_o = request_valid_i && (ones != 32'sd2);
  assign data_o = response_valid_o && (ones > 32'sd2);
  assign error_o = request_valid_i && (ones == 32'sd2);
endmodule : pit173_bad
`default_nettype wire
```

**Why this is incorrect:** with original `b=0`, raw flips at Hamming positions 3
and 5 produce syndrome 6. The inner decoder flips data position 6 as well, so its
outer word is `4'b0111`. The outer majority then releases `1` with no error.
Two raw flips became three outer data errors and a wrong accepted logical bit.

**Example.**

```systemverilog
`default_nettype none
module pit173_good (
  input  logic request_valid_i,
  input  logic [6:0] raw_word_i,
  output logic response_valid_o,
  output logic data_o,
  output logic error_o
);
  timeunit 1ns;
  timeprecision 1ps;
  logic [2:0] syndrome;
  logic [3:0] outer_word;


  // Hamming positions are one-based; raw_word_i[0] is position 1.
  assign syndrome[0] = raw_word_i[0] ^ raw_word_i[2] ^
      raw_word_i[4] ^ raw_word_i[6];
  assign syndrome[1] = raw_word_i[1] ^ raw_word_i[2] ^
      raw_word_i[5] ^ raw_word_i[6];
  assign syndrome[2] = raw_word_i[3] ^ raw_word_i[4] ^
      raw_word_i[5] ^ raw_word_i[6];
  // Extract the four data positions after the inner SEC correction.
  assign outer_word = {
    raw_word_i[6] ^ (syndrome == 3'd7),
    raw_word_i[5] ^ (syndrome == 3'd6),
    raw_word_i[4] ^ (syndrome == 3'd5),
    raw_word_i[2] ^ (syndrome == 3'd3)
  };

  // Detect-only outer policy for the specified raw-error composition.
  assign response_valid_o = request_valid_i &&
      ((outer_word == 4'b0000) || (outer_word == 4'b1111));
  assign data_o = response_valid_o && (outer_word == 4'b1111);
  assign error_o = request_valid_i && !response_valid_o;
endmodule : pit173_good
`default_nettype wire
```

**Why the correction works within this scope:** the outer layer accepts only an
exact repetition codeword. The inner Hamming decoder repairs every admitted
single raw flip. Every admitted two-flip pattern leaves a nonuniform outer word
and is rejected. The finite codebook enumeration establishes those statements
for the stated bit mapping and decoder. This policy changes the outer layer's
correction behavior deliberately; it is not a universal prescription to disable
outer ECC, and it does not promise recovery from arbitrary inner faults.

**Evidence and limits:** all 256 binary combinations of the seven-bit raw word and
request qualifier were executed. An independent oracle enumerates all sixteen
valid Hamming codewords and finds the unique nearest codeword by Hamming distance;
it does not reuse the RTL syndrome equations. The composed safety checks cover
all 58 original-bit/fault assignments with zero, one, or two raw flips: 2 no-fault,
14 single-flip, and 42 double-flip assignments. The incorrect composition silently
corrupts six double-flip assignments. The corrected composition returns all sixteen
no/single-error cases correctly and rejects all 42 double-error cases. Outside
the declared budget, sixteen original-bit/fault assignments of weight six or seven
produce wrong corrected-unit accepts; they remain recorded rather than being
promoted into a larger fault guarantee. No DRAM chip, physical injection campaign,
unknown on-die code, or arbitrary-width code is qualified by this example.

**Technical basis:** Patel et al.,
[Understanding and Modeling On-Die Error Correction in Modern
DRAM][ref-understanding-and-modeling-on-die-error-correction-i],
DSN 2019, sections 3.3–4.2, models decoding as an error-transforming map and
explains miscorrection. Their
[Bit-Exact ECC Recovery (BEER)](https://people.inf.ethz.ch/omutlu/pub/BEER-bit-exact-ECC-recovery_micro20.pdf),
MICRO 2020, sections 2.2, 3.3, and 7.2.1, explains why a second mitigation layer
must account for the first layer's behavior. The fixed concatenated code and
counterexample above are original deductions; no BEER/EINSim execution, inferred
manufacturer matrix, reported device result, or source-paper performance claim
is transferred to these modules.

---

<a id="sv-pit-174"></a>

### SV-PIT-174: Intermediate rounding creates a false final midpoint

**Condition/symptom:** a format-conversion path uses nearest-even rounding at both
stages, yet its final value differs from directly rounding the original input to
the destination format. Each individual rounder can be correct for its local input.

**Cause:** the first rounding discards which side of a final-format midpoint held
the original value. The second stage treats the newly created midpoint as an exact
tie. At `9/16`, rounding first to quarters gives `1/2`; rounding that value to the
nearest even integer gives zero, whereas direct nearest-even integer rounding gives
one. A larger intermediate format alone does not eliminate this phenomenon.

**Prevention:** apply [SV-RTL-019](sv-code-standard.md#sv-rtl-019) to the complete
conversion path. Prefer a single final rounding when the necessary bits can be
retained. Otherwise preserve enough residual information or use a justified staged
rounding construction. In the fixed binary lattice below, round-to-odd at a format
with two extra fractional bits preserves the side of the final midpoint. Exact
intermediate values remain exact. Round-to-odd means choosing an adjacent odd
lattice index for an inexact value; it does not mean nearest with ties-to-odd.

**Detection:** test original inputs just above and below every destination midpoint,
both signs, exact intermediate values, and destination endpoints. Compare against
an exact single-rounding reference. Local tests of each rounder, or checking an
error of at most one output unit, can miss an incorrect final tie decision.

**Context.** a signed two-stage format conversion. These complete combinational
alternatives admit every known nine-bit signed input, interpreted as its signed
integer value divided by 16 (`W=9`, `F=4`). The six-bit signed output is the nearest
integer, with ties to even. The internal eight-bit format has two fractional bits;
all intermediate and final rounded values fit, so neither stage clips or wraps.
There is no arithmetic, rescaling, or other quantization between the two rounding
operations. The intermediate representation is private and is not required to be
a nearest-rounded externally visible result.

**Counterexample.**

```systemverilog
`default_nettype none
module pit174_bad (
  input  logic signed [8:0] sample_f4_i,
  output logic signed [5:0] result_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef logic signed [7:0] intermediate_t;
  typedef logic signed [5:0] result_t;
  logic signed [8:0] floor_f2;
  intermediate_t intermediate_f2, floor_integer;
  logic increment_f2, increment_integer;

  // First nearest-even rounding: four fractional bits become two.
  assign floor_f2 = sample_f4_i >>> 2;
  assign increment_f2 = sample_f4_i[1] &&
      (sample_f4_i[0] || floor_f2[0]);
  assign intermediate_f2 = intermediate_t'(
      floor_f2 + $signed({8'b0, increment_f2}));

  // Second nearest-even rounding can mistake a created midpoint for an exact tie.
  assign floor_integer = intermediate_f2 >>> 2;
  assign increment_integer = intermediate_f2[1] &&
      (intermediate_f2[0] || floor_integer[0]);
  assign result_o = result_t'(
      floor_integer + $signed({7'b0, increment_integer}));
endmodule : pit174_bad
`default_nettype wire
```

The first rounder correctly produces a nearest-even quarter value; that local
accuracy is insufficient for the specified final conversion. The second rounder
cannot recover whether an even-index midpoint was exact or newly created.

**Example.**

```systemverilog
`default_nettype none
module pit174_good (
  input  logic signed [8:0] sample_f4_i,
  output logic signed [5:0] result_o
);
  timeunit 1ns;
  timeprecision 1ps;
  typedef logic signed [7:0] intermediate_t;
  typedef logic signed [5:0] result_t;
  logic signed [8:0] floor_f2;
  intermediate_t intermediate_f2, floor_integer;
  logic increment_f2, increment_integer;

  // Preserve exact values; otherwise choose the adjacent odd lattice index.
  assign floor_f2 = sample_f4_i >>> 2;
  assign increment_f2 = (|sample_f4_i[1:0]) && !floor_f2[0];
  assign intermediate_f2 = intermediate_t'(
      floor_f2 + $signed({8'b0, increment_f2}));

  // The two remaining fractional bits preserve the side of each final midpoint.
  assign floor_integer = intermediate_f2 >>> 2;
  assign increment_integer = intermediate_f2[1] &&
      (intermediate_f2[0] || floor_integer[0]);
  assign result_o = result_t'(
      floor_integer + $signed({7'b0, increment_integer}));
endmodule : pit174_good
`default_nettype wire
```

An exact final midpoint has an even index in the quarter lattice. An inexact
intermediate value is forced to an adjacent odd index, so it cannot become that
midpoint. The final nearest-even operation therefore retains the correct direction.
For negative two's-complement inputs, the arithmetic shift supplies a floor and
the discarded low bits supply its nonnegative remainder; selecting the adjacent
odd index is symmetric across signs. This is a fixed-width conversion argument,
not permission to substitute round-to-odd inside arbitrary arithmetic algorithms.
Changing the spacing, range, intervening arithmetic, or externally promised
intermediate rounding requires a new argument.

**Evidence and limits:** all 512 signed inputs were simulated. An independent exact
`Fraction` reference computes single nearest-integer rounding without reproducing
the RTL's shifts, slices, guard bits, or sticky predicate. The incorrect design
disagrees on 64 inputs; the corrected design agrees on all 512. The directed raw
input nine gives incorrect zero and corrected one. This does not qualify arbitrary
formats, floating-point special values, four-state behavior, or physical timing.

**Technical basis:** Boldo and Melquiond's
[When double rounding is odd](https://guillaume.melquiond.fr/doc/05-imacs17_1-article.pdf),
IMACS 2005, sections II–III, and their
[Emulation of FMA and correctly-rounded sums: proved algorithms using rounding to
odd](https://guillaume.melquiond.fr/doc/08-tc.pdf),
IEEE Transactions on Computers 57(4), 2008, sections II–III, especially Theorem 3,
analyze double rounding and prove a round-to-odd construction under explicit
precision and exponent hypotheses. Their Coq proofs are research evidence for
their mathematical models. These fixed-point SV units and finite test are original
teaching artifacts; the authors' floating-point proof was not rerun or transferred
to this RTL. This mechanism is distinct from changing an arithmetic reduction order
in [SV-PIT-084](#sv-pit-084) and from choosing the wrong midpoint policy in
[SV-PIT-098](#sv-pit-098).

---

<a id="sv-pit-175"></a>

### SV-PIT-175: A stage count silently replaces the hyperbolic CORDIC shift schedule

**Condition/symptom:** adding stages to a hyperbolic angle reducer improves the
last local step size but leaves a large residual for some inputs, including zero.
Every individual add/subtract operation can be correct.

**Cause:** the implementation equates an execution-stage number with a strictly
increasing shift index. In the classic binary hyperbolic CORDIC schedule, selected
indices repeat: `4, 13, 40, 121, ...`, with the next repeated index equal to three
times the previous one plus one. Without the required repetition, the remaining
microrotations can be too small to undo an earlier choice. More small late steps
do not necessarily repair that gap.

**Prevention:** record the complete ordered iteration schedule as part of the
algorithm contract in [SV-ARC-023](sv-module-architecture.md#sv-arc-023). Distinguish
execution stages, shift indices, table addresses, and latency. A complete CORDIC
implementation must use the same schedule for all participating coordinates and
for its gain compensation. Generalizing a loop bound also requires generalizing
the repetition schedule, convergence range, constant precision, and error argument.

**Detection:** include zero, range endpoints, and inputs near changes in the greedy
direction decisions. Check a global decomposition identity and the advertised
residual bound against independently generated constants. Count-only checks and
tests of the final microrotation's size do not establish convergence.

**Context.** the angle-decomposition subproblem. Each complete combinational
unit accepts a known signed input with twelve fractional bits. The admitted raw
range is `[-4096,4096]`, representing `[-1,1]` radians. Thirteen greedy rotations
produce direction bits and a signed residual in the same scale. A direction bit
of one subtracts that stage's table angle; zero adds it. At a zero residual the
selected direction is subtraction. The table is nearest-even quantization of
`4096 * atanh(2**(-shift_index))`. The required residual magnitude is at most one
raw unit, or `2**(-12)` radians, throughout this finite input domain.

The two alternatives use the same number of execution stages. The incorrect one
uses shifts one through thirteen; the corrected one repeats shift four and ends
at shift twelve. Separate per-stage signals describe an acyclic feed-forward
chain. There is no clock or transaction protocol in this small unit. It does not
compute the `x/y` coordinates, hyperbolic functions, or gain correction.

**Counterexample.**

```systemverilog
`default_nettype none
module pit175_bad (
  input  logic signed [13:0] angle_rad_f12_i,
  output logic signed [14:0] residual_rad_f12_o,
  output logic        [12:0] subtract_o
);
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic signed [14:0] AngleRadF12 [1:13] = '{
    15'sd2250, 15'sd1046, 15'sd515, 15'sd256, 15'sd128,
    15'sd64, 15'sd32, 15'sd16, 15'sd8, 15'sd4,
    15'sd2, 15'sd1, 15'sd1
  };
  for (genvar stage = 0; stage < 13; stage++) begin : gen_rotation
    // Wrong: a stage count is treated as a strictly increasing shift index.
    localparam int unsigned ShiftIndex = stage + 1;
    logic signed [14:0] before_rad_f12, after_rad_f12;
    logic subtract;
    if (stage == 0) begin : gen_input
      assign before_rad_f12 = $signed({angle_rad_f12_i[13], angle_rad_f12_i});
    end else begin : gen_previous
      assign before_rad_f12 = gen_rotation[stage - 1].after_rad_f12;
    end
    assign subtract = (before_rad_f12 >= 15'sd0);
    assign subtract_o[stage] = subtract;
    assign after_rad_f12 = subtract
        ? before_rad_f12 - AngleRadF12[ShiftIndex]
        : before_rad_f12 + AngleRadF12[ShiftIndex];
  end
  assign residual_rad_f12_o = gen_rotation[12].after_rad_f12;
endmodule : pit175_bad
`default_nettype wire
```

For a zero input, the final residual is `-177` raw units. The extra small angle at
shift thirteen cannot replace the omitted repetition of the much larger angle at
shift four.

**Example.**

```systemverilog
`default_nettype none
module pit175_good (
  input  logic signed [13:0] angle_rad_f12_i,
  output logic signed [14:0] residual_rad_f12_o,
  output logic        [12:0] subtract_o
);
  timeunit 1ns;
  timeprecision 1ps;
  localparam logic signed [14:0] AngleRadF12 [1:13] = '{
    15'sd2250, 15'sd1046, 15'sd515, 15'sd256, 15'sd128,
    15'sd64, 15'sd32, 15'sd16, 15'sd8, 15'sd4,
    15'sd2, 15'sd1, 15'sd1
  };
  for (genvar stage = 0; stage < 13; stage++) begin : gen_rotation
    // Thirteen stages execute shifts 1,2,3,4,4,5,...,12.
    localparam int unsigned ShiftIndex = (stage < 4) ? stage + 1 : stage;
    logic signed [14:0] before_rad_f12, after_rad_f12;
    logic subtract;
    if (stage == 0) begin : gen_input
      assign before_rad_f12 = $signed({angle_rad_f12_i[13], angle_rad_f12_i});
    end else begin : gen_previous
      assign before_rad_f12 = gen_rotation[stage - 1].after_rad_f12;
    end
    assign subtract = (before_rad_f12 >= 15'sd0);
    assign subtract_o[stage] = subtract;
    assign after_rad_f12 = subtract
        ? before_rad_f12 - AngleRadF12[ShiftIndex]
        : before_rad_f12 + AngleRadF12[ShiftIndex];
  end
  assign residual_rad_f12_o = gen_rotation[12].after_rad_f12;
endmodule : pit175_good
`default_nettype wire
```

The repeated fourth shift supplies the missing correction range. In this specific
thirteen-stage schedule no shift thirteen is reached, so the next required repeat
does not occur yet. The conditional stage mapping is deliberately fixed to this
case; extending it unchanged to a larger stage count is not a general scheduler.

**Evidence and limits:** all 8,193 admitted Q12 input values were simulated. The
corrected residual magnitude is at most one raw unit for every input; the
incorrect unit violates that bound on 433 inputs and reaches magnitude 177. For
both alternatives, 16,386 independent reconstruction checks verify that the
original input equals the signed sum of its declared table angles plus its
reported residual. This oracle does not replay the greedy recurrence. Table
constants independently generated with 80- and 120-digit Decimal logarithms agree
with the source. That numerical agreement is not an interval-certified proof of
transcendental rounding. No full CORDIC function, arbitrary precision, pipeline,
four-state runtime, PPA, or physical implementation is qualified by this fixture.

**Technical basis:** J. S. Walther,
[A unified algorithm for elementary functions][ref-a-unified-algorithm-for-elementary-functions],
Spring Joint Computer Conference, 1971, printed pages 379–383 were visually read;
the convergence scheme, equations 22–33, Table II, and the use-of-shifters section
on page 381 specify the repeated hyperbolic sequence. Its real-valued convergence
reasoning motivates the schedule. The quantized constants, finite Q12 domain,
residual contract, modules, and enumeration above are original examples. This is
a schedule defect, separate from changing a feedback recurrence by inserting a
register in [SV-PIT-123](#sv-pit-123).

---

<a id="debug-header-case-study"></a>

## Documentation case study: a debug header describes a different artifact

Consider three processor debug modules during source inspection.

All three headers describe a nonsynthesizable formal harness with proof stimulus,
while their bodies implement the functional RTL summarized below. This discrepancy
illustrates [SV-DOC-001](sv-documentation.md#sv-doc-001) and
[SV-DOC-002](sv-documentation.md#sv-doc-002): descriptions must match actual responsibility,
ports, processes, and instances.

| Source | Observed implementation | Contract to document |
| --- | --- | --- |
| debug_unit_breakpoint.sv | Enable-qualified combinational PC comparison; no clock or run-control state machine in this module. | Describe the comparator and identify who qualifies the instruction and acknowledges halt. |
| debug_unit_debug_regs.sv | Samples PC/opcode/state/status each clock and accumulates halt/fault flags; reset initializes them, including a specific SHCSR value. | Specify age, layout, validity, sticky behavior, and reset clearing. Atomic reads across addresses need an additional integration contract. |
| debug_unit_instruction_trace.sv | Registers valid and PC/opcode; retains payload when input is invalid; has no ready signal or FIFO. | Name the capture event and valid cycle, then define delivery capacity and loss policy in the consumer integration. |

**Example, a truthful header for a comparator.** This is an original illustrative
header for the first module in the table.

```systemverilog
// Combinational breakpoint address comparator.
// hit_o is high when enable_i is high and the two PC values match.
// The integrating run controller owns instruction qualification and halt timing.
// This module contains no clocked state and is not a formal harness.
```

The final column lists the interface properties an integrator still has to establish. Core-PC versus SoC-CSR age differences
and bridge command/timeout behavior are adjacent integration questions, not behavior
attributed to these three isolated modules. The corresponding architecture contracts
are [SV-ARC-031 through SV-ARC-036](sv-module-architecture.md#observability-and-debug).

---

<a id="documentation-extraction-failure"></a>

## Documentation extraction case: a successful build omits the API

In the exercised `sphinx-systemverilog 0.6.2` / MyST profile, direct
`{autosvpackage}` / `{autosvmodule}` fences previously returned Sphinx exit code zero,
rendered RST as text, and did not register the required SV objects. The expected-symbol
inventory detected that omission. The working profile embeds these RST directives
inside MyST `eval-rst`, then validates the inventory independently of the build exit code.
The [documentation workflow](sv-documentation.md#documentation-flow) describes the inventory check.

**Example, the working directive body.** Inside a MyST `eval-rst` fence, use the
RST directive below. The full fence spelling and executable configuration belong to
[SV-DOC-020](sv-documentation.md#sv-doc-020),
[SV-DOC-024](sv-documentation.md#sv-doc-024), and
[SV-DOC-030](sv-documentation.md#sv-doc-030).

```rst
.. autosvmodule:: doc_register
```

This is a qualification result for the recorded plugin profile, not a claim that
every future MyST or Sphinx extension version behaves the same way.

---

<a id="cwe-cve"></a>

## 8. CWE: weakness classes and mapping boundaries

CWE identifies a weakness class; CVE identifies a disclosed vulnerability. The
[CWE-1194 Hardware Design view](https://cwe.mitre.org/data/definitions/1194.html)
is a navigation index: MITRE explicitly prohibits mapping a vulnerability to that
view identifier. The concrete cause determines the appropriate specific entry.
A CWE title is not an automatic diagnosis of an RTL file.

This selection is an engineering review catalog, not an exhaustive classification
or automatic mapping. Official English names are retained for lookup and auditing.

| Weakness | Official name | Review question | Related requirements |
| --- | --- | --- | --- |
| [CWE-1191](https://cwe.mitre.org/data/definitions/1191.html) | On-Chip Debug and Test Interface With Improper Access Control | Who can obtain access through debug or test? | [SV-SEC-009](sv-compliance.md#sv-sec-009), [SV-SEC-010](sv-compliance.md#sv-sec-010) |
| [CWE-1231](https://cwe.mitre.org/data/definitions/1231.html) | Improper Prevention of Lock Bit Modification | Can an unauthorized path clear a lock? | [SV-SEC-008](sv-compliance.md#sv-sec-008) |
| [CWE-1234](https://cwe.mitre.org/data/definitions/1234.html) | Hardware Internal or Debug Modes Allow Override of Locks | Can an internal mode bypass protection? | [SV-SEC-008](sv-compliance.md#sv-sec-008), [SV-SEC-010](sv-compliance.md#sv-sec-010) |
| [CWE-1239](https://cwe.mitre.org/data/definitions/1239.html) | Improper Zeroization of Hardware Register | Can the next owner observe the previous owner's state? | [SV-SEC-011](sv-compliance.md#sv-sec-011), [SV-SEC-012](sv-compliance.md#sv-sec-012) |
| [CWE-1241](https://cwe.mitre.org/data/definitions/1241.html) | Use of Predictable Algorithm in Random Number Generator | Is the randomness construction suitable for its purpose? | [SV-SEC-021](sv-compliance.md#sv-sec-021) |
| [CWE-1244](https://cwe.mitre.org/data/definitions/1244.html) | Internal Asset Exposed to Unsafe Debug Access Level or State | Is each asset protected at the required debug level and state? | [SV-SEC-009](sv-compliance.md#sv-sec-009) |
| [CWE-1245](https://cwe.mitre.org/data/definitions/1245.html) | Improper Finite State Machines (FSMs) in Hardware Logic | Can illegal states or transitions release a protected capability? | [SV-SEC-013](sv-compliance.md#sv-sec-013), [SV-SEC-022](sv-compliance.md#sv-sec-022) |
| [CWE-1247](https://cwe.mitre.org/data/definitions/1247.html) | Improper Protection Against Voltage and Clock Glitches | Is the fault model and detection evidence sufficient? | [SV-SEC-019](sv-compliance.md#sv-sec-019), [SV-SEC-020](sv-compliance.md#sv-sec-020) |
| [CWE-1256](https://cwe.mitre.org/data/definitions/1256.html) | Improper Restriction of Software Interfaces to Hardware Features | Can software manipulate sensitive clock, voltage, or telemetry features? | [SV-SEC-001](sv-compliance.md#sv-sec-001), [SV-SEC-002](sv-compliance.md#sv-sec-002), [SV-SEC-019](sv-compliance.md#sv-sec-019) |
| [CWE-1260](https://cwe.mitre.org/data/definitions/1260.html) | Improper Handling of Overlap Between Protected Memory Ranges | Does overlap or remapping weaken protection? | [SV-SEC-006](sv-compliance.md#sv-sec-006) |
| [CWE-1262](https://cwe.mitre.org/data/definitions/1262.html) | Improper Access Control for Register Interface | Does MMIO expose an unauthorized field or side effect? | [SV-SEC-002](sv-compliance.md#sv-sec-002), [SV-SEC-007](sv-compliance.md#sv-sec-007) |
| [CWE-1264](https://cwe.mitre.org/data/definitions/1264.html) | Hardware Logic with Insecure De-Synchronization between Control and Data Channels | Does authorization travel with the correct data? | [SV-SEC-004](sv-compliance.md#sv-sec-004), [SV-SEC-005](sv-compliance.md#sv-sec-005), [SV-SEC-015](sv-compliance.md#sv-sec-015) |
| [CWE-1271](https://cwe.mitre.org/data/definitions/1271.html) | Uninitialized Value on Reset for Registers Holding Security Settings | Is there an unsafe interval before protection is initialized? | [SV-SEC-003](sv-compliance.md#sv-sec-003), [SV-SEC-014](sv-compliance.md#sv-sec-014) |
| [CWE-1272](https://cwe.mitre.org/data/definitions/1272.html) | Sensitive Information Uncleared Before Debug/Power State Transition | Does a transition expose data that should have been cleared? | [SV-SEC-012](sv-compliance.md#sv-sec-012), [SV-SEC-016](sv-compliance.md#sv-sec-016) |
| [CWE-1280](https://cwe.mitre.org/data/definitions/1280.html) | Access Control Check Implemented After Asset is Accessed | Does the check finish before every protected effect? | [SV-SEC-004](sv-compliance.md#sv-sec-004) |
| [CWE-1300](https://cwe.mitre.org/data/definitions/1300.html) | Improper Protection of Physical Side Channels | Does physical behavior expose sensitive information? | [SV-SEC-018](sv-compliance.md#sv-sec-018) |
| [CWE-1310](https://cwe.mitre.org/data/definitions/1310.html) | Missing Ability to Patch ROM Code | Is there a realistic response to ROM defects? | [SV-SEC-027](sv-compliance.md#sv-sec-027) |
| [CWE-1342](https://cwe.mitre.org/data/definitions/1342.html) | Information Exposure through Microarchitectural State after Transient Execution | Can transient state cross a trust boundary? | [SV-SEC-023](sv-compliance.md#sv-sec-023) |

**Distinguish neighboring classifications.** CWE-1300 concerns physical channels;
a purely digital latency dependency may require another, more precise entry.
CWE-1260 concerns overlap between protected regions, not every overflow or bounds
error. CWE-1264 concerns security-relevant control/data desynchronization and
MUST NOT be assigned to every clock crossing. The cross-references guide review;
they do not establish a finding's final classification.

---

## 9. Published CVEs and lessons for RTL review

**Source review date:** December 4, 2026. Dates below identify historical
publications; they do not promise the latest support status of every product.
Mitigations are those reported by the cited sources. An operational decision
requires the bulletin and revision for the exact product.

The first three cases describe processor implementation failures. Public sources
do not necessarily expose the responsible RTL, so the proposed design lessons
are **engineering inferences**, not audits of the original HDL. The fourth case
explicitly concerns the interaction between hardware debug and boot sequencing.

### CVE-2024-44067, GhostWrite

**Date:** the CVE record was published on August 19, 2024.
**Applicability:** the T-Head C910/C920 implementations identified by the sources,
not the RISC-V instruction set in general.

The CVE record describes instructions on T-Head XuanTie C910 and C920 processors
that let an unprivileged attacker write arbitrary physical memory. The researchers
associate the issue with vector-extension instructions and describe disabling that
functionality as a mitigation. This is an implementation-specific finding, not
evidence of a general RISC-V ISA defect. Sources:
[official CVE Project record](https://www.cve.org/CVERecord?id=CVE-2024-44067)
and [researchers' publication](https://ghostwriteattack.com/).

**Proposed application:** [SV-SEC-004](sv-compliance.md#sv-sec-004),
[SV-SEC-006](sv-compliance.md#sv-sec-006),
[SV-SEC-023](sv-compliance.md#sv-sec-023), and
[SV-SEC-025](sv-compliance.md#sv-sec-025). Exercise reserved or illegal instruction
encodings and special paths that bypass normal translation. Tests restricted to
documented legal instructions may miss an overly permissive decoder.

**Example, an illustrative design obligation, not the vulnerable implementation.**
The abstract `vector_store_authorized` signal includes the actual privilege,
translation, and protection decisions for this implementation.

```systemverilog
ap_vector_store_requires_authorization: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  vector_store_commit |-> vector_store_authorized
);
```

### CVE-2023-20593, Zenbleed

**Date:** AMD first published its bulletin on July 24, 2023.
**Applicability:** affected Zen 2 products listed by AMD, according to model and update.

AMD reports that under specific microarchitectural conditions on Zen 2 CPUs, a
register may not be correctly written with zero, allowing data from another process
or thread to appear in a YMM register. The bulletin lists microcode and BIOS/AGESA
updates by product. Source:
[AMD-SB-7008, Cross-Process Information Leak][ref-amd-sb-7008-cross-process-information-leak].

**Proposed application:** [SV-SEC-011](sv-compliance.md#sv-sec-011),
[SV-SEC-012](sv-compliance.md#sv-sec-012),
[SV-SEC-023](sv-compliance.md#sv-sec-023), and
[SV-SEC-025](sv-compliance.md#sv-sec-025). Clearing policy must reach the effective
state implementation, including renaming, speculation, and rollback where present.
Checking only the architectural description of a zero result does not cover all
microarchitectural storage.

**Example, a bounded-scope checker for an explicit clear operation.** For a
block whose contract physically clears `secret_q` on the next sampled cycle,
this property checks that register only; it does not cover hidden copies.

```systemverilog
ap_explicit_clear_reaches_storage: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  clear_secret_i |=> secret_q == '0
);
```

### CVE-2022-40982, Gather Data Sampling

**Date:** Intel first published the bulletin on August 8, 2023; the CVE identifier's
year is not the disclosure date. **Applicability:** affected processors in Intel's list.

Intel classifies the issue as information exposure through microarchitectural state
after transient execution in particular vector units. Its bulletin provides
microcode/firmware mitigation information. The technical guidance explains how
previous vector-register data can cross security domains. Sources:
[INTEL-SA-00828](https://web.archive.org/web/20261117181444/https://www.intel.com/content/www/us/en/security-center/advisory/intel-sa-00828.html)
and [Gather Data Sampling][ref-gather-data-sampling].

**Proposed application:** [SV-SEC-017](sv-compliance.md#sv-sec-017),
[SV-SEC-023](sv-compliance.md#sv-sec-023), and
[SV-SEC-026](sv-compliance.md#sv-sec-026). Information-flow analysis must include
buffers and transient effects. Functional checking after retirement does not
measure everything an observer may infer.

**Example, an illustrative two-instance observation check.** This fragment assumes
a harness with equal public inputs and legitimately different secret inputs. Its
observable vector must be justified by the threat model; retirement data alone
would be an incomplete choice for a timing observer.

```systemverilog
ap_public_observations_match: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  compare_phase |-> (public_observables_a == public_observables_b)
);
```

### CVE-2019-18827, JTAG access during the boot window

**Date:** the CVE record was published on December 16, 2019.
**Applicability:** the Barco ClickShare Button R9861500D01 boot sequence described
by the record.

The record describes devices whose JTAG interface was disabled only after ROM
code execution, leaving access possible earlier in boot. MITRE lists this case
as an example of CWE-1244. Barco's release notes record a mitigation in firmware
series 1.9.1. Sources:
[official CVE Project record](https://www.cve.org/CVERecord?id=CVE-2019-18827),
[CWE-1244](https://cwe.mitre.org/data/definitions/1244.html), and
Barco ClickShare release notes R33050095.

**Proposed application:** [SV-SEC-003](sv-compliance.md#sv-sec-003),
[SV-SEC-009](sv-compliance.md#sv-sec-009), and
[SV-SEC-010](sv-compliance.md#sv-sec-010). Protection must be active from the first
moment the asset can be accessed. The case does not establish a specific
SystemVerilog bug: it demonstrates a boot/debug policy and integration failure.
The CVE record and vendor notes describe historical versions differently;
maintenance decisions require the exact product bulletin.

**Example, a boot-policy check that is not disabled during reset.** The sampled
property assumes `debug_authorized` is defined from power/reset entry and the asset
can be accessed at those samples. Continuous asynchronous exposure needs additional
structural and temporal evidence.

```systemverilog
ap_debug_closed_until_authorized: assert property (
  @(posedge debug_clk_i)
  !debug_authorized |-> !protected_debug_access
);
```

CVEs in simulators, parsers, EDA tools, or drivers are not presented here as defects
in the generated circuit. They can affect the development supply chain and
integration, addressed by [SV-SEC-027](sv-compliance.md#sv-sec-027), but require their
own causal analysis. A lint result does not automatically detect the processor
vulnerabilities discussed above.

---

## 10. Recording a finding

A report MAY cite an `SV-PIT-*` scenario for discoverability. Corrective action
MUST identify the violated requirement, observed behavior, affected configuration,
and reproducible evidence. The [documentation guide](sv-documentation.md) defines
the contract; the [compliance guide](sv-compliance.md) defines acceptance. Add a
CWE when cause and impact justify the classification. A historical CVE may be
comparative context; its identifier MUST NOT be assigned to a new vulnerability.

**Example, a minimal finding record.** Paths below are illustrative and do not
claim that an actual project finding or counterexample exists.

```yaml
id: FIND-017
scenario: SV-PIT-051
requirement: SV-SEC-006
configuration:
  address_bits: 32
  protected_window: "0x1000..0x1fff inclusive"
stimulus:
  first_byte: "0x1ffe"
  length_bytes: 4
expected: reject_before_any_write
observed: final_two_bytes_written_outside_authorized_window
evidence: artifacts/find-017/counterexample.vcd
cwe_status: pending_cause_and_impact_review
```

[ref-the-authored-gated-history-explanation]: https://verificationacademy.com/forums/t/past-with-gating-signal-assertion/46542
[ref-amd-ug949-clock-exceptions-precedence-over-set-max-d]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Clock-Exceptions-Precedence-Over-set_max_delay
[ref-altera-check-read-during-write-behavior]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/check-read-during-write-behavior
[ref-nist-sp-800-38d]: https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-38d.pdf
[ref-opentitan-lifecycle-controls]: https://opentitan.org/book/hw/ip/lc_ctrl/doc/theory_of_operation.html#life-cycle-decoded-outputs-and-controls
[ref-opentitan-alert-handler-theory]: https://opentitan.org/book/hw/top_earlgrey/ip_autogen/alert_handler/doc/theory_of_operation.html
[ref-cdc-report-rules]: https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Understanding-the-Clock-Domain-Crossings-Report-Rules
[ref-yosyshq-ap011-clock-signals]: https://yosyshq.readthedocs.io/projects/ap011/en/latest/unexpected.html#clock-signals
[ref-google-random-function-policy]: https://google.github.io/styleguide/verilogguide.html#forbidden-system-functions
[ref-accellera-uvm-1-2-user-s-guide-5-2-5-3]: https://www.accellera.org/images/downloads/standards/uvm/uvm_users_guide_1.2.pdf
[ref-doulos-register-layer-guidance]: https://www.doulos.com/knowhow/systemverilog/uvm/easier-uvm/easier-uvm-coding-guidelines/summary-of-the-easier-uvm-coding-guidelines
[ref-primary-explanation-of-the-integral-conversion]: https://verificationacademy.com/forums/t/using-time-as-the-unit-of-a-parameter/48443
[ref-google-phase-methods]: https://google.github.io/styleguide/verilogguide.html#uvm-phase-super-convention
[ref-sby-formal-extensions-sampled-value-functions]: https://symbiyosys.readthedocs.io/en/latest/verilog.html#systemverilog-functions
[ref-build-reliable-and-efficient-reset-networks-with-a-c]: https://dvcon-proceedings.org/wp-content/uploads/build-reliable-and-efficient-reset-networks-with-a-comprehensive-reset-domain-crossing-verification-solution.pdf
[ref-altera-understanding-metastability-in-fpgas-wp-01082]: https://community.altera.com/t5/s/jgyke29768/attachments/jgyke29768/fpga-device/49242/1/wp-01082-quartus-ii-metastability.pdf
[ref-quartus-prime-pro-design-recommendations-synchronize]: https://docs.altera.com/r/docs/683082/25.1.1/quartus-prime-pro-edition-user-guide-design-recommendations/synchronizer-data-toggle-rate-in-mtbf-calculation?contentId=KrosmhDqcAPU1q5_PG08Zw
[ref-amd-ug949-issues-when-trying-to-eliminate-reset-in-h]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Issues-When-Trying-to-Eliminate-Reset-in-HDL-Code
[ref-amd-ug949-gate-clock-or-data-paths]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Gate-Clock-or-Data-Paths
[ref-arm-cmsis-dsp-v1-17-1-fir-arithmetic-contracts]: https://arm-software.github.io/CMSIS-DSP/v1.17.1/group__FIR.html
[ref-documented-cross-destination-deadlock]: https://docs.amd.com/r/en-US/axi_interconnect/How-Deadlock-Occurs?contentId=41gf7dpbP5oEPz8D4Pncsw
[ref-single-destination-policy-lifetime]: https://docs.amd.com/r/en-US/axi_interconnect/Avoiding-Deadlock-Using-Single-Slave-Per-ID?contentId=nsoIh~zoaLBicdjUVSffTw
[ref-ibex-instruction-fetch]: https://ibex-core.readthedocs.io/en/latest/03_reference/instruction_fetch.html
[ref-rmw-integrity-policy]: https://opentitan.org/book/hw/ip/sram_ctrl/doc/theory_of_operation.html
[ref-uncorrectable-rmw-refusal]: https://docs.amd.com/r/en-US/am011-versal-acap-trm/ECC-Protection?contentId=MbUaG6LvBmZU7wWNlbYslg
[ref-amd-ug1292-v2024-1-avoiding-positive-hold-requiremen]: https://docs.amd.com/api/khub/documents/l0_DOS3th0gXOZ8T2szPnA/content
[ref-nvdla-ping-pong-register-ownership]: https://nvdla.org/hw/v1/hwarch.html#ping-pong-synchronization-mechanism
[ref-opentitan-shadow-register-programmer-s-model]: https://opentitan.org/book/util/reggen/index.html#shadow-registers
[ref-ibex-lsu-misaligned-accesses-and-protocol-sections]: https://ibex-core.readthedocs.io/en/latest/03_reference/load_store_unit.html
[ref-amd-pg149-convergent-rounding-version-7-2]: https://docs.amd.com/r/en-US/pg149-fir-compiler/Convergent-Rounding
[ref-yosyshq-0-66-binary-operators]: https://yosyshq.readthedocs.io/projects/yosys/en/v0.66/cell/word_binary.html
[ref-arm-cmsis-dsp-v1-17-1-vector-absolute-value]: https://arm-software.github.io/CMSIS-DSP/v1.17.1/group__BasicAbs.html
[ref-altera-parameterizable-macros-v24-3-glitchless-clock]: https://docs.altera.com/r/docs/772350/24.3/parameterizable-macros-for-altera-fpgas-user-guide/glitchless-clock-mux-parameterizable-macro-ipm_cdc_glitchless_clk_mux
[ref-amd-ug572-revision-1-11-bufgctrl]: https://docs.amd.com/r/en-US/ug572-ultrascale-clocking/BUFGCTRL
[ref-risc-v-m-extension-version-2-0-snapshot-v20260120]: https://docs.riscv.org/reference/isa/v20260120/unpriv/m-st-ext.html
[ref-strong-completion-and-transaction-multiplicity]: https://verificationacademy.com/forums/t/checking-sequences-directly-in-sva-or-is-it-better-to-use-auxillary-code/41598
[ref-property-operands-versus-action-block-operands]: https://verificationacademy.com/forums/t/i-dont-understand-these-sentences-about-concurrent-assertion-and-simulation-event/40313/4
[ref-fork-scope-initialization-and-automatic-lifetime]: https://verificationacademy.com/forums/t/fork-join-none-in-a-loop-correct-place-to-initialize-local-copy-of-loop/31800/2
[ref-analysis-fifo-object-ownership]: https://verificationacademy.com/forums/t/will-this-still-cause-overriding-issues-if-the-sent-class-handle-is-stored-in-analysis-fifo/42160/2
[ref-opentitan-key-manager-invalid-entry-wiping]: https://opentitan.org/book/hw/ip/keymgr/doc/theory_of_operation.html#invalid-entry-wiping
[ref-amd-am026-programming-the-controller-receiving-frame]: https://docs.amd.com/r/en-US/am026-versal-ai-edge-prime-gen2-trm/Programming-the-Controller
[ref-array-reduction-overflow]: https://verificationacademy.com/forums/t/array-reduction-sum-method-with-clause-overflow-protection/40646
[ref-expression-context-versus-a-reduction-s-internal-typ]: https://verificationacademy.com/forums/t/expression-bit-length-and-associativity/51613
[ref-google-s-public-wait-fork-guidance]: https://google.github.io/styleguide/verilogguide.html#wait-and-fork
[ref-dave-rich-s-authored-isolation-explanation]: https://verificationacademy.com/forums/t/disabling-all-the-threads-called-in-a-fork-join/29250
[ref-ti-j784s4-sdl-ecc-sections-2-2-1-2-2-3]: https://software-dl.ti.com/jacinto7/esd/processor-sdk-rtos-j784s4/11_02_00_06/exports/docs/sdl/sdl_docs/userguide/j784s4/modules/ecc.html
[ref-st-tn1222-rev-1-section-1-printed-page-8]: https://www.st.com/resource/en/technical_note/dm00235503-how-to-inject-fake-fault-in-the-fccu-stmicroelectronics.pdf
[ref-task-output-and-automatic-reference-explanation]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/55605/systemverilog-task-output-signal-does-not-have-correct-value/1387946
[ref-event-versus-current-slot-triggered-state-explanatio]: https://verificationacademy.com/forums/t/what-difference-between-event-and-wait-event-triggered/30742/2
[ref-show-ahead-fifos]: https://www.fpgarelated.com/showthread/comp.arch.fpga/1806-1.php
[ref-why-iff-does-not-exclude-a-bin]: https://verificationacademy.com/forums/t/excluding-the-already-defined-bins/51411
[ref-cadence-discussion-of-merged-and-instance-coverage]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/49532/how-to-merge-coverage-for-each-instances-of-the-agents
[ref-accellera-ucis-1-0-section-6-4-3-12-and-cginst-options]: https://www.accellera.org/images/downloads/standards/ucis/UCIS_Version_1.0_Final_June-2012.pdf
[ref-accellera-wrapper-object-discussion]: https://web.archive.org/web/20250715042347/https://forums.accellera.org/topic/6720-array-of-covergroup-wrapper-objects-problems/
[ref-analysis-callback-ordering]: https://verificationacademy.com/forums/t/uvm-analysis-imp-decl-write-function-ordering/37110
[ref-configuration-data-ordering-report]: https://verificationacademy.com/forums/t/concurrent-transactions-in-uvm-scoreboard/39172
[ref-unsigned-difference-discussion]: https://web.archive.org/web/20250524185218/https://stackoverflow.com/questions/2061245/how-to-subtract-two-unsigned-ints-with-wrap-around-or-overflow
[ref-captured-timer-answer]: https://api.stackexchange.com/2.3/answers/652067?site=electronics&filter=withbody
[ref-inline-constraint-lookup]: https://verificationacademy.com/forums/t/how-to-separate-the-namespace-between-a-random-constrained-objects-member-and-the-calling-class-member/50322
[ref-selected-member-randomization-and-active-constraints]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/36379/sv-constraint-solver-issue
[ref-object-and-scope-randomization]: https://web.archive.org/web/20250806000310/https://forums.accellera.org/topic/1235-stdrandomize-vs-randomize-vs-thisrandomize-and-scope/
[ref-function-boundaries-versus-ordinary-solve-ordering]: https://verificationacademy.com/forums/t/system-verilog-randomization-inconsistency-in-lrm/35875
[ref-opposite-direction-unpacked-array-assignments]: https://api.stackexchange.com/2.3/questions/70171508/answers?site=stackoverflow&filter=withbody
[ref-sv-bc-explanation-of-guaranteed-short-circuiting-and]: https://www.accellera.org/images/eda/sv-bc/11114.html
[ref-intentional-wildcard-comparisons-and-constant-synthe]: https://web.archive.org/web/20240823172701/https://stackoverflow.com/questions/64164773/wildcard-operator-in-system-verilog-and-its-synthesizability
[ref-2021-state-sequence-discussion]: https://verificationacademy.com/forums/t/concurrent-assertion-for-state-coverage/39229
[ref-impact-of-cache-architecture-and-interface-on-performance]: https://janders.eecg.utoronto.ca/pdfs/james_fccm.pdf
[ref-peakrdl-regblock-field-properties]: https://peakrdl-regblock.readthedocs.io/en/stable/props/field.html
[ref-axi-introduction-version-3-0-page-53]: https://documentation-service.arm.com/static/6800e9e95b1a8c5a27aa1a59
[ref-pg313-v1-1-axi-id-single-or-multiple-ids]: https://docs.amd.com/r/en-US/pg313-network-on-chip/AXI-ID-Single-or-Multiple-IDs
[ref-tilelink-specification-1-9-3]: https://sifive.cdn.prismic.io/sifive/928d6a82-77a9-4291-8b60-5e815429b1ab_tilelink_spec_1.9.3.pdf
[ref-microchip-avr1003-section-2-7-external-oscillator-fa]: https://onlinedocs.microchip.com/oxy/GUID-E67844AC-6EF1-4149-B445-44B52E1F1DC2-en-US-2/GUID-00BEA35B-CFEB-49DB-8FCF-7ECFD0354526.html
[ref-one-consequent-satisfying-multiple-request-attempts]: https://verificationacademy.com/forums/t/sva-how-to-solve-false-pass-of-same-consequent-condition-used-for-back-to-back-antecedent/39275/5
[ref-nxp-um10204-revision-7-0]: https://community.nxp.com/pwmxy87654/attachments/pwmxy87654/other/18306/1/UM10204_I2CSpec.pdf
[ref-reported-reset-interrupted-uvm-register-access-inves]: https://verificationacademy.com/forums/t/how-are-registers-supposed-to-deal-with-resets-in-uvm-2020/51540
[ref-mark-wickert-ece-5650-4650-section-6-9]: https://faculty.uccs.edu/mwickert/wp-content/uploads/sites/58/2024/07/N5650_6.pdf
[ref-nco-operation]: https://onlinedocs.microchip.com/oxy/GUID-916339E8-05A7-45CB-819E-1A087791894A-en-US-9/GUID-360F7B06-7611-4B2A-BC23-79D3D8EC3BC5.html
[ref-adder-description]: https://onlinedocs.microchip.com/oxy/GUID-916339E8-05A7-45CB-819E-1A087791894A-en-US-9/GUID-39A22885-BC8D-4B5A-8FEB-88F6088B99D6.html
[ref-risc-v-cmo-extension-version-1-0-0-20240411-specific]: https://docs.riscv.org/reference/isa/v20240411/unpriv/cmo.html
[ref-ben-cohen-s-june-2025-explanation]: https://verificationacademy.com/forums/t/regarding-disable-iff/50484/3
[ref-doulos-september-2024-sva-webinar-q-a]: https://www.doulos.com/media/whbl2ydq/2409-27-qalog_sva_expert_in_one_hour.pdf
[ref-sby-symbolic-value-documentation]: https://symbiyosys.readthedocs.io/en/latest/verilog.html#unconstrained-variables
[ref-yosys-0-70-formal-extensions]: https://yosyshq.readthedocs.io/projects/yosys/en/v0.70/using_yosys/verilog.html#non-standard-or-systemverilog-features-for-formal-verification
[ref-nvidia-research-publication-page]: https://research.nvidia.com/publication/2018-10_dawg-defense-against-cache-timing-attacks-speculative-execution-processors
[ref-identities-and-root-keys]: https://opentitan.org/book/doc/security/specs/identities_and_root_keys/
[ref-secure-hardware-recommendations]: https://opentitan.org/book/doc/security/implementation_guidelines/hardware/index.html
[ref-rename-stage-free-list-and-footnote-5]: https://docs.boom-core.org/en/latest/sections/rename-stage.html#the-free-list
[ref-2026-02-23-explanation-of-per-element-cycles]: https://verificationacademy.com/forums/t/iteration-of-elements-in-an-array-declared-as-randc/51565/2
[ref-2016-06-29-packed-tuple-answer]: https://api.stackexchange.com/2.3/questions/38106026/answers?site=stackoverflow&filter=withbody
[ref-2022-08-17-and-2022-08-20-finite-match-explanation]: https://verificationacademy.com/forums/t/sva-condition-met-between-two-disabled-sections-not-showing-pass-finish/40737
[ref-2022-01-19-comparison-of-nonconsecutive-and-goto-rep]: https://verificationacademy.com/forums/t/request-acknowledge-related-assertion/39977
[ref-accellera-2016-sva-tutorial]: https://accellera.org/images/resources/videos/SystemVerilog_Assertions_Tutorial_2016.pdf
[ref-zero-sign-and-overflow-detection-schemes-for-general]: https://api.crossref.org/works/10.1109/acssc.1988.754625
[ref-exploiting-symmetry-in-temporal-logic-model-checking]: https://www.cs.cmu.edu/~emc/papers/Conference%20Papers/Exploiting%20Symmetry%20In%20Temporal%20Logic%20Model%20Checking.pdf
[ref-symmetry-reductions-in-model-checking]: https://www.cs.cmu.edu/~emc/papers/Conference%20Papers/Symmetry%20Reductions%20in%20Model%20Checking.pdf
[ref-the-cheri-capability-model-revisiting-risc-in-an-age]: https://www.cl.cam.ac.uk/research/security/ctsrd/pdfs/201406-isca2014-cheri.pdf
[ref-understanding-and-modeling-on-die-error-correction-i]: https://people.inf.ethz.ch/omutlu/pub/understanding-and-modeling-in-DRAM-ECC_dsn19.pdf
[ref-a-unified-algorithm-for-elementary-functions]: https://www.ece.ucdavis.edu/~vojin/CLASSES/EPFL/Papers/21-Welther-El_funct.pdf
[ref-amd-sb-7008-cross-process-information-leak]: https://www.amd.com/en/resources/product-security/bulletin/amd-sb-7008.html
[ref-gather-data-sampling]: https://web.archive.org/web/20260912183634/https://www.intel.com/content/www/us/en/developer/articles/technical/software-security-guidance/advisory-guidance/gather-data-sampling.html

[fluid-pipelines-paper]: https://web.archive.org/web/20250616034144/http://masc.soe.ucsc.edu/docs/iccd16.pdf

[ref-nxp-an5284]: https://web.archive.org/web/20230416064942/https://www.nxp.jp/docs/en/application-note/AN5284.pdf

<!-- EOF -->

