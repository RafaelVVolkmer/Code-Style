<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog Documentation Standard

[SystemVerilog development guides](README.md)

This guide defines how to document SystemVerilog IP: source comments, integration
contracts, reference material extracted from declarations, diagrams generated from
RTL, and verification records. An integrator must be able to identify the behavior
offered, the environment's obligations, and the scope of the evidence without
relying on a conversation with the author.

The organization adapts the [C documentation standard](../c/c-documentation.md).
The hardware guidance preserves construction in
source-file order, complete templates, entity contracts, field applicability, and
publication validation. Requirements have been rewritten for hardware objects and
semantics. They are this project's policy, rather than IEEE requirements or a
literal translation of the C examples.

This guide belongs to the six-document set:

- [Coding standard](sv-code-standard.md)
- [Common pitfalls](sv-common-pitfalls.md)
- [Documentation](sv-documentation.md)
- [Module architecture](sv-module-architecture.md)
- [Compliance and evidence](sv-compliance.md)
- [Tests and formal verification](test/sv-tests-formal.md)

**MUST**, **MUST NOT**, **SHOULD**, and **MAY** follow the governance defined in the
coding standard. External references support technical choices and tool
qualification; the IP specification remains the authority for its behavior.
Extended recurring-failure and anti-pattern case studies belong to the
[common-pitfalls guide](sv-common-pitfalls.md). Each rule here includes a local
incorrect/correct teaching pair that shows the specific defect and its repair.

---

## Navigation

- [Reading, completion, and adaptation from C](#reading-and-adaptation)
- [Documentation rules](#documentation-rules)
- [Building a package](#build-package)
- [Building an interface](#build-interface)
- [Building an RTL module](#build-module)
- [Building an assertion module](#build-checker)
- [Building a verification top](#build-testbench)
- [DV classes, tasks, and includes](#document-dv)
- [Fields, comments, and extraction dialect](#fields-and-dialect)
- [External contract and delivered examples](#external-contract)
  - [Completed RTL module](#completed-rtl-module)
- [Reference, diagram, and publication flow](#documentation-flow)
- [Acceptance criteria and evidence](#documentation-acceptance)
- [References and adaptation decisions](#documentation-references)

For source revisions and adoption decisions, see the
[technical sources](sv-code-standard.md#sources-and-adaptation-decisions).

Adapt the inline examples to the design under review. The [language index](README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

<details>
<summary>IP contracts</summary>

- [SV-DOC-001: Identify the contract authority and revision](#sv-doc-001)
- [SV-DOC-002: Document purpose, boundary, and integration](#sv-doc-002)
- [SV-DOC-003: Give ports an operational meaning](#sv-doc-003)
- [SV-DOC-004: Describe parameters as a configuration space](#sv-doc-004)
- [SV-DOC-005: Specify clock and reset completely](#sv-doc-005)
- [SV-DOC-006: State the timing and flow contract](#sv-doc-006)
- [SV-DOC-007: Treat structs and interfaces as contracts](#sv-doc-007)
- [SV-DOC-008: Expose package and function semantics](#sv-doc-008)
- [SV-DOC-009: Describe states, errors, and priorities](#sv-doc-009)
- [SV-DOC-010: Document observable memory and register behavior](#sv-doc-010)
- [SV-DOC-011: Specify arithmetic and fixed-point representation](#sv-doc-011)
- [SV-DOC-012: Scope checkers and formal claims](#sv-doc-012)
- [SV-DOC-013: Describe security and trust boundaries](#sv-doc-013)
- [SV-DOC-014: Maintain checkable traceability](#sv-doc-014)

</details>

<details>
<summary>Source organization and comment style</summary>

- [SV-DOC-015: Version sources, generators, and related changes](#sv-doc-015)
- [SV-DOC-016: Qualify comments and extraction](#sv-doc-016)
- [SV-DOC-017: Complete applicable template sections](#sv-doc-017)
- [SV-DOC-018: Identify provenance and file responsibility](#sv-doc-018)
- [SV-DOC-019: Describe actual organization and visibility](#sv-doc-019)
- [SV-DOC-020: Define the comment dialect and attachment rules](#sv-doc-020)
- [SV-DOC-021: Specify function and task contracts](#sv-doc-021)
- [SV-DOC-022: Document DV classes and infrastructure](#sv-doc-022)
- [SV-DOC-023: Record preprocessing and compilation units](#sv-doc-023)

</details>

<details>
<summary>Extraction, publication and evidence</summary>

- [SV-DOC-024: Check the extraction inventory for completeness](#sv-doc-024)
- [SV-DOC-025: Make documentation configuration reproducible](#sv-doc-025)
- [SV-DOC-026: Identify declaration, contract, and netlist sources](#sv-doc-026)
- [SV-DOC-027: Qualify the SystemVerilog frontend and semantics](#sv-doc-027)
- [SV-DOC-028: State the diagram stage and scope](#sv-doc-028)
- [SV-DOC-029: Reproduce and invalidate derived artifacts](#sv-doc-029)
- [SV-DOC-030: Check diagnostics, links, and rendered output](#sv-doc-030)
- [SV-DOC-031: Publish evidence with its execution scope](#sv-doc-031)
- [SV-DOC-032: Separate editorial templates from implementations](#sv-doc-032)

</details>

</details>

---

<a id="reading-and-adaptation"></a>

## Reading, completion, and adaptation from C

### Authority for each topic

| Topic | Responsible rule or document |
| --- | --- |
| Identifiers, direction, state, and units | [SV-RTL-005](sv-code-standard.md#sv-rtl-005), [SV-RTL-006](sv-code-standard.md#sv-rtl-006), [SV-RTL-051](sv-code-standard.md#sv-rtl-051) |
| Formatting and one principal unit per file | [SV-RTL-003](sv-code-standard.md#sv-rtl-003), [SV-RTL-004](sv-code-standard.md#sv-rtl-004) |
| Interfaces, payloads, and signal ownership | [SV-ARC-002](sv-module-architecture.md#sv-arc-002) through [SV-ARC-007](sv-module-architecture.md#sv-arc-007) |
| Handshake, pipeline, reset, and conservation | [SV-ARC-009](sv-module-architecture.md#sv-arc-009) through [SV-ARC-016](sv-module-architecture.md#sv-arc-016) |
| State, dependencies, and macros | [SV-RTL-009](sv-code-standard.md#sv-rtl-009), [SV-RTL-010](sv-code-standard.md#sv-rtl-010) |
| Properties, assumptions, proof, and cover | [Tests and formal verification](test/sv-tests-formal.md) |
| Acceptance, risk, waivers, and security | [Compliance and evidence](sv-compliance.md) |

Documentation explains these decisions. A comment cannot change a port's direction,
scope, width, signedness, driver ownership, or reset implementation. A discrepancy
between a declaration and its description must be resolved by review.

### Correspondence between C and SystemVerilog constructs

| Element of the C guide | Adaptation in this SystemVerilog guide |
| --- | --- |
| Implementation file and contract headers | RTL module, interface, and package, with each declaration and contract attached to its owning object. |
| Public, internal, and private separation | Integration interface, shared subsystem contracts, and local block details; actual visibility follows SV and the architecture. |
| Entry/composition file | Integration or testbench top, with configuration, instances, clocks, resets, and test completion. |
| License and file identity | Actual SPDX provenance, responsibility, direct dependencies, and a contract reference. |
| Complete sections in source order | Readable banners, declaration, types, state, helper functions, logic, and named closure. |
| Types, enumerations, and fields | `typedef`, `enum`, `struct packed`, applicable unions, encodings, and representation invariants. |
| Operation arguments and results | `function`/`task` arguments, ports, elaboration parameters, effects, preconditions, and guarantees. |
| Ownership and concurrency | Signal-driver and state ownership in RTL; handles, queues, copies, and concurrent processes in DV. |
| Blocking and execution limits | Task waits, timeout, and cancellation; protocol latency, throughput, and backpressure. |
| Initialization and shutdown | Reset, release, flush, draining, retention, power states, and testbench termination as applicable. |
| Groups and relationships | Sphinx pages and indices, qualified names, and checkable import/instantiation references. |
| Generator validation and output inspection | Diagnostic-aware builds, entity inventory, reference inspection, and diagram review. |

There is no automatic equivalence between a C `internal.h` and an SV interface,
or between C `static` and SV `static` lifetime. The adaptation preserves the actual
semantics of each language. A package does not
provide layout opacity merely by convention, and a `modport` specifies a directional
view rather than a security boundary. Preprocessor guards belong to `.svh` includes
where needed; compilation order and file ownership remain explicit. C linkage,
pointer prototypes, and `errno` conventions have no direct counterpart in RTL ports.

### Completing the templates

| Category | Application |
| --- | --- |
| Required | Retain and complete the block or information for the stated file kind. |
| Conditional | Retain when the entity, dependency, guarantee, or restriction exists. |
| Optional | Retain only when the information has an owner and can be maintained. |
| Outside the profile | Follow the relevant architecture rule instead of adding an unsupported category. |

Each template shows provenance, identity, principal entity, applicable categories,
and closure. Concatenating the SystemVerilog blocks within one numbered construction
chapter, in order, produces its corresponding skeleton. Tables and explanatory text
are not part of that source. Different chapters represent separate files.

`TODO_DOC_*` identifies information to complete; `TODO_IMPL_*` identifies missing
implementation. These markers are permitted **only in editorial templates** and
MUST NOT appear in a contract published as complete. Remove inapplicable sections.
Additional dates and named authors are optional; the release record must make the
commit, provenance, and review owner recoverable.

Bodies marked as pending are not complete RTL or tests. The
[register documentation example](#documentation-flow) describes a reference build. Its results apply to its
own sources and configuration.

The short **Examples** under every rule compare an explicitly incorrect pattern
with the corrected contract or gate. Incorrect snippets are teaching material and
MUST NOT enter production source lists or acceptance scripts. Both sides are
illustrative fragments unless explicitly linked to an executed fixture. Surrounding declarations, project paths,
and tool profiles are
stated where needed. A manifest example describes evidence fields; writing it does
not execute or prove its contents.

### Spacing, banners, and diagnostic ownership

Use two spaces per indentation level, UTF-8, LF, a final newline, no tabs or trailing
spaces, and the line limit in SV-RTL-004. Identifiers remain ASCII. Source comments,
contracts, tables, examples, and explanatory prose use English.

Use the framed comments from the [C module templates](../c/c-documentation.md#private-c).
Keep the SPDX notice in an ordinary `/* ... */` block. Give each source file a framed
`@file` block with its real filename, owning group and responsibility. Center the
spaced category name inside its own banner. Place the entity's framed `@brief` block
immediately above the declaration. Short comments inside a process explain local decisions.

Use `@par` for applicable hardware contracts. For a module, describe the sampling edge,
reset assertion and release, transfer event, and behavior under backpressure. For a package, describe
representation and consumers. For an assertion, state the sampling event, reset disable condition and
obligation. For a DV task, document waits, cancellation and output arguments. Reserve `@return`
for a function that returns a value. Indent each `@retval` one extra eight-column step.

Place a short `/** @brief ... */` immediately above each documented port, parameter
or field. This keeps the description attached to the declaration even at the end of an
ANSI port list. The [completed stage](#completed-rtl-module) shows the form for all eight ports.

The publication profile must keep file headers and section banners separate from entity descriptions.
Check the rendered entity and port inventory. Publish hardware paragraphs and group relationships on the
linked contract page when the extractor cannot represent them. Keep excerpts focused on the rule they illustrate.

Leave one blank line between categories and one line containing a space and an asterisk (`*`) between logical contract
fields. Align tags with spaces. Use named closure for modules, interfaces, packages,
generate blocks, and other constructs required by the coding standard. The directives
in [SV-RTL-008](sv-code-standard.md#sv-rtl-008) protect complete files; `.svh` includes
follow their owner's policy. The editorial `/* EOF */` marker occupies its own final
line, followed by a newline.

The SV parser checks syntax, types, and elaboration. The formatter owns source layout.
The extractor and Sphinx own their dialect and references. Contract review owns
meaning and completeness. Evidence from each activity retains that activity's scope.

---

<a id="documentation-rules"></a>

## Documentation rules

---

<a id="sv-doc-001"></a>

### SV-DOC-001: Identify the contract authority and revision

**Requirement:** Each block MUST identify its reference specification, revision,
status, and source location. Repeated information MUST point to one authority.
Disagreements between comments, specification, and implementation MUST be resolved
before accepting a change.

**Rationale:** A single authority keeps the protocol description and implementation
review tied to the same decision.

**Evidence:** Commit-linked review and synchronization checks for generated fields.
An incomplete specification identifies its gaps. External-code reviews also record
the scope actually inspected: module, integration, or test. Observed behavior,
analysis, and project recommendations are distinguished from executed evidence.

**Context.** versioned contract record.

**Counterexample.**

```yaml
block: command_queue
contract: docs/ip/command_queue/latest.md
source: rtl/command_queue.sv
source_revision: main
status: APPROVED
review_result: PASS
evidence: null
```

A moving branch and an unversioned contract cannot identify what was approved; `PASS`
without a review record invents evidence. Name the contract revision and source
revision, and retain the unexecuted status until the identified review occurs.

This YAML describes a planned review; the unexecuted status is deliberate.

**Example.**

```yaml
block: command_queue
contract: docs/ip/command_queue/contract.md
contract_revision: 3
source: rtl/command_queue.sv
source_revision: pending_review
status: DRAFT
review_result: NOT_RUN
```

---

<a id="sv-doc-002"></a>

### SV-DOC-002: Document purpose, boundary, and integration

**Requirement:** Modules MUST describe purpose, public interfaces, dependencies,
target restrictions, and behavior outside their scope. A header summary SHOULD point to details
in the contract. Local comments explain non-obvious decisions.
The header MUST correctly identify the artifact as functional RTL, interface,
package, testbench, checker, formal harness, or technology wrapper.

**Rationale:** The declared responsibility lets an integrator select the component
and identify the wrappers and obligations it requires.

**Evidence:** Review the description against actual ports, processes, and instances,
including advertised latency, effects, and resources. See
[Google, Header Comment](https://google.github.io/styleguide/verilogguide.html#header)
and the [header case study](sv-common-pitfalls.md#debug-header-case-study).

**Context.** correct functional-RTL header.

**Counterexample.**

```systemverilog
// Formal-only testbench: nonsynthesizable proof stimulus, with no functional RTL.
module breakpoint_match (
  input wire logic enable_i,
  input wire logic [11:0] pc_i,
  input wire logic [11:0] breakpoint_pc_i,
  output wire logic hit_o
);
  assign hit_o = enable_i && (pc_i == breakpoint_pc_i);
endmodule : breakpoint_match
```

The body implements a combinational comparator, so the formal-testbench header
misidentifies the artifact and its integration role. Describe the actual functional RTL
and assign halt acknowledgement to the component that implements it.

This is a complete combinational unit.

**Example.**

```systemverilog
`default_nettype none
/** ============================================================================
 *  @brief      Compare two 12-bit addresses while enabled.
 *
 *  @par Integration
 *              Run control owns halt acknowledgement and architectural stopping behavior.
 * ========================================================================== */
module breakpoint_match (
  input wire logic enable_i,
  input wire logic [11:0] pc_i,
  input wire logic [11:0] breakpoint_pc_i,
  output wire logic hit_o
);
  assign hit_o = enable_i && (pc_i == breakpoint_pc_i);
endmodule : breakpoint_match
`default_nettype wire
```

---

<a id="sv-doc-003"></a>

### SV-DOC-003: Give ports an operational meaning

**Requirement:** Ports MUST document direction, type/width, domain, polarity,
validity qualifier, unit, and effect. Reserved inputs, unused outputs, and forbidden
combinations MUST have a defined treatment. Names and units MUST agree with
[SV-RTL-051](sv-code-standard.md#sv-rtl-051).

Signal tables MUST distinguish representation width from value unit. A 16-bit
`length_bytes_i` represents a length in bytes. Cycle quantities identify the clock
domain and counted event; words and beats have a defined size and meaning. Scaled
values identify the scale and rounding rule.

**Rationale:** An operational description identifies what is sampled and what
consequence the sampled value has.

**Evidence:** Complete signal tables matched to elaborated declarations. The
[Comportable specification](https://opentitan.org/book/doc/contributing/hw/comportability/)
provides examples of explicit clock and interface contracts.

**Context.** port-list fragment.

**Counterexample.**

```systemverilog
input logic [15:0] length_bytes_i, // A 16-byte bus; use whenever it changes.
input logic command_valid_i,
output logic command_ready_o
```

The declaration has a 16-bit representation, not a 16-byte bus, and arbitrary changes do
not constitute command acceptance. State the value unit separately and identify the
valid/ready sampling event.

The surrounding module defines `clk_i` and a ready/valid command channel.

**Example.**

```systemverilog
/** @brief Input: byte count; 16-bit representation. */
input logic [15:0] length_bytes_i,
/** @brief Sample length only on valid && ready at clk_i. */
input logic command_valid_i,
/** @brief Output: capacity to accept this command. */
output logic command_ready_o
```

---

<a id="sv-doc-004"></a>

### SV-DOC-004: Describe parameters as a configuration space

**Requirement:** Every parameter MUST specify type, unit, default, legal domain,
dependencies, and structural effects. The documentation distinguishes admitted,
elaborated, simulated, proved, and physically implemented configurations, including
extremes and prohibited combinations. Unit naming follows SV-RTL-051 and its stated
structural exceptions.

In the delivered examples, `DataWidth`, `AddrWidth`, and `hold_register.Width` measure
bits. `Depth` counts entries; `Stages` counts pipeline stages. These meanings remain
separate from byte capacity and from latency under stalls.

**Rationale:** The declared type describes representation; the contract defines the
supported subset and effects of each setting.

**Evidence:** Configuration matrix, rejection policy, and results for each
configuration used by the product. Missing evidence is identified explicitly.

**Context.** parameter-list fragment.

**Counterexample.**

```systemverilog
// Every unsigned value is supported; these settings have no structural limits.
parameter int unsigned DataWidth = 32,
parameter int unsigned DepthEntries = 4,
parameter int unsigned Stages = 1
```

An unsigned type also admits zero and very large values; it does not establish legal
vector widths, storage depths, or generate branches. Document the supported domain and
structural meaning of each parameter, then enforce that domain before accepting an
elaboration.

These comments define a legal configuration space; the integration gate must enforce it.

**Example.**

```systemverilog
/** @brief Bits per entry; supported values: 8, 16, 32. */
parameter int unsigned DataWidth = 32,
/** @brief Stored entries; supported range: 1..16. */
parameter int unsigned DepthEntries = 4,
/** @brief Pipeline stages; qualified variants: 0, 1, 3. */
parameter int unsigned Stages = 1
```

---

<a id="sv-doc-005"></a>

### SV-DOC-005: Specify clock and reset completely

**Requirement:** Each domain MUST specify active edge, relationships with other
clocks, reset polarity, assertion/release, applicable minimum duration, and
synchronization responsibility. The contract lists cleared, retained, and invalid
state after reset, including outstanding transactions.

Diagnostic contracts identify flags, fault context, and capture identifiers that
survive partial reset or changes of program/owner. Separate debug and target resets
require a way to identify previous-session data or a rule preventing its observation.

For stoppable or switchable domains, record quiescence acknowledgement, pending-work
ownership, wake capture, isolation values, and the conditions for removing isolation
and enabling new traffic. Identify which circuitry remains powered and clocked to
complete shutdown and wake. Shared-clock paths between independent asynchronous
reset domains also need assertion-side RDC analysis, not only reset-release checks.
See [SV-ARC-039](sv-module-architecture.md#sv-arc-039),
[SV-ARC-040](sv-module-architecture.md#sv-arc-040), and
[SV-PIT-080](sv-common-pitfalls.md#sv-pit-080).

**Rationale:** Integration needs both reset timing and a recovery policy.

**Evidence:** Per-domain table and reset-during-operation scenarios, supported by
constraints, RDC analysis, and recovery/removal checks where applicable.

**Context.** source contract beside a resettable valid register.

**Counterexample.**

```systemverilog
// Reset is synchronous and clears both validity and all payload storage.
logic valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) valid_q <= 1'b0;
  else         valid_q <= valid_d;
end
```

The sensitivity list implements asynchronous assertion, and this process clears only
`valid_q`. Correct the contract to describe assertion/release responsibility and
retained payload instead of promising reset effects absent from the RTL.

The containing module declares scalar `clk_i`, `rst_ni`, and `valid_d`.

**Example.**

```systemverilog
// Domain: clk_i rising edge. Reset asserts asynchronously, active low.
// Integration synchronizes release to clk_i; reset aborts pending transfers.
// Payload storage is retained, but invalid until a later accepted input.
logic valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) valid_q <= 1'b0;
  else         valid_q <= valid_d;
end
```

---

<a id="sv-doc-006"></a>

### SV-DOC-006: State the timing and flow contract

**Requirement:** Interfaces MUST define acceptance, availability, conditional
minimum/maximum latency, throughput, capacity, backpressure, ordering, flush,
cancellation, and simultaneous-event priorities. A cycle count identifies its two
boundary events and behavior during stalls.

Observation contracts identify field age, event unit, and whether a view is current
telemetry or a coherent snapshot. PC, opcode, and result have an explicit association
with fetch, decode, execution, retirement, or another named event. Multi-access
snapshots describe capture, validity, version/epoch, and interrupted-read recovery
under [SV-ARC-032](sv-module-architecture.md#sv-arc-032). Trace specifies validity,
capacity, order, loss/overwrite, and producer delay under
[SV-ARC-033](sv-module-architecture.md#sv-arc-033).

For forks and joins, identify the required participants, identity/order relation,
per-branch acceptance, and cancellation after partial delivery. For unbackpressurable
responses, state when capacity is reserved and when it becomes reusable. List the
resource/ordering obligations retained while a transaction waits; a local channel
contract alone does not establish composed progress. See
[SV-ARC-041](sv-module-architecture.md#sv-arc-041) and
[SV-ARC-042](sv-module-architecture.md#sv-arc-042).

**Rationale:** Timing and capacity are observable parts of a block's behavior.

**Evidence:** Timing tables for normal transfer, stall, and cancellation; progress
bounds tied to actual consumer obligations. Snapshot and trace cases include
concurrent updates, interrupted reads, slow consumers, and visible discontinuities.

**Context.** channel event definitions.

**Counterexample.**

```systemverilog
// Every valid cycle consumes an item; completion is always one cycle later.
logic input_transfer, output_transfer;
assign input_transfer = in_valid_i;
assign output_transfer = out_valid_o;
```

A held offer during backpressure would be counted repeatedly, and an unconditional
completion deadline contradicts an arbitrarily stalled consumer. Define acceptance with
both handshake signals and state the conditions under which the nominal latency applies.

The surrounding block has scalar handshake signals in one rising-edge clock domain.

**Example.**

```systemverilog
// Acceptance events are sampled at posedge clk_i while rst_ni is high.
// Capacity: one transaction. Nominal latency: one cycle with no output stall.
// Under stall, completion depends on out_ready_i; no unconditional deadline.
logic input_transfer, output_transfer;
assign input_transfer = rst_ni && in_valid_i && in_ready_o;
assign output_transfer = rst_ni && out_valid_o && out_ready_i;
```

---

<a id="sv-doc-007"></a>

### SV-DOC-007: Treat structs and interfaces as contracts

**Requirement:** Composite types MUST describe fields, shared validity, and reserved
values. Interfaces MUST specify modports, signal ownership, parameters, clocks,
and responsibilities. Externally observable layouts and serialization are documented.
Shared types and CSR/trace schemas MUST have one identified authority; documentation
and host decoders point to the same format revision.

Any translation between internal and external representations covers every field,
including invalid/reserved encodings. Exported enum widths follow an explicit
compatibility rule. Serialized formats identify version, bit/byte order, field
positions, and evolution policy.

**Rationale:** A complete representation contract gives equal-width objects a shared
meaning and defines the protocol beyond modport direction declarations.

**Evidence:** Producer/consumer mapping, adapter review, exported-enum cases, and
encoding/decoding examples. Type/layout changes identify all affected consumers.

**Context.** packed trace format.

**Counterexample.**

```systemverilog
// Packed layout: epoch[11:0], pc[23:12], opcode[39:24].
typedef struct packed {
  logic [11:0] epoch;
  logic [11:0] pc;
  logic [15:0] opcode;
} retirement_trace_t;
```

The first member of this packed struct occupies the most significant bits, so this table
reverses the actual field positions. Publish the declaration-derived layout and identify
the validity and format-version contract.

This declaration belongs in its owning package; the serial transport's byte order
remains a separately documented mapping.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Carry one retired instruction on a valid trace transfer.
 *
 *  @par Packed Layout
 *              Format v1 maps epoch to bits 39:28, pc to 27:16, and opcode to 15:0.
 * ========================================================================== */
typedef struct packed {
  logic [11:0] epoch;
  logic [11:0] pc;
  logic [15:0] opcode;
} retirement_trace_t;
```

---

<a id="sv-doc-008"></a>

### SV-DOC-008: Expose package and function semantics

**Requirement:** Packages MUST list public types, constants, dependencies, and
representation conventions. Functions MUST specify domain, result, signedness,
bounds, error policy, and any effects admitted by their profile. Compilation order
must be reproducible.

**Rationale:** Shared declarations need shared interpretations at every consumer.

**Evidence:** Public-symbol documentation and boundary tests. Function evaluation
time is distinguished from physical delay or a separately implemented protocol.

**Context.** pure function in a package.

**Counterexample.**

```systemverilog
/**
 * @brief Add without losing carry.
 * @return Full unsigned sum, 0..510.
 */
function automatic logic [7:0] add_with_carry(
  input logic [7:0] a,
  input logic [7:0] b
);
  return a + b;
endfunction : add_with_carry
```

The eight-bit result cannot represent the promised range: for example, 255 + 1 wraps to
zero. Match the result width and explicitly extended arithmetic to the documented domain
and carry-preservation guarantee.

The result is an unsigned nine-bit sum.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Add two unsigned eight-bit values without losing carry.
 *
 *  @details    Consumes no simulation time and modifies no shared state.
 *
 *  @param[in]  a Input: unsigned integer, 0..255.
 *  @param[in]  b Input: unsigned integer, 0..255.
 *
 *  @return     Nine-bit sum, 0..510; unknown input bits follow SV arithmetic.
 * ========================================================================== */
function automatic logic [8:0] add_with_carry(
  input logic [7:0] a,
  input logic [7:0] b
);
  return {1'b0, a} + {1'b0, b};
endfunction : add_with_carry
```

---

<a id="sv-doc-009"></a>

### SV-DOC-009: Describe states, errors, and priorities

**Requirement:** State machines and controllers MUST describe relevant transitions,
exit conditions, illegal states, error response, and priorities among reset, flush,
acceptance, and completion. Diagrams agree with tables and code.
Halt/step contracts distinguish request, acknowledgement, trap, and quiescence,
including the step unit and activities that continue during a halt. Timeout contracts
cover pending effects, late responses, retry, and return to service; see
[SV-ARC-035](sv-module-architecture.md#sv-arc-035) and
[SV-ARC-036](sv-module-architecture.md#sv-arc-036).

**Rationale:** Transition descriptions make persistent effects and recovery
obligations visible to integrators.

**Evidence:** Simultaneous-event cases and links from transitions to assertions and
coverage. Illustrative diagrams are labeled as illustrations.

**Context.** next-state priority fragment.

**Counterexample.**

```systemverilog
// Priority: flush > detected error > accepted work.
always_comb begin
  state_d = state_q;
  if (start_fire)   state_d = Active;
  else if (fault_i) state_d = Error;
  else if (flush_i) state_d = Idle;
end
```

The branch order gives accepted work the highest priority, contradicting the comment.
Make implementation order and documented simultaneous-event priority agree.

`Idle`, `Active`, and `Error` are members of the surrounding `state_t`; the sequential
reset remains specified separately.

**Example.**

```systemverilog
// Within a non-reset cycle: flush > detected error > accepted work.
always_comb begin
  state_d = state_q;
  if (flush_i)          state_d = Idle;
  else if (fault_i)     state_d = Error;
  else if (start_fire)  state_d = Active;
end
```

---

<a id="sv-doc-010"></a>

### SV-DOC-010: Document observable memory and register behavior

**Requirement:** Memories MUST specify depth, width, latency, enables, write
mask granularity, collisions, read-during-write, initialization, retention, and ECC.
CSRs specify reset, permissions, read/write effects, reserved fields, and concurrent
hardware/software access.

Status distinguishes current level, pulse, counter, and sticky history. Every
persistent field declares its set event, clearing agent, event/clear priority, and
association with first-event, last-event, or queued context. Read-to-clear and FIFO
pop effects are explicit. See [SV-ARC-034](sv-module-architecture.md#sv-arc-034)
and [SV-SEC-007](sv-compliance.md#sv-sec-007).

Memory integrity contracts specify partial-write decode/merge/re-encode policy,
uncorrectable/uninitialized old data, repair ownership, and visibility of deferred
writes. Configuration registers identify staging versus committed state, activation
acknowledgement, active-bank ownership, and the configuration retained by in-flight
work. If a protected update protocol is selected, document read/phase side effects
and ownership across all admitted writers. See
[SV-ARC-043](sv-module-architecture.md#sv-arc-043),
[SV-ARC-044](sv-module-architecture.md#sv-arc-044), and
[SV-SEC-033](sv-compliance.md#sv-sec-033).

**Rationale:** The contract separates array contents, output state, collision behavior,
and software-visible effects.

**Evidence:** Model/macro correspondence, collision and initialization cases, generated
field provenance, simultaneous clear/event tests, repeated reads, and context coherence.
Any claimed compatibility with another architecture identifies the actual revision
and implemented fields.

**Context.** a set-dominant sticky field.

**Counterexample.**

```systemverilog
// FAULT is sticky; a new event wins over a simultaneous clear.
logic fault_d;
assign fault_d = (fault_q || fault_event) && !clear_fault;
```

With both `fault_event` and `clear_fault` asserted, this expression clears the status
and loses the event. Use set-dominant logic when that is the specified CSR priority, and
document read and clear effects beside it.

The containing module supplies a resettable `fault_q` register and scalar
`fault_event`/`clear_fault` signals.

**Example.**

```systemverilog
// FAULT: sticky status, reset 0; software clears by writing one.
// A new event wins over clear in the same cycle. Reads have no side effects.
logic fault_d;
assign fault_d = (fault_q && !clear_fault) || fault_event;
```

---

<a id="sv-doc-011"></a>

### SV-DOC-011: Specify arithmetic and fixed-point representation

**Requirement:** Documentation MUST specify total width `W`, fractional bits `F`,
signedness, scale, domain, intermediate widths, rounding, saturation/wrap, and
invalid-condition behavior. Approximation errors have explicit bounds and assumptions.
List the ordered intermediate quantization points, including their rounding and
overflow policy. State whether reassociation or fusion is permitted within each
region; identical final formats do not make different intermediate conversions
equivalent. See [SV-PIT-084](sv-common-pitfalls.md#sv-pit-084).

**Rationale:** The representation equation connects finite integer arithmetic to the
physical quantity and removes ambiguity in abbreviated Q-format names.

**Evidence:** Representation/value equation, extreme-value examples, and a reference
to the model used for bit-exact comparison.

**Context.** fixed-point type contract.

**Counterexample.**

```systemverilog
// Q4.12; signed range -16 through +16, with scale 4096.
typedef logic signed [15:0] sample_q12_t;
```

Sixteen total bits with twelve fractional bits cannot represent the stated endpoints.
Specify total width, fractional count, and the value equation; derive the asymmetric
two's-complement range from those quantities.

This is a package declaration fragment.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Represent a signed 16-bit value with 12 fractional bits.
 *
 *  @par Representation
 *              Divide the signed raw value by 4096. The range is -8 through 8 - 1/4096.
 *
 *  @par Arithmetic
 *              Each consuming operation specifies its rounding and overflow behavior.
 * ========================================================================== */
typedef logic signed [15:0] sample_q12_t;
```

---

<a id="sv-doc-012"></a>

### SV-DOC-012: Scope checkers and formal claims

**Requirement:** Checkers MUST identify requirements, observed signals, clock, reset,
history, assumptions, and diagnosed behavior. Documentation distinguishes a property
that is written, enabled, exercised, satisfied in simulation, or formally proved,
with the scope of each result.

**Rationale:** The property text states an obligation; the campaign record states
what evidence has actually been obtained.

**Evidence:** Results linked to execution manifests, with explicit roles for `cover`
and `assume`. See [OpenTitan Assertions](https://opentitan.org/book/hw/formal/),
[SBY reference](https://yosyshq.readthedocs.io/projects/sby/en/latest/reference.html),
and the [formal guide](test/sv-tests-formal.md).

**Context.** annotated checker fragment.

**Counterexample.**

```systemverilog
// Formally proved for all configurations; no campaign record is needed.
ap_hold: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid_i && !ready_i |=> valid_i && $stable(payload_i)
);
```

Writing an assertion does not run a proof or qualify every parameter setting. Document
the requirement, sampling, reset, and assumptions, then attach only the results
established by an identified campaign.

Signals belong to one synchronous channel; this new fragment is illustrative and has no
execution claim.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Check producer stability as required by CHAN_HOLD_001.
 *
 *  @par Sampling
 *              Sample on the rising edge of clk_i. Reset aborts pending obligations.
 *
 *  @par Assumptions
 *              This passive checker introduces no environment assumptions.
 * ========================================================================== */
ap_hold: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid_i && !ready_i |=> valid_i && $stable(payload_i)
);
```

---

<a id="sv-doc-013"></a>

### SV-DOC-013: Describe security and trust boundaries

**Requirement:** Security-relevant blocks MUST identify assets, authorized agents,
adversary observations, lifecycle, debug/DFT, fault response, and retained-data
handling. Claims of zeroization or attack resistance identify their conditions,
observables, and evidence.

**Rationale:** A security contract names the protected information and all relevant
paths by which it can be accessed or observed.

**Evidence:** Threat model and links from controls to requirements and negative tests;
physical limits follow the [compliance guide](sv-compliance.md).

**Context.** public contract beside an authorization predicate.

**Counterexample.**

```systemverilog
// Key reads require an authorized session AND the permitted lifecycle state.
logic key_read_allowed;
assign key_read_allowed = session_authorized || lifecycle_allows_key_read;
```

The OR permits access when only one required condition holds. Express the actual
trust-boundary rule as a conjunction, with separate evidence that the authorization
inputs themselves are valid and trustworthy.

This fragment uses scalar, validated authorization inputs; implementation of their
validation is outside this snippet.

**Example.**

```systemverilog
// Asset: retained key registers. Trust boundary: service host to key store.
// Read permission requires both an authorized session and the allowed lifecycle.
// Faulted/unknown authorization encodings must be rejected before this predicate.
logic key_read_allowed;
assign key_read_allowed = session_authorized && lifecycle_allows_key_read;
```

---

<a id="sv-doc-014"></a>

### SV-DOC-014: Maintain checkable traceability

**Requirement:** Requirements MUST have stable IDs linked to implementation,
properties/tests, and results. Behavior changes update these relationships. A style
rule becomes a checked functional obligation only through a corresponding contract.

**Rationale:** Traceability distinguishes missing requirements, missing verification,
and failed verification.

**Evidence:** Matrix with no orphaned references and an owner for each gap. The
[OpenTitan DV methodology](https://opentitan.org/book/doc/contributing/dv/methodology/index.html)
illustrates separation between testplan and verification strategy.

**Context.** a checkable, unexecuted traceability record.

**Counterexample.**

```yaml
requirement_id: CHAN_HOLD_001
implementation: rtl/channel_register.sv
checker: dv/channel_checker.sv::ap_reset_clears_valid
result: PASS
evidence: null
```

A reset-clearing property does not check stalled-payload retention, and the claimed pass
has no evidence. Link the hold requirement to its corresponding implementation/checker
and preserve `NOT_RUN` until that configuration is exercised.

Paths and IDs must resolve in the adopting project.

**Example.**

```yaml
requirement_id: CHAN_HOLD_001
implementation: rtl/channel_register.sv
checker: dv/channel_checker.sv::ap_hold
configuration: {payload_bits: 32, stages: 1}
result: NOT_RUN
evidence: null
owner: channel_verification
```

---

<a id="sv-doc-015"></a>

### SV-DOC-015: Version sources, generators, and related changes

**Requirement:** Specifications, source data, generators, versions, commands, and
options MUST be versioned. Generated content identifies its source and reproduction
method. Interface, parameter, and timing changes update documentation in the same
functional revision. A schema shared by RTL, register tables, and host/trace decoders
identifies the revision and derivation of every product.

**Rationale:** Regeneration preserves corrections when they are made at the owning
source rather than at an independent generated copy.

**Evidence:** Reproducible regeneration with no unexplained differences. See
[Google, Generated Code](https://google.github.io/styleguide/verilogguide.html#generated-code)
and [OpenTitan IP documentation](https://opentitan.org/book/doc/contributing/doc/example_ip_block.html).

**Context.** GNU Make grouped-target dependency fragment.

**Counterexample.**

```makefile
rtl/status_regs.sv docs/ip/status_regs.md:
	python3 tools/gen_regs.py --schema spec/status_regs.json \
		--rtl rtl/status_regs.sv --docs docs/ip/status_regs.md
```

Neither the schema nor the generator is a prerequisite, so existing outputs can remain
stale after either changes. Ordinary independent targets also do not express one
invocation producing both files. Use a grouped target with the actual shared
dependencies.

`gen_regs.py` is the adopting project's versioned generator and must produce both
outputs from the same schema.

**Example.**

```makefile
rtl/status_regs.sv docs/ip/status_regs.md &: spec/status_regs.json tools/gen_regs.py
	python3 tools/gen_regs.py --schema spec/status_regs.json \
		--rtl rtl/status_regs.sv --docs docs/ip/status_regs.md
```

---

<a id="sv-doc-016"></a>

### SV-DOC-016: Qualify comments and extraction

**Requirement:** Documentation MUST remain readable in source. A defined convention
MAY use tags such as `@brief`; the chosen extractor MUST be qualified for the
SystemVerilog constructs it documents, including type parameters, packages,
interfaces, and modports.

**Rationale:** A reference build is useful when its parsed entities and descriptions
match the source contract.

**Evidence:** Known extraction cases compared with published output. The
[Doxygen manual](https://www.doxygen.nl/manual/config.html#cfg_extension_mapping)
describes extension mappings and filters; frontend qualification still establishes
whether the selected parser interprets the language correctly.

**Context.** exercised extraction dialect configuration.

**Counterexample.**

```text
# Doxyfile: treating the extension as C++ supposedly enables all SV constructs.
FILE_PATTERNS = *.sv
EXTENSION_MAPPING = sv=C++
OPTIMIZE_OUTPUT_VHDL = YES
```

Mapping `.sv` to a different language parser does not qualify SystemVerilog packages,
interfaces, or type parameters. Select the exercised SV extractor and comment dialect,
then check its emitted entities and known limits.

This fragment belongs in Sphinx `conf.py`; sources and dependencies are supplied by the
full configuration.

**Example.**

```python
extensions = ["myst_parser", "sphinx_systemverilog"]
source_suffix = {".md": "markdown"}
sv_doc_style = "doxygen"
sv_viewcode = True
```

---

<a id="sv-doc-017"></a>

### SV-DOC-017: Complete applicable template sections

**Requirement:** Each file MUST retain its header, principal-entity contract,
applicable categories, and closure. Every retained category contains the associated
information. Inapplicable conditional or optional fields are removed. Incomplete
integration contracts identify pending work and its owner.

**Rationale:** A completed contract gives the integrator usable information for every
applicable category.

**Evidence:** Filled-file review against the applicability matrix and absence of
pending markers in material released as complete.

**Context.** release-content gate.

**Counterexample.**

```python
from pathlib import Path

def release_ready(path):
    # A brief description supposedly proves the template is complete.
    return "@brief" in Path(path).read_text(encoding="utf-8")
```

An unfinished template can contain `@brief` while retaining missing contracts and
implementation markers. Review applicable sections and reject pending markers in the
actual release-content roots.

The listed roots contain product sources and published IP contracts, excluding the
teaching templates in this guide.

**Example.**

```python
from pathlib import Path

roots = [Path("rtl"), Path("docs/ip")]
for root in roots:
    for path in root.rglob("*"):
        if path.is_file() and path.suffix in {".sv", ".svh", ".md", ".rst"}:
            text = path.read_text(encoding="utf-8")
            if "TODO_DOC_" in text or "TODO_IMPL_" in text:
                raise SystemExit(f"Unfinished release content: {path}")
```

---

<a id="sv-doc-018"></a>

### SV-DOC-018: Identify provenance and file responsibility

**Requirement:** New files MUST identify applicable provenance/license, filename,
responsibility, documentation owner, RTL/DV/formal profile, and reference contract.
Direct dependencies are described when present. Third-party content retains its
attribution, and new files use their actual ownership and license information.

**Rationale:** File identity makes responsibility and reuse conditions recoverable.

**Evidence:** Actual SPDX metadata, a resolved contract path, and dependencies
consistent with the filelist and architecture.

**Context.** illustrative administrative header.

**Counterexample.**

```systemverilog
/* Copied unchanged into channel_register.sv from another component.
 * File: old_fifo.sv
 * SPDX-License-Identifier: MIT
 * Contract: docs/ip/retired_fifo_v1.md
 * Owner: unknown
 */
```

A copied file identity, obsolete contract, and unverified license do not establish
provenance for the new file. Use confirmed rights information and the current file,
owner, profile, and contract; the illustrative rights holder below must be replaced
before adoption.

Replace the example rights holder and license with the confirmed information for the
adopting project.

**Example.**

```systemverilog
/*
 * SPDX-FileCopyrightText: 2026 Example Project contributors
 * SPDX-License-Identifier: MIT
 */

/** ============================================================================
 *  @file       channel_register.sv
 *  @ingroup    stream_subsystem
 *
 *  @brief      Store a channel transfer in synthesizable RTL.
 *
 *  @par Contract
 *              docs/ip/channel_register.md, revision 3
 *
 *  @par Direct Module Dependencies
 *              stream_pkg.sv supplies the channel payload type.
 * ========================================================================== */
```

---

<a id="sv-doc-019"></a>

### SV-DOC-019: Describe actual organization and visibility

**Requirement:** Documentation MUST distinguish integration contracts, internal
subsystem contracts, and local details. Banners, groups, and filenames MUST NOT be
presented as language access controls. Each shared declaration has one owner,
referenced by its consumers.

**Rationale:** Ownership and language scope provide a consistent basis for type
compatibility and integration review.

**Evidence:** Contract index, direct relationships, and consistent scopes, imports,
modports, class `local`/`protected` access, and compilation dependencies.

**Context.** qualified use of an owned type.

**Counterexample.**

```systemverilog
package stream_pkg;
  // PRIVATE: this banner prevents downstream modules from using payload_t.
  typedef logic [31:0] payload_t;
endpackage : stream_pkg

// This qualified use remains legal despite the banner.
stream_pkg::payload_t accepted_payload_q;
```

A comment does not hide a package declaration from consumers. Document real language
visibility and shared-type ownership; use the qualified owner rather than claiming an
access boundary that the language does not enforce.

The package is compiled before the module that declares this variable.

**Example.**

```systemverilog
// Integration type owned by stream_pkg; this block does not redeclare its layout.
stream_pkg::payload_t accepted_payload_q;

// Local implementation state, outside the public channel contract.
logic payload_pending_q;
```

---

<a id="sv-doc-020"></a>

### SV-DOC-020: Define the comment dialect and attachment rules

**Requirement:** The profile MUST define delimiters, supported tags, attachment
rules, and representation of unsupported fields. No obligation may depend on a tag
that the profile discards. Output inspection covers required parameters, ports,
fields, functions, directions, and references.

**Rationale:** The published contract must preserve the semantics carried by source
comments as well as their text.

**Evidence:** An extraction fixture with known entities and fields, and an
expected-versus-published mapping. See [fields and dialect](#fields-and-dialect).

**Context.** retain direction in both signature and prose.

**Counterexample.**

```systemverilog
/*
 * @brief Return eight-bit parity.
 * @param[in] data The value.
 * @return Parity.
 */
function automatic logic parity(input logic [7:0] data);
  return ^data;
endfunction : parity
```

The ordinary block comment is not the adopted documentation delimiter, and direction
appears only in a tag qualifier the exercised extractor does not preserve semantically.
Attach a documentation comment and retain direction and four-state behavior in readable
prose.

This function belongs in a package or module permitted by the profile.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Return the population parity of an eight-bit value.
 *
 *  @param[in]  data Input: all eight bits participate in the XOR reduction.
 *
 *  @return     XOR reduction of all eight input bits.
 *          @retval     0 An even number of bits are set and all bits are known.
 *          @retval     1 An odd number of bits are set and all bits are known.
 *          @retval     X At least one input bit is X or Z.
 * ========================================================================== */
function automatic logic parity(input logic [7:0] data);
  return ^data;
endfunction : parity
```

---

<a id="sv-doc-021"></a>

### SV-DOC-021: Specify function and task contracts

**Requirement:** Public and internal contract operations MUST describe purpose,
argument passing modes, units and domains, results where present, preconditions,
and observable effects. Timing, lifetime, shared-state effects, and concurrency are
explicit when relevant. A task's results through `output`, `inout`, or `ref` belong
in its argument descriptions and guarantees; tasks without return values have no
fictional `@return` entry.

For selectors, lookup functions, and encoders, the return contract MUST distinguish no match from the first valid
index, and an exact count from a saturated count with a separate empty/overflow indication. Name which fields are
meaningful when success is false and which effects must be suppressed. Link the caller's success qualification to
its example or property; [SV-PIT-147](sv-common-pitfalls.md#sv-pit-147) supplies an original paired
resource-selector example.

**Rationale:** An operation's caller needs both data semantics and its interaction
with time and shared objects.

**Evidence:** Contract/declaration/call-site review, with waits, timeouts,
cancellation, and post-error state covered by the verification plan as applicable.

**Context.** a bounded DV task with explicit passing modes.

**Counterexample.**

```systemverilog
/**
 * @brief Wait for clock edges without consuming simulation time.
 * @return True on completion.
 */
task automatic wait_cycles(input int unsigned count_cycles, output bit completed);
  completed = 1'b0;
  repeat (count_cycles) @(posedge clk);
  completed = 1'b1;
endtask : wait_cycles
```

The task can consume simulation time and has no function return value. Document the
counted clock events and the `output` argument, including normal completion, overlapping
calls, and cancellation ownership.

`clk` is the enclosing testbench clock. The task observes it without driving shared
signals.

**Example.**

```systemverilog
/** ============================================================================
 *  @brief      Wait for a fixed number of rising clock edges.
 *
 *  @details    Automatic locals; overlapping calls share only the observed clock.
 *
 *  @param[in]  count_cycles Input: number of clk rising edges to wait; zero returns now.
 *  @param[out] completed Output: set on normal completion; caller owns cancellation.
 * ========================================================================== */
task automatic wait_cycles(input int unsigned count_cycles, output bit completed);
  completed = 1'b0;
  repeat (count_cycles) @(posedge clk);
  completed = 1'b1;
endtask : wait_cycles
```

---

<a id="sv-doc-022"></a>

### SV-DOC-022: Document DV classes and infrastructure

**Requirement:** Classes, transactions, drivers, monitors, scoreboards, and sequences
MUST identify responsibility, lifecycle, handle ownership, copy policy, concurrent
processes, and reset/end-of-test behavior as applicable. Random configuration and
constraints describe relevant stimulus-space restrictions. Comparison authority and
test-completion criteria are explicit.

For inherited verification classes, identify the base-phase obligations retained
or intentionally replaced, required call ordering, and configuration/override
deadlines. Distinguish required configuration from optional values with documented
defaults. Define who may change a shared configuration object after build and how
consumers observe that change. The operational checks are governed by
[SV-VER-031](sv-compliance.md#sv-ver-031).

A register-model contract identifies desired, mirrored, and observed DUT state;
frontdoor/backdoor purposes; access side effects; prediction ownership; reset
synchronization; and concurrency/cancellation policy. Link this contract to
[SV-VER-028](sv-compliance.md#sv-ver-028). A foreign reference model also specifies
argument widths/signedness, two-state/four-state conversion, ABI, resource
ownership, execution/reentrancy constraints, initialization/reset/cleanup, and
error propagation under [SV-VER-030](sv-compliance.md#sv-ver-030).

**Rationale:** The DV contract determines when an object may change and which
component owns the expected result.

**Evidence:** Environment contract, configuration, and test-linked PASS/FAIL criteria;
UVM, DPI, and tool limits remain separate from the synthesizable RTL profile.

**Context.** immutable-by-convention scoreboard handoff.

**Counterexample.**

```systemverilog
class observed_transfer;
  logic [31:0] data;

  // Return an independent scoreboard copy.
  function observed_transfer copy_value();
    return this;
  endfunction : copy_value
endclass : observed_transfer
```

Returning `this` shares the same mutable object, so later producer updates also change
the supposed scoreboard copy. Allocate a new object and copy the packed value;
handle-containing classes require their own deeper copy policy.

This class contains only a packed value; `copy_value` creates a distinct object with an
independent value.

**Example.**

```systemverilog
class observed_transfer;
  logic [31:0] data;

  /** ==========================================================================
   *  @brief      Copy the packed data into a new transaction.
   *
   *  @return     A new object owned by the caller. This value has no nested handles.
   * ======================================================================== */
  function observed_transfer copy_value();
    observed_transfer result = new();
    result.data = data;
    return result;
  endfunction : copy_value
endclass : observed_transfer
```

---

<a id="sv-doc-023"></a>

### SV-DOC-023: Record preprocessing and compilation units

**Requirement:** Extraction MUST record filelist and order, includes, defines,
libraries, and compilation-unit organization needed to interpret the sources.
Public/infrastructure macros describe expansion, arguments, and effects. `.svh`
includes identify their owner and inclusion policy; the build also prevents
duplicate declarations.

**Rationale:** A reproducible preprocessing context identifies exactly which
configuration is being documented.

**Evidence:** Explicit configuration and a test of the actual profile. Imports refer
to declarations already made available by the build; DV extraction and synthesis
input remain separately identified.

**Context.** documentation build units.

**Counterexample.**

```python
# channel_register.sv references stream_pkg and the CHANNEL_PROFILE definition.
sv_build_units = [str(ROOT / "rtl/channel_register.sv")]
sv_include_dirs = []
sv_defines = {}
```

The package dependency and selected preprocessing context are missing, so extraction may
fail or describe a different configuration. Supply the owning package first and
reproduce the actual include/define inputs.

This Sphinx configuration fragment specifies package-before-consumer order; `ROOT` is
the project root `Path`.

**Example.**

```python
sv_build_units = [
    str(ROOT / "rtl/stream_pkg.sv"),
    str(ROOT / "rtl/channel_register.sv"),
]
sv_include_dirs = [str(ROOT / "rtl/include")]
sv_defines = {"CHANNEL_PROFILE": "1"}
```

---

<a id="sv-doc-024"></a>

### SV-DOC-024: Check the extraction inventory for completeness

**Requirement:** The project MUST keep an expected inventory of integration entities
and check each against the published reference. Members not extracted in a given
profile, such as fields, interface signals, modports, or properties, receive a
maintained table/section with a checkable destination. Inventory coverage is assessed
independently of the warning count.

**Rationale:** A publication is complete only with respect to its declared inventory.

**Evidence:** Inventory comparison, resolved normative references, and a record of
extractor gaps. `:undoc-members:` is one selection option rather than a completeness
check.

**Context.** delivered inventory gate.

**Counterexample.**

```python
from pathlib import Path

if not Path("build/html/api.html").exists():
    raise SystemExit("API page missing")
print("All integration entities are documented.")
```

An HTML page can exist with missing required objects or even rendered directive text.
Check the selected object inventory and editorial anchors instead of inferring
completeness from page existence.

For a Sphinx build, the inventory checker should compare the published objects and anchors with the expected set.

**Example.**

```bash
python3 "${INVENTORY_CHECKER:?set the inventory checker path}" "${HTML_BUILD:?set the HTML output directory}"
```

---

<a id="sv-doc-025"></a>

### SV-DOC-025: Make documentation configuration reproducible

**Requirement:** Every published build MUST identify source revision, tool versions,
parameters, defines, top, options, dependencies, and commands. Extraction, simulation,
synthesis, and formal configurations are distinguishable and share the same authority
for inputs intended to represent the same design.

**Rationale:** Configuration identity ties the generic declaration and instantiated
diagram to a documented relationship.

**Evidence:** Versioned manifest, observed versions, input hashes, and explicit
justification of differences between configurations.

**Context.** register configuration.

**Counterexample.**

```json
{
  "top": "doc_register",
  "documentation_parameters": {"CheckParity": "1"},
  "diagram_parameters": {"CheckParity": "0"},
  "published_as": "one_identical_configuration"
}
```

The API and diagram describe different parity configurations while claiming one
identity. Use the same authoritative setting, or explicitly label and justify distinct
configurations with their own manifests.

The design manifest below records the parity setting used for both outputs.

**Example.**

```json
{
  "top": "doc_register",
  "filelist": "files.f",
  "parameters": {"CheckParity": "1"},
  "defines": {},
  "include_dirs": [],
  "frontend": "read_slang",
  "standard": "1800-2017"
}
```

---

<a id="sv-doc-026"></a>

### SV-DOC-026: Identify declaration, contract, and netlist sources

**Requirement:** Publications MUST distinguish content derived from declarations,
normative text, elaboration/synthesis, and verification results. Port reference and
timing contract remain complementary. Each diagram is scoped to the represented
configuration and transformation, with verification evidence reported separately.

A generated signal name or source-location attribute is not a guaranteed
one-to-one correspondence to an RTL declaration. Transformations may merge origins,
introduce helper state, or lose location metadata. Retain the input and transformed
artifacts needed to explain a diagram or witness, and label an unresolved origin
as unresolved instead of manufacturing a source link. The [YosysHQ async2sync mapping
discussion](https://yosyshq.discourse.group/t/async2sync-and-write-aiger-vmap/120)
and [source-location design discussion][ref-source-location-design-discussion]
provide concrete examples. Their implementation proposals and later revisions do
not establish that every installed pass preserves complete provenance.

**Rationale:** Each source answers a different integration question and may use a
different abstraction.

**Evidence:** Captions, source links, and associated results, with inputs and limits
recorded in the [documentation flow](#documentation-flow).

**Context.** a caption with provenance.

**Counterexample.**

````markdown
```{figure} _static/generated/doc_register.svg
:alt: Physically implemented and fully verified register.

Post-layout schematic; timing closed and functional correctness formally proved.
```
````

The register figure comes from generic `prep -flatten`, so the caption invents
placement, timing, and proof evidence. Name its actual transformation and configuration
and keep unexecuted activities explicit.

Include the generated SVG and the maintained contract page as inputs to the MyST build.

**Example.**

````markdown
```{figure} _static/generated/doc_register.svg
:alt: Generic register, mux, and parity logic for doc_register.

doc_register, CheckParity=1; generic netlist after prep -flatten.
Source contract: contract.md. Technology mapping and functional proof: NOT_RUN.
```
````

---

<a id="sv-doc-027"></a>

### SV-DOC-027: Qualify the SystemVerilog frontend and semantics

**Requirement:** The netlist frontend MUST support and preserve the constructs used
by the selected configuration. Elaboration, type, dependency, and top-selection
errors stop generation. Qualification uses the actual language and sources.

**Rationale:** Comment extraction and synthesis elaboration are independent paths,
even when both use SystemVerilog analysis libraries.

**Evidence:** Exercised profile, elaboration log, and review of interfaces, structs,
type parameters, memories, and other used features. Alternatives and exclusions are
explicit.

**Context.** SystemVerilog frontend selection.

**Counterexample.**

```text
# The -sv switch supposedly qualifies every SystemVerilog construct.
read_verilog -sv rtl/doc_register.sv
prep -top doc_register -flatten
write_json build/diagram/doc_register.json
```

This recipe omits the package source and assumes a language switch establishes full
feature support. Read the complete filelist through the qualified frontend and stop on
elaboration or top-selection errors.

These Yosys commands assume a file list named `files.f` and a top-level parameter named `CheckParity`.

**Example.**

```text
slang_version
read_slang -j 1 --std 1800-2017 --no-synthesis-define --top doc_register -G CheckParity=1 -f files.f
prep -top doc_register -flatten
```

---

<a id="sv-doc-028"></a>

### SV-DOC-028: State the diagram stage and scope

**Requirement:** Each generated diagram MUST declare top, configuration, stage, and
abstractions. A view after `prep` is described as generic coarse-grain synthesis;
a mapped view identifies target, libraries, and passes. `flatten` is identified as
hierarchy expansion. Blackboxes, memories, and removed logic affecting interpretation
are explained.

**Rationale:** A structural view is interpreted through the transformations and target
that produced it.

**Evidence:** Matching script/caption, with inspection of data/control paths, port
widths, and cell types.

**Context.** explicit unmapped export.

**Counterexample.**

```text
prep -top doc_register -flatten
write_json build/diagram/doc_register.json
# Caption: mapped FPGA LUTs, placed registers, and closed physical timing.
```

Preparation and flattening do not perform technology mapping, placement, or timing
signoff. Label the exported generic cells accurately; a mapped view requires its own
target libraries, passes, and implementation evidence.

The selected top has already been read.

**Example.**

```text
prep -top doc_register -flatten
write_rtlil build/diagram/doc_register.il
write_json build/diagram/doc_register.json
# Caption: coarse generic cells; no technology mapping or physical placement.
```

---

<a id="sv-doc-029"></a>

### SV-DOC-029: Reproduce and invalidate derived artifacts

**Requirement:** Generated tables, SVGs, and pages MUST be reproducible from their
sources. Rebuild policy accounts for transitive sources, includes, defines,
parameters, scripts, skin, versions, and configuration. Corrections belong to the
owning source or generator.

**Rationale:** Artifact identity and dependency tracking connect a figure to its
current inputs.

**Evidence:** Clean release rebuild, hashes, and comparison of relevant artifacts.
The project defines the complete invalidation boundary beyond any extension cache.

**Context.** documentation rebuild and figure freshness.

**Counterexample.**

```bash
# RTL and parameters changed, but the previous release's figure is copied anyway.
cp release-v1/doc_register.svg docs/_static/generated/doc_register.svg
sphinx-build -b html docs build/html
```

Copying a previous image bypasses regeneration and its dependency identity. Rebuild the
SVG from the current configuration and verify its source/configuration/exporter hashes
before publication.

Run from its directory with the pinned dependencies installed.

**Example.**

```bash
python tools/export_diagram.py
python tools/check_diagram.py
```

---

<a id="sv-doc-030"></a>

### SV-DOC-030: Check diagnostics, links, and rendered output

**Requirement:** Publication MUST block extraction failures, broken mandatory local
links, missing required entities, invalid diagrams, and material inconsistencies.
Warnings are resolved or receive a scoped waiver with rationale and owner. Review
checks comment attachment and rendered meaning as well as process status.

**Rationale:** A complete gate verifies both the tool's conclusion and the required
published objects.

**Evidence:** Logs, inventory, and negative fixtures. A nonexistent typed reference
must be detected in the adopted profile. Reference builds use neither global warning
suppression nor optional directives for required symbols.

**Context.** preserve the build's failure status.

**Counterexample.**

```bash
sphinx-build -E -b html -n -W --keep-going docs build/html || true
python tools/check_inventory.py build/html || true
```

Both failures are converted into successful shell completion, allowing a broken
publication to pass. Preserve the build and inventory return statuses so either failed
gate stops acceptance.

Run from the documentation source directory with the inventory checker on the indicated path.

**Example.**

```bash
set -e
sphinx-build -E -b html -n -W --keep-going docs build/html
python tools/check_inventory.py build/html
```

---

<a id="sv-doc-031"></a>

### SV-DOC-031: Publish evidence with its execution scope

**Requirement:** Every documentation release MUST record what was executed, its
result, and its limits. Parsing, extraction, HTML build, netlist generation,
simulation, BMC, proof, cover, equivalence, and physical analysis have separate
statuses. Published artifacts include sufficient inputs for authorized reproduction.

**Rationale:** An execution record distinguishes a documented procedure from an
obtained result.

**Evidence:** Activity-specific PASS/FAIL/ERROR/INCONCLUSIVE/NOT_RUN records, logs,
and configurations; distributed third-party material retains its license notices.

For a research-derived rule, record which source statements were actually inspected,
their revision or date where available, and whether they are an author explanation,
an issue report, a merged fix, a normative standard, or an original deduction. A
minimal reproducer written for this guide demonstrates its declared mechanism; it
does not independently reproduce an entire upstream product defect. Keep source
limitations adjacent to the rule, including tool behavior that disagrees with the
expected language semantics. Record rejected near-duplicates so repeated research
does not silently multiply equivalent controls.

When an expert discussion contains a correction, identify the decisive reply and
its corrected scope rather than treating the whole thread as one consistent
recommendation. A paper's formal leakage or fault model MUST remain attached to
any adopted security claim; a bounded Boolean demonstration does not establish
physical protection. Record a discovery-only abstract, inaccessible full text,
and an actually inspected full source as different read statuses. Source prestige
or obscurity does not replace a reproducible mechanism and a stated contract.

For an academic result, identify the actual manuscript/version and read
sections, distinguish its publication date from hosting or indexing dates,
and map each adopted theorem's hypotheses to the implementation contract.
Label an original reduced example separately from a reproduction of the
authors' artifact. A proof assistant used by a paper does not establish a
proof of a derived SV implementation. Record whether an evaluated artifact,
its benchmark, and its proof scripts were actually obtained and rerun; retain
unsupported features, unsuccessful qualifications, and untested model gaps.

**Context.** publication scope and unexecuted activities.

**Counterexample.**

```yaml
artifact: examples/documentation
derived_from: sphinx_exit_code_zero
results:
  parsing_and_elaboration: PASS
  sphinx_html_and_inventory: PASS
  functional_simulation: PASS
  formal_proof: PASS
  technology_mapping: PASS
```

A successful documentation build supplies none of the claimed simulation, proof, or
mapping results. Record each activity independently and retain `NOT_RUN` for activities
absent from the executed example campaign.

These values summarize the recorded example scope, not the editorial templates.

**Example.**

```yaml
artifact: examples/documentation
configuration: {top: doc_register, CheckParity: 1}
results:
  parsing_and_elaboration: PASS
  sphinx_html_and_inventory: PASS
  generic_netlist_and_svg: PASS
  functional_simulation: NOT_RUN
  formal_proof: NOT_RUN
  technology_mapping: NOT_RUN
```

---

<a id="sv-doc-032"></a>

### SV-DOC-032: Separate editorial templates from implementations

**Requirement:** Fill-in templates MUST be labeled and separated from executable
examples. Compilation, synthesis, or simulation claims point to the completed copies
actually executed. A displayed fragment receives only the evidence established for
that fragment.

**Rationale:** Template identity keeps an editorial skeleton separate from an
implementation of its intended contract.

**Evidence:** File/result manifest distinguishing templates, illustrative fragments,
extraction fixtures, and reference implementations.

**Context.** classify a template explicitly.

**Counterexample.**

```yaml
artifact: sample_block.sv
kind: reference_implementation
implementation_complete: true
remaining_markers: [TODO_DOC_RESET_POLICY, TODO_IMPL_DATAPATH]
compile_status: PASS
simulation_status: PASS
proof_status: PASS
```

Pending contract and datapath markers identify an unfinished template, and the execution
claims have no supporting implementation campaign. Classify it as editorial and leave
compile, simulation, and proof status unexecuted.

This record belongs to the documentation inventory and does not claim that the template
implements its intended function.

**Example.**

```yaml
artifact: sample_block.sv
kind: editorial_template
implementation_complete: false
markers_allowed: [TODO_DOC_, TODO_IMPL_]
compile_status: NOT_RUN
simulation_status: NOT_RUN
proof_status: NOT_RUN
```

The [debug header case study](sv-common-pitfalls.md#debug-header-case-study)
illustrates why artifact identity is reviewed against the actual implementation.
Its architecture implications are specified in
[SV-ARC-031 through SV-ARC-036](sv-module-architecture.md#observability-and-debug).

---

<a id="build-package"></a>

## 1. Build `sample_pkg.sv`

The package owns shared types and value functions. Concrete names demonstrate the
conventions and must be replaced consistently. `TODO_DOC_*` and `TODO_IMPL_*` mark
this chapter as an **editorial template with unfinished implementation**. Shared
synthesizable declarations contain no mutable hardware state. DV packages may use
additional constructs under their verification profile.

### 1.1. License and file contract

**Required.** Use actual provenance. An explicitly linked source/contract page
publishes the administrative comment; automatic extraction of `@file` or Doxygen
groups is not assumed.

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

`default_nettype none

/** ============================================================================
 *  @file       sample_pkg.sv
 *  @ingroup    TODO_DOC_SUBSYSTEM
 *
 *  @brief      TODO_DOC_PACKAGE_RESPONSIBILITY.
 *
 *  @details    Synthesizable shared declarations.
 *
 *  @par Contract
 *              TODO_DOC_CONTRACT_PATH_AND_REVISION
 *
 *  @par Direct Module Dependencies
 *              TODO_DOC_DIRECT_DEPENDENCIES_OR_NONE
 *
 *  @par Used By
 *              sample_if, sample_block, and their verification environment
 * ========================================================================== */
```

<!-- REUSE-IgnoreEnd -->

| Field | Obligation | Completion |
| --- | --- | --- |
| SPDX provenance | Required | Applicable year, rights holder, and license expression; retain third-party notices. |
| File / Owner / Profile | Required | Actual filename, documentation owner, and admitted source profile. |
| Purpose / Contract | Required | Responsibility and contract authority, with recoverable revision. |
| Direct dependencies | Conditional | Packages, libraries, and directly consumed includes; state absence where useful. |
| Used by | Conditional | Relevant consumers or approved consumer classes, especially where use is restricted; keep synchronized. |

### 1.2. Opening, time context, and constants

**Opening required; constants conditional.** The project profile defines the time
context. `timeunit` and `timeprecision` belong to the unit, independently of a name's
`_ms` or `_cycles` suffix. Package type configuration follows an architecture supported
by the selected language/tool profile; packages do not use module-style parameter lists.

```systemverilog
/** ============================================================================
 *  @brief      Shared payload definitions for the sample channel.
 *
 *  @par Public contract
 *              TODO_DOC_SHARED_REPRESENTATION_AND_COMPATIBILITY.
 *
 *  @par Invariants
 *              TODO_DOC_VALID_PAYLOAD_RELATIONSHIPS.
 *
 *  @par Compilation Order
 *              Compile this package before importing its declarations.
 * ========================================================================== */
package sample_pkg;
  timeunit 1ns;
  timeprecision 1ps;

  /** ==========================================================================
   *                     P U B L I C - C O N S T A N T S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Maximum payload length represented by this contract, in bytes.
   *
   *  @details    TODO_DOC_REASON_FOR_LIMIT_AND_ZERO_LENGTH_POLICY.
   * ======================================================================== */
  localparam int unsigned MaxPayloadBytes = 4096;
```

The value `4096` is illustrative and must change if the contract uses another limit.
`localparam` prevents instantiation override while leaving the package declaration
accessible to consumers. Document protocol limits as well as numeric type limits.

### 1.3. Enums, structs, aliases, and representations

**Conditional for each existing type.** Explain every enumeration value and field,
including reserved values. Define software/wire byte order separately from the
packed declaration's bit layout.

```systemverilog
  /** ==========================================================================
   *                         P U B L I C - T Y P E S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Operation carried by the sample payload.
   *
   *  @par Transfer
   *              TODO_DOC_TRANSFER_MEANING.
   *
   *  @par Discard
   *              TODO_DOC_DISCARD_MEANING.
   *
   *  @par Encodings 2'b10 and 2'b11
   *              TODO_DOC_RESERVED_ENCODING_RESPONSE.
   * ======================================================================== */
  typedef enum logic [1:0] {
    Transfer = 2'b00,
    Discard  = 2'b01
  } operation_t;

  /** ==========================================================================
   *  @brief      Payload transferred atomically by the channel.
   *
   *  @par Fields
   *              operation selects the action; length_bytes measures bytes; data carries one 32-bit
   *              word. The word-to-byte order is TODO_DOC_BYTE_ORDER, independent of packed
   *              declaration order.
   *
   *  @par Validity
   *              TODO_DOC_FIELD_VALIDITY_AND_CROSS_FIELD_INVARIANTS.
   * ======================================================================== */
  typedef struct packed {
    /** @brief Action; reserved values follow the enum contract. */
    operation_t operation;
    /** @brief Byte count; 16-bit representation. */
    logic [15:0] length_bytes;
    /** @brief Payload bits; not a quantity measured in bytes. */
    logic [31:0] data;
  } payload_t;

  /** ==========================================================================
   *  @brief      Packed view of the complete payload representation.
   *
   *  @details    TODO_DOC_WHERE_BIT_LAYOUT_IS_OBSERVABLE_AND_VERSIONED.
   * ======================================================================== */
  typedef logic [$bits(payload_t)-1:0] payload_bits_t;
```

| Information kind | Obligation |
| --- | --- |
| Enum | Named values, meanings, contractual encodings, invalid states, and recovery. |
| `struct packed` | Fields, widths, value units, common validity, and cross-field invariants. |
| Unpacked array | Bounds, indexing direction, element meaning, occupancy, and invalid-index handling. |
| Alias | Represented type, additional restrictions, and boundaries where layout/signedness are observable. |
| `union` / `union packed` | Reason for overlap, valid interpretation, external selector where present, and each view's extension/truncation. |

A union contract explains how consumers select its interpretation. SystemVerilog's
own union semantics apply. If the extractor publishes only a typedef declaration,
the external field table remains required.

### 1.4. Shared value functions

**Conditional.** Declare argument name, direction, and type. The description repeats
`Input` because the exercised extraction dialect removes `[in]` from the tag.

```systemverilog
  /** ==========================================================================
   *                     P U B L I C - F U N C T I O N S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Decide whether a byte count belongs to the supported domain.
   *
   *  @param[in]  length_bytes Input: byte count encoded in 16 bits.
   *
   *  @return     Predicate value for TODO_DOC_ACCEPTED_DOMAIN.
   *
   *  @pre        TODO_DOC_POLICY_FOR_UNKNOWN_INPUT_BITS.
   *  @post       The result describes the input; no shared state is modified.
   *
   *  @par Timing
   *              no simulation time is consumed.
   *
   *  @par Side effects
   *              none.
   *
   *  @par Representation
   *              TODO_DOC_ZERO_AND_MAXIMUM_BOUNDARIES.
   * ======================================================================== */
  function automatic logic is_length_valid(input logic [15:0] length_bytes);
    /* TODO_IMPL_LENGTH_PREDICATE */
  endfunction : is_length_valid
```

A combinational function's physical delay depends on its use and target implementation.
Document each distinct return condition before adding `@retval 0` or `@retval 1`;
these tags are omitted from this template until its domain is completed. A `void`
function omits return-value fields and describes its effects.

### 1.5. Closure

**Required.** The closing name matches the declaration. A newline follows the final
editorial marker.

```systemverilog
endpackage : sample_pkg

`default_nettype wire

/* EOF */
```

---

<a id="build-interface"></a>

## 2. Build `sample_if.sv`

The interface contract identifies signals, roles, configuration, and timing rules.
`source` and `sink` are described from the viewpoint of the component using the
modport. This declaration template provides neither endpoint behavior nor CDC logic.

### 2.1. License and identity

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

`default_nettype none

/** ============================================================================
 *  @file       sample_if.sv
 *  @ingroup    TODO_DOC_SUBSYSTEM
 *
 *  @brief      group one ready/valid channel and its payload.
 *
 *  @details    Synthesizable channel declaration.
 *
 *  @par Contract
 *              TODO_DOC_CONTRACT_PATH_AND_REVISION
 *
 *  @par Direct Module Dependencies
 *              sample_pkg.sv
 * ========================================================================== */
```

<!-- REUSE-IgnoreEnd -->

### 2.2. Contract, parameters, and context ports

**Required.** `PayloadT` has a contractual type domain. The adopting flow must provide
and qualify any mechanism used to reject incompatible type choices.

```systemverilog
/** ============================================================================
 *  @brief      One synchronous ready/valid channel.
 *
 *  @tparam     PayloadT Fixed-size packed payload type accepted by both endpoints.
 *
 *  @par Transfer
 *              sampled on the rising edge of clk_i when rst_ni, valid and ready are all asserted.
 *
 *  @par Producer
 *              hold valid and payload stable while an offer is stalled.
 *
 *  @par Consumer
 *              drive ready according to available capacity.
 *
 *  @par Reset
 *              the integration contract defines assertion, release and flushing.
 *
 *  @par During reset
 *              no transaction is accepted while rst_ni is low.
 *
 *  @par Clock domain
 *              both endpoints belong to the same domain; this is not a CDC.
 *
 *  @par Layout
 *              TODO_DOC_EXTERNAL_PACKING_RULES_IF_APPLICABLE.
 * ========================================================================== */
interface sample_if #(
  parameter type PayloadT = sample_pkg::payload_t
) (
  /** @brief Input: shared rising-edge clock. */
  input logic clk_i,
  /** @brief Input: active-low reset qualifier; see the reset contract. */
  input logic rst_ni
);
  timeunit 1ns;
  timeprecision 1ps;
```

Complete the assertion/release policy, required `valid` behavior during reset, and
ownership of each obligation. Endpoint logic implements reset behavior; declaring
`rst_ni` on the interface supplies the shared signal and its contract.

### 2.3. Signals and roles

**Required for a channel interface.** Integration drives clocks and resets;
endpoints consume them.

```systemverilog
  /** ==========================================================================
   *                      C H A N N E L - S I G N A L S
   * ======================================================================== */

  /** @brief Producer-owned offer indicator. */
  logic valid;
  /** @brief Consumer-owned acceptance capability. */
  logic ready;
  /** @brief Producer-owned data, meaningful while valid is asserted. */
  PayloadT payload;

  /** ==========================================================================
   *                      P U B L I C - M O D P O R T S
   * ======================================================================== */

  modport source (
    input clk_i, rst_ni, ready,
    output valid, payload
  );

  modport sink (
    input clk_i, rst_ni, valid, payload,
    output ready
  );

  modport monitor (
    input clk_i, rst_ni, valid, ready, payload
  );
```

| Member | Driver | Consumer | Contract condition |
| --- | --- | --- | --- |
| `clk_i`, `rst_ni` | Integration | Both endpoints and monitors | Shared domain and reset. |
| `valid` | Source | Sink and monitor | Offer persists during a stall; reset behavior is specified. |
| `payload` | Source | Sink and monitor | Every transaction field remains coherent throughout the offer. |
| `ready` | Sink | Source and monitor | Acceptance occurs on the edge sampling `valid && ready`. |

This is maintained contract content. The inventory points to the table when the
extractor does not provide individual entries for internal interface signals and
modports. The interface drawing and this behavioral table have complementary roles.

DV clocking blocks receive their own event, input/output skew, direction, and driver
discipline descriptions. Their use is scoped to the tool/profile that accepts them.

### 2.4. Closure

```systemverilog
endinterface : sample_if

`default_nettype wire

/* EOF */
```

---

<a id="build-module"></a>

## 3. Build `sample_block.sv`

This template demonstrates the order of a stateful block with two interfaces. Its
pending sections make it an unfinished implementation. Matching configurations and
types across both interface instances are integration preconditions to verify.

### 3.1. License and file contract

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

`default_nettype none

/** ============================================================================
 *  @file       sample_block.sv
 *  @ingroup    TODO_DOC_SUBSYSTEM
 *
 *  @brief      TODO_DOC_OBSERVABLE_TRANSFORMATION.
 *
 *  @details    Synthesizable RTL.
 *
 *  @par Contract
 *              TODO_DOC_CONTRACT_PATH_AND_REVISION
 *
 *  @par Direct Module Dependencies
 *              sample_pkg.sv, sample_if.sv
 *
 *  @par Verification
 *              TODO_DOC_TESTPLAN_AND_CHECKER_IDS
 * ========================================================================== */
```

<!-- REUSE-IgnoreEnd -->

### 3.2. Module contract, parameters, and ports

**Required.** Interfaces and scalar ports receive operational descriptions covering
units, validity, and timing guarantees in addition to their declared types.

```systemverilog
/** ============================================================================
 *  @brief      TODO_DOC_OBSERVABLE_TRANSFORMATION.
 *
 *  @pre        TODO_DOC_ENVIRONMENT_OBLIGATIONS.
 *  @post       TODO_DOC_GUARANTEES_UNDER_THOSE_OBLIGATIONS.
 *
 *  @par Configuration
 *              1 <= DepthEntries <= 65535. Depth counts stored transactions.
 *
 *  @par Payload type
 *              in_if and out_if must match PayloadT in layout and semantics.
 *
 *  @par Clock/reset
 *              TODO_DOC_EDGES_ASSERTION_RELEASE_AND_RECOVERY.
 *
 *  @par Transfer
 *              TODO_DOC_INPUT_AND_OUTPUT_ACCEPTANCE_EVENTS.
 *
 *  @par Timing
 *              TODO_DOC_LATENCY_THROUGHPUT_CAPACITY_AND_READY_PATHS.
 *
 *  @par State
 *              TODO_DOC_RESET_FLUSH_RETENTION_AND_EVENT_PRIORITIES.
 *
 *  @par Errors
 *              TODO_DOC_ILLEGAL_INPUT_AND_RESERVED_ENCODING_RESPONSE.
 *
 *  @par Security
 *              TODO_DOC_ASSETS_AND_TRUST_BOUNDARY_IF_APPLICABLE.
 *
 *  @par Evidence
 *              TODO_DOC_VERIFIED_CONFIGURATIONS_AND_RESULT_LOCATION.
 * ========================================================================== */
module sample_block #(
  /** @brief Transaction capacity, in entries. */
  parameter int unsigned DepthEntries = 4,
  /** @brief Fixed-size packed payload. */
  parameter type PayloadT = sample_pkg::payload_t
) (
  /** @brief Input: rising-edge clock for all stored state. */
  input logic clk_i,
  /** @brief Input: active-low reset; policy specified above. */
  input logic rst_ni,
  /** @brief Channel: input transactions; block drives ready. */
  sample_if.sink in_if,
  /** @brief Channel: output transactions; block drives valid/data. */
  sample_if.source out_if
);
  timeunit 1ns;
  timeprecision 1ps;
```

`DepthEntries` counts entries. `PayloadT` does not automatically reconfigure interface
instances created elsewhere. The integrator configures and checks all three
declarations, including field meanings as well as widths. Interface clocks and
resets match the block's declared domain. The plan covers parameter extremes and
rejection of illegal combinations.

### 3.3. Local dependencies, types, constants, and state

**Conditional.** Import only required symbols or use qualified names. The build
specifies compilation order independently of comments.

```systemverilog
  /** ==========================================================================
   *                        P R I V A T E - T Y P E S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Internal control state.
   *
   *  @par Idle
   *              TODO_DOC_IDLE_OBSERVABLE_CONDITION.
   *
   *  @par Active
   *              TODO_DOC_ACTIVE_TRANSITIONS_AND_EXIT_CONDITION.
   *
   *  @par Error
   *              TODO_DOC_RECOVERY_AND_SAFE_OUTPUTS.
   *
   *  @par Encoding 2'b11
   *              TODO_DOC_ILLEGAL_STATE_RESPONSE.
   * ======================================================================== */
  typedef enum logic [1:0] {
    Idle   = 2'b00,
    Active = 2'b01,
    Error  = 2'b10
  } state_t;

  /** ==========================================================================
   *                    P R I V A T E - C O N S T A N T S
   * ======================================================================== */

  // Counts every occupancy value from zero through DepthEntries, inclusive.
  localparam int unsigned CountWidthBits =
      (DepthEntries < 2) ? 1 : $clog2(DepthEntries + 1);

  /** ==========================================================================
   *                        P R I V A T E - S T A T E
   * ======================================================================== */

  state_t state_q, state_d;
  logic [CountWidthBits-1:0] occupancy_entries_q, occupancy_entries_d;
  PayloadT payload_q, payload_d;
```

Storage implementing `DepthEntries` remains to be written; the shown `payload_q` is
only a placeholder for the state organization. The state section explains register
ownership, reset/retention, bounds, and invariants. Routine local combinational wires
need not each be documented as public APIs. Instantiated RAMs and FIFOs have their
own contracts and parameter relationships.

### 3.4. Helper functions and logic

**Conditional for each existing category.** A local function's complete contract
appears at its definition, following SV's declaration rules.

```systemverilog
  /** ==========================================================================
   *                    P R I V A T E - F U N C T I O N S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Identify the internal error state.
   *
   *  @details    No time is consumed and no shared state is modified.
   *
   *  @param[in]  state Input: current control state.
   *
   *  @return     TODO_DOC_PREDICATE_AND_UNKNOWN_VALUE_POLICY.
   * ======================================================================== */
  function automatic logic has_error(input state_t state);
    /* TODO_IMPL_STATE_PREDICATE */
  endfunction : has_error

  /** ==========================================================================
   *                P R I V A T E - C O M B I N A T I O N A L
   * ======================================================================== */

  // Priority: TODO_DOC_FLUSH_ERROR_TRANSFER_AND_STATE_UPDATE_PRIORITY.
  always_comb begin : next_state_logic
    /* TODO_IMPL_DEFAULTS_OUTPUTS_AND_NEXT_STATE */
  end

  /** ==========================================================================
   *                   P R I V A T E - S E Q U E N T I A L
   * ======================================================================== */

  // This template selects asynchronous assertion; confirm the project policy.
  always_ff @(posedge clk_i or negedge rst_ni) begin : state_registers
    if (!rst_ni) begin
      /* TODO_IMPL_RESET_VALUES */
    end else begin
      /* TODO_IMPL_STATE_UPDATES */
    end
  end
```

Complete combinational defaults, enables, invalid-state recovery, and nonblocking
assignments according to the coding standard. Every `generate` branch receives a
name, legal condition, observable difference, and exercised configuration. A bypass
branch describes its combinational paths and zero storage capacity. Instance
connections are named, with documented relationships among parameters and types.

### 3.5. Closure

```systemverilog
endmodule : sample_block

`default_nettype wire

/* EOF */
```

---

<a id="build-checker"></a>

## 4. Build `sample_channel_sva.sv`

This unit is an assertion `module`, which avoids requiring the language's `checker`
construct in every frontend. `_sva` is the example's naming convention; the file and
manifest identify its purpose. Its temporal expression is concrete, while the full
template still contains documentation fields to complete.

### 4.1. License and identity

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

`default_nettype none

/** ============================================================================
 *  @file       sample_channel_sva.sv
 *  @ingroup    TODO_DOC_VERIFICATION_OWNER
 *
 *  @brief      check producer stability on a stalled ready/valid channel.
 *
 *  @details    Simulation/formal checker; excluded from production synthesis.
 *
 *  @par Contract
 *              TODO_DOC_PROTOCOL_REQUIREMENT_ID_AND_REVISION
 *
 *  @par Binding
 *              TODO_DOC_OBSERVED_INSTANCE_AND_SIGNAL_MAPPING
 * ========================================================================== */
```

<!-- REUSE-IgnoreEnd -->

### 4.2. Entity, signals, and properties

```systemverilog
/** ============================================================================
 *  @brief      Observe the producer side of one ready/valid channel.
 *
 *  @par Sampling
 *              rising edge of clk_i; asynchronous disable while rst_ni is low.
 *
 *  @par Obligation
 *              a stalled offer remains valid with a stable payload next cycle.
 *
 *  @par Scope
 *              producer behavior only; no end-to-end conservation proof is claimed.
 *
 *  @par Evidence
 *              TODO_DOC_ENABLED_EXERCISED_AND_FORMAL_STATUS_SEPARATELY.
 * ========================================================================== */
module sample_channel_sva #(
  parameter type PayloadT = sample_pkg::payload_t
) (
  input logic clk_i,
  input logic rst_ni,
  input logic valid_i,
  input logic ready_i,
  input PayloadT payload_i
);
  timeunit 1ns;
  timeprecision 1ps;

  /** ==========================================================================
   *                  P R O T O C O L - P R O P E R T I E S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      A stalled producer holds its offer through the next sample.
   *
   *  @par Sampling
   *              Sample on the rising edge of clk_i. An active reset aborts the
   *              pending obligation.
   *
   *  @par Requirement
   *              TODO_DOC_STALL_STABILITY_REQUIREMENT_ID
   * ======================================================================== */
  ap_hold_when_stalled: assert property (
    @(posedge clk_i) disable iff (!rst_ni)
    valid_i && !ready_i |=> valid_i && $stable(payload_i)
  );

  /** ==========================================================================
   *  @brief      Cover a rising edge that accepts an offered transfer.
   * ======================================================================== */
  cp_transfer: cover property (
    @(posedge clk_i) disable iff (!rst_ni)
    valid_i && ready_i
  );

endmodule : sample_channel_sva

`default_nettype wire

/* EOF */
```

### 4.3. Accompanying checker table

**Required.** Record property, environment, and result separately.

| Field | Required content |
| --- | --- |
| Requirement | ID and revision of the observed behavior. |
| Connection | Instance, `bind` or explicit instantiation, concrete signals and type. |
| Sampling | Clock, edge, reset, `disable iff`, valid-history interval, and X/Z behavior. |
| Obligation | Antecedent, guarantee, temporal window, and owner of each part. |
| Assumptions | Harness list, justification, and effect on the conclusion; the passive checker introduces none implicitly. |
| Exercise | Reached antecedents, covers, relevant scenarios, and vacuity review. |
| Result | Written, parsed, enabled, simulated, or proved, with distinct configuration and logs. |

For a DUT input in a block proof, stability may be an environment obligation
expressed as an assumption in the harness. On a DUT output, it may be a guarantee
to prove. Any change between these roles follows an explicit boundary-contract
change. History using `$past`, fairness, bounds, and reset follows the formal guide.
Counterexample and cover waveforms identify their task and result separately from
Yosys structural diagrams.

---

<a id="build-testbench"></a>

## 5. Build `tb_sample.sv`

The test top owns executed configuration, composition, and completion criteria.
A hardware top has a similar instance/domain organization, while time-based stimulus
and `$finish` belong specifically to the testbench profile.

### 5.1. License and environment contract

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

`default_nettype none

/** ============================================================================
 *  @file       tb_sample.sv
 *  @ingroup    TODO_DOC_VERIFICATION_OWNER
 *
 *  @brief      TODO_DOC_TEST_SCOPE_AND_EXCLUSIONS.
 *
 *  @details    Simulation-only testbench.
 *
 *  @par Direct Module Dependencies
 *              sample_pkg, sample_if, sample_block
 *
 *  @par Test Plan
 *              TODO_DOC_REQUIREMENT_AND_TEST_IDS
 *
 *  @par Completion
 *              TODO_DOC_SCOREBOARD_ASSERTION_TIMEOUT_AND_EXIT_POLICY
 * ========================================================================== */
```

<!-- REUSE-IgnoreEnd -->

### 5.2. Configuration and composition

```systemverilog
/** ============================================================================
 *  @brief      TODO_DOC_TEST_RESPONSIBILITY.
 *
 *  @par Configuration
 *              DepthEntries=4 and PayloadT=sample_pkg::payload_t.
 *
 *  @par Reset
 *              TODO_DOC_INITIAL_AND_MID_TRANSACTION_RESET_SCENARIOS.
 *
 *  @par Randomization
 *              TODO_DOC_SEED_CONSTRAINTS_AND_REPRODUCTION_COMMAND.
 *
 *  @par Completion
 *              TODO_DOC_DRAIN_OBJECTIONS_WATCHDOG_AND_ERROR_POLICY.
 * ========================================================================== */
module tb_sample;
  timeunit 1ns;
  timeprecision 1ps;

  /** ==========================================================================
   *                   T E S T - C O N F I G U R A T I O N
   * ======================================================================== */

  localparam int unsigned DepthEntries = 4;
  localparam time ClockPeriodNs = 10ns;
  typedef sample_pkg::payload_t payload_t;

  logic clk;
  logic rst_n;

  /** ==========================================================================
   *                          C O M P O S I T I O N
   * ======================================================================== */

  sample_if #(.PayloadT(payload_t)) input_bus (
    .clk_i(clk),
    .rst_ni(rst_n)
  );

  sample_if #(.PayloadT(payload_t)) output_bus (
    .clk_i(clk),
    .rst_ni(rst_n)
  );

  sample_block #(
    .DepthEntries(DepthEntries),
    .PayloadT(payload_t)
  ) dut (
    .clk_i(clk),
    .rst_ni(rst_n),
    .in_if(input_bus),
    .out_if(output_bus)
  );

  /** ==========================================================================
   *                       T E S T - E X E C U T I O N
   * ======================================================================== */

  initial begin : run_test
    /* TODO_IMPL_CLOCK_RESET_DRIVERS_MONITORS_CHECKERS_AND_FINISH */
  end

endmodule : tb_sample

`default_nettype wire

/* EOF */
```

`ClockPeriodNs` is a `time` value with an explicit unit literal under `timeunit 1ns`.
Changing the scope's unit requires reviewing numeric values and conversions; the
identifier suffix has no language-level scaling effect. Clock generation, reset,
interface drivers, and test termination are deliberately unfinished in this skeleton,
so no simulation PASS is associated with it.

### 5.3. Execution contract

| Topic | What to record |
| --- | --- |
| Initialization | Configuration order, object creation, virtual-interface binding, and reset release. |
| Drivers and monitors | Signal owner and sampling/driving region or event; clocking-block discipline where used. |
| Scoreboard | Reference model, ordering, reset/cancellation handling, and outstanding transactions. |
| Constraints | Stimulus restrictions, separately identified illegal cases, and unexercised scenarios. |
| Completion | Draining condition, applicable objections, watchdog, and process-level error propagation. |
| Reproduction | Seed, test, parameters, simulator options, filelist, revision, and result location. |

---

<a id="document-dv"></a>

## 6. DV classes, tasks, and includes

### 6.1. Class template in an include owned by a package

This is one valid DV organization: the owning package includes the `.svh` in the
correct scope. The include is not an independent principal compilation unit.
Projects choosing a class-per-`.sv`/package organization document the equivalent
ownership, with one owner for each declaration.

<!-- REUSE-IgnoreStart -->

```systemverilog
/*
 * SPDX-FileCopyrightText: TODO_DOC_YEAR TODO_DOC_RIGHTS_HOLDER
 * SPDX-License-Identifier: TODO_DOC_SPDX_EXPRESSION
 */

/** ============================================================================
 *  @file       sample_driver.svh
 *  @ingroup    sample_dv_pkg
 *
 *  @brief      Drive a ready/valid interface from its owning verification package.
 *
 *  @details    Simulation-only class, included once by its owning package.
 *
 *  @par Contract
 *              TODO_DOC_DRIVER_CONTRACT
 *
 *  @par Direct Module Dependencies
 *              sample_if and sample_pkg::payload_t
 * ========================================================================== */

`ifndef SAMPLE_DV_SAMPLE_DRIVER_SVH_
`define SAMPLE_DV_SAMPLE_DRIVER_SVH_

/** ============================================================================
 *  @brief      Drive one sample channel from a single owning process.
 *
 *  @par Lifecycle
 *              TODO_DOC_CONSTRUCTION_BIND_RESET_RUN_AND_STOP.
 *
 *  @par Concurrency
 *              TODO_DOC_ALLOWED_CALLERS_AND_SERIALIZATION.
 *
 *  @par Ownership
 *              TODO_DOC_INTERFACE_HANDLE_AND_TRANSACTION_COPY_POLICY.
 *
 *  @par Termination
 *              TODO_DOC_PENDING_TRANSFER_AND_TIMEOUT_POLICY.
 * ========================================================================== */
class sample_driver;

  /** ==========================================================================
   *                      P R I V A T E - H A N D L E S
   * ======================================================================== */

  local virtual sample_if #(sample_pkg::payload_t) vif;

  /** ==========================================================================
   *                       P U B L I C - M E T H O D S
   * ======================================================================== */

  /** ==========================================================================
   *  @brief      Bind the driver to one interface instance.
   *
   *  @param[in]  channel Input: non-null interface handle, borrowed for driver life.
   *
   *  @pre        TODO_DOC_VALID_INSTANCE_AND_EXCLUSIVE_DRIVER_REQUIREMENT.
   *  @post       TODO_DOC_BOUND_STATE_WITHOUT_STARTING_BACKGROUND_THREADS.
   * ======================================================================== */
  function new(input virtual sample_if #(sample_pkg::payload_t) channel);
    /* TODO_IMPL_BIND_AND_ARGUMENT_VALIDATION */
  endfunction : new

  /** ==========================================================================
   *  @brief      Offer one payload until acceptance, cancellation or timeout.
   *
   *  @param[in]  payload Input: packed value copied when the task is called.
   *  @param[in]  timeout_cycles Input: limit in clk_i sampling cycles.
   *  @param[out] accepted Output: completion result, defined on every exit path.
   *
   *  @pre        TODO_DOC_RESET_STATE_BINDING_AND_SINGLE_CALLER_REQUIREMENT.
   *  @post       TODO_DOC_DRIVEN_SIGNAL_STATE_ON_SUCCESS_TIMEOUT_AND_RESET.
   *
   *  @par Blocking
   *              TODO_DOC_WAIT_EVENT_BOUND_AND_ZERO_TIMEOUT_SEMANTICS.
   *
   *  @par Concurrency
   *              TODO_DOC_SERIALIZATION_OF_OVERLAPPING_CALLS.
   *
   *  @par Side effects
   *              TODO_DOC_VALID_PAYLOAD_AND_QUEUE_UPDATES.
   *
   *  @par Timing
   *              TODO_DOC_SAMPLING_AND_DRIVING_DISCIPLINE.
   * ======================================================================== */
  task send_packet(
    input sample_pkg::payload_t payload,
    input int unsigned timeout_cycles,
    output bit accepted
  );
    /* TODO_IMPL_TRANSACTION_DRIVER */
  endtask : send_packet

endclass : sample_driver

`endif // SAMPLE_DV_SAMPLE_DRIVER_SVH_

/* EOF */
```

<!-- REUSE-IgnoreEnd -->

The packed `payload` argument is copied by value. A class transaction passed as
`input` instead copies its handle, without cloning the object. `ref` and `const ref`
arguments need the corresponding lifetime and aliasing contracts. `automatic`
specifies per-activation storage lifetime; shared objects/signals require their
own synchronization discipline.

The template uses a full virtual interface to demonstrate binding. A production
driver selects the project's view and clocking discipline, qualifies tool support,
and restricts signal-driving ownership. The class contract records that choice.

### 6.2. UVM classes, transactions, and callbacks

Adopt UVM when the environment requires it. Document the base class, factory and
configuration usage, selected phases, objections, and completion policy, with links
to the library's own reference. Transactions describe random fields, constraints,
units, invariants, copy/clone policy, comparison, printing, and packing as applicable.

An override documents which inherited setup, connections, checks, and termination
work it preserves, with the order required by that base implementation. Configuration
documents required versus optional values, consumption deadlines, and ownership
after build. A RAL page states the predictor and access path, distinguishes model
state from DUT state, and defines reset, side effects, concurrent users, and abort
recovery. These are conditional UVM obligations, not restrictions on portable RTL.

Callbacks and DPI need concrete direction, types, resource ownership, reentrancy,
and execution context. DPI also specifies the language/ABI boundary. Covergroups
record sampling events, bins, exclusions, and requirement relationships. Reported
percentages identify their denominator and configuration.

---

<a id="fields-and-dialect"></a>

## Fields, comments, and extraction dialect

### Contract content and publication form

The chosen format preserves required information even when the tool lacks an exact
Doxygen-C tag equivalent. A field may be published in an extracted comment, maintained
table, or both, with its authority identified and repeated content synchronized.

| Information | Obligation | Adopted form and meaning |
| --- | --- | --- |
| Entity summary | Required | `@brief`; one concrete responsibility. |
| Details | Conditional | `@details`; limits, relationships, and behavior beyond the summary. |
| File identity | Required | Administrative block and linked page, independently of unqualified `@file` extraction. |
| Owner and groups | Required for organization | Sphinx IP/subsystem index and qualified names; qualify any grouping tags used. |
| Dependencies and consumers | Conditional | Direct dependencies and the purpose of each relationship, with resolved links. |
| Provided/consumed interfaces | Conditional | Ports, modports, protocol, contract side, and configuration. |
| Elaboration parameters | Required when present | Declaration comment and table of type, unit, default, domain, and effect. |
| Type parameters | Required when present | Qualified `@tparam` use and table of representation, required operations, and compatibility. |
| Ports | Required | Extracted declaration plus direction, domain, unit, validity, and effect. |
| Fields and enum values | Required when contractual | Item descriptions and invariants, with table completeness checked even when the typedef is extracted. |
| Subroutine arguments | Required | Exact-name `@param`; retain Input/Output/Inout/Ref in text when the tag loses direction. |
| Return value | Conditional | `@return` for a value-returning function; value, domain, signedness, error, and unknown-value policy. |
| Distinct outcomes | Conditional | `@retval` for each contractual outcome, explaining its condition. |
| Preconditions | Conditional on obligations | `@pre`; data validity, reset, capacity, clock, handle, and concurrency. |
| Guarantees | Conditional on behavior | `@post`; outputs/state under the preconditions, including error and cancellation. |
| Invariants | Conditional | `@par Invariants` and linked properties, with execution evidence recorded separately. |
| Observation/restriction | Conditional | `@note`/`@warning` for a specific condition and consequence. |
| Related entity | Optional unless normative | `@see` for assistance; required links use typed roles or checked editorial anchors. |
| Additional version/date/author | Optional by profile | Maintained header metadata with an owner and a clear meaning for each date. |
| Dependency/call graphs | Optional | Identified generator, scope, and limits; qualify any `@showrefs`/`@showrefby` support. |
| End of file | Required in the template | Matching syntactic closure, editorial marker, and final newline; include guards only where applicable. |

### Operational paragraphs adapted from the C guide's intent

These headings are **optional when applicable**. Information necessary for correct
use remains required, even when organized differently. An RTL contract may use a
more appropriate hardware term for the same obligation.

| Heading or intent | In RTL | In DV/functions/tasks |
| --- | --- | --- |
| Ownership | Signal drivers, state ownership, and reset/flush responsibility. | Borrowed/retained handles, clone/copy, queues, and process ownership. |
| Reentrancy | Simultaneous operations, capacity, acceptance, and pending state. | Reentry, callbacks, and overlapping calls where present. |
| Thread Safety / Concurrency | Clock domains, arbitration, and concurrent resource access. | SV processes, synchronization, semaphores, mailboxes, TLM, and shared objects. |
| Blocking | Backpressure and progress/latency conditions. | Wait events, timeout, interruption, and task completion. |
| Side Effects | State updates, transaction consumption, CSR effects, interrupts, and errors. | Changes to objects, signals, test files, or spawned processes. |
| Complexity / Cost | Measured target resources/paths and structural formulae with assumptions. | Algorithm/storage cost, distinguished from simulated time. |
| Startup | Power/reset sequencing and the beginning of validity. | Construction, configuration, binding, and process startup. |
| Failure Recovery | Error/invalid-state response, flush, recovery, and signaling. | Post-timeout/abort state, draining, and remaining resources/processes. |
| Shutdown | Quiescence, retention, and power-down where implemented. | Test completion, objections, pending queues, and resource closure. |

Each term retains its domain-specific meaning. Packed data does not acquire heap
ownership by analogy with C; CDC uses its own hardware protocol and implementation
contract. Area, power, and frequency claims identify measurements and target conditions.

### Exercised comment profile

The demonstration uses `sphinx-systemverilog==0.6.2`, `sv_doc_style = "doxygen"`, and
`pyslang==12.2.0`. The [dialect manual](https://fvutils.github.io/sphinx-systemverilog/usage/doxygen-style.html)
describes a command subset. The package's test qualifies only the entities and
combinations exercised by its fixtures; additional features require review.

| Form | Treatment in this profile |
| --- | --- |
| `/** ... */` next to the entity | Principal contract form in these templates. |
| Leading `/** @brief ... */` on ports and parameters | The completed stage publishes the parameter and all eight port descriptions with their declarations. |
| `@brief`, `@param`, `@return` | Used by the executed example and checked in output. |
| `@details`, `@tparam`, `@retval`, `@pre`, `@post`, `@note`, `@warning` | Documented by the extractor; the project's fixture exercises the tags its profile adopts. |
| `@param[in]` / `[out]` | Direction is removed during conversion in the inspected dialect; retain it in prose/signature/table. |
| `@file`, C entity tags, groups, `@par`, `@invariant`, Doxygen graphs | Use explicit text/pages or qualify a specific extension/filter instead of assuming equivalence. |
| Trailing `/**< ... */` | In the stage example this spelling left the final port and parameter descriptions out of the generated reference. Use the leading form shown above. |
| `@copydoc` / repeated contracts | Use a supported, checked mechanism that preserves the contract authority. |

For `extern` methods defined outside the class, the declaration owns the caller's
contract. Any repeated definition-side contract stays synchronized and is checked
for duplicate rendering. A single-source generation mechanism requires qualification.
Implementation comments may explain decisions without changing public preconditions.

### Required references

Use inventory names and typed roles in RST or MyST pages. These RST examples are valid
when the corresponding entities are included in the build:

```rst
:sv:mod:`elastic_pipeline`
:sv:interface:`stream_if`
:sv:package:`stream_pkg`
:sv:type:`stream_pkg::payload_t`
:sv:port:`elastic_pipeline::in_valid_i`
:sv:param:`elastic_pipeline::Stages`
```

Use `sv:func`, `sv:task`, and `sv:class` for their corresponding categories and actual
qualified names. A modport or SVA object not extracted as an entity receives an
editorial section with a checked Sphinx label and `ref` link. Class-property extraction
and temporal SVA-property extraction are separate capabilities.

Required links in the exercised profile appear in Sphinx pages and have their rendered
destinations checked. Qualify inferred references, generic roles, and RST markup
inside converted comments before using them for a mandatory link. The failure analysis
for silent extraction omissions belongs to the [pitfall catalogue](sv-common-pitfalls.md).

---

<a id="external-contract"></a>

## Fill-in contract template

Bracketed values are fields to complete. “Not applicable” needs a reason; “not run”
is an evidence status, rather than a justification for exemption.

```text
Unit: [name and kind: module/package/interface/checker]
Purpose: [offered behavior and boundary]
Revision: [specification, commit, target, language profile]
Dependencies: [packages, IP, tools, and macros]
Clocks: [edge, domain, relationships, and clock enable]
Reset: [polarity, assertion/release, state, and outstanding work]
Acceptance: [exact event, qualifiers, and signal ownership]
Flow: [latency, capacity, throughput, stalls, order, and cancellation]
Errors: [illegal inputs, diagnostics, safe outputs, and recovery]
Security: [assets, permissions, retention, and model limits]
Evidence: [configurations, tests/properties, status, and gaps]
```

| Parameter or type | Unit/scale | Default | Domain and relationships | Effect | Verified configurations |
| --- | --- | --- | --- | --- | --- |
| `[name]` | `[bits/bytes/cycles/etc.; factor or not applicable]` | `[value]` | `[bounds]` | `[structure/timing]` | `[result or not run]` |

| Port/field | Direction and domain | Representation type/width | Value unit/scale | Validity and effect |
| --- | --- | --- | --- | --- |
| `[name]` | `[role/clock]` | `[type/W/F]` | `[bytes/cycles/etc.; factor or not applicable]` | `[sampling and consequence]` |

| Requirement | Implementation | Checker/test | Configuration | Result and artifact |
| --- | --- | --- | --- | --- |
| `[ID]` | `[unit]` | `[ID]` | `[parameters]` | `[status, revision, evidence]` |

### Completed RTL module

This one-entry stage illustrates the file header, declaration contract and private sections
in a complete implementation. A consumer can use the contract to predict what happens when
one transfer leaves on the same edge that another arrives.

```systemverilog
/*
 * SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
 * SPDX-License-Identifier: MIT
 */

`default_nettype none

/** ============================================================================
 *  @file       stream_stage.sv
 *  @ingroup    stream
 *
 *  @brief      Implement a single-clock, one-entry ready/valid stage.
 * ========================================================================== */

/** ============================================================================
 *  @brief      Hold one payload until the downstream consumer accepts it.
 *
 *  @par Configuration
 *              WidthBits is the payload width in bits and must be positive.
 *
 *  @par Clock and Reset
 *              Both endpoints sample on the rising edge of clk_i. The integration
 *              logic supplies a synchronous active-low reset. A reset edge drops
 *              the pending item. Payload bits have meaning only while valid.
 *
 *  @par Transfer
 *              With reset released, each endpoint transfers on valid and ready.
 *              A stall holds the outgoing payload. An accepted output can be
 *              replaced by an accepted input on the same edge.
 *
 *  @par Timing
 *              Earliest output transfer is one edge after input acceptance.
 *              Downstream ready has a combinational path to upstream ready.
 * ========================================================================== */
module stream_stage #(
  /** @brief Number of bits carried by each transfer. */
  parameter int unsigned WidthBits = 8
) (
  /** @brief Rising-edge clock shared by both endpoints. */
  input  logic                 clk_i,
  /** @brief Active-low reset, sampled on clk_i. */
  input  logic                 rst_ni,
  /** @brief Producer offers the current input word. */
  input  logic                 in_valid_i,
  /** @brief The stage can accept the offered word. */
  output logic                 in_ready_o,
  /** @brief Input payload, meaningful while in_valid_i. */
  input  logic [WidthBits-1:0] in_data_i,
  /** @brief The stage offers a stored word. */
  output logic                 out_valid_o,
  /** @brief The consumer can accept the offered word. */
  input  logic                 out_ready_i,
  /** @brief Output payload held stable during a stall. */
  output logic [WidthBits-1:0] out_data_o
);
  timeunit 1ns;
  timeprecision 1ps;

  /** ==========================================================================
   *                         P R I V A T E - S T A T E
   * ======================================================================== */

  logic                 valid_q;
  logic [WidthBits-1:0] data_q;

  /** ==========================================================================
   *                   C H A N N E L - H A N D S H A K E
   * ======================================================================== */

  assign in_ready_o  = rst_ni && (!valid_q || out_ready_i);
  assign out_valid_o = rst_ni && valid_q;
  assign out_data_o  = data_q;

  always_ff @(posedge clk_i) begin : store_transfer
    if (!rst_ni) begin
      valid_q <= 1'b0;
    end else if (in_ready_o) begin
      valid_q <= in_valid_i;
      if (in_valid_i) begin
        data_q <= in_data_i;
      end
    end
  end
endmodule : stream_stage

`default_nettype wire

/* EOF */
```

---

<a id="annotated-example-the-delivered-pipeline-and-memory"></a>

## Annotated pipeline and memory example

The root `examples/` directory contains complete implementations and tests. The paths
below identify those sources; this section documents their contracts without copying
the RTL into a second authority.

| Unit | Information the documentation must preserve |
| --- | --- |
| `examples/rtl/stream_pkg.sv` | `payload_t` contains `data[31:0]`, `tag[3:0]`, `last`, and `error`: 38 bits transferred together. `valid` and `ready` belong to the channel. |
| `examples/rtl/stream_if.sv` | `source` drives `valid/payload`; `sink` drives `ready`; `monitor` observes. The demonstrated type-parameter profile requires a fixed-size packed representation. |
| `examples/rtl/elastic_pipeline.sv` | Single-domain core. Acceptance is sampled at the rising edge with `valid && ready`; the producer retains a stalled transaction. |
| `examples/rtl/stream_pipeline.sv` | Interface adapter; endpoints share clock, reset, and the same type contract. The core uses the input domain. |
| `examples/dv/stream_checker.sv` | Passive producer-obligation checker. `ap_hold_when_stalled` checks persistence; end-to-end conservation is a separate obligation. |

For `Stages=3`, capacity is three transactions. With available input and no stalls,
sustained throughput is one transfer per cycle, and sampled input-to-output transfer
latency is three cycles. Under backpressure, the maximum completion time depends on
the consumer. The `ready` path remains combinational across the stages and therefore
belongs to timing integration review.

With `Stages=0`, the block is a bypass with no transaction storage. In every variant,
active-low reset masks boundary handshakes; stateful variants discard pending
transactions. Integration synchronizes reset release and specifies protocol recovery.
The example's scope excludes CDC bridging and complete secret-zeroization mechanisms.

In `examples/rtl/sync_memory.sv`, `memory_if` owns the widths. The declared domain is
`1 <= AddrWidth <= 12` and `1 <= DataWidth <= 64`; the executed configuration is 4/32.
A sampled read provides its result and `rd_valid` after that edge for the following
cycle. A same-address simultaneous read/write returns the old value in this model.
Reset clears output state and retains the array; every address must have been written
before its first read. A physical macro must preserve this contract.

Executed results are recorded in the release validation report, distinguishing
elaboration, lint, and simulation from formal proof and physical analysis. Traceability
points to that report and retains the stated configuration limits.

---

<a id="documentation-flow"></a>

## Reference, diagram, and publication flow

### 1. Flow architecture

This guide recommends **Sphinx + MyST + sphinx-systemverilog**, with an explicit
**SV frontend + Yosys + netlistsvg** stage for logic diagrams. Documentation and
elaboration tools have separate responsibilities and share the release's identified
configuration.

| Path | Inputs | Transformation | Product and question answered |
| --- | --- | --- | --- |
| Code reference | SV, comments, filelist, includes, and defines | `pyslang` and `sphinx-systemverilog` | Declarations and local contracts: which entities, types, parameters, and ports exist? |
| Integration contract | Markdown/RST, tables, requirements, and examples | MyST/Sphinx | Obligations and guarantees: how is the block integrated, configured, and verified? |
| Logic schematic | Synthesizable RTL, top, parameters, and frontend profile | `read_slang` → Yosys `prep` → JSON → netlistsvg | One elaborated configuration: which connections, registers, and operators exist at this stage? |
| Evidence | Actual lint, simulation, formal, or implementation results | Controlled report import | What was executed and established, under which configuration? |

`sphinx-systemverilog` supplies the source reference; Yosys prepares the netlist;
netlistsvg renders that netlist; Sphinx publishes these products with their source,
caption, and checkable references. Properties require their own verification flow.
This separation supports renderer changes while preserving the IP contract and
makes configuration relationships explicit.

<a id="2-complete-accompanying-example"></a>

### 2. Example documentation build

The following paths belong to the reference documentation build for a register with optional parity.
To reproduce it, supply the listed sources, configuration, tools and locks in a separate workspace. The package and
register are independent of the `sample_*` templates and of the pipeline and memory examples.

| Example path | Responsibility |
| --- | --- |

| `rtl/doc_types_pkg.sv` | Ten-bit packed payload and parity function. |
| `rtl/doc_register.sv` | Enable-controlled register with synchronous reset and `CheckParity` parameter. |
| `files.f` | Explicit package-before-module compilation order. |
| `design.json` | Top, parameter, defines, includes, frontend, and diagram stage. |
| `requirements.txt`, `requirements-docs.lock` | Direct documentation dependencies and locked transitive versions. |
| `requirements-diagram.txt`, `package-lock.json` | Yosys environment and renderer npm dependency tree. |
| `docs/conf.py`, `docs/api.md` | Extraction and Sphinx/MyST configuration. |
| `docs/contract.md` | Maintained contract and port/field tables. |
| `tools/export_diagram.py` | RTLIL, JSON, SVG, and manifest generation. |
| `tools/check_diagram.py` | Verification of hashes relevant to the example. |
| `expected-symbols.json`, `tools/check_inventory.py` | Expected inventory and editorial-anchor supplements. |
| `docs/_static/generated/` | Published SVG and manifest. |
| `logs/`, `VALIDATION.md` | Preserved logs and execution scope. |

The following versions were exercised. Their use here does not make them mandatory
for unrelated projects.

| Component | Observed/pinned version |
| --- | --- |
| Python | 3.12 in the recorded environment |
| Sphinx | 9.1.1 |
| MyST parser | 5.2.0 |
| sphinx-systemverilog | 0.6.2 |
| Extractor pyslang | 12.2.0 |
| YoWASP Yosys | Package `0.71.0.0.post1285`; Yosys `0.71`, git `b4c586fd3` |
| Embedded frontend | `sv-elab` revision `2cfcfbe388b1d8b32e4d31da3449db5bf747c00c`; Slang `12.1.0+42710c788` |
| netlistsvg | 1.0.2 |
| Node / npm | 24.22.3 / 11.19.1 |

The embedded Slang frontend and the extractor's `pyslang` package have distinct
versions and integrations. Each path is qualified separately. Locks capture the
recorded execution; upgrades require review and repetition of the cases exercising
affected features.

### 3. Freeze inputs and configuration

The example identifies its represented configuration as follows:

```json
{
  "top": "doc_register",
  "filelist": "files.f",
  "defines": {},
  "include_dirs": [],
  "parameters": {"CheckParity": "1"},
  "frontend": "read_slang",
  "standard": "1800-2017",
  "stage": "prep -top doc_register -flatten; coarse RTLIL, no technology mapping",
  "flatten": true
}
```

Its `files.f` contains ordered relative paths:

```text
rtl/doc_types_pkg.sv
rtl/doc_register.sv
```

Larger projects also record libraries, compilation units, type parameters, memory
initialization files, wrappers, and tool-injected definitions. The example's
filelist readers implement this small format, rather than the full response-file
grammar of arbitrary simulators.

The extracted reference shows the source default `CheckParity=1`, and the frontend
receives that same value explicitly. The exercised `sphinx-systemverilog 0.6.2`
profile has no `sv_parameter_overrides` setting. `sv_structure_tops` selects structural
tops; an alternate elaborated parameter configuration needs a qualified representation
and a label distinguishing it from the generic declaration.

### 4. Prepare the environment and reproduce

Once the example files and tools are present, run from the parent of `examples/documentation`.

```bash
cd examples/documentation
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements-docs.lock -r requirements-diagram.txt
npm ci --ignore-scripts --no-audit --no-fund

python tools/export_diagram.py
python tools/check_diagram.py
sphinx-build -E -b html -n -W --keep-going docs build/html
python tools/check_inventory.py build/html
```

Installation requires access to the corresponding distributions. A routine documentation
build can use the accompanying SVG and validate its hashes without installing the
netlist frontend. Install the documentation lock and run `make docs` for that path.
After changing a relevant input, run `make diagram`, inspect its output, then run
`make docs`.

HTML is written to `build/html/index.html`. Diagram generation writes script, logs,
RTLIL, and JSON under `build/diagram/`, then publishes SVG/manifest under
`docs/_static/generated/`. The package excludes virtual environments, `node_modules`,
and the full generated site. YoWASP's initial runtime startup time is a build cost,
independent of circuit execution time.

### 5. Configure documentation extraction

Create `docs/conf.py` in the example workspace. Its key settings use explicit inputs and shared configuration.

```python
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DESIGN = json.loads((ROOT / "design.json").read_text(encoding="utf-8"))

extensions = ["myst_parser", "sphinx_systemverilog"]
source_suffix = {".md": "markdown"}
sv_doc_style = "doxygen"
sv_viewcode = True
sv_build_units = [
    str(ROOT / line.strip())
    for line in (ROOT / DESIGN["filelist"]).read_text(encoding="utf-8").splitlines()
    if line.strip() and not line.lstrip().startswith("#")
]
sv_include_dirs = [str(ROOT / path) for path in DESIGN["include_dirs"]]
sv_defines = DESIGN["defines"]
sv_structure_tops = [DESIGN["top"]]
```

The fixture retains one narrow waiver, `DOC-WVR-001`: the extension attempts to
resolve the keyword `typedef` as an SV object. `conf.py` contains only
`nitpick_ignore = [("sv:obj", "typedef")]`, with a recorded rationale. Actual missing
symbols remain subject to failure; the example's negative reference check confirms
that behavior for its selected case.

RST pages can use the automatic directives directly:

```rst
.. autosvpackage:: doc_types_pkg
   :members:
   :undoc-members:

.. autosvmodule:: doc_register
   :members:
   :undoc-members:
```

For MyST, the tested version combination places those directives inside `eval-rst`,
as used in `docs/api.md`:

````markdown
```{eval-rst}
.. autosvpackage:: doc_types_pkg
   :members:
   :undoc-members:
```

```{eval-rst}
.. autosvmodule:: doc_register
   :members:
   :undoc-members:
```
````

Use this qualified form with the expected-symbol inventory. The corresponding
failure case is documented in [common pitfalls](sv-common-pitfalls.md#documentation-extraction-failure), keeping the
procedure here focused on the accepted configuration.

`members` selects entity members; `undoc-members` may include members lacking
comments. The expected inventory establishes which language entities must appear.
Required integration entities use mandatory directives and checked destinations.

### 6. Complete entities the extractor does not publish

The example publication requires eleven named SV objects and three editorial
anchors. The expected inventory (`examples/documentation/expected-symbols.json`)
is compared with `objects.inv` and HTML by the
inventory checker (`examples/documentation/tools/check_inventory.py`).
The checker verifies this selected set rather than discovering every public API in
an arbitrary repository.

The payload-field table remains editorial. In a separate `stream_if` probe, the
extractor published the interface, parameter, and context ports, but provided no
individual API entries for `valid`, `ready`, `payload`, or modports. This is an
observed limit of that configuration; other versions require their own assessment.

For every integration entity, record qualified name, category, source, configuration,
and documentation destination. Maintained sections supplement extraction where needed,
with their source relationship checked and editorial origin labeled. Review field
meanings and values as well as inventory counts.

### 7. Elaborate RTL for the diagram

The example exporter produces this sequence for its concrete configuration:

```text
slang_version
read_slang -j 1 --std 1800-2017 --no-synthesis-define --top doc_register -G CheckParity=1 -f files.f
prep -top doc_register -flatten
write_rtlil build/diagram/doc_register.il
write_json build/diagram/doc_register.json
```

The exporter runs Yosys with the script and preserves its log. `read_slang` is the
SystemVerilog frontend, and `-G` sets the elaborated parameter. In the exercised
YoWASP distribution, `-j 1` selects a single thread compatible with the runtime.
Check command syntax and frontend availability against the selected distribution's
help and a known compatibility case.

`--no-synthesis-define` is a choice **for this fixture**, keeping its defines aligned
with documentation extraction. Other projects follow their actual synthesis profile.
Record deliberate RTL/DV/formal/diagram differences because defines may select
assertions, macros, memory models, or different implementations.

The [Yosys manual](https://yosyshq.readthedocs.io/projects/yosys/en/stable/using_yosys/synthesis/synth.html)
describes `prep` as generic coarse-grain synthesis. Here it converts processes and
prepares/optimizes structure while retaining generic operators. `-flatten` expands
the selected hierarchy. A subsequent target-specific mapping flow would select
library cells, LUTs, or other physical resources.

The native `read_verilog -sv` frontend may cover a project's selected subset.
Interfaces, packages, type parameters, and verification constructs need feature-specific
qualification. An SV-to-Verilog conversion alternative records translator, version,
supported constructs, and source correspondence. This synthesis path uses synthesizable
RTL; testbenches, UVM, and randomization constraints belong to separate inputs/profiles.

### 8. Generate, include, and interpret the SVG

After elaboration, render the exported netlist:

```bash
node_modules/.bin/netlistsvg build/diagram/doc_register.json -o docs/_static/generated/doc_register.svg
```

netlistsvg reads the JSON structure and writes
SVG. The exporter checks the output format and records versions, parameters, inputs,
and hashes. Visual inspection then checks readability, names, flow direction, and
abstractions.

The example netlist for `doc_register` with `CheckParity=1` contains seven cells after `prep -flatten`.
Three `$dff` banks hold ten state bits. Two muxes, one `$reduce_xor` and one `$xor` implement the combinational
logic. The manifest records the sources, configuration and tool versions. A caption should identify this
generic synthesis stage. Technology mapping and functional verification require their own results.

A MyST page can include the generated SVG as an external resource with this caption.

````markdown
```{figure} _static/generated/doc_register.svg
:alt: Register netlist with storage, muxes, and parity logic.

doc_register, CheckParity=1; generic operators after prep -flatten.
```
````

| View | Information conveyed | Required accompanying context |
| --- | --- | --- |
| Editorial architecture | Block responsibilities, domains, and protocol. | Drawing authority and relation to RTL, including design-intent status where applicable. |
| Port symbol | Boundary, names, and groupings. | Signal contract; internal logic is outside this view. |
| Instance hierarchy | Composition and parent/child relationships. | Parameters and hierarchy cut points. |
| Netlist after `prep` | Registers, muxes, operators, and connections for a configuration. | Frontend, passes, optimization, blackboxes, and memory state. |
| Mapped netlist | Cells/resources selected for a target. | Library/device, scripts, constraints, and revision. |
| Illustrative waveform | Intended event sequence. | Explicit illustration label. |
| Simulation/formal trace | An execution, counterexample, or cover path. | Configuration, task, result, assumptions, and file origin. |

To show particular gates or LUTs, intentionally generate the appropriate mapped
stage and use a compatible renderer. Placement, routing, parasitics, and STA remain
separate implementation analyses. Explain expected logic removed by constants or
optimization through the source and transformation record.

Partition large projects by block and provide navigation links. Retain hierarchical
views and identified cut points when they communicate integration more clearly than
a fully expanded design.

### 9. Alternative using `sphinxcontrib-hdl-diagrams`

The extension invokes synthesis and drawing tools from Sphinx. A mixed VHDL/Verilog example can use a
conversion step before drawing. Check which frontend accepts each source language.

The implementation examined accepted `.v`, `.il` and `.py` inputs. Its `yosys_script` hook ran after
`prep` and module selection. For SystemVerilog input, run a qualified frontend before that stage.

An explicit integration uses RTLIL exported before the documentation build:

```rst
.. hdl-diagram:: generated/doc_register.il
   :type: netlistsvg
   :module: doc_register
```

Place the `.il` at the stated path and install/configure the extension and its tools.
The inspected implementation selects system Yosys with
`hdl_diagram_yosys = "system"`; confirm the setting in the pinned version. The directive
may execute additional passes, so record the full sequence and inspect the resulting
figure.

The recorded build used an external SVG. The alternative `.il` integration still requires its own build test.
The exercised route is SV → `read_slang` → Yosys → JSON → netlistsvg → external SVG →
Sphinx. The external resource path is sufficient to publish the generated figure.

### 10. Figure freshness, caching, and traceability

The example manifest includes configuration, hashes for both sources, filelist,
configuration and exporter, frontend/runtime/renderer versions, the Yosys script,
rendering command, cell types, and product hashes. The checker compares delivered
inputs and SVG to detect stale artifacts within this fixture's dependency boundary.

Projects with transitive includes, libraries, initialization files, skins, or further
scripts extend that boundary. Cache keys account for all result-affecting inputs and
versions. Prefer a clean release rebuild with explicit input identity checks.

Hashes identify bytes. Layout, SVG IDs, or metadata may change without changing logic.
Review therefore compares inputs/configuration and, where necessary, netlist structure,
names, and resources. Functional equivalence has its own analysis and evidence.

### 11. Publish the six guides and IP documentation

For the directory layout shown below, a Sphinx root index can include all six Markdown guides.

```rst
.. toctree::
   :maxdepth: 2
   :caption: SystemVerilog Standards

   core/system-verilog/sv-code-standard
   core/system-verilog/sv-common-pitfalls
   core/system-verilog/sv-documentation
   core/system-verilog/sv-module-architecture
   core/system-verilog/sv-compliance
   core/system-verilog/test/sv-tests-formal
```

Add IP pages for contracts, reference material, figures, and evidence. Check relative
links, labels, embedded HTML, and Markdown extensions in the destination Sphinx build.
Use explicit Sphinx labels or configured anchor conversion where HTML anchors do not
become Sphinx references. The recorded validation covered four example pages;
an integrated Sphinx build of all six guides remains a separate activity.

HTML is the qualified output here. PDF requires its builder, dependencies, any SVG
conversion, and inspection of pagination/captions. A PDF rendering profile needs its
own figure-legibility checks. Markdown remains readable on GitHub while Sphinx
publication has its own link, inventory, and rendering gates.

---

<a id="documentation-acceptance"></a>

## Acceptance criteria and evidence

### Before generation

1. Complete product templates and remove inapplicable categories. Literal pending
   markers remain only in pages teaching the template itself.
2. Check names, directions, arguments, enum values, fields, types, defaults, and
   units against actual declarations. Separate value units from representation width.
3. Check preconditions, guarantees, errors, reset, flush, concurrency, and progress
   against the contract and verification plan.
4. Identify owners and consumers of shared declarations. Check imports, includes,
   applicable guards, and compilation order.
5. Freeze documentation, diagram, and verification configurations. State differences,
   unexecuted variants, and abstractions.
6. Check headers, applicable banners, comment attachment, named closure, and final
   newline against the SV profile.

Use operational headings that correspond to actual IP obligations. Public-type,
unit, reset, or timing changes require compatibility review even when port names
remain unchanged.

### Flow gates

| Gate | Acceptance condition | Evidence |
| --- | --- | --- |
| Content | Required contracts complete, pending work declared, authority identified. | Review and requirement links. |
| HDL input | Completed fixture accepted by the relevant profile. | Filelist, versions, parameters, and diagnostics. |
| Extraction | Every required entity extracted or covered by a checked editorial supplement. | Expected inventory, `objects.inv`, anchors, and field inspection. |
| References | Normative links resolve to the correct entity/category. | Nitpicky build, checkers, and missing-reference negative control. |
| Netlist | Correct top/configuration, successful frontend, known transformations. | Script, log, RTLIL/JSON, and manifest. |
| Figure | Valid, readable, current SVG with a stage-specific caption. | Hashes, inspection, and file provenance. |
| Rendering | Correct pages/resources; warnings resolved or narrowly waived. | Sphinx log and published-content review. |
| Delivery | Sufficient inputs/results, versions, and separate statuses. | Package/revision, manifest, residual risks, and execution record. |

To reproduce the publication checks for a design, first elaborate the file list and parameters used for
the diagram. Regenerate the SVG and its manifest and verify the input hashes. Build the documentation and
compare its inventory with the expected entities. Supply the paths from the design under review.

```bash
set -e
sphinx-build -E -b html -n -W --keep-going "${DOC_SOURCE:?set the source directory}" "${HTML_BUILD:?set the output}"
python3 "${INVENTORY_CHECKER:?set the inventory checker path}" "$HTML_BUILD"
```

For changes to these Markdown guides, run `lua scripts/check/guides.lua` and `lua scripts/check/links.lua --offline`.
The Sphinx commands above apply to a publication build with the documentation extension installed.

In the Sphinx command, `-E` rebuilds the environment, `-n` enables strict reference
checking, and `-W` makes warnings a failure. `--keep-going` remains explicit for
clarity and compatibility; the tested recent versions already continue to gather
warning diagnostics. A project may add `-w` to archive diagnostics, while preserving
the actual exit code.

External-link availability is tracked separately from mandatory local references.
Record temporary outages or network restrictions without disabling the entire gate.
Unavailable build dependencies are environment failures with their own status.

### Inspect published material

Inspect the file page, principal entity, types, functions, and integration interface.
Check banner attachment, type/alias destinations, trailing-comment preservation, and
duplicate content. The source contract remains readable without generated HTML.

In the figure, check ports, widths, top, parameters, controls, reset, state, and cut
points. A struct field may appear as a vector range; its representation table explains
the mapping. Review captions and blackbox disclosure after changing optimization,
flattening, or frontend.

Property records distinguish parsing, enabled evaluation, antecedent exercise,
coverage, bounded analysis, and unbounded proof. SymbiYosys tasks, engines,
assumptions, depth, results, and counterexamples remain governed by
[sv-tests-formal.md](test/sv-tests-formal.md).

### Recorded register documentation checks

| Activity | Recorded result | Limit |
| --- | --- | --- |
| Two example sources | Parsing, types, and elaboration with pyslang, without diagnostics. | Those sources and the example configuration. |
| Example extraction/publication | Four pages, eleven SV objects, and three editorial anchors checked. | This profile; no claim of an integrated six-guide site build. |
| Nonexistent required reference | Negative control detected; the build failed as required. | Detection of that reference category. |
| Artificial missing-required-object expectation | Negative control detected by the inventory checker. | A nonexistent name added only to a temporary inventory. |
| Figure elaboration/generic synthesis | `read_slang`, `prep`, RTLIL, and JSON executed. | `doc_register`, `CheckParity=1`, without target mapping. |
| Figure rendering | Actual SVG, manifest, and hashes checked. | Layout and structure of the prepared configuration. |
| `sphinxcontrib-hdl-diagrams` alternative over `.il` | NOT_RUN. | Recipe and implementation inspected; integration not executed. |
| Example functional simulation/formal proof | NOT_RUN. | Separate activities from publication and diagram generation. |
| `sample_*` templates | Editorial templates. | Pending fields/bodies; no validated-implementation claim. |

A publication record should identify the build commands, waivers, inventory and negative controls.
The recorded diagram run establishes the generic netlist shape. Record SBY proof, cover, pipeline simulation
and memory tests separately when those activities run.

---

<a id="documentation-references"></a>

## References and adaptation decisions

Primary references were consulted on 4 December 2026. Actually executed versions are
pinned in the example and manifest. `latest`, `stable`, and branch URLs may change;
upgrades require renewed qualification of affected features.

| Source | Use in this adaptation |
| --- | --- |
| [C Documentation Standard, identified snapshot](../c/c-documentation.md) | File construction, applicability, entity contracts, and publication inspection adapted to SV. |
| lowRISC Verilog Coding Style | RTL organization, naming, and useful comments under the coding guide's adaptation decisions. |
| lowRISC DV Coding Style | Verification-infrastructure organization and responsibility. |
| [Google Verilog Style Guide](https://google.github.io/styleguide/verilogguide.html) | Headers, parameters, dependencies, and generated-code clarity. |
| [Sphinx: Markdown](https://www.sphinx-doc.org/en/master/usage/markdown.html) and [sphinx-build](https://www.sphinx-doc.org/en/master/man/sphinx-build.html) | MyST integration, builds, references, and diagnostic handling. |
| [sphinx-systemverilog on PyPI](https://pypi.org/project/sphinx-systemverilog/) | Extension identity and version. |
| [Extractor configuration](https://fvutils.github.io/sphinx-systemverilog/getting-started.html), [modules/interfaces](https://fvutils.github.io/sphinx-systemverilog/usage/modules.html), [Doxygen dialect](https://fvutils.github.io/sphinx-systemverilog/usage/doxygen-style.html), and [references](https://fvutils.github.io/sphinx-systemverilog/usage/cross-referencing.html) | Advertised features compared with inspected behavior and fixtures; limits recorded. |
| [Yosys frontends](https://yosyshq.readthedocs.io/projects/yosys/en/stable/cmd/index_frontends.html) and [generic synthesis](https://yosyshq.readthedocs.io/projects/yosys/en/stable/using_yosys/synthesis/synth.html) | SV elaboration and distinction between preparation, flattening, and mapping. |
| [YoWASP Yosys](https://pypi.org/project/yowasp-yosys/) | Distribution actually used for the example. |
| netlistsvg | Netlist JSON-to-SVG rendering. |
| [hdl-diagram](https://sphinxcontrib-hdl-diagrams.readthedocs.io/en/latest/directives/hdl-diagram.html) | Alternative integration, accepted formats, and scope of the mixed-language example. |
| [Doxygen languages and getting started](https://www.doxygen.nl/manual/starting.html) | Relationship between familiar comment syntax and suitable language-parser support. |

Normative wording expresses this guide set's proposed policy. Familiar comment
conventions retain the C guide's usability, while parsers, objects, timing contracts,
and gates follow SystemVerilog. Layout decisions and examples are adaptations;
tool capabilities are attributed only where documented or observed.

[ref-source-location-design-discussion]: https://yosyshq.discourse.group/t/consistent-source-location-transfer-with-patch/121

<!-- EOF -->

