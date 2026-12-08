<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog Code Standard

[SystemVerilog development guides](README.md)

This standard defines how to write readable, parameterized, verifiable RTL for reusable
blocks. A review is expected to produce an understandable contract, an implementation
consistent with that contract, and evidence identified by configuration. Comments,
naming conventions, and resolved diagnostics contribute to that result.

The organization follows the [C guides](../c/README.md): stable rules, architecture,
a catalog of recurring failures, documentation, and evidence criteria. The requirements
here address hardware. C pointers, ABIs, callbacks, `errno`, and heap management do not
become RTL requirements merely because the document structure is shared.

Every rule contains a local incorrect/correct code comparison. The incorrect
fragments deliberately violate the stated contract and are teaching examples,
not executable fixtures or recommended implementation choices. Longer recurring-
failure analyses remain in [sv-common-pitfalls.md](sv-common-pitfalls.md). The
correct fragments retain their stated scope, dependencies, and validation limits.

For source revisions and adoption decisions, see the
[technical sources](sv-code-standard.md#sources-and-adaptation-decisions).

Adapt the inline examples to the design under review. The [language index](README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

- [Navigation](#navigation)
- [Common governance](#common-governance)
  - [Profiles](#profiles)
  - [Examples and claim boundaries](#examples-and-claim-boundaries)
- [Identity, style, and composition](#identity-style-and-composition)
- [Types, widths, and arithmetic](#types-widths-and-arithmetic)
- [Combinational and sequential processes](#combinational-and-sequential-processes)
- [Reset, clocks, FSMs, and resources](#reset-clocks-fsms-and-resources)
- [Advanced transition and activity contracts](#advanced-transition-and-activity-contracts)
- [Quick review checklist](#quick-review-checklist)
- [Sources and adaptation decisions](#sources-and-adaptation-decisions)
  - [How the references were combined](#how-the-references-were-combined)
  - [S01, IEEE and Accellera: language](#s01-ieee-and-accellera-language)
  - [S02, lowRISC: RTL](#s02-lowrisc-rtl)
  - [S03, Google: style, contracts, and flow](#s03-google-style-contracts-and-flow)
  - [S04, lowRISC: verification](#s04-lowrisc-verification)
  - [S05, SystemVerilog.dev: design patterns](#s05-systemverilogdev-design-patterns)
  - [S06, AMIQ EDA: maintenance and refactoring](#s06-amiq-eda-maintenance-and-refactoring)
  - [S07, Verible](#s07-verible)
  - [S08, Verilator](#s08-verilator)
  - [S09, AMD: synthesis and FPGA resources](#s09-amd-synthesis-and-fpga-resources)
  - [S10, Intel/Altera: reset and synchronization](#s10-intelaltera-reset-and-synchronization)
  - [S11, Rule structure and units](#s11-rule-structure-and-units)
  - [S12, AMD: methodology, resources, and constraints](#s12-amd-methodology-resources-and-constraints)
  - [S13, Altera/Intel: inferred memory and collision behavior](#s13-alteraintel-inferred-memory-and-collision-behavior)
  - [S14, NVIDIA NVDLA: IP integration contract](#s14-nvidia-nvdla-ip-integration-contract)
  - [S15, Arm: AXI handshake obligations](#s15-arm-axi-handshake-obligations)
  - [S16, Debug organization and integration](#s16-debug-organization-and-integration)
  - [Reference attribution and licenses](#reference-attribution-and-licenses)
- [Terminology](#terminology)

<details>
<summary>Identity, style, and composition</summary>

- [SV-RTL-001: Freeze the language and tool profile](#sv-rtl-001)
- [SV-RTL-002: Separate RTL, DV, formal, and technology sources](#sv-rtl-002)
- [SV-RTL-003: Give each file one primary design unit](#sv-rtl-003)
- [SV-RTL-004: Keep formatting stable](#sv-rtl-004)
- [SV-RTL-005: Make names communicate type and role](#sv-rtl-005)
- [SV-RTL-006: Identify direction, state, and domain in names](#sv-rtl-006)
- [SV-RTL-051: Make quantities, units, and scales explicit](#sv-rtl-051)
  - [Vocabulary and spelling](#vocabulary-and-spelling)
  - [Component order](#component-order)
  - [Value unit and representation width](#value-unit-and-representation-width)
  - [Permitted structural names](#permitted-structural-names)
  - [Conversions and semantic review](#conversions-and-semantic-review)
- [SV-RTL-007: Connect ports and parameters explicitly](#sv-rtl-007)
- [SV-RTL-008: Declare every signal](#sv-rtl-008)
- [SV-RTL-009: Keep packages free of shared hardware state](#sv-rtl-009)
- [SV-RTL-010: Restrict macro use](#sv-rtl-010)

</details>

<details>
<summary>Types, widths, and arithmetic</summary>

- [SV-RTL-011: Preserve four-state hardware representation](#sv-rtl-011)
- [SV-RTL-012: Distinguish packed words from unpacked collections](#sv-rtl-012)
- [SV-RTL-013: Group payload fields that share validity](#sv-rtl-013)
- [SV-RTL-014: Express literal width intentionally](#sv-rtl-014)
- [SV-RTL-015: Make signedness explicit at every boundary](#sv-rtl-015)
- [SV-RTL-016: Preserve carry and full products](#sv-rtl-016)
- [SV-RTL-017: Bound shifts and bit selections](#sv-rtl-017)
- [SV-RTL-018: Define division and remainder domains](#sv-rtl-018)
- [SV-RTL-019: Specify fixed-point format and rounding](#sv-rtl-019)
- [SV-RTL-020: Validate enum conversions and reserved values](#sv-rtl-020)
- [SV-RTL-021: Make truncation explicit](#sv-rtl-021)
- [SV-RTL-022: Declare admissible parameter domains](#sv-rtl-022)
- [SV-RTL-023: Handle depth one and zero-stage pipelines](#sv-rtl-023)

</details>

<details>
<summary>Combinational and sequential processes</summary>

- [SV-RTL-024: Select a process that expresses the intent](#sv-rtl-024)
- [SV-RTL-025: Give each variable one owner](#sv-rtl-025)
- [SV-RTL-026: Use nonblocking assignments for state](#sv-rtl-026)
- [SV-RTL-027: Assign complete defaults with a defined policy](#sv-rtl-027)
- [SV-RTL-028: Write combinational dependencies in calculation order](#sv-rtl-028)
- [SV-RTL-029: Make next-state priorities explicit](#sv-rtl-029)
- [SV-RTL-030: Complete case behavior and review qualifiers](#sv-rtl-030)
- [SV-RTL-031: Keep unknowns visible in decoders](#sv-rtl-031)
- [SV-RTL-032: Define product behavior without assigning X](#sv-rtl-032)
- [SV-RTL-033: Distinguish logical equality from case equality](#sv-rtl-033)
- [SV-RTL-053: Distinguish Boolean, bitwise, and reduction operations](#sv-rtl-053)
- [SV-RTL-034: Bound loops and functions by their hardware cost](#sv-rtl-034)
- [SV-RTL-035: Name generate branches and isolate configurations](#sv-rtl-035)
- [SV-RTL-036: Express RTL latency through state and clocks](#sv-rtl-036)
- [SV-RTL-052: Distinguish initialization from continuous assignment](#sv-rtl-052)

</details>

<details>
<summary>Reset, clocks, FSMs, and resources</summary>

- [SV-RTL-037: Define reset policy per domain](#sv-rtl-037)
- [SV-RTL-038: Initialize control and isolate invalid data](#sv-rtl-038)
- [SV-RTL-039: Distinguish clock enable from clock gating](#sv-rtl-039)
- [SV-RTL-040: Give CDC a protocol and a physical implementation](#sv-rtl-040)
- [SV-RTL-041: Analyze reset-domain crossings and reconvergence](#sv-rtl-041)
- [SV-RTL-042: Define safe FSM outputs and recovery](#sv-rtl-042)
- [SV-RTL-043: Specify FIFO and counter boundary behavior](#sv-rtl-043)
- [SV-RTL-044: Specify observable memory semantics](#sv-rtl-044)
- [SV-RTL-045: Confine tristates and I/O behavior to the appropriate boundary](#sv-rtl-045)
- [SV-RTL-046: Authorize external effects at their commit point](#sv-rtl-046)
- [SV-RTL-047: Justify timing exceptions and CDC attributes](#sv-rtl-047)
- [SV-RTL-048: Evaluate PPA on the selected target](#sv-rtl-048)
- [SV-RTL-054: Confirm inference of the intended resources](#sv-rtl-054)
- [SV-RTL-049: Keep functional communication on explicit interfaces](#sv-rtl-049)
- [SV-RTL-050: Make diagnostics affect the corresponding gate](#sv-rtl-050)

</details>

<details>
<summary>Advanced transition and activity contracts</summary>

- [SV-RTL-055: Constrain the transitions of a published Gray code](#sv-rtl-055)
- [SV-RTL-056: Isolate inactive datapaths under an explicit transaction contract](#sv-rtl-056)

</details>

</details>

---

## Navigation

- [Architecture and reuse](sv-module-architecture.md)
- [Block documentation](sv-documentation.md)
- [Recurring failures and CWE/CVE](sv-common-pitfalls.md)
- [Dynamic verification and security](sv-compliance.md)
- [Testing and formal verification](test/sv-tests-formal.md)
- [Sources and adaptation decisions](#sources)

---

<a id="governance"></a>

## Common governance

**MUST / MUST NOT** express obligations and prohibitions for a project adopting this
standard. **SHOULD** expresses a preference: an alternative needs a technical rationale.
**MAY** identifies a permitted option. These words do not assign the same normative
force to external sources: citing an IEEE publication does not turn a local coding
policy into an IEEE requirement.

Semantics are determined by the selected language edition and applicable protocol
specifications. The product contract constrains behavior; this guide defines
implementation and evidence practices. A conflict must be resolved in a recorded
architecture decision identifying the affected rule and appropriate review.

An exception MUST identify the rule, exact scope, rationale, risk, alternative evidence,
owner, reviewer, and reassessment condition. A waiver comment without that record does
not discharge the requirement. Identifiers are neither renumbered nor reused when a
rule is retired. The pitfalls catalog points to controls; it does not create a competing
set of normative rules.

### Profiles

| Profile | Contract |
| --- | --- |
| `RTL-PORTABLE` | Selected and validated synthesizable subset; SV-2017-compatible syntax by default. Explicit types, widths, and states. |
| `SV2023` | IEEE 1800-2023 features enabled individually after qualification through the required flow. |
| `ASIC` | Identified libraries, reset, clock gating, SRAM, DFT, UPF where applicable, and physical sign-off requirements. |
| `FPGA` | Identified device family and tool versions; initialization, memory, and DSP behavior matched to target resources. |
| `DV` | Testbench constructs, classes, randomization, and timing permitted outside synthesized RTL. |
| `SECURE` | Threat model, lifecycle/debug policy, and applicable controls from the security guide. |

A block can have several profiles. Selecting SV-2017 conservatively for portability does
not claim it is the latest edition: IEEE 1800-2023 is the newer reference confirmed in
this research [S01](#s01). Language support does not mean that every feature is
synthesizable in every tool.

### Examples and claim boundaries

Every rule contains a concrete example. Unless expressly identified as a complete file,
code fences are **fragments** requiring the declared enclosing module, package, harness,
script, or configuration. Their comments state the important assumptions; omitted
surrounding signals are inputs or state of that context, not permission to use implicit
nets. Every numbered entry pairs a deliberately incorrect example with its
correction. Extended recurring-failure analysis belongs to
[sv-common-pitfalls.md](sv-common-pitfalls.md).

The [formal register example](test/sv-tests-formal.md#independent-symbiyosys-example) includes the
design, harness and task configuration. For each example, record which parameters, simulation cases,
synthesis settings or proof obligations were actually checked.

---

## Identity, style, and composition

---

<a id="sv-rtl-001"></a>

### SV-RTL-001: Freeze the language and tool profile

**Applicability:** All profiles.

**Requirement:** Each target MUST declare its language edition, frontends, versions,
options, defines, libraries, and permitted features. Features accepted by simulation but
rejected by required synthesis, formal, or integration flows MUST NOT enter the common
profile.

The profile MUST distinguish formatting/style lint, parsing, type analysis, elaboration,
and synthesis. Verible supports useful style and syntax checks; a clean result does not
establish connectivity or elaboration of the actual filelist. Optional rules, fatal
warning options, and waivers must be versioned. `--help_rules` lists rules without
analyzing the design.

Record compatibility extensions separately from the selected standard language
profile. An accepted streaming expression is not necessarily legal in the same
context without the compatibility option: a stream has no self-determined
integral type, and an explicit type cast supplies a different context from a
size-only cast. Require an appropriate typed assignment or cast and qualify the
actual downstream tools. See Mike Popoloski's explanations of
stream typing
and the deliberately added
streaming compatibility flag.
Do not infer standard legality from acceptance in an extension mode.

**Rationale:** Portability applies to an actual flow configuration. An isolated parser
check does not establish agreement between tools.

**Acceptance evidence:** A reproducible manifest and a small capability fixture for each
sensitive feature: interfaces, type parameters, structs, arrays, casts, `bind`, and SVA.

**Examples.**

**Context for the correct pattern.** Illustrative build-manifest fragment; the referenced lock file supplies
concrete tool versions and hashes in an adopting project.

**Counterexample.**

```yaml
language: systemverilog
tool_version: latest
rtl_filelist: rtl.f
required_stages: [simulate]
features:
  interface_modport: accepted_if_the_simulator_parses_it
```

**Why it is incorrect.** A floating tool version and a simulation-only gate do not freeze the selected language or
qualify the synthesis/formal interfaces. The corrected manifest identifies the language edition, profile,
lockfile, and required stages; the adopting project must supply the concrete lockfile.

**Example.**

```yaml
language: IEEE-1800-2017
profile: RTL-PORTABLE
tools_lock: tools.lock.json
rtl_filelist: rtl.f
required_stages: [parse, elaborate, lint, synthesize]
features:
  packed_struct: qualified
  interface_modport: requires_target_qualification
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-002"></a>

### SV-RTL-002: Separate RTL, DV, formal, and technology sources

**Applicability:** All profiles.

**Requirement:** The project MUST maintain separate filelists for production RTL,
testbenches, formal harnesses, and technology wrappers. A synthesis build MUST NOT
depend on UVM classes, test DPI, or stimulus generation.

**Rationale:** File selection is part of the product. Separate directories still need
verified filelists and dependency boundaries.

**Acceptance evidence:** Elaborate the production top using only its filelist; audit
defines and transitive dependencies.

**Examples.**

**Context for the correct pattern.** Filelist fragments for a hypothetical block; packages precede consumers.

**Counterexample.**

```text
# rtl.f -- incorrectly reused as the synthesis, simulation, and formal manifest
rtl/channel_pkg.sv
rtl/channel_core.sv
dv/channel_sequence_class.sv
dv/tb_channel.sv
formal/channel_harness.sv
```

**Why it is incorrect.** This synthesis source set includes a DV class, a stimulus top, and a formal environment.
Separate manifests keep each profile's dependencies and permitted constructs explicit while reusing the same
functional RTL.

**Example.**

```text
# rtl.f
rtl/channel_pkg.sv
rtl/channel_core.sv
tech/memory_wrapper.sv

# sim.f
-f rtl.f
dv/channel_checker.sv
dv/tb_channel.sv

# formal.f
-f rtl.f
formal/channel_harness.sv
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-003"></a>

### SV-RTL-003: Give each file one primary design unit

**Applicability:** All profiles.

**Requirement:** A `.sv` filename MUST match its primary module, package, interface, or
checker. `.svh` includes MUST contain material intentionally designed for inclusion.
An RTL module MUST NOT be textually included as a replacement for a compilation filelist.

**Rationale:** Predictable names simplify review, diagnostic navigation, and variant
selection.

**Acceptance evidence:** A unit inventory without duplicate names and explicit ordering
of packages before their consumers.

**Examples.**

**Context for the correct pattern.** Complete `parity_check.sv`; a project filelist selects this file.

**Counterexample.**

```systemverilog
// utilities.sv: two unrelated primary design units in one source file.
module parity_check(input wire logic [7:0] data_i, output wire logic parity_o);
  assign parity_o = ^data_i;
endmodule

module signal_inverter(input wire logic data_i, output wire logic data_o);
  assign data_o = ~data_i;
endmodule
```

**Why it is incorrect.** Combining unrelated primary modules under an unrelated filename violates the file-to-unit
ownership convention. Give each primary module its own matching file and select those files through the manifest.

**Example.**

```systemverilog
`default_nettype none
module parity_check (
  input wire logic [7:0] data_i,
  output wire logic parity_o
);
  assign parity_o = ^data_i;
endmodule : parity_check
`default_nettype wire
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-004"></a>

### SV-RTL-004: Keep formatting stable

**Applicability:** All profiles.

**Requirement:** Code MUST use two spaces per indentation level, LF line endings, a
final newline, no tabs, and no trailing spaces. Lines MUST remain within 100 columns,
except URLs, paths, or data whose meaning would be damaged by splitting. Identifiers
MUST use ASCII; documentation MAY use UTF-8. Write prose and comments in English.
Use the [module comment layout](sv-documentation.md#spacing-banners-and-diagnostic-ownership)
for file headers, section banners and declaration contracts. Document ports, clock edges,
reset behavior and transfer timing where they affect the caller.

**Rationale:** The format follows the consulted RTL guides without importing the C
profile's eight-column tabs. Visual changes must remain distinguishable from functional
changes.

**Acceptance evidence:** A versioned formatter, reviewable diff, and text checks.

**Examples.**

**Context for the correct pattern.** Module-body fragment with scalar clock, reset, and enable, and eight-bit
`data_i`/`data_q` declared by the enclosing block.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i)begin if(!rst_ni)data_q<='0;else if(enable_i)data_q<=data_i;end
```

**Why it is incorrect.** The behavior can be equivalent, but compressed control flow obscures the reset and enable
branches and defeats the agreed formatting policy. The corrected layout makes each branch and assignment visible.

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    data_q <= '0;
  end else if (enable_i) begin
    data_q <= data_i;
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-005"></a>

### SV-RTL-005: Make names communicate type and role

**Applicability:** All profiles.

**Requirement:** Modules, signals, variables, fields, functions, tasks, their arguments,
and instances MUST use `lower_snake_case`. Packages end in `_pkg`, interfaces in `_if`,
and concrete typedefs in `_t`. Type parameters use `UpperCamelCase` with a `T` suffix,
such as `PayloadT`. Parameters and constants use `UpperCamelCase`; macros use
`UPPER_SNAKE_CASE`; enum literals use `UpperCamelCase`. Conventions MUST remain consistent
within the project.

Measurable quantities MUST follow [SV-RTL-051](#sv-rtl-051), preserving category-specific
spelling: `timeout_ms`, `TimeoutMs`, and `TIMEOUT_MS`. Functions and tasks MUST name their
operation, such as `calculate_crc`, `send_packet`, or `wait_for_response`. Predicates MUST
express a condition, such as `is_aligned` or `has_error`. Arguments use semantic names,
such as `length_bytes`. `_i`, `_o`, and `_io` describe hardware port direction and do not
replace `input`, `output`, `inout`, or `ref` declarations.

**Rationale:** Spelling distinguishes an entity, value, and preprocessor mechanism.
Terms should express the domain rather than unexplained local abbreviations.

**Acceptance evidence:** A convention table and review of ambiguous names, including
quantities, enum values, and concrete versus parameterized types.

**Examples.**

**Context for the correct pattern.** Package-body declarations; the function is pure and all argument metadata
is explicit.

**Counterexample.**

```systemverilog
localparam int unsigned w = 32;
typedef logic [w-1:0] DW;
typedef enum logic [1:0] {s0, s1, s2} S;
function automatic logic f(input logic [31:0] x);
  return x[1:0] == 2'b00;
endfunction
```

**Why it is incorrect.** These names hide the width's unit, type roles, state meanings, and alignment predicate.
The corrected names expose those roles while preserving the small function's behavior.

**Example.**

```systemverilog
localparam int unsigned DataWidthBits = 32;
typedef logic [DataWidthBits-1:0] data_word_t;
typedef enum logic [1:0] {Idle, Active, Fault} state_t;

function automatic logic is_word_aligned(input logic [31:0] address_bytes);
  return address_bytes[1:0] == 2'b00;
endfunction : is_word_aligned
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-006"></a>

### SV-RTL-006: Identify direction, state, and domain in names

**Applicability:** RTL.

**Requirement:** Data/control ports MUST use `_i`, `_o`, or `_io`; stored state uses
`_q`, and next state uses `_d`. The primary clock is `clk_i`; an active-low reset is
`rst_ni`. Additional signals MUST identify their domain where needed. Polarity MUST NOT
be inferred from the name alone.

For numeric signals, the unit precedes the direction or state suffix:
`timeout_ms_i`, `packet_length_bytes_o`, `bus_timeout_cycles_q`. A domain qualifier,
when required, precedes the quantity. The same stem MUST be retained for next and stored
state, such as `remaining_bytes_d` and `remaining_bytes_q`. The distinctions among
units, scales, and counts in [SV-RTL-051](#sv-rtl-051) also apply.

**Rationale:** Suffixes aid reading; the contract still declares edge, polarity, and reset
type. Signals inside an interface need not repeat direction suffixes that would conflict
with their modports.

**Acceptance evidence:** A port table with direction and domain, plus convention lint
adapted to interfaces.

**Examples.**

**Context for the correct pattern.** Declarations and connections inside a module with a synchronous active-low
reset; `remaining_bytes_d` is assigned by that module's next-state logic.

**Counterexample.**

```systemverilog
logic [15:0] a;
logic [15:0] b;
always_ff @(posedge clk_i) begin
  if (!rst_ni) b <= '0;
  else         b <= a;
end
assign remaining_bytes_o = b;
```

**Why it is incorrect.** The internal names erase the quantity and the distinction between next and stored state.
The corrected stem keeps the byte unit and uses `_d`, `_q`, and `_o` consistently.

**Example.**

```systemverilog
logic [15:0] remaining_bytes_d;
logic [15:0] remaining_bytes_q;

always_ff @(posedge clk_i) begin
  if (!rst_ni) remaining_bytes_q <= '0;
  else         remaining_bytes_q <= remaining_bytes_d;
end
assign remaining_bytes_o = remaining_bytes_q;
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-051"></a>

### SV-RTL-051: Make quantities, units, and scales explicit

**Applicability:** RTL, DV, and formal; parameters, constants, signals, variables, fields,
and arguments representing quantities.

**Requirement:** A measurable quantity MUST identify the unit of its represented value
in its name. A count or index MUST identify the object counted or indexed. Names of
width, capacity, length, time, and frequency MUST NOT rely on an implicit assumption
about bits, bytes, cycles, or scale. The bounded exceptions below preserve unambiguous
structural names; they do not permit unitless generic quantity names.

This rule adapts the intention of `CSTYLE-002` from the C guide [S11](#s11). The lowRISC
constant policy also recommends units, with exceptions for dimensionless quantities
and bit widths [S02](#s02). Here the bit-width exception is restricted to the documented
structural names below. This is a project convention, not a SystemVerilog syntax rule.

#### Vocabulary and spelling

| Quantity or role | `lower_snake_case` suffix | Parameter or constant | Required meaning |
| --- | --- | --- | --- |
| Time in seconds | `_s` | `TimeoutS` | Numeric value expressed in seconds. |
| Time in milliseconds | `_ms` | `TimeoutMs` | Numeric value expressed in milliseconds. |
| Time in microseconds | `_us` | `TimeoutUs` | Use ASCII `us` in identifiers. |
| Time in nanoseconds or picoseconds | `_ns`, `_ps` | `ClockPeriodNs`, `JitterPs` | Declare precision and rounding where applicable. |
| Frequency in hertz | `_hz` | `ClockFrequencyHz` | Numeric frequency value, not a clock net. |
| Number of bits | `_bits` | `PayloadWidthBits` | Bit count of the named quantity. |
| Number of bytes | `_bytes` | `BufferSizeBytes` | A byte means eight bits in this guide. |
| Number of cycles | `_cycles` | `TimeoutCycles` | Identify the clock domain and counted event. |
| Number of channel transfers | `_beats` | `BurstLengthBeats` | Define a beat and whether accepted transfers are counted. |
| Number of storage positions | `_entries` | `FifoDepthEntries` | Define the capacity of each entry. |
| Number of words | `_words` | `MemoryDepthWords` | Define the number of bits or bytes per word. |
| Percentage | `_pct` | `ThresholdPct` | Percentage value with an explicit domain and fractional scale. |
| Count of identified objects | `_count` | `ChannelCount` | The stem identifies the object: `packet_count`, `retry_count`. |
| Index into identified objects | `_idx` | `FirstLaneIdx` | The stem identifies the collection; the contract defines base and bounds. |

Corresponding spellings are `timeout_ms`, `TimeoutMs`, and `TIMEOUT_MS`, or
`clock_frequency_hz`, `ClockFrequencyHz`, and `CLOCK_FREQUENCY_HZ`. Macros follow this
spelling only when already permitted by [SV-RTL-010](#sv-rtl-010). Configurable values
MUST remain typed parameters; a suffix does not justify introducing a macro.

Prefer hertz and bytes at block boundaries. When another scale is required, the project
MUST add it to the vocabulary and record its exact factor. Ambiguous abbreviations
such as `_kb`, `_mb`, or `_b` MUST NOT replace an unambiguous unit. The declaration MUST
distinguish decimal from binary multiples where relevant. Adding a suffix does not
perform a numeric conversion.

#### Component order

For a numeric signal, use
`[domain_]<quantity>_<unit_or_role>[_i|_o|_io|_q|_d]`.
Brackets identify optional components of this description, not identifier characters.
The domain may be omitted when there is only one and the contract identifies it.
For counts and indices, the stem names the object, with `_count` or `_idx` describing
the role, as in `packet_count_q` or `lane_idx`.

| Name | Interpretation |
| --- | --- |
| `timeout_ms_i` | Input containing a numeric duration in milliseconds. |
| `packet_length_bytes_o` | Output containing a length in bytes. |
| `remaining_bytes_d` / `remaining_bytes_q` | Next and stored values of the remaining byte count. |
| `bus_timeout_cycles_q` | Count in the `bus` clock domain, according to the declared event. |
| `core_clock_frequency_hz` | Numeric value describing the frequency of the `core` domain. |
| `clk_core_i` | Clock net following SV-RTL-006. |

Struct fields and function/task arguments retain the unit, such as
`request.length_bytes` and `timeout_ms`, without gaining a hardware-port suffix merely
because they are arguments. `_q` and `_d` express hardware state and next state; they
are not mandatory suffixes for local testbench variables. A port exporting a registered
value still ends in `_o`; the implementation may use the corresponding `_q` internally.

#### Value unit and representation width

The suffix MUST describe what the value means. The vector width storing that value is
a separate property.

**Examples.**

**Context for the correct pattern.** Module parameter/declaration fragment expressing different dimensions.

**Counterexample.**

```systemverilog
parameter int unsigned ClockFrequency = 100;
parameter int unsigned Timeout = 10;
parameter int unsigned Payload = 32;
parameter int unsigned BufferSize = 1024;
logic [15:0] packet_length;
logic [31:0] bus_timeout_q;
```

**Why it is incorrect.** These names leave frequency scale, time unit, payload width, buffer capacity, length
unit, and timeout event ambiguous. The corrected declarations encode the represented quantity's unit, keeping it
distinct from the vector's storage width.

**Example.**

```systemverilog
parameter int unsigned ClockFrequencyHz = 100_000_000;
parameter int unsigned TimeoutMs = 10;
parameter int unsigned PayloadWidthBits = 32;
parameter int unsigned BufferSizeBytes = 1024;

localparam int unsigned LengthWidthBits = 16;

logic [PayloadWidthBits-1:0] payload;
logic [LengthWidthBits-1:0] packet_length_bytes;
logic [LengthWidthBits-1:0] remaining_bytes_d;
logic [LengthWidthBits-1:0] remaining_bytes_q;
logic [31:0] bus_timeout_cycles_q;
```

`packet_length_bytes` holds a byte count represented by 16 bits. `payload` holds data:
it does not need `_bits` merely because it is a packed vector. Flags, masks, opcodes,
opaque identifiers, FSM states, and type parameters do not receive artificial physical
units.

`_count` and `_idx` describe roles, not interchangeable physical units. `packet_count_q`
counts packets; `lane_idx` selects a lane. `byte_count_q` is permitted because the counted
object already declares the unit, as does `length_bytes_q`. Redundant unit repetition
SHOULD be avoided. In a limit or size without an explicitly counted object, `_count`
alone does not resolve the unit.

#### Permitted structural names

`DataWidth`, `AddrWidth`, `CountWidth`, and `PayloadWidth` MAY be retained for representation widths in
bits when the parameter table and local declaration make that meaning explicit.
`DataWidthBits`, `AddrWidthBits`, `CountWidthBits`, and `PayloadWidthBits` SHOULD be used in new interfaces,
especially when the block also uses bytes. This permission does not extend to runtime
packet lengths, which MUST distinguish `length_bits`, `length_bytes`, or `length_beats`.
`Width` MAY also be retained for an elementary register's sole data width, identified
in bits by the contract, as in `hold_register`.

`Depth` MAY be retained for the number of entries of a single memory/FIFO identified
by the contract; the width of each entry MUST be defined. `Stages` MAY remain the
number of structural stages. At a boundary involving several kinds of storage or
count, use more specific names, such as `FifoDepthEntries`, `MemoryDepthWords`, or
`PipelineStageCount`.

The accompanying examples use `DataWidth`/`AddrWidth`/`PayloadWidth`/`Width` in bits, `Depth` in memory
entries of `DataWidth` bits, and `Stages` in structural stages. Those meanings are
recorded in [SV-DOC-004](sv-documentation.md#sv-doc-004). `Stages` MUST NOT be renamed
automatically to `LatencyCycles`: stalls, enables, bypass, and protocol semantics can
change the relationship between structure and observed time.

#### Conversions and semantic review

Physical time and cycle count MUST have different names: `TimeoutMs` for a configuration
in milliseconds and `TimeoutCycles` for the converted limit. The contract MUST define
the frequency used, rounding, representable range, treatment of zero, and the counter's
start/end events. With clock gating, clock enables, or variable frequency, it MUST
clarify whether the counter measures clock edges, enabled cycles, or elapsed time.
The numeric conversion, not the suffix alone, establishes the physical duration.

Conversions among bits, bytes, words, beats, and cycles MUST declare factors, alignment,
and any padding. Integer division, extension, and multiplication MUST be reviewed under
[SV-RTL-014](#sv-rtl-014) through [SV-RTL-019](#sv-rtl-019); a correct name does not
prevent overflow or truncation. For fixed point, physical unit and encoding scale MUST
appear in the contract; `_pct` alone does not identify the fractional bit count.

In DV, the name of a `time` or `realtime` variable MUST NOT be treated as a
`timeunit`/`timeprecision` declaration. Time literals, scope units, and conversions must
remain consistent with the declared meaning. Numeric values exported as nanoseconds
require explicit conversion when the stored representation uses another unit.

Repeated timing conversions MUST specify accumulated phase or event-count error as
well as the rounding of one interval. When a rational-rate contract requires preserved
fractional phase, retain that remainder across intervals. Mean frequency, minimum
spacing, pulse width, and clock-tree suitability remain separate obligations; see
[SV-PIT-152](sv-common-pitfalls.md#sv-pit-152). A dimensionless numerator/denominator
pair is permitted when the represented ratio and its relationship to a named clock
domain are explicit.

**Rationale:** Names make dimensional intent reviewable. Contracts and verification
establish the relationship among unit, representation, and behavior.

**Acceptance evidence:** Port/field and parameter tables record unit, scale, and domain;
review compares names with computed or stored values. Conversion checks exercise the
bounds and rounding relevant to the change. A spelling regex does not establish
dimensional correctness.

**Technical basis:** [S11, CSTYLE-002](#s11), [S02, Constants](#s02),
[SV-DOC-003](sv-documentation.md#sv-doc-003),
[SV-DOC-004](sv-documentation.md#sv-doc-004), and [SV-RTL-019](#sv-rtl-019).
Vocabulary, suffix order, and exception scope are this guide's decisions.

---

<a id="sv-rtl-007"></a>

### SV-RTL-007: Connect ports and parameters explicitly

**Applicability:** RTL.

**Requirement:** Instances MUST use named port and parameter connections. Unused ports
MUST appear as explicitly open outputs or inputs tied to the value defined by the
contract. Project-owned RTL MUST NOT use `.*`, positional connections, or `defparam`.

Input ports of project-owned modules MUST NOT rely on default values in their
declarations to compensate for a missing connection. An intentional tie-off belongs in
the instance/wrapper and must be visible in review, following [Google, S03](#s03).

**Rationale:** The connectivity review should remain explicit when ports are added or
reordered.

**Acceptance evidence:** Elaboration without missing ports, incompatible directions, or
unjustified extension/truncation.

**Examples.**

**Context for the correct pattern.** Instantiation fragment using the accompanied `hold_register`; the enclosing
module declares an eight-bit input/output and the clock/reset ports.

**Counterexample.**

```systemverilog
hold_register #(8) u_sample (
  clk_i, rst_ni, 1'b1, sample_i, sample_o
);
```

**Why it is incorrect.** Positional connections make meaning depend on declaration order and make an interface
edit harder to review. This is a project-style violation even when the present port order happens to match; named
parameters and ports expose the connection contract.

**Example.**

```systemverilog
hold_register #(.Width(8)) u_sample (
  .clk_i(clk_i),
  .rst_ni(rst_ni),
  .load_i(1'b1),
  .data_i(sample_i),
  .data_o(sample_o)
);
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-008"></a>

### SV-RTL-008: Declare every signal

**Applicability:** RTL.

**Requirement:** All signals MUST be declared explicitly with a type and width or a
defined composite type. Implicit nets MUST NOT be accepted. Complete, project-owned
`.sv` files MUST establish `` `default_nettype none`` before the first design unit and
restore `` `default_nettype wire`` after the last, under this profile's compilation-unit
contract. The build MUST also detect undeclared names and treat implicit-net creation
as a failure.

`logic` specifies a four-state data type; `wire` specifies a net kind. `var` explicitly
identifies a variable. Procedurally assigned state requires the appropriate object kind.
ANSI declarations such as `input logic` are accepted by the exercised profile's tools.
Where a boundary needs explicit kind selection, use `input wire logic` or
`input var logic` according to the intended semantics and qualify the combination.
Declaring a port already declares its identifier.

The directive is compilation/preprocessing state, not a `module` scope. A `.svh` file
MUST respect its including file's policy; it must not restore `wire` in the middle of a
protected file without a documented need. Third-party IP needs a controlled compilation
boundary or inclusion wrapper with an explicit policy. Restoring `wire` does not restore
an arbitrary prior value: it is the boundary convention selected by this profile.
`resetall` MUST NOT be substituted without reviewing the other directives it affects.

**Rationale:** Explicit declarations make connectivity intentional and keep compilation
state controlled. The recurring typo scenario is [SV-PIT-002](sv-common-pitfalls.md#sv-pit-002).

**Acceptance evidence:** A negative undeclared-name fixture fails; the valid fixture
passes; the final boundary restores the expected policy. Also check undriven signals,
multiple drivers, and open connections. The directive alone does not establish the
correct name, width, driver, or source for a declared signal. The reproducible fixture
is in examples/policy/ (`examples/policy/README.md`).

**Examples.**

**Context for the correct pattern.** Complete source file with explicit typed nets.

**Counterexample.**

```systemverilog
`default_nettype wire
module signal_copy (
  input wire logic [7:0] data_i,
  output wire logic [7:0] data_o
);
  assign data0 = data_i;
  assign data_o = data0;
endmodule
```

**Why it is incorrect.** The undeclared `data0` becomes an implicit scalar net under this directive, losing the
intended eight-bit path. Explicit declarations and `default_nettype none` turn this mistake into a diagnostic
instead of an inferred connection.

**Example.**

```systemverilog
`default_nettype none

module signal_copy (
  input wire logic [7:0] data_i,
  output wire logic [7:0] data_o
);
  assign data_o = data_i;
endmodule : signal_copy

`default_nettype wire
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-009"></a>

### SV-RTL-009: Keep packages free of shared hardware state

**Applicability:** RTL.

**Requirement:** Packages MUST hold types, constants, and pure functions; they MUST NOT
serve as hidden mutable state shared by blocks. Dependencies MUST form an acyclic graph.
Global compilation-unit imports are prohibited; prefer qualification or explicit local
imports.

**Rationale:** Hierarchy must reveal register ownership and dependencies. A shared
namespace does not replace a port.

**Acceptance evidence:** A dependency diagram/list, compile order, and inspection of
nonconstant package variables.

**Examples.**

**Context for the correct pattern.** Complete contract package; the function has no state or external side effects.

**Counterexample.**

```systemverilog
package word_pkg;
  logic [31:0] last_word;
  function automatic logic even_parity(input logic [31:0] word);
    last_word = word;
    return ^word;
  endfunction
endpackage
```

**Why it is incorrect.** The parity function changes package-global state, so calls share an undeclared hardware
side effect. An automatic function is not pure merely because its local lifetime is automatic. The corrected
package contains types, constants, and a side-effect-free function.

**Example.**

```systemverilog
`default_nettype none
package word_pkg;
  localparam int unsigned WordWidthBits = 32;
  typedef logic [WordWidthBits-1:0] word_t;

  function automatic logic even_parity(input word_t word);
    return ^word;
  endfunction : even_parity
endpackage : word_pkg
`default_nettype wire
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-010"></a>

### SV-RTL-010: Restrict macro use

**Applicability:** RTL.

**Requirement:** Macros MUST be limited to documented preprocessing, compatibility, or
assertion infrastructure. Types, constants, and functions MUST use language constructs.
Every macro with a functional effect MUST be reviewed after expansion.

Variants controlled by `SYNTHESIS`, `SIMULATION`, `FORMAL`, or project defines MUST declare
what they remove or replace. Checkers and specialized models may be separated; functional
model differences require the correspondence in
[SV-COMP-011](sv-compliance.md#sv-comp-011). Prefer conditional compilation around complete
declarations or processes over expression fragments. Every delivered configuration
requires an identified filelist and set of defines.

**Rationale:** Reviewing expanded text makes its evaluation, order, and configuration
behavior explicit.

**Acceptance evidence:** A per-target define inventory and a preprocessed diff when a
functional macro changes.

**Examples.**

**Context for the correct pattern.** Module-body fragment. This define controls only an observer; the associated
functional assignments remain outside the conditional.

**Counterexample.**

```systemverilog
`ifdef ENABLE_PROTOCOL_ASSERTIONS
  assign write_enable_o = request_valid_i && authorized_i;
`else
  assign write_enable_o = request_valid_i;
`endif
```

**Why it is incorrect.** Disabling an observer define also removes functional authorization in this example.
Observation switches must not change the DUT contract; keep functional assignments independent and conditionally
compile only the intended checker.

**Example.**

```systemverilog
`ifdef ENABLE_PROTOCOL_ASSERTIONS
  a_valid_known: assert property (@(posedge clk_i)
    disable iff (!rst_ni) !$isunknown(valid_i));
`endif
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

## Types, widths, and arithmetic

---

<a id="sv-rtl-011"></a>

### SV-RTL-011: Preserve four-state hardware representation

**Applicability:** RTL.

**Requirement:** RTL signals and registers MUST use `logic` with an explicit width, or
equivalent composite types. `bit` and other two-state types MUST NOT erase X/Z at relevant
boundaries. A net kind such as `wire` MUST be used when net/resolution semantics are needed.

**Rationale:** `logic` does not imply a flip-flop, and `wire` does not imply combinational
logic. Storage follows the process; the type choice must preserve initialization and
driver observability.

`logic` is a data type; `wire` and `var` identify object kinds. Under port declaration
rules, `input logic` can be a net with a four-state type; `output logic` with an explicit
type normally declares a variable. Use `input wire logic` or `output var logic` when
needed to make the boundary explicit, qualifying the form in the chosen frontend.
A variable can have a single continuous assignment where the language permits it.
Multiple drivers and resolution require an intentional net contract. See
[SV-RTL-008](#sv-rtl-008).

**Acceptance evidence:** Type lint and X tests in a four-state simulator at relevant
boundaries; two-state simulation supplies complementary evidence.

**Examples.**

**Context for the correct pattern.** Module-body fragment preserving unknown data in the stored representation;
the enclosing block declares the clock, active-low synchronous reset, and load input.

**Counterexample.**

```systemverilog
bit [7:0] data_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni)     data_q <= '0;
  else if (load_i) data_q <= data_i;
end
```

**Why it is incorrect.** A two-state `bit` register converts X/Z input values to a two-state representation and
can hide unknown hardware behavior in simulation. The common RTL profile preserves the four-state representation
with `logic`.

**Example.**

```systemverilog
logic [7:0] data_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni)      data_q <= '0;
  else if (load_i)  data_q <= data_i;
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-012"></a>

### SV-RTL-012: Distinguish packed words from unpacked collections

**Applicability:** RTL.

**Requirement:** Words and bit representations MUST use descending packed dimensions
`[Width-1:0]`. Collections of words MUST declare their unpacked dimension explicitly,
preferably `[0:Depth-1]`. Protocol bit order MUST be documented separately.

**Rationale:** Dimension placement changes the type. A vector's direction alone does not
define byte endianness in a memory or bus.

**Acceptance evidence:** Asymmetric patterns, index bounds, and serialization/deserialization
checks; a published layout for external interfaces.

Whole unpacked-array assignment follows declaration position rather than
preserving equal numeric index values. A boundary adapter MUST state whether
lane identity is positional or numeric, and provide an explicit map when that
contract requires one. See [SV-PIT-132](sv-common-pitfalls.md#sv-pit-132) and
[Dave Rich's opposite-direction example][ref-dave-rich-s-opposite-direction-example].
For streaming serialization, document the stream direction, slice size, field
order, and treatment of any partial slice. A default one-bit reversal is not a
byte-order conversion. Qualify the selected frontend and synthesis support;
[Jonathan Bromley's streaming discussion](https://groups.google.com/g/comp.lang.verilog/c/QW8mdEJWfVY)
explains chunk ordering but does not claim tested synthesis support.

**Examples.**

**Context for the correct pattern.** Declaration fragment with positive `WordWidthBits` and `DepthEntries`.

**Counterexample.**

```systemverilog
logic words [0:15][31:0];
logic [7:0] first_byte;
assign first_byte = words[0][7:0];
```

**Why it is incorrect.** Both dimensions after the identifier are unpacked: each word is an unpacked collection of
scalar elements, not a packed 32-bit value. Its unpacked slice cannot be used as the intended packed byte
assignment. Define the packed word type first, then the unpacked memory dimension.

**Example.**

```systemverilog
localparam int unsigned WordWidthBits = 32;
localparam int unsigned DepthEntries = 16;
typedef logic [WordWidthBits-1:0] word_t;
word_t words [0:DepthEntries-1];
logic [7:0] first_byte;
assign first_byte = words[0][7:0]; // Explicit low-byte extraction.
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-013"></a>

### SV-RTL-013: Group payload fields that share validity

**Applicability:** RTL.

**Requirement:** Data and metadata accepted, retained, and discarded together MUST be
grouped in a `typedef struct packed` when that improves the boundary. Fields with
different clocks, destinations, or validity conditions MUST NOT be aggregated merely
to reduce the port count.

**Rationale:** A type should represent a semantic unit with a shared transfer event.

**Acceptance evidence:** Each field has a source, meaning, and transfer instant; the
scoreboard compares the whole transaction. See SV-ARC-003 and SV-ARC-004.

**Examples.**

**Context for the correct pattern.** Package declaration fragment; every field uses the channel's common handshake.

**Counterexample.**

```systemverilog
typedef struct {
  logic [31:0] data;
  logic [3:0] tag;
  logic last;
  logic error;
} payload_t;

payload_t payload;
logic [37:0] channel_bits;
assign channel_bits = payload;
```

**Why it is incorrect.** This interface needs a single packed 38-bit transfer, but the structure is unpacked. Its
direct assignment to the packed channel is not the required representation. The corrected packed type groups all
fields under one channel-validity contract.

**Example.**

```systemverilog
typedef struct packed {
  logic [31:0] data;
  logic [3:0] tag;
  logic last;
  logic error;
} payload_t;
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-014"></a>

### SV-RTL-014: Express literal width intentionally

**Applicability:** RTL.

**Requirement:** Datapath constants MUST have an explicit width/base or named type.
Contextual fills MUST use `'0` and `'1`. Unsized literals in generate counters or parameter
arithmetic are permitted when their promotion is reviewed.

**Rationale:** The objective is deliberate operand sizing and signedness, not mechanically
casting every number.

**Acceptance evidence:** No unresolved width diagnostics; review operand and intermediate
widths as well as the destination width.

**Examples.**

**Context for the correct pattern.** Module-body declarations and assignments for a sixteen-bit datapath.

**Counterexample.**

```systemverilog
logic [15:0] all_ones;
assign all_ones = 1'b1;
```

**Why it is incorrect.** A one-bit unsigned one is zero-extended here, producing `16'h0001`, not sixteen set bits.
Use the context-sized fill literal `'1` when every destination bit must be one.

**Example.**

```systemverilog
typedef logic [15:0] word_t;
localparam word_t HeaderMask = 16'hff00;
word_t mask;
word_t cleared;
word_t all_ones;
assign mask = HeaderMask;
assign cleared = '0;
assign all_ones = '1;
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-015"></a>

### SV-RTL-015: Make signedness explicit at every boundary

**Applicability:** RTL.

**Requirement:** Signed operations MUST declare signed operands. Mixed signed/unsigned
arithmetic MUST be resolved through deliberate extension and conversion before the
operation. `$signed` and `signed'` change interpretation; they do not automatically add
useful operand bits.

**Rationale:** Finite intermediate expressions require their own range argument,
independently of a later destination assignment.

**Acceptance evidence:** Minimum negative, maximum positive, zero, and sign-boundary
cases; a reference model with the same representation.

**Examples.**

**Context for the correct pattern.** Compare a signed eight-bit input with an unsigned eight-bit input in a
nine-bit signed domain able to represent both ranges.

**Counterexample.**

```systemverilog
// signed_i is signed [7:0]; unsigned_i is unsigned [7:0].
assign less_than_o = signed_i < unsigned_i;
```

**Why it is incorrect.** The mixed comparison uses unsigned interpretation, so a negative signed operand can
compare as a large positive value. The corrected extensions place both input ranges in a common nine-bit signed
domain.

**Example.**

```systemverilog
logic signed [8:0] signed_ext;
logic signed [8:0] unsigned_ext;
assign signed_ext = $signed({signed_i[7], signed_i});
assign unsigned_ext = $signed({1'b0, unsigned_i});
assign less_than_o = signed_ext < unsigned_ext;
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-016"></a>

### SV-RTL-016: Preserve carry and full products

**Applicability:** RTL.

**Requirement:** Addition with carry MUST reserve an extra bit before the operation;
a full product MUST reserve a width appropriate to both operands. Intentional truncation
MUST identify discarded bits and the overflow policy.

**Rationale:** The contract must account for every significant result bit, including
bits used for control, size, or authorization.

**Acceptance evidence:** Exhaustive tests at small widths and proofs/bounds at production
widths; observable carry/overflow where the contract promises them.

For array reductions, establish the element count, admitted value range and signedness,
then select a `with` expression type wide enough for the complete total. Casting the
completed `.sum()` result does not change the reduction's internal type. This differs
from context propagation into ordinary operators; do not extrapolate one casting rule
to every expression form. Qualify synthesis support or use an explicitly widened,
constant-bound loop. See [SV-PIT-112](sv-common-pitfalls.md#sv-pit-112) and
[Dave Rich's explanation of reduction expression context][ref-dave-rich-s-explanation-of-reduction-expression-cont].

**Redundant arithmetic representations.** A carry-save, signed-digit, or other
redundant datapath MUST define how its stored components decode to the advertised
value. Zero, sign, comparison, and overflow predicates MUST describe that value in
the specified exact or modular domain. A raw component test is permitted only when
its equivalence is established for that representation. Normalization or a proven
specialized predicate belongs at the control boundary; see
[SV-PIT-167](sv-common-pitfalls.md#sv-pit-167). Preserving a data result does not
by itself preserve status flags.

**Examples.**

**Context for the correct pattern.** Module-body fragment for unsigned `W`-bit operands, with elaboration
precondition `W >= 1`.

**Counterexample.**

```systemverilog
logic [W-1:0] narrow_sum;
logic [W-1:0] narrow_product;
assign narrow_sum = a + b;
assign narrow_product = a * b;
assign sum_ext = {1'b0, narrow_sum};
assign product = {{W{1'b0}}, narrow_product};
```

**Why it is incorrect.** The intermediate destinations discard carry and high product bits before the later
extensions. Widening an already truncated result cannot recover those bits. The corrected expressions preserve
full widths before storing the result.

**Example.**

```systemverilog
logic [W-1:0] a, b;
logic [W:0] sum_ext;
logic [2*W-1:0] product;
assign sum_ext = {1'b0, a} + {1'b0, b};
assign product = {{W{1'b0}}, a} * {{W{1'b0}}, b};
```

`sum_ext[W]` is unsigned carry; it is not the signed-overflow condition. Zero extension
makes the product expression's intended full width explicit.

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-017"></a>

### SV-RTL-017: Bound shifts and bit selections

**Applicability:** RTL.

**Requirement:** The contract MUST define shifts greater than or equal to the width,
operand signedness, and lost bits. Arithmetic right shift MUST operate on a signed
expression. Variable indices and part-selects MUST have established bounds before
causing effects.

**Rationale:** Control-domain validation makes shifts and selections implement the
intended operation throughout their accepted range.

**Acceptance evidence:** Shift amounts 0, `Width-1`, `Width`, and the maximum representable
value; minimum/maximum indices and invalid encodings.

**Examples.**

**Context for the correct pattern.** Module-body fragment for signed eight-bit `data_i` and unsigned four-bit
`shift_amount_i`. This contract returns zero and reports invalid for shifts of eight or more.

**Counterexample.**

```systemverilog
assign shift_valid_o = 1'b1;
assign shifted_o = data_i >> shift_amount_i;
```

**Why it is incorrect.** For the stated signed eight-bit contract, this uses a logical right shift and accepts
out-of-domain shift counts. The corrected pattern performs an arithmetic shift only within the admitted range and
returns the specified invalid result otherwise.

**Example.**

```systemverilog
assign shift_valid_o = shift_amount_i < 4'd8;
assign shifted_o = shift_valid_o
                 ? ($signed(data_i) >>> shift_amount_i)
                 : 8'sd0;
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-018"></a>

### SV-RTL-018: Define division and remainder domains

**Applicability:** RTL.

**Requirement:** The contract MUST cover zero divisors, signed minima, out-of-range
quotients, and error policy. Variable RTL division MUST have measured cost and latency;
constant division MUST also be checked for sign and rounding behavior.

A shift-based replacement for signed division MUST preserve the specified quotient
rounding, including negative values with a nonzero remainder. Arithmetic right shift
alone does not implement truncation toward zero; see
[SV-PIT-099](sv-common-pitfalls.md#sv-pit-099).

**Rationale:** Finite integer arithmetic has a specific domain, and operator syntax
alone does not establish an acceptable implementation cost.

**Acceptance evidence:** Boundary vectors, deterministic error responses, and target
synthesis reports supporting PPA decisions.

**Examples.**

**Context for the correct pattern.** Combinational module-body fragment for unsigned eight-bit operands; error
returns a zero quotient. This fragment makes no resource or latency claim about synthesis.

**Counterexample.**

```systemverilog
assign quotient_o = numerator_i / denominator_i;
assign divide_error_o = 1'b0;
```

**Why it is incorrect.** A zero denominator receives neither the required error indication nor the specified zero
quotient. The corrected branch defines this exceptional input instead of relying on division behavior outside the
contract.

**Example.**

```systemverilog
always_comb begin
  quotient_o = 8'd0;
  divide_error_o = (denominator_i == 8'd0);
  if (!divide_error_o) begin
    quotient_o = numerator_i / denominator_i;
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

**Additional technical basis:** [YosysHQ 0.66, Binary operators][ref-yosyshq-0-66-binary-operators] documents the
distinction between truncating and floored division.

---

<a id="sv-rtl-019"></a>

### SV-RTL-019: Specify fixed-point format and rounding

**Applicability:** RTL.

**Requirement:** Fixed-point operators MUST declare total width, signedness, fractional
bit count, physical scale, rounding, saturation or wrap, and error domain. Conversions
MUST use named functions or reviewed blocks.

The contract MUST identify the ordered points where rounding, saturation, or truncation
occurs. Algebraic reassociation, tree balancing, and multiply-add fusion MUST preserve
those finite-width semantics or be approved as numerical contract changes; see
[SV-PIT-084](sv-common-pitfalls.md#sv-pit-084).

The selected midpoint rule MUST be checked for both signs; adding half before a
shift does not by itself implement ties-to-even. Review the retained-bit decision
and widened intermediate in [SV-PIT-098](sv-common-pitfalls.md#sv-pit-098).

A sign change during quantization is not by itself a general overflow predicate: a negative fraction can round to
zero legally. Preserve sufficient width through the specified rounding, then compare against destination limits
before narrowing. Distinguish inexactness from range overflow and actual saturation in status outputs. A rounding
increment can cross a limit even when the pre-round quotient fits. See
[SV-PIT-136](sv-common-pitfalls.md#sv-pit-136) and [Gisselquist's concrete sign-change
failure][ref-gisselquist-s-concrete-sign-change-failure]. The source explicitly calls its own sign-only correction
incomplete; this guide uses a full range comparison for the stated conversion.

Feedback arithmetic MUST specify its finite-word-length dynamics, including permitted
zero-input behavior. Real-valued stability alone does not prove finite settling after
quantization; see [SV-PIT-150](sv-common-pitfalls.md#sv-pit-150). Where the algorithm
intentionally works modulo a power of two, preserve the ring operations and establish
the range of the decoded observable. Saturating an internal state is not an automatic
repair for wraparound; the CIC witness in [SV-PIT-151](sv-common-pitfalls.md#sv-pit-151)
shows when it destroys the required result.

Successive format conversions MUST preserve the required final rounding,
not merely implement each stage's local rounding correctly. An intermediate
nearest rounding can create a false final midpoint. Retain enough original
rounding information, round only once, or establish a staged construction
with its precision and range conditions. The round-to-odd construction in
[SV-PIT-174](sv-common-pitfalls.md#sv-pit-174) applies to its stated fixed
binary lattice with two extra fractional bits and no intervening arithmetic;
it is not a universal replacement for an externally specified rounding mode.

**Rationale:** Qm.n conventions disagree about whether the sign bit is included.
Recording `W` and `F` removes that ambiguity. A proof over real numbers still needs a
quantization and overflow argument for the finite implementation.

**Acceptance evidence:** A bit-accurate model, maximum-error/bound analysis, rounding
halfway cases, and values near the extremes.

**Examples.**

**Context for the correct pattern.** Exact wide multiplication fragment for signed `W=16`, `F=12` inputs.
The output has `W=32`, `F=24`; no narrowing occurs in this fragment.

**Counterexample.**

```systemverilog
logic signed [15:0] product_f12;
assign product_f12 = lhs_i * rhs_i;
```

**Why it is incorrect.** Multiplying two encodings with 12 fractional bits produces 24 fractional bits before
rescaling. This destination both truncates the product and labels it with an undeclared F12 interpretation. The
corrected example retains the exact 32-bit F24 product; any later narrowing needs its own rounding and overflow
policy.

**Example.**

```systemverilog
logic signed [31:0] lhs_ext;
logic signed [31:0] rhs_ext;
logic signed [31:0] product_f24;
assign lhs_ext = $signed({{16{lhs_i[15]}}, lhs_i});
assign rhs_ext = $signed({{16{rhs_i[15]}}, rhs_i});
assign product_f24 = lhs_ext * rhs_ext;
```

The reference value of either input is its signed integer encoding divided by `2^12`.
The product of the original sixteen-bit operands fits in 32 bits. A following conversion
to `W=16`, `F=12` must independently specify rounding and saturation; for example, a
selected ties-to-even mode requires explicit halfway-case handling. The label “Q4.12”
alone is insufficient without the convention.

**Technical basis:** [S01](#s01).

**Additional technical basis:** [Arm CMSIS-DSP v1.17.1 FIR
documentation][ref-arm-cmsis-dsp-v1-17-1-fir-documentation] is an illustrative primary source for explicit
intermediate precision and output conversion boundaries. The preservation requirement is this guide's policy.

**Additional technical basis:** [AMD PG149, Convergent Rounding, version
7.2][ref-amd-pg149-convergent-rounding-version-7-2] distinguishes midpoint parity from one-direction tie rules.

---

<a id="sv-rtl-020"></a>

### SV-RTL-020: Validate enum conversions and reserved values

**Applicability:** RTL.

**Requirement:** FSMs and closed selectors MUST use a typed enum. Conversions from
external bits to an enum MUST validate membership in the permitted set; a static cast
is not that validation. Reserved values MUST have a defined response.

**Rationale:** The type improves review; the input boundary still defines which bit
encodings are authorized operations.

**Acceptance evidence:** Non-enumerated encodings, handling without prohibited effects,
and legality assertions.

**Examples.**

**Context for the correct pattern.** Module-body decoder for a two-bit external selector. The enclosing block
uses `operation_legal` to qualify effects.

**Counterexample.**

```systemverilog
typedef enum logic [1:0] {Read = 2'b00, Write = 2'b01, Reject = 2'b10} operation_t;
operation_t operation;
logic operation_legal;
assign operation = operation_t'(operation_bits_i);
assign operation_legal = 1'b1;
```

**Why it is incorrect.** A static enum cast does not validate that an external encoding is an allowed command. It
accepts reserved or unknown encodings into the typed representation while falsely declaring them legal. The
corrected decoder explicitly identifies accepted values and the rejection path.

**Example.**

```systemverilog
typedef enum logic [1:0] {Read = 2'b00, Write = 2'b01, Reject = 2'b10} operation_t;
operation_t operation;
logic operation_legal;
always_comb begin
  operation = Reject;
  operation_legal = 1'b0;
  case (operation_bits_i)
    2'b00: begin operation = Read;  operation_legal = 1'b1; end
    2'b01: begin operation = Write; operation_legal = 1'b1; end
    default: begin end
  endcase
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-021"></a>

### SV-RTL-021: Make truncation explicit

**Applicability:** RTL.

**Requirement:** Size and type casts MUST express an intentional conversion; they MUST
NOT be used solely to silence a warning. A slice MUST expose a deliberate truncation
and identify the retained bits.

**Rationale:** Value preservation or loss belongs to the contract, independently of
whether a diagnostic disappears.

**Acceptance evidence:** Contract comments, proved bounds, and cases with nonzero
discarded bits.

**Examples.**

**Context for the correct pattern.** Module-body fragment defining unsigned modulo-256 output plus an overflow
indicator for a sixteen-bit input.

**Counterexample.**

```systemverilog
assign low_byte_o = value_i;
assign discarded_nonzero_o = 1'b0;
```

**Why it is incorrect.** Assigning a sixteen-bit value to the eight-bit output silently narrows it, and the fixed
flag conceals discarded nonzero bits. The corrected slice makes modulo-256 behavior explicit and reports the
discarded high bits.

**Example.**

```systemverilog
assign low_byte_o = value_i[7:0];
assign discarded_nonzero_o = |value_i[15:8];
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-022"></a>

### SV-RTL-022: Declare admissible parameter domains

**Applicability:** RTL.

**Requirement:** Width, depth, channel-count, and latency parameters MUST declare bounds
and relationships. Illegal configurations MUST fail configuration validation/elaboration
before release.

**Rationale:** A parameter's representation is not its admissible architectural domain.

**Acceptance evidence:** Positive and negative configuration matrices covering minima,
maxima, and interactions. Time-zero assertions provide supporting checks and do not
replace build validation.

**Examples.**

**Context for the correct pattern.** Python configuration-validator fragment executed before elaboration. It
rejects nonintegers as well as out-of-domain widths.

**Counterexample.**

```python
def validate_memory_config(config):
    if config["AddrWidth"] > 12 or config["DataWidth"] > 64:
        raise ValueError("Memory configuration is too large")
```

**Why it is incorrect.** The upper-bound check accepts zero, negative values, booleans, and some noninteger
values. These do not belong to the declared positive-integer domain. Validate type and both bounds before
elaboration or conversion to an unsigned parameter.

**Example.**

```python
def validate_memory_config(config):
    address_width = config["AddrWidth"]
    data_width = config["DataWidth"]
    if type(address_width) is not int or not 1 <= address_width <= 12:
        raise ValueError("AddrWidth must be an integer from 1 through 12")
    if type(data_width) is not int or not 1 <= data_width <= 64:
        raise ValueError("DataWidth must be an integer from 1 through 64")
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-023"></a>

### SV-RTL-023: Handle depth one and zero-stage pipelines

**Applicability:** RTL.

**Requirement:** `$clog2` calculations MUST handle `Depth=1` explicitly, and `Depth=0`
MUST be rejected or have its own specified semantics. A pipeline supporting `Stages=0`
MUST use a separate generate branch to avoid invalid ranges or indices.

**Rationale:** Structural edge cases need explicit representations and elaboration paths.
The associated failures are [SV-PIT-011](sv-common-pitfalls.md#sv-pit-011) and
[SV-PIT-034](sv-common-pitfalls.md#sv-pit-034).

Companion assertions also need the admitted boundary configurations. A
zero-stage datapath does not make a zero-count temporal repetition a Boolean
identity; review the checker's elaborated sequence and any explicit bypass
branch as described in [SV-VER-032](sv-compliance.md#sv-ver-032).

**Acceptance evidence:** Elaboration and tests for `Depth=1`, non-power-of-two depth,
`Stages=0/1`, and a larger configuration.

**Examples.**

**Context for the correct pattern.** Address-width fragment for a memory whose configuration validator requires
positive `Depth`.

**Counterexample.**

```systemverilog
localparam int unsigned AddrWidth = $clog2(Depth);
logic [AddrWidth-1:0] read_address;
```

**Why it is incorrect.** For `Depth=1`, `$clog2(Depth)` is zero and the declaration becomes the unintended
`[-1:0]` range. It does not create a useful zero-bit address. The corrected dimension guard supports depth one
while keeping depth-zero rejection separate.

**Example.**

```systemverilog
localparam int unsigned AddrWidth = (Depth > 1) ? $clog2(Depth) : 1;
logic [AddrWidth-1:0] read_address;
```

This dimension guard does not authorize `Depth=0`. A non-power-of-two depth still has
unused address encodings that the memory must reject. [SV-RTL-035](#sv-rtl-035) gives a
separate zero-stage generate branch.

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

## Combinational and sequential processes

---

<a id="sv-rtl-024"></a>

### SV-RTL-024: Select a process that expresses the intent

**Applicability:** RTL.

**Requirement:** Combinational logic MUST use `assign` or `always_comb`. Edge-triggered
state MUST use `always_ff`. Latches MAY use `always_latch` only in cells or blocks
explicitly approved by the profile.

**Rationale:** The process kind exposes intent and enables diagnostics; assignments and
clock behavior still require review.

**Acceptance evidence:** No unexpected inferred latches and no multiple functional
clocks/events updating the same register.

Check combinational evaluation from initial inputs without relying on an
incidental time-zero transition or source-file process ordering. The historical
[comp.lang.verilog discussion by Stephen Williams, Jonathan Bromley, Jan Decaluwe,
and Steven Sharp](https://groups.google.com/g/comp.lang.verilog/c/ndhNNWaDxM8)
explains why startup ordering is a poor substitute for an explicit process kind.
Its Verilog-2001 initialization rules and then-current synthesis limitations
must not be imported as current SystemVerilog rules. Current profile support
remains subject to [SV-RTL-001](#sv-rtl-001); simulation startup evaluation does
not establish physical reset behavior.

**Examples.**

**Context for the correct pattern.** Module-body fragment for an eight-bit enabled register with synchronous
active-low reset; its combinational next value and stored state have separate roles.

**Counterexample.**

```systemverilog
always_latch begin
  if (!rst_ni)     data_q <= '0;
  else if (load_i) data_q <= data_i;
end
```

**Why it is incorrect.** The stated service is an edge-triggered register, but this process describes a
level-sensitive latch. The corrected next-value expression and `always_ff` make the clocked storage contract
explicit.

**Example.**

```systemverilog
logic [7:0] data_d, data_q;
assign data_d = load_i ? data_i : data_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) data_q <= '0;
  else         data_q <= data_d;
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-025"></a>

### SV-RTL-025: Give each variable one owner

**Applicability:** RTL.

**Requirement:** Each RTL variable MUST have one owning process. Reset, functional
updates, debug, and test mode MUST be arbitrated by that owner or by an appropriate
primitive. Multiple drivers are permitted only for intentional resolved nets at physical
boundaries.

**Rationale:** Register update priority belongs in an explicit implementation contract.

**Acceptance evidence:** Driver lint, elaboration, and review of debug/DFT muxes and reset.

**Examples.**

**Context for the correct pattern.** One owning process for an eight-bit register; reset has highest priority,
then an already-authorized debug write, then the functional load.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni)     data_q <= '0;
  else if (load_i) data_q <= data_i;
end
always_ff @(posedge clk_i) begin
  if (debug_write_accept) data_q <= debug_data_i;
end
```

**Why it is incorrect.** Two processes own the same variable, and a coincident debug write and functional load
have no single declared priority. The corrected owning process expresses reset, debug, and functional priority in
one place.

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    data_q <= '0;
  end else if (debug_write_accept) begin
    data_q <= debug_data_i;
  end else if (load_i) begin
    data_q <= data_i;
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-026"></a>

### SV-RTL-026: Use nonblocking assignments for state

**Applicability:** RTL.

**Requirement:** State updates in `always_ff` MUST use `<=`. Combinational calculations
in `always_comb` MUST use `=`. A state variable MUST NOT receive both assignment kinds.
Next-state calculation SHOULD be separate when the logic exceeds a simple enable/mux.

**Rationale:** Event scheduling must preserve reads of the old state and avoid dependency
on process execution order.

**Acceptance evidence:** Assignment lint, multistage examples, and tests observing the
required per-edge advancement.

**Examples.**

**Context for the correct pattern.** Two-stage, eight-bit fixed-cycle pipeline with synchronous active-low reset.
Both updates read pre-edge values.

**Counterexample.**

```systemverilog
logic [7:0] first_q, second_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    first_q = '0;
    second_q = '0;
  end else begin
    first_q = data_i;
    second_q = first_q;
  end
end
```

**Why it is incorrect.** The second blocking assignment reads the just-updated first variable, collapsing the
intended two-stage behavior. Nonblocking state assignments let both stages sample pre-edge values.

**Example.**

```systemverilog
logic [7:0] first_q, second_q;
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    first_q <= '0;
    second_q <= '0;
  end else begin
    first_q <= data_i;
    second_q <= first_q;
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-027"></a>

### SV-RTL-027: Assign complete defaults with a defined policy

**Applicability:** RTL.

**Requirement:** `always_comb` MUST assign all its outputs on every path. Defaults MUST
represent next-state retention or a functionally safe output, according to the contract.
Arbitrary defaults MUST NOT conceal an illegal input.

**Rationale:** Combinational completeness and independent legality checking serve
separate purposes.

**Acceptance evidence:** No unintended latches in reports and independent assertions for
forbidden conditions.

**Examples.**

**Context for the correct pattern.** Module-body fragment for a two-bit command. The contract accepts `00` as
no-op and `01` as write; all other encodings produce an explicit error with no write.

**Counterexample.**

```systemverilog
always_comb begin
  if (command_i == 2'b01) begin
    write_enable_o = command_accept;
    command_error_o = 1'b0;
  end
end
```

**Why it is incorrect.** Other command values leave both outputs unassigned. The process therefore does not
implement the required combinational no-op and explicit rejection behavior. Defaults plus complete decoding define
every path.

**Example.**

```systemverilog
always_comb begin
  write_enable_o = 1'b0;
  command_error_o = 1'b0;
  case (command_i)
    2'b00: begin end
    2'b01: write_enable_o = command_accept;
    default: command_error_o = command_accept;
  endcase
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-028"></a>

### SV-RTL-028: Write combinational dependencies in calculation order

**Applicability:** RTL.

**Requirement:** Dependencies inside `always_comb` MUST be written in calculation order;
temporaries MUST be assigned before being read. The implementation MUST NOT depend on
the block executing again to repair a prior-value read of a variable it also writes.

**Rationale:** Implicit sensitivity and scheduling require explicit data dependencies.

**Acceptance evidence:** Read-before-write analysis and tests after simultaneous input
changes; split expressions or use `assign` where that clarifies the dependency.

**Examples.**

**Context for the correct pattern.** Module-body fragment for two unsigned eight-bit inputs.

**Counterexample.**

```systemverilog
logic [8:0] sum_ext;
logic sum_parity;
always_comb begin
  sum_parity = ^sum_ext;
  sum_ext = {1'b0, lhs_i} + {1'b0, rhs_i};
end
```

**Why it is incorrect.** Parity is calculated from the previous `sum_ext` value before the block updates it. A
variable written by the process is not a mechanism for retriggering that process to repair its calculation order.
Compute the sum before its dependent parity.

**Example.**

```systemverilog
logic [8:0] sum_ext;
logic sum_parity;
always_comb begin
  sum_ext = {1'b0, lhs_i} + {1'b0, rhs_i};
  sum_parity = ^sum_ext;
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-029"></a>

### SV-RTL-029: Make next-state priorities explicit

**Applicability:** RTL.

**Requirement:** Priority among reset, flush, error, transfer, and counter updates MUST
appear in one understandable flow. Multiple nonblocking assignments to the same register
within one cycle SHOULD be avoided; when unavoidable, priority MUST be documented and
verified.

**Ordered operations within one cycle.** When several lanes implement an ordered
sequence of abstract operations, derive each lane's observations from the state
after all older accepted lanes. Computing only the final next-state array does
not repair an earlier incorrect intermediate observation. In a multi-instruction
rename group, a younger source and its displaced destination mapping must both
select the youngest applicable older lane's mapping; invalid or unaccepted lanes
must have no effect. Check dependency chains and repeated destinations within one
group, including the displaced mappings later used for resource release.

The BOOM maintainers' [Rename Stage](https://docs.boom-core.org/en/latest/sections/rename-stage.html),
Figure 15 caption and Stale Destination Specifiers section, supplies the superscalar
bypass and later-release context. The lane-order formulation is this guide's
integration requirement; it is not a statement that nonblocking assignments
execute instruction semantics sequentially.

**Rationale:** A local source edit must not silently redefine the priority of simultaneous
events.

**Acceptance evidence:** Every relevant pair of simultaneous events, especially enqueue
plus dequeue and clear plus increment.

Target inference templates MUST preserve the specified priority among reset, enable,
and other controls. In particular, moving synchronous reset underneath a functional
enable changes behavior when reset is asserted while the enable is low. If the required
priority differs from the primitive's native priority, accept or optimize the extra
logic while preserving the contract; do not change semantics just to obtain a dedicated
control pin. Recheck any constraint that depends on the resulting pin mapping.

**Additional technical basis:** [Altera Quartus Prime Pro 25.1, Secondary Register Control
Signals](https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/secondary-register-control-signals-such-as-clear-and-clock-enable)
describes native priority and emulation consequences. This is target guidance, not a
universal rule that every RTL reset belongs inside clock enable.

**Examples.**

**Context for the correct pattern.** Next-state fragment for an occupancy counter. `push_accept`/`pop_accept`
already include capacity checks; the owning sequential block handles reset. Flush takes
priority over transfers, and simultaneous accepted push/pop preserves occupancy.

**Counterexample.**

```systemverilog
always_comb begin
  count_d = count_q;
  if (flush_i) begin
    count_d = '0;
  end else begin
    if (push_accept) count_d = count_q + 1'b1;
    if (pop_accept)  count_d = count_q - 1'b1;
  end
end
```

**Why it is incorrect.** When push and pop are both accepted, the later assignment decrements occupancy instead of
leaving it unchanged. The corrected joint event decoding preserves occupancy for simultaneous transfers and
retains explicit flush priority.

**Example.**

```systemverilog
always_comb begin
  count_d = count_q;
  if (flush_i) begin
    count_d = '0;
  end else begin
    case ({push_accept, pop_accept})
      2'b10: count_d = count_q + 1'b1;
      2'b01: count_d = count_q - 1'b1;
      default: begin end
    endcase
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-030"></a>

### SV-RTL-030: Complete case behavior and review qualifiers

**Applicability:** RTL.

**Requirement:** Cases MUST define behavior for every admissible input and a `default`
for remaining inputs unless an exception is proved and recorded. `unique`, `unique0`,
and `priority` MUST be used only when their promises hold; their diagnostics MUST be
enabled.

**Rationale:** Qualifiers communicate promises to simulation and synthesis. An independent
legality property remains necessary where required by the contract.

| Case qualifier | Checks multiple matches | Checks no match without `default` |
| --- | --- | --- |
| `unique` | Yes. | Yes. |
| `unique0` | Yes. | No. |
| `priority` | No; order remains significant. | Yes. |

`default` does not remove overlap checking for `unique`/`unique0`. These qualifiers do not
complete combinational assignments themselves. The table describes their semantic intent;
confirm the diagnostics actually enabled by the simulator and project options.

**Acceptance evidence:** Zero-match and multiple-match cases, plus review of how synthesis
uses the promise.

A data selector MUST distinguish required priority from mutual exclusion. An ordered
`if` chain communicates priority; a parallel rewrite is admissible only when overlapping
conditions have defined equivalent behavior or are excluded by an established contract.
Do not introduce `unique` or a synthesis parallel-case promise solely to reduce logic
depth. Conversely, avoid accidental priority when the interface selects one binary
alternative. Inspect the mapped structure before claiming a timing improvement.

**Additional technical basis:** [Altera Quartus Prime Pro 25.1, Priority
Multiplexers](https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/priority-multiplexers)
distinguishes selector intent and possible logic depth; actual mapping remains target
and tool dependent.

**Examples.**

**Context for the correct pattern.** FSM transition fragment; `state_t` declares `Idle`, `Busy`, and `Fault`.
The separate assertion checks membership even though the `case` has a `default`.

**Counterexample.**

```systemverilog
always_comb begin
  unique case (state_q)
    Idle: state_d = start_i ? Busy : Idle;
    Busy: state_d = done_i ? Idle : Busy;
  endcase
end
```

**Why it is incorrect.** The declared `Fault` state and other encodings have no assignment or recovery branch.
`unique` diagnoses particular promise violations when enabled; it does not supply the missing behavior. The
corrected case is complete and checks state membership independently.

**Example.**

```systemverilog
always_comb begin
  state_d = state_q;
  unique case (state_q)
    Idle: if (start_i) state_d = Busy;
    Busy: if (done_i)  state_d = Idle;
    Fault: state_d = Fault;
    default: state_d = Fault;
  endcase
end

a_legal_state: assert property (@(posedge clk_i)
  disable iff (!rst_ni) state_q inside {Idle, Busy, Fault});
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-031"></a>

### SV-RTL-031: Keep unknowns visible in decoders

**Applicability:** RTL.

**Requirement:** `casex` is prohibited in project-owned RTL. `casez` MAY be used only for
an intentional masked pattern, accompanied by known-value and overlap validation.
Security decoders MUST use exact comparisons and a safe response.

**Rationale:** A decoder must preserve the distinction between an authorized encoding
and an unknown or reserved input. See [SV-PIT-021](sv-common-pitfalls.md#sv-pit-021).

**Acceptance evidence:** X/Z injection in four-state simulation and overlapping-pattern
tests.

**Examples.**

**Context for the correct pattern.** Exact opcode decoder fragment; the enclosing block qualifies use of its
outputs with an accepted request.

**Counterexample.**

```systemverilog
always_comb begin
  allow_read = 1'b0;
  allow_write = 1'b0;
  decode_error = 1'b0;
  casex (opcode_i)
    4'h1: allow_read = 1'b1;
    4'h2: allow_write = 1'b1;
    default: decode_error = 1'b1;
  endcase
end
```

**Why it is incorrect.** `casex` treats unknown selector bits as wildcards; an opcode such as `4'b000x` can match
the read encoding. The exact case decoder routes that unknown value to the defined rejection path instead of
granting a decoded operation.

**Example.**

```systemverilog
always_comb begin
  allow_read = 1'b0;
  allow_write = 1'b0;
  decode_error = 1'b0;
  case (opcode_i)
    4'h1: allow_read = 1'b1;
    4'h2: allow_write = 1'b1;
    default: decode_error = 1'b1;
  endcase
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-032"></a>

### SV-RTL-032: Define product behavior without assigning X

**Applicability:** RTL.

**Requirement:** Project-owned synthesizable RTL MUST NOT assign X as an optimization
shortcut or error mechanism. Errors MUST have defined output/state and an assertion.
DV models MAY deliberately produce X to test a boundary, with that purpose identified.

**Rationale:** Simulation unknowns and synthesis don't-cares have different roles; the
product's response must be defined independently of either mechanism.

**Acceptance evidence:** Classification of X/Z assignments and comparison of synthesis
and verification assumptions.

**Examples.**

**Context for the correct pattern.** Module-body fragment. `request_accept` is a valid accepted request;
`operation_legal` and `write_requested` belong to its already-decoded payload.

**Counterexample.**

```systemverilog
assign write_enable_o = operation_legal
                      ? (request_accept && write_requested)
                      : 1'bx;
assign response_error_o = request_accept && !operation_legal;
```

**Why it is incorrect.** The illegal-operation path assigns X to an external-effect enable. That is not a defined
rejection response and may become an optimization freedom in synthesis. The corrected implementation
deterministically suppresses the write while reporting the accepted request's error.

**Example.**

```systemverilog
assign write_enable_o = request_accept && operation_legal && write_requested;
assign response_error_o = request_accept && !operation_legal;
a_reject_has_no_write: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (request_accept && !operation_legal) |-> (!write_enable_o && response_error_o));
```

This observer checks the specified rejection response; an invalid request need not be a
test failure when rejection is supported behavior.

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-033"></a>

### SV-RTL-033: Distinguish logical equality from case equality

**Applicability:** RTL.

**Requirement:** Functional comparisons of known data MUST express the intended
mathematical operation. `===`/`!==` MAY be used in checkers to detect X/Z; they MUST NOT
legitimize unknown states in the functional path. Assertions MUST check known values
separately where required.

**Rationale:** `==` can yield X, whereas `===` produces a defined result treating X/Z as
symbols. Initialization and known-value contracts remain independent requirements.

**Acceptance evidence:** Relevant combinations of known/unknown operands and review of
two-state modeling limits.

Treat wildcard equality (`==?`/`!=?`) and integral `inside` as separate
comparison contracts: X/Z bits on the right are wildcard positions, including
when the right-hand value is supplied dynamically. A left-side unknown is not
itself a wildcard, but a wildcard on the right can mask that position. Exact
known-value observers MUST reject unknown operands before accepting equality;
intentional static decode masks require their own documented input contract.
See [SV-PIT-134](sv-common-pitfalls.md#sv-pit-134) and
[Shalom Bresticker's inside-operator clarification](https://www.accellera.org/images/eda/sv-bc/10476.html).

**Examples.**

**Context for the correct pattern.** Functional comparison plus an observer, in a module with same-width operands
and separately checked known `valid_i`.

**Counterexample.**

```systemverilog
assign equal_o = (lhs_i === rhs_i);
```

**Why it is incorrect.** For this functional numeric comparator, equal X/Z patterns must not be accepted as
evidence of valid equal operands. Case equality produces a definite match for such patterns. Use ordinary equality
for the function and a separate known-value observer for its admitted inputs.

**Example.**

```systemverilog
assign equal_o = (lhs_i == rhs_i);
a_operands_known: assert property (@(posedge clk_i)
  disable iff (!rst_ni) valid_i |-> !$isunknown({lhs_i, rhs_i}));
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-053"></a>

### SV-RTL-053: Distinguish Boolean, bitwise, and reduction operations

**Applicability:** RTL, checkers, and reference models.

**Requirement:** Control conditions MUST be one-bit Boolean expressions. Logical
`&&`, `||`, and `!`, bitwise `&`, `|`, `^`, and `~`, and unary reductions MUST be selected
according to the intended operation. For a vector predicate, explicitly identify whether
it means any bit, all bits, parity, equality, or an interval. Use parentheses to separate
reductions from logical terms.

Transformations involving replicated masks or multiplexers MUST preserve the required
four-state behavior. Equivalence for 0/1 inputs alone does not establish equivalence for
X/Z. The recurring operator-substitution scenario is
[SV-PIT-056](sv-common-pitfalls.md#sv-pit-056).

**Rationale:** Explicit predicates make the selected bit relationship reviewable.

**Acceptance evidence:** Asymmetric and disjoint patterns, zero, all bits active, and
unknown inputs in the four-state profile. Two-state testing does not validate X/Z semantics.

**Examples.**

**Context for the correct pattern.** Module-body expressions; masks are equally sized packed vectors, and
`valid`/`ready` are scalar channel controls declared by the surrounding block.

**Counterexample.**

```systemverilog
assign has_match = request_mask && grant_mask;
```

**Why it is incorrect.** Logical AND asks whether both vectors are nonzero, not whether their set bits intersect.
For `0001` and `0010` it reports true despite no overlap. The corrected mask intersection followed by reduction OR
implements the intended predicate.

**Example.**

```systemverilog
assign any_pending = |pending_mask;
assign all_granted = &grant_mask;
assign matching_mask = request_mask & grant_mask;
assign transfer = valid && ready;
assign has_match = |(request_mask & grant_mask);
```

**Technical basis:** lowRISC RTL, Logical vs Bitwise,
with this guide's acceptance policy and original examples.

---

<a id="sv-rtl-034"></a>

### SV-RTL-034: Bound loops and functions by their hardware cost

**Applicability:** RTL.

**Requirement:** Synthesizable loops MUST have structural bounds and cost defined by
the profile. Combinational functions MUST be `automatic`, without hidden state or timing.
Recursion, dynamic arrays, queues, and classes MUST NOT appear in the common RTL profile.

Functions MUST have an explicit return type, and every argument MUST declare its type
and direction without inheriting them unintentionally from a prior argument. Prefer
inputs and a return value for pure functions. `automatic` does not make a global side
effect pure. For DV lifetime and concurrency, see
[SV-VER-025](sv-compliance.md#sv-ver-025).

A search or selection function MUST preserve the distinction between a valid result and no result. Return a packed
success/index result, an explicitly out-of-domain sentinel with sufficient width, or another documented
representation whose consumers check success before causing effects. An in-range default index alone is not a
no-match indication. For count functions, distinguish the exact domain `0..N` from an index domain `0..N-1`; see
[SV-PIT-147](sv-common-pitfalls.md#sv-pit-147).

**Rationale:** A bounded RTL loop can replicate hardware; structural cost must remain
visible independently of the source's procedural appearance.

**Acceptance evidence:** Elaboration bounds, resource counts, and absence of global
side effects in combinational functions.

**Examples.**

**Context for the correct pattern.** Pure module-local function; `W >= 1` is a validated constant parameter.

**Counterexample.**

```systemverilog
function logic calculate_parity(input logic [W-1:0] word);
  logic parity = 1'b0;
  for (int unsigned bit_idx = 0; bit_idx < W; bit_idx++) begin
    parity = parity ^ word[bit_idx];
  end
  return parity;
endfunction
```

**Why it is incorrect.** This static function initializes its static local once, so later calls can accumulate the
prior call's parity. It is not the required pure combinational function. The corrected automatic function
explicitly initializes its local accumulator on each call and keeps a structural loop bound.

**Example.**

```systemverilog
function automatic logic calculate_parity(input logic [W-1:0] word);
  logic parity;
  parity = 1'b0;
  for (int unsigned bit_idx = 0; bit_idx < W; bit_idx++) begin
    parity = parity ^ word[bit_idx];
  end
  return parity;
endfunction : calculate_parity
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-035"></a>

### SV-RTL-035: Name generate branches and isolate configurations

**Applicability:** RTL.

**Requirement:** Each generate branch and loop MUST have a stable `gen_*` label.
Parameters MUST select complete structures without references to absent indices or
instances. Unconditional standalone generate blocks without `if`, `for`, or `case`
MUST NOT be used.

**Rationale:** Constraints, `bind`, debug, and evidence depend on stable hierarchy and
well-defined variant boundaries.

**Acceptance evidence:** Elaborate each admitted branch and review constraint/checker
paths for every variant.

**Examples.**

**Context for the correct pattern.** Wrapper-body fragment using the accompanied `elastic_pipeline`; `PayloadT`
and all port types are declared consistently by the wrapper. Only the selected branch
is elaborated.

**Counterexample.**

```systemverilog
PayloadT stage_q [0:Stages-1];
always_ff @(posedge clk_i) begin
  stage_q[0] <= in_payload_i;
  for (int unsigned stage_idx = 1; stage_idx < Stages; stage_idx++) begin
    stage_q[stage_idx] <= stage_q[stage_idx-1];
  end
end
assign out_payload_o = stage_q[Stages-1];
```

**Why it is incorrect.** The storage and final index are formed even when `Stages=0`; this does not implement a
zero-storage bypass and produces an unintended range/index. Separate named elaboration branches ensure that only
the valid configuration's structure exists.

**Example.**

```systemverilog
if (Stages == 0) begin : gen_bypass
  assign in_ready_o = rst_ni && out_ready_i;
  assign out_valid_o = rst_ni && in_valid_i;
  assign out_payload_o = in_payload_i;
end else begin : gen_buffered
  elastic_pipeline #(.PayloadT(PayloadT), .Stages(Stages)) u_pipeline (
    .clk_i(clk_i), .rst_ni(rst_ni),
    .in_valid_i(in_valid_i), .in_ready_o(in_ready_o),
    .in_payload_i(in_payload_i),
    .out_valid_o(out_valid_o), .out_ready_i(out_ready_i),
    .out_payload_o(out_payload_o)
  );
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-036"></a>

### SV-RTL-036: Express RTL latency through state and clocks

**Applicability:** RTL.

**Requirement:** `#` delays, `wait`, and stimulus events MUST NOT model physical delay in
production RTL. Pipeline latency MUST be described through state and clock behavior;
physical constraints belong to the timing flow. Functional `initial` blocks MAY be used
only when explicitly supported by the target profile.

**Rationale:** A clocked implementation and its timing constraints define the hardware
contract. FPGA initialization is a target choice, not a portable ASIC reset.

**Acceptance evidence:** Synthesis without functional logic discarded due to behavioral
timing; separate review of configuration assertions in `initial` blocks.

Propagation-delay chains and self-clearing asynchronous feedback MUST NOT define a
pulse-width contract in the portable synchronous profile. Synthesis can remove a
Boolean-redundant chain, and preserving it does not establish physical pulse width.
Use clocked state for a whole-cycle pulse; qualify a dedicated primitive for a genuine
subcycle requirement. See [SV-PIT-114](sv-common-pitfalls.md#sv-pit-114) and
[Altera Quartus Prime Pro 25.1, Use Synchronous Pulse
Generators][ref-altera-quartus-prime-pro-25-1-use-synchronous-pulse].

**Examples.**

**Context for the correct pattern.** Module-body fragment for one cycle of latency on a same-clock, eight-bit
sample stream, with synchronous active-low reset.

**Counterexample.**

```systemverilog
assign #10 sample_q = sample_i;
assign #10 sample_valid_q = sample_valid_i;
```

**Why it is incorrect.** A simulation time delay is not a portable implementation of one clock cycle of RTL
storage. Its meaning depends on time units and it does not sample at the clock edge. The corrected register
expresses latency through clocked state.

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    sample_q <= '0;
    sample_valid_q <= 1'b0;
  end else begin
    sample_q <= sample_i;
    sample_valid_q <= sample_valid_i;
  end
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-052"></a>

### SV-RTL-052: Distinguish initialization from continuous assignment

**Applicability:** RTL and its subroutines; the lifetime distinction also applies to DV.

**Requirement:** Signals that track inputs MUST be driven by `assign` or an appropriate
combinational process. Static-lifetime variable initialization MUST NOT replace that
logic: it executes once. Automatic-variable initialization occurs on entry to the
corresponding activation lifetime and may form part of a pure function's calculation.
Neither form changes the variable into a continuously driven net.

In combinational functions, declaring a temporary and then assigning it in the
calculation sequence SHOULD be preferred for clarity. FPGA state initialization is
permitted only by the target profile, with its power-up/configuration effect identified.
It is distinct from local reset and does not establish the same behavior for ASICs.
The extended initializer failure analysis is in
[SV-PIT-055](sv-common-pitfalls.md#sv-pit-055).

**Rationale:** The declaration must communicate whether it creates storage with an
initial value or a signal that tracks its drivers.

**Acceptance evidence:** Review variable initializers and test input changes after time
zero. For FPGA initialization, check the inferred attribute/initial state and its
relationship to each reset.

**Examples.**

**Context for the correct pattern.** Module-body fragment; `select_i` and `payload_i` are scalar inputs.

**Counterexample.**

```systemverilog
logic selected = select_i & payload_i;
```

**Why it is incorrect.** For this module-scope variable, the declaration initializes static storage; it does not
recompute `selected` whenever either input changes. The corrected declaration plus continuous assignment expresses
the intended combinational relationship.

**Example.**

```systemverilog
logic selected;
assign selected = select_i & payload_i;
```

**Technical basis:** [Google, Use logic for synthesis][ref-google-use-logic-for-synthesis]
and [AMD UG901, Initial Values](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/Initial-Values).
Separating the declaration from `assign` is this guide's clarity policy.

---

## Reset, clocks, FSMs, and resources

---

<a id="sv-rtl-037"></a>

### SV-RTL-037: Define reset policy per domain

**Applicability:** RTL.

**Requirement:** Each domain MUST declare synchronous or asynchronous reset, polarity,
minimum duration, priority, reset values, and effects on transactions. Asynchronous reset
MUST have domain-synchronized release or an approved mechanism addressing recovery/removal.

The startup plan MUST separately identify prerequisites for the first functional
event: available clocks, configuration, memory initialization, I/O calibration,
training, and policy validity where applicable. A generic reset-release or
`init_done` signal MUST NOT substitute for a missing prerequisite. Document whether
each completion remains valid across warm reset, suspend, or power changes.
[Microchip's PolarFire power-up guide, DS60001676M][ref-microchip-s-polarfire-power-up-guide-ds60001676m]
provides a target-specific example: relevant I/O-bank calibration precedes DDR
training in addition to device initialization. In that guide, `AUTOCALIB_DONE`
confirms the end of the sequence enabling calibration engines; it does not establish
completed calibration of every bank. Observe the relevant `BANK_#_CALIB_STATUS`
as specified in sections 2.6–2.7. Use the qualified primitive and sequencing for the
selected target; this is not a universal AND-gate reset recipe.

**Rationale:** lowRISC selects active-low asynchronous reset, but every FPGA family,
SRAM, and cell library still needs its own applicable policy.

**Acceptance evidence:** Reset plan, RDC analysis, applicable timing, and assertion/release
tests with traffic and different domain ordering.

**Examples.**

**Context for the correct pattern.** Behavioral fragment for asynchronous assertion and two-edge release in the
destination domain. The adopting project must qualify synchronizer cells, placement,
reset timing, and reliability; this fragment alone does not perform that qualification.

**Counterexample.**

```systemverilog
assign rst_domain_no = rst_async_ni;
```

**Why it is incorrect.** Directly forwarding the asynchronous reset does not implement the required
destination-clock release sequence. The corrected behavioral pattern synchronizes release; the selected physical
reset/synchronizer implementation still requires qualification.

**Example.**

```systemverilog
logic [1:0] reset_release_q;
always_ff @(posedge clk_i or negedge rst_async_ni) begin
  if (!rst_async_ni) reset_release_q <= 2'b00;
  else               reset_release_q <= {reset_release_q[0], 1'b1};
end
assign rst_domain_no = reset_release_q[1];
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03), [S09](#s09), [S10](#s10).

---

<a id="sv-rtl-038"></a>

### SV-RTL-038: Initialize control and isolate invalid data

**Applicability:** RTL.

**Requirement:** Controls affecting validity, authorization, or external effects MUST
have a defined reset state. Datapaths MAY omit reset when their non-observability until
valid is demonstrated. If the contract promises a zero output, that value MUST be
produced even when internal data storage is not reset.

When a datapath must update independently of control reset, its process MUST express
that update policy independently. Omitting a datapath assignment from a reset branch
while retaining it under `else` describes a reset-controlled hold. Check the inferred
enable or feedback path; see [SV-PIT-082](sv-common-pitfalls.md#sv-pit-082).

For FPGA, the state loaded at device configuration and the release of execution MUST
be treated separately from later local resets. Critical controllers require a stable
clock and release appropriate to the domain. The selected device family and flow define
the implementation technique ([AMD UG949, S12](#s12)).

**Rationale:** Control validity and data initialization have different implementation
costs and security obligations. Retained data still requires a confidentiality argument.

**Acceptance evidence:** Validity-gating properties, post-reset X tests, and analysis of
retained-state confidentiality.

**Examples.**

**Context for the correct pattern.** Module-body fragment for eight-bit data with synchronous control reset.
Invalid output is zero; the retained payload is observable only after a new load.

**Counterexample.**

```systemverilog
logic [7:0] payload_q;
logic payload_valid_q;
always_ff @(posedge clk_i) begin
  if (load_i) payload_q <= payload_i;
  if (!rst_ni)     payload_valid_q <= 1'b0;
  else if (load_i) payload_valid_q <= 1'b1;
end
assign payload_o = payload_q;
assign payload_valid_o = payload_valid_q;
```

**Why it is incorrect.** This contract requires zero on the invalid output, but the unmasked port exposes retained
or uninitialized payload bits while validity is low. The corrected output qualification enforces the specified
observation policy without claiming that storage was erased.

**Example.**

```systemverilog
logic [7:0] payload_q;
logic payload_valid_q;
always_ff @(posedge clk_i) begin
  if (load_i) payload_q <= payload_i;
end
always_ff @(posedge clk_i) begin
  if (!rst_ni)     payload_valid_q <= 1'b0;
  else if (load_i) payload_valid_q <= 1'b1;
end
assign payload_o = payload_valid_q ? payload_q : 8'd0;
assign payload_valid_o = payload_valid_q;
```

This is output-validity control, not zeroization of the retained storage.

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03), [S09](#s09).

**Additional technical basis:** The reset-process distinction is supported by [AMD UG949, Issues When Trying to
Eliminate Reset in HDL Code][ref-amd-ug949-issues-when-trying-to-eliminate-reset-in-h].

---

<a id="sv-rtl-039"></a>

### SV-RTL-039: Distinguish clock enable from clock gating

**Applicability:** RTL.

**Requirement:** A clock enable SHOULD implement a local functional condition. Clocks
MUST NOT be generated by arbitrary RTL AND/OR gates. ASIC gating, clock muxes, and FPGA
global clock resources MUST use approved wrappers and cells, including their test-mode
behavior.

In the common portable synchronous profile, rate reduction SHOULD use the parent
clock with a clock enable. Ripple stages, combinationally decoded counter states,
and fabric-delay chains MUST NOT directly create functional clocks or a pulse-width
contract. Actual divided clocks MUST use qualified PLL/divider/clock-network resources
or a reviewed synchronous-divider implementation, with a declared generated-clock
waveform, pulse-width limits, reset/startup behavior, and test-mode contract. A counter
output used as a clock belongs to that qualified clock structure; naming it as data
or deriving it from a flip-flop does not remove the clock-distribution obligations.

A clock mux integration MUST preserve its source-activity, relation, control-pin,
and switching-completion conditions. Where normal switching needs edges from both
sources, a source MUST remain enabled until the required handoff has completed.
Stopped-clock recovery requires a separately qualified mode. Select, enable, and
bypass pins MUST NOT be treated as interchangeable: their timing and glitch
behavior can differ. See [SV-PIT-101](sv-common-pitfalls.md#sv-pit-101).

**Rationale:** Clock-control implementation must preserve pulse integrity, reset behavior,
and the assumptions used for progress.

**Acceptance evidence:** Generated-clock reports, gating analysis, STA, CDC, and test-mode
behavior.

**Examples.**

**Context for the correct pattern.** Module-body fragment using a clock enable for a local counter; reset is
synchronous and active low. The counter's wrap behavior is explicitly modulo its width.

**Counterexample.**

```systemverilog
logic gated_clk;
assign gated_clk = clk_i && count_enable_i;
always_ff @(posedge gated_clk) begin
  if (!rst_ni) enabled_cycles_q <= '0;
  else         enabled_cycles_q <= enabled_cycles_q + 1'b1;
end
```

**Why it is incorrect.** An arbitrary enable transition while `clk_i` is high can create a clock edge in this
fabric gate. Use a clock enable for this local register, or a separately qualified clock-gating primitive when the
architecture actually requires gating.

**Example.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    enabled_cycles_q <= '0;
  end else if (count_enable_i) begin
    enabled_cycles_q <= enabled_cycles_q + 1'b1;
  end
end
```

**Technical basis:** [S01](#s01), [S09](#s09), [S10](#s10), and
[Altera, Avoid Asynchronous Clock Division][ref-altera-avoid-asynchronous-clock-division].
The stated obligation is this guide's policy, with target-specific generated-clock
implementations qualified under their actual device and timing flow.

**Additional technical basis:** [Altera parameterizable macros v24.3, glitchless clock
mux][ref-altera-parameterizable-macros-v24-3-glitchless-clock] specifies source activity and relation conditions;
[AMD UG572 revision 1.11, BUFGCTRL][ref-amd-ug572-revision-1-11-bufgctrl] describes distinct CE/S/IGNORE behavior.
Apply the chosen primitive's conditions, not a universal mux timing bound.

---

<a id="sv-rtl-040"></a>

### SV-RTL-040: Give CDC a protocol and a physical implementation

**Applicability:** RTL.

**Requirement:** Clock crossings MUST use reviewed structures appropriate to the
information: level, pulse, transaction, or stream. A coherent bus MUST NOT be synchronized
by independently applying two flip-flops to each bit. Pulses MUST have a width/rate
contract or a handshake.

The source cone, synchronizer stages, and destination fanout MUST be reviewed as one
crossing. A combinational source decode feeding a standard level synchronizer MUST
be registered or supported by an explicitly justified hazard-free implementation.
An unresolved first stage MUST NOT drive functional consumers. Consumers that need
one cycle-coherent control in a destination domain MUST share the qualified resolved
observation, or have an explicit protocol tolerating independent observation cycles.
Separately synchronizing the same control into the same domain does not establish
that coherence. Crossings into different destination domains remain separate qualified
crossings. Preserve these properties through synthesis and physical implementation;
see [SV-PIT-067](sv-common-pitfalls.md#sv-pit-067).

Where a profile allocates a quantitative metastability budget, each physical
synchronizer chain MUST have a justified device/cell model, input-transition rate,
receiving-clock modes, available settling time, and operating conditions. Review
actual implementation timing; register count alone is insufficient. Inventory all
relevant chains and combine assessed failure rates using the declared system
failure model, rather than treating the minimum individual MTBF as the design
MTBF. Record common-cause/dependence limitations, recovery or diagnostic
assumptions, and any excluded population. Do not reuse unrelated power-activity
settings or default activity as an unreviewed metastability assumption. See
[SV-PIT-081](sv-common-pitfalls.md#sv-pit-081).

Include clock-enable inputs in the crossing inventory. An asynchronous control
MUST NOT directly enable destination counters/FSMs or enable its own ordinary
synchronizer chain; moving the asynchronous dependency onto an enable does not
qualify it. Any sampled-control or bundled-data implementation needs the stated
stability, progress, and physical assumptions for that structure.

**Additional authored discussion:** Lothar M. and Christophz's replies in
[EmbDev, Clock domain crossing](https://embdev.net/topic/506993) identify an
asynchronous enable and independent bus sampling in the same proposed design.
Those mechanisms reinforce the existing control and bus-coherence obligations.

Related external protocol wires need a temporal decoding contract as well as individually qualified
synchronizers. Bound their differential observation delay, including filters, and verify the receiver
against reordered observations. When a control symbol is distinguished by a minimum stable interval, qualify
the candidate within that interval before committing it; an arbitrary extra delay is not sufficient.
[SV-PIT-148](sv-common-pitfalls.md#sv-pit-148) illustrates the I2C START/STOP ambiguity.

**Rationale:** Synchronizer reliability for a level is a separate concern from multi-bit
atomicity and event delivery. Logic proof does not establish physical settling
time or an analog failure rate.

**Acceptance evidence:** CDC inventory, physical constraints, attributes/cells,
post-implementation reliability assessment and aggregate budget where applicable,
and testing/proof of the abstract protocol. Reliability evidence identifies the
activity units and source, clock modes, target corners, chain population, and
model/assumptions used.

**Examples.**

**Context for the correct pattern.** Behavioral fragment for a persistent single-bit level. The technology profile
must select the required depth and physical synchronizer implementation. The destination
reset is asynchronously asserted and synchronously released by its reset infrastructure.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_dst_i or negedge rst_dst_ni) begin
  if (!rst_dst_ni) level_dst_o <= 1'b0;
  else             level_dst_o <= level_async_i;
end
```

**Why it is incorrect.** The first destination sampler directly drives functional consumers, with no reviewed
settling chain or physical CDC implementation. The corrected example shows a persistent-level synchronizer
structure; its depth, cell choice, and reliability remain target-qualified obligations.

**Example.**

```systemverilog
logic [1:0] level_sync_q;
always_ff @(posedge clk_dst_i or negedge rst_dst_ni) begin
  if (!rst_dst_ni) level_sync_q <= 2'b00;
  else             level_sync_q <= {level_sync_q[0], level_async_i};
end
assign level_dst_o = level_sync_q[1];
```

This example is scoped to a persistent level; a bus or pulse requires its own qualified
primitive and protocol. See the scenarios in
[SV-PIT-028](sv-common-pitfalls.md#sv-pit-028) and
[SV-PIT-029](sv-common-pitfalls.md#sv-pit-029).

**Technical basis:** [S03](#s03), [S10](#s10), and AMD UG906
[Combinatorial Logic](https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Combinatorial-Logic),
[Fanout](https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Fanout), and
[CDC report rules][ref-cdc-report-rules].
The stated obligation is this guide's integration policy; vendor classifications
support the target-specific structural review. Quantitative assessment is also
informed by [Altera WP-01082, Understanding Metastability in
FPGAs][ref-altera-wp-01082-understanding-metastability-in-fpgas]
and [Quartus synchronizer activity semantics][ref-quartus-synchronizer-activity-semantics].
Historical device constants are not a qualification for a current target.

---

<a id="sv-rtl-041"></a>

### SV-RTL-041: Analyze reset-domain crossings and reconvergence

**Applicability:** RTL.

**Requirement:** Signals reconverging after synchronizers and blocks with different
resets MUST receive specific analysis. A unilateral reset MUST NOT cause the other
domain to interpret old state as a new transaction.

Analyze asynchronous reset assertion paths as well as reset release and restart.
Resetting a source register can change its output asynchronously to an active
receiver even when both registers share a functional clock. Synchronizing the
source reset's deassertion alone does not protect that receiver. Establish a
qualified crossing, receiver hold/isolation before source reset, or a proven reset
ordering appropriate to the information contract. The control must be effective
before the hazardous change; deriving an unqualified hold from the same reset
assertion does not establish that ordering. See
[SV-PIT-080](sv-common-pitfalls.md#sv-pit-080).

Changing synchronizer depth can also change reset-ordering correctness. If a clear/isolation notification
must reach a receiver before reset-altered data or pointers, qualify the relative paths for every admitted
stage configuration and clock mode. Additional stages on only the control path can remove the intended lead
time even while improving that chain's settling opportunity. A clearable Gray FIFO can couple data-path and
clear-controller stage counts and restricts the asynchronous-reset profile. Its numerical minima are
implementation-specific; the general obligation is to preserve the justified ordering and physical
assumptions when parameters change.

**Rationale:** Cancellation, pointer realignment, and reset exit require a protocol
that defines when both sides are operational.

**Acceptance evidence:** One domain stopped/reset while another runs, including
source-reset assertion into a live same-clock receiver; recovery scenarios;
RDC reports; hold/reset ordering and implementation timing; and reconvergence
review. Digital reset scenarios do not by themselves establish analog
metastability protection.

**Examples.**

**Context for the correct pattern.** Integration fragment. `peer_reset_done_sync` comes from a qualified crossing;
`restart_handshake_complete` is cleared on local or detected peer restart and asserted
only after the recovery protocol completes.

**Counterexample.**

```systemverilog
assign request_ready_o = local_reset_done && queue_ready;
assign request_accept = request_valid_i && request_ready_o;
```

**Why it is incorrect.** The local side starts accepting requests without checking the peer's restart or the
recovery handshake. The corrected integration gate waits for both domains and the declared restart protocol before
restoring traffic.

**Example.**

```systemverilog
logic link_operational;
assign link_operational = local_reset_done
                       && peer_reset_done_sync
                       && restart_handshake_complete;
assign request_ready_o = link_operational && queue_ready;
assign request_accept = request_valid_i && request_ready_o;
```

**Technical basis:** [S03](#s03), [S10](#s10), and Shi, You, and Takara,
[Build Reliable and Efficient Reset Networks with a Comprehensive Reset Domain Crossing Verification
Solution][ref-build-reliable-and-efficient-reset-networks-with-a-c],
DVCon Europe 2020, assertion-side reset crossings and isolation/reset-order
solutions.

---

<a id="sv-rtl-042"></a>

### SV-RTL-042: Define safe FSM outputs and recovery

**Applicability:** RTL.

**Requirement:** FSMs MUST separate state, transitions, and effects in a reviewable way;
a combinational block plus a sequential block SHOULD be used. Illegal state MUST have
detection and defined destination/effects. Redundant encodings required by security MUST
be preserved and checked after synthesis.

**Rationale:** Recovery behavior and implemented encoding must support the claimed fault
response. A source-level default alone is not a fault-tolerance argument.

**Acceptance evidence:** Transition coverage, deadlock/progress checks, illegal-state
injection, and inspection of implemented encoding.

**Examples.**

**Context for the correct pattern.** Transition/output fragment for a typed `state_t` with `Idle`, `Busy`, and
`Fault`. The owning sequential block resets to `Idle` and assigns `state_q <= state_d`.

**Counterexample.**

```systemverilog
always_comb begin
  state_d = state_q;
  write_enable_o = (state_q != Idle) && result_commit;
  fault_o = 1'b0;
  case (state_q)
    Idle: if (start_accept) state_d = Busy;
    Busy: if (result_commit) state_d = Idle;
    default: state_d = Idle;
  endcase
end
```

**Why it is incorrect.** The broad non-idle enable also permits writes in fault or invalid states, and the default
silently returns to normal operation. The corrected decoder authorizes writes only in the intended state and gives
invalid encodings explicit safe outputs and recovery.

**Example.**

```systemverilog
always_comb begin
  state_d = state_q;
  write_enable_o = 1'b0;
  fault_o = 1'b0;
  case (state_q)
    Idle: if (start_accept) state_d = Busy;
    Busy: begin
      write_enable_o = result_commit;
      if (result_commit) state_d = Idle;
    end
    Fault: fault_o = 1'b1;
    default: begin
      state_d = Fault;
      fault_o = 1'b1;
    end
  endcase
end
```

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-043"></a>

### SV-RTL-043: Specify FIFO and counter boundary behavior

**Applicability:** RTL.

**Requirement:** A FIFO MUST define full/empty behavior, fall-through, simultaneous
read/write, flush, reset, and valid depths. Counters MUST have an explicit boundary
policy: saturate, wrap, or report an error. Invalid addresses at non-power-of-two depths
MUST be blocked.

A FIFO contract MUST distinguish a normal read request from acceptance of an
already valid show-ahead output. An internal nonempty indication is not an
output-valid indication unless the selected mode defines that relationship.
Keep a fetched result owned until consumption, even when the underlying storage
has become empty; see [SV-PIT-122](sv-common-pitfalls.md#sv-pit-122).
For asynchronous FIFOs, state the clock domain, update latency, resolution, and
conservative/approximate meaning of each flag and count. Do not substitute an
almost-full/empty warning for a hard admission guard without a demonstrated
margin that includes its actual update behavior.

**Additional discussion basis:** Philip Freidin's [show-ahead explanation][ref-show-ahead-explanation]
and Peter Alfke's [flag-domain discussion](https://www.fpgarelated.com/showthread/comp.arch.fpga/70286-1.php).
The selected primitive's current documentation determines its numerical timing;
these historical discussions motivate the contract distinction.

A wrapping timestamp counter MUST also define its epoch, units, and usable
observation horizon. Known-later elapsed subtraction retained in the timestamp
width requires fewer than one full wrap between samples; inferring relative
order without that direction information requires a justified separation
strictly below half the range or additional epoch information. Reset is a new
epoch. A wrapped absolute deadline is not suitable for an ordinary unsigned
comparison; see [SV-PIT-128](sv-common-pitfalls.md#sv-pit-128).

**Additional arithmetic basis:** Matthew Slattery and JimYuill's
[unsigned-difference discussion][ref-unsigned-difference-discussion]
and [RFC 1982 section 3.2](https://www.rfc-editor.org/rfc/rfc1982.html#section-3.2).
The RTL width and horizon obligations are this guide's explicit adaptation.

**Rationale:** Capacity boundaries and simultaneous events are part of the channel's
observable behavior.

**Acceptance evidence:** Occupancy, item conservation, and order invariants; tests for
depth one, full plus pop/push, empty plus push/pop, and reset with stored data.

**Examples.**

**Context for the correct pattern.** Occupancy fragment for a non-fall-through FIFO. An empty FIFO does not pop;
a full FIFO can accept a simultaneous replacement when a pop is accepted. Data storage
and read-during-write behavior must implement that same contract.

**Counterexample.**

```systemverilog
assign push_accept = push_i;
assign pop_accept = pop_i;
always_comb begin
  count_d = count_q;
  case ({push_accept, pop_accept})
    2'b10: count_d = count_q + 1'b1;
    2'b01: count_d = count_q - 1'b1;
    default: begin end
  endcase
end
```

**Why it is incorrect.** Raw requests are treated as accepted operations, so an empty pop underflows the counter
and a full push exceeds capacity. The corrected acceptance equations enforce empty/full policy, including the
specified simultaneous replacement at full occupancy.

**Example.**

```systemverilog
assign empty = (count_q == '0);
assign full = (count_q == CountWidth'(Depth));
assign pop_accept = pop_i && !empty;
assign push_accept = push_i && (!full || pop_accept);
always_comb begin
  count_d = count_q;
  case ({push_accept, pop_accept})
    2'b10: count_d = count_q + 1'b1;
    2'b01: count_d = count_q - 1'b1;
    default: begin end
  endcase
end
```

`CountWidth` must represent `Depth` as well as zero; configuration validation establishes
that range before elaboration.

**Technical basis:** [S01](#s01), [S02](#s02), [S03](#s03). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-044"></a>

### SV-RTL-044: Specify observable memory semantics

**Applicability:** RTL.

**Requirement:** Memory wrappers MUST declare read latency, enables, byte enables,
read-during-write behavior, port collisions, ECC, initialization, and errors. Simulation
models and inferred/instantiated macros MUST agree for the admitted conditions.

Attributes that relax behavior, such as `ramstyle = "no_rw_check"` in the Altera/Intel
flow, require functional justification. Their use MUST demonstrate that the excluded
collision cannot occur or that its results are unobservable under the contract. If a
collision can change contents, include future reads in that analysis. An assertion that
merely repeats an environment assumption does not establish the obligation. For ports
on different clocks, use the macro's collision window and restrictions, not only equality
of RTL cycle numbers. See [SV-PIT-058](sv-common-pitfalls.md#sv-pit-058).

For mixed-width ports, collision analysis MUST map each local address into the
same underlying storage geometry. With contiguous eight-bit and 32-bit ports,
narrow byte index 6 overlaps wide word index 1 even though the raw indices are
unequal. Apply the target primitive's collision granularity, byte-enable rules,
and clock window after that mapping. Disjoint logical byte masks alone do not
establish that a physical macro admits the simultaneous operations.

**Additional implementation basis:** [Dagobah's mixed-width RAM discussion][ref-dagobah-s-mixed-width-ram-discussion]
uses word/lane address decomposition; the Hardcaml common-clock collision
model
compares corresponding upper address portions for unequal widths. These are
primary implementation examples, not physical qualification or company standards.

ROMs and initialized memories MUST specify content/version, first valid read, placement
of address/data registers, and latency. Verify real modes and output-register absorption
in the target resource when the structure changes.

**Rationale:** `READ_FIRST`, `WRITE_FIRST`, and `NO_CHANGE` implement different contracts.
Output reset and array-content policy remain separate.

**Acceptance evidence:** Collisions, address bounds, invalid reads, inference reports,
and equivalence or technology-wrapper review.

A physical memory contract MUST also include the primitive's clock and input-control
timing during startup, reset, clock changes, and shutdown. For example, AMD UltraScale
block RAM has restrictions whose violation can corrupt contents even with write enable
low. Qualify the supported clock-buffer, driving-logic, or memory-enable sequence for
the chosen primitive; do not generalize a low `WE` or `EN` value into immunity to arbitrary
clock/address timing violations. See [SV-PIT-119](sv-common-pitfalls.md#sv-pit-119).

**Additional technical basis:** [AMD UG573, Block RAM Summary, usage
rules](https://docs.amd.com/r/en-US/ug573-ultrascale-memory-resources/Block-RAM-Summary).
The applicability is the selected memory primitive and mode.

**Examples.**

**Context for the correct pattern.** Module-body model for sixteen eight-bit words, four-bit addresses, synchronous
active-low output reset, and old-data read-during-write. The contract requires each
address to be written before its first read; the array is retained across reset.

**Counterexample.**

```systemverilog
logic [7:0] memory [0:15];
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    read_valid_q <= read_enable_i;
    if (write_enable_i) memory[write_address_i] = write_data_i;
    if (read_enable_i)  read_data_q <= memory[read_address_i];
  end
end
```

**Why it is incorrect.** The blocking array write changes the value before a same-address read in this process,
contrary to the stated old-data collision contract. The corrected nonblocking model observes the pre-edge array
value; target macro behavior still needs verification.

**Example.**

```systemverilog
logic [7:0] memory [0:15];
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    read_valid_q <= 1'b0;
    read_data_q <= '0;
  end else begin
    read_valid_q <= read_enable_i;
    if (write_enable_i) memory[write_address_i] <= write_data_i;
    if (read_enable_i)  read_data_q <= memory[read_address_i];
  end
end
```

This behavioral fragment does not establish inference or collision support in a physical
macro; the target wrapper must be checked against it.

**Technical basis:** [S01](#s01), [S09](#s09), [S13](#s13). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-045"></a>

### SV-RTL-045: Confine tristates and I/O behavior to the appropriate boundary

**Applicability:** RTL.

**Requirement:** Internal tristates MUST NOT be used in the common profile. Bidirectional
pins MUST have a wrapper exposing input, output, and output-enable, with documented
polarity and contention prevention. Analog/RF paths belong to their own components and
models.

For an open-drain profile, the output path MUST select between driving low and
releasing the pad; input observation MUST come from the pad path rather than the
local drive command. Declare the admitted voltage, pull-up, filtering, line-sharing,
and timing assumptions at the integration boundary. Do not turn this profile into
a universal rule: [NXP UM10204 Rev. 7.0, section 3.1.1][ref-nxp-um10204-revision-7-0]
permits push-pull SCL for its specified single-controller, no-stretching case,
and other speed modes have distinct electrical behavior. See
[SV-PIT-118](sv-common-pitfalls.md#sv-pit-118).

**Rationale:** Pad, PHY, transceiver, and RF behavior requires the relevant implementation
and electrical contract.

**Acceptance evidence:** Pad review, turnaround timing, reset states, and absence of
simultaneous opposing drivers.

**Examples.**

**Context for the correct pattern.** Behavioral pad-wrapper fragment with `pad_io` declared `inout wire logic`;
`rst_ni` is active low, and output enable is active high. A technology implementation may
replace the assignment with its approved pad cell.

**Counterexample.**

```systemverilog
tri [7:0] internal_bus;
assign internal_bus = source_a_enable_i ? source_a_data_i : 8'bz;
assign internal_bus = source_b_enable_i ? source_b_data_i : 8'bz;
assign internal_result_o = internal_bus;
```

**Why it is incorrect.** This introduces internal tristate ownership and possible contention into a profile that
confines tristates to approved I/O boundaries. Internal selection needs an explicit mux/arbitration contract. The
corrected example shows the permitted pad-wrapper location.

**Example.**

```systemverilog
assign pad_io = (rst_ni && output_enable_i) ? output_data_i : 1'bz;
assign input_data_o = pad_io;
```

**Technical basis:** [S01](#s01), [S09](#s09).

---

<a id="sv-rtl-046"></a>

### SV-RTL-046: Authorize external effects at their commit point

**Applicability:** RTL.

**Requirement:** Write enables, CSR accesses, DMA, and irreversible commands MUST follow
a valid acceptance and every required permission. Request data and authorization
attributes MUST remain associated until commit.

**Rationale:** The commit point must act on a coherent request and its applicable access
policy throughout stalls, flushes, and privilege changes.

**Acceptance evidence:** Assertions at each effect point, plus stalls and privilege/reset/
flush changes while work is in flight.

**Examples.**

**Context for the correct pattern.** Commit fragment. `request_q` is one retained packed transaction carrying
address, data, write intent, and authorization. `commit` includes valid ownership,
required revalidation, and absence of cancellation.

**Counterexample.**

```systemverilog
assign write_enable_o = commit && request_q.write && authorized_i;
assign write_address_o = request_q.address;
assign write_data_o = request_q.data;
```

**Why it is incorrect.** The retained address/data are authorized using a live input that can belong to another
request or context. The corrected pattern keeps authorization associated with the committed transaction and
includes any required revalidation in `commit`.

**Example.**

```systemverilog
assign write_enable_o = commit && request_q.write && request_q.authorized;
assign write_address_o = request_q.address;
assign write_data_o = request_q.data;
a_authorized_write: assert property (@(posedge clk_i)
  disable iff (!rst_ni) write_enable_o |-> commit && request_q.authorized);
```

**Technical basis:** [S01](#s01).

---

<a id="sv-rtl-047"></a>

### SV-RTL-047: Justify timing exceptions and CDC attributes

**Applicability:** RTL.

**Requirement:** Attributes such as `dont_touch`/`async_reg` and constraints such as
`set_false_path`, `set_multicycle_path`, and `set_clock_groups` MUST be limited to a
justified scope and linked to the contract. A clean report alone is not justification
for excluding a path.

Review MUST check effectively applied exceptions, precedence, and endpoint collections
after elaboration. Empty collections or a broad exception neutralizing a required bound
must fail the gate. In Vivado, for example, `set_clock_groups` can override a
`set_max_delay` used to constrain a CDC path. Gray buses and other multi-bit schemes may
still require delay/skew bounds supporting their correctness assumptions. The recurring
precedence failure is [SV-PIT-057](sv-common-pitfalls.md#sv-pit-057).

A multicycle exception MUST follow an admitted launch/capture and operand-stability
contract. Review the selected data versus enable/control pins and both effective
setup and hold edge relationships. The common-clock setup N / hold N-1 pattern
is conditional on that edge relationship, not a general CDC prescription. See
[SV-PIT-091](sv-common-pitfalls.md#sv-pit-091).

Timed external interfaces MUST identify minimum and maximum I/O budgets, reference
clock/edge, and the source of their values. Constraints MUST use reviewed values and be
adapted to the actual process/corner; [NVDLA, S14](#s14) provides an integration example.

**Rationale:** The constraints must preserve the physical obligations assumed by the
logical design.

**Acceptance evidence:** Independent constraint review, affected endpoints, unconstrained
paths, ignored/overridden exceptions, and reports on paths that must remain bounded.
Check setup and hold at external interfaces.

**Examples.**

**Context for the correct pattern.** Illustrative Vivado Tcl fragment after synthesis. `timing_budget.tcl`
supplies reviewed `CdcDelayNs`; object names must match the actual instance and netlist.
The reports are reviewed for precedence, not merely produced.

**Counterexample.**

```tcl
source timing_budget.tcl
set src [get_pins -hier -quiet -filter {NAME =~ *wr_gray_q_reg*/Q}]
set dst [get_pins -hier -quiet -filter {NAME =~ *wr_gray_sync1_q_reg*/D}]
set_false_path -from $src -to $dst
set_max_delay -datapath_only $CdcDelayNs -from $src -to $dst
```

**Why it is incorrect.** The false-path exception takes precedence over the intended maximum-delay check on the
same crossing. Issuing the maximum-delay command later does not establish that budget. The corrected example
checks endpoints and reviews active and ignored exceptions and the actual paths.

**Example.**

```tcl
source timing_budget.tcl
set src [get_pins -hier -quiet -filter {NAME =~ *wr_gray_q_reg*/Q}]
set dst [get_pins -hier -quiet -filter {NAME =~ *wr_gray_sync1_q_reg*/D}]
if {[llength $src] == 0 || [llength $dst] == 0} {
  error "Required CDC endpoints were not found"
}
set_max_delay -datapath_only $CdcDelayNs -from $src -to $dst
report_exceptions -ignored -file ignored_exceptions.rpt
report_timing -from $src -to $dst -max_paths 20 -file cdc_paths.rpt
```

**Technical basis:** [S09](#s09), [S10](#s10), [S12](#s12), [S14](#s14).

**Additional technical basis:** The pin and hold-edge distinction is documented in [AMD UG1292 v2024.1,
p.4][ref-amd-ug1292-v2024-1-p-4] and [UG903, Multicycle Paths][ref-ug903-multicycle-paths].

---

<a id="sv-rtl-048"></a>

### SV-RTL-048: Evaluate PPA on the selected target

**Applicability:** RTL.

**Requirement:** A claimed area, power, or frequency improvement MUST compare the same
configuration, library, constraints, and tool effort. Behavior and verification
assumptions MUST be preserved, or the change MUST be declared functional.

**Rationale:** Source size does not establish PPA. Area, timing, leakage, latency, and
memory use require separately identified measurements and tradeoffs.

**Acceptance evidence:** Comparable reports, functional regression, appropriate
equivalence, and representative activity for power estimates.

Power-evidence records MUST identify the workload/mode, measurement interval,
activity source, clock definitions, and netlist/hierarchy to which activity was
applied. Review annotation coverage, unmatched nodes, tool-default activity, and
unmodeled blocks that materially affect the comparison. An imported activity file
or a tool's successful exit alone does not establish that the intended nodes were
annotated; the flow MUST preserve and resolve activity-import errors.

Functional equivalence does not imply an identical mapped netlist or identical
PPA. Preserve exact source bytes and relevant mapping seeds/options for a reported
result; compare measured implementations after even a behavior-preserving rewrite.
If exploring multiple mappings, retain the selection criterion and validate the
selected artifact. [YosysHQ's mapping discussion][ref-yosyshq-s-mapping-discussion]
and the underlying maintainer explanation
show that naming and ordering perturbations can affect heuristic mapping. They do
not justify changing the project's formatting conventions or claiming a universal
number of runs guarantees an optimum. A tool upgrade likewise requires the relevant
functional and implementation regression, as the [reported timing regression and
resolution](https://yosyshq.discourse.group/t/timing-closure-degraded/139) illustrate.

**Examples.**

**Context for the correct pattern.** Python review-gate fragment for parsed measurement records. Measurement
values are supplied by target reports; no values are fabricated here.

**Counterexample.**

```python
area_change = candidate["cell_area"] - baseline["cell_area"]
if area_change < 0:
    print("ACCEPT: smaller implementation")
```

**Why it is incorrect.** A smaller reported area is insufficient when target, libraries, constraints, tool effort,
or behavior differ. The corrected gate first establishes comparable records and behavior-preservation evidence
before calculating the area change.

**Example.**

```python
for key in ("target", "configuration", "library", "constraints", "tool_effort"):
    if baseline[key] != candidate[key]:
        raise ValueError(f"Incomparable PPA records: {key}")
if not candidate["behavior_preservation_passed"]:
    raise ValueError("Behavior-preservation evidence is incomplete")
area_change = candidate["cell_area"] - baseline["cell_area"]
print(f"Cell area change: {area_change}")
```

**Technical basis:** [S09](#s09).

**Additional technical basis:** Activity provenance and annotation review are supported by [AMD UG907, Netlist
Element Activity][ref-amd-ug907-netlist-element-activity]. [UG835, `read_saif`][ref-ug835-read-saif] documents
hierarchy stripping, unmatched-net output, and the error-suppression behavior of `-quiet`. These tool-specific
facts motivate the general evidence policy; they do not set a universal minimum annotation percentage.

---

<a id="sv-rtl-054"></a>

### SV-RTL-054: Confirm inference of the intended resources

**Applicability:** Profiles depending on RAM, ROM, DSP, SRL, clock buffers, or other target
primitives.

**Requirement:** Where architecture depends on a dedicated resource, the delivery MUST
confirm its inference and configuration in target reports/netlists. Reset, enable,
latency, width, signedness, update priority, and attributes MUST suit the intended
resource. A changed mapping MUST be corrected or explicitly accepted with functional
and resource assessment.

In FPGA profiles, clearing qualifiers instead of all data storage may be appropriate
when invalid data is unobservable and retention/zeroization requirements permit it.
Security resets MUST NOT be removed to meet an area target. For DSP and other dedicated
resources, also check whether adjacent register stages were absorbed as planned.
Additional fanout on an intermediate read-data node can prevent memory output-register
absorption in some targets. Review observation taps and reset/enable behavior against
the selected primitive's requirements; do not impose one vendor's fanout or control
restriction on every technology.

**Rationale:** Target reports establish resource selection and configuration beyond
syntax acceptance and simulation behavior.

**Acceptance evidence:** Resource/configuration reports, budget comparisons, and relevant
semantic tests. Record control sets and control fanout when they affect FPGA utilization
or timing; justify the result for the selected device without imposing a universal
numeric threshold.

Optimization-preservation and debug attributes MUST have a stated object, purpose,
tool stage, and removal or retention decision for delivery. `KEEP`, `DONT_TOUCH`,
`MARK_DEBUG`, and `preserve` are not portable synonyms. Inspect whether they block
register absorption, retiming, replication, or required boundary optimization. Remove
obsolete debug restrictions; retain and verify restrictions required for CDC, safety,
security, or a qualified implementation.

For FPGA control sets, inspect placement and fanout evidence before forcing driver
replication. Indiscriminate `MAX_FANOUT` on reset/enable nets can create additional
control sets and congestion in applicable AMD devices. Removing or remapping enables
can also change power. No fixed fanout threshold, reset polarity, or blanket attribute
ban is imposed across vendors.

**Additional technical basis:** [AMD UG901 2026.2, KEEP][ref-amd-ug901-2026-2-keep],
[AMD UG901 2026.2, DONT_TOUCH](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/DONT_TOUCH),
[AMD UG1388 2026.2, Reduce the Number of Control Sets][ref-amd-ug1388-2026-2-reduce-the-number-of-control-sets],
and [Altera Hyperflex Handbook 25.1.1, Retiming Restrictions][ref-altera-hyperflex-handbook-25-1-1-retiming-restrictio].

**Examples.**

**Context for the correct pattern.** Illustrative post-synthesis Vivado Tcl fragment. The project supplies a
reviewed `ExpectedMinBlockRamCount`; the reference-name filter is qualified for its family.

**Counterexample.**

```python
from pathlib import Path

source = Path("rtl/memory.sv").read_text(encoding="utf-8")
block_ram_inference_passed = 'ram_style = "block"' in source
if block_ram_inference_passed:
    print("PASS: block RAM inferred")
```

**Why it is incorrect.** Finding an RTL attribute does not establish that synthesis inferred a block RAM with the
required ports, timing, and collision mode. The corrected gate inspects the actual post-synthesis cells and
reports, with configuration and property review still required.

**Example.**

```tcl
source resource_budget.tcl
report_utilization -hierarchical -file utilization.rpt
set block_rams [get_cells -hier -quiet -filter {REF_NAME =~ RAMB*}]
if {[llength $block_rams] < $ExpectedMinBlockRamCount} {
  error "Expected block RAM inference was not observed"
}
foreach cell $block_rams {
  report_property $cell
}
```

Register placement, collision modes, and latency still require review of the reported
properties; a cell count alone is insufficient.

**Technical basis:** [S12, AMD UG949](#s12), [S13, Altera/Intel](#s13), and
[SV-RTL-044](#sv-rtl-044). This gate applies where architecture depends on the resource.

**Additional technical basis:** The register-absorption review includes [AMD UG949, Checking for Multi-Fanout on
the Output of Read Data Registers][ref-amd-ug949-checking-for-multi-fanout-on-the-output-of]; its specific
inference conditions are target-dependent.

---

<a id="sv-rtl-049"></a>

### SV-RTL-049: Keep functional communication on explicit interfaces

**Applicability:** RTL.

**Requirement:** Functional RTL MUST NOT read or drive peer-block state through
hierarchical references. Connections MUST cross ports. `bind`, probes, and backdoors
MAY exist under a verification contract, without becoming an invisible product dependency.

**Rationale:** Hierarchy organizes implementation; the public interface carries functional
communication.

**Acceptance evidence:** Hierarchical-reference review and integration tests using only
the public interface.

**Examples.**

**Context for the correct pattern.** Composition fragment for two project modules with declared public ports;
`producer` exposes its status instead of requiring a consumer to inspect internal state.

**Counterexample.**

```systemverilog
// Consumer-module body with a hidden dependency on a composition instance path.
assign producer_busy = system_top.u_producer.busy_q;
assign accept_work_o = request_valid_i && !producer_busy;
```

**Why it is incorrect.** Functional behavior depends on another module's private register and its enclosing
hierarchy name. The corrected composition connects an explicit public status port, allowing the implementation and
hierarchy to evolve behind the contract.

**Example.**

```systemverilog
logic producer_busy;
producer u_producer (
  .clk_i(clk_i), .rst_ni(rst_ni), .busy_o(producer_busy)
);
consumer u_consumer (
  .clk_i(clk_i), .rst_ni(rst_ni), .producer_busy_i(producer_busy)
);
```

**Technical basis:** [S01](#s01), [S02](#s02), [S04](#s04). The stated obligation is this
bundle's policy.

---

<a id="sv-rtl-050"></a>

### SV-RTL-050: Make diagnostics affect the corresponding gate

**Applicability:** All profiles.

**Requirement:** Width, driver, latch, clock, truncation, unsupported-feature, and removed-
assertion warnings MUST fail their corresponding gate or have a specific waiver.
Missing tools, timeouts, and skipped tests MUST NOT be reported as passes.

**Rationale:** The result must identify whether the intended analysis actually ran and
completed under the required diagnostic policy.

**Acceptance evidence:** A known injected fault and distinct pass/fail/inconclusive/not-run
records. Style lint must reject a deliberate enabled-rule violation; elaboration must
reject a missing required dependency. Each stage retains its own scope. For Verible,
check the actual fatal options and rule list for the selected version.

**Examples.**

**Context for the correct pattern.** Python command-runner fragment; command output remains visible, and every
failure path returns a nonzero status. The build manifest supplies the real command.

**Counterexample.**

```python
import subprocess

result = subprocess.run(command, check=False)
print("PASS: analysis completed")
```

**Why it is incorrect.** The command's failure status is ignored and every completed invocation is labeled PASS.
The corrected runner propagates failure, missing tools, and timeout status instead of turning diagnostics into a
successful gate.

**Example.**

```python
import subprocess

try:
    subprocess.run(command, check=True, timeout=60)
except FileNotFoundError as error:
    raise SystemExit(f"NOT_RUN: {error}")
except subprocess.TimeoutExpired:
    raise SystemExit("INCONCLUSIVE: analysis timed out")
except subprocess.CalledProcessError as error:
    raise SystemExit(f"FAIL: exit status {error.returncode}")
else:
    print("PASS: command completed under the selected diagnostic policy")
```

**Technical basis:** [S07](#s07), [S08](#s08).

---

## Advanced transition and activity contracts

---

<a id="sv-rtl-055"></a>

### SV-RTL-055: Constrain the transitions of a published Gray code

**Applicability:** Gray-coded pointers, counters, and status values crossing clock
domains. The selected primitive's documented protocol remains authoritative.

**Requirement:** A Gray-coded crossing MUST establish that each normal source
publication changes at most one encoded bit, including wrap. Register the published
encoding, or justify an equivalent implementation that excludes source glitches.
The expression `binary ^ (binary >> 1)` alone does not establish this transition
contract. Multi-entry advances, arbitrary reloads, truncated ranges, and reset
jumps MUST use a separately justified encoding or transport protocol.

The receiving contract MUST distinguish a latest-status observation from lossless
delivery of every intermediate value. A FIFO pointer observer can permit skipped
source states; another primitive can require a tighter sampling relationship.
Check transition distance in the domain where the value is published, and check
the receiver's actual ordering, occupancy, or delivery contract separately. Apply
the physical path/skew obligations in [SV-RTL-047](#sv-rtl-047); logical Gray
encoding does not replace them. Coordinate reset and restart as required by the
chosen crossing.

**Rationale:** Gray encoding protects a legal transition sequence. It does not
make every transition between two encoded numbers a single-bit transition.

**Acceptance evidence:** Source transition/wrap checks; minimum and maximum legal
advance; any batching or reload mechanism; destination skip policy; reset recovery;
and the implemented crossing's physical constraints and timing reports.

**Context.** publish an accepted batch one unit at a time. Both modules accept
a batch of one to three events on `batch_valid_i && batch_ready_o`. The producer
holds the batch count stable while stalled. The output is a modulo-16 accumulated
status, and the receiver's protocol tolerates delayed publication and skipped
observations without ambiguity about a complete wrap. A reset cancels unpublished
work only as part of a coordinated link reset. These source publishers are not
complete CDC primitives or event queues. Their throughput differs: the correction
backpressures the next batch until the current batch has been published.

**Counterexample.**

```systemverilog
module gray_batch_publisher (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       batch_valid_i,
  input  logic [1:0] batch_count_i,
  output logic       batch_ready_o,
  output logic [3:0] gray_o
);
  logic [3:0] binary_q, binary_d;
  assign batch_ready_o = rst_ni;
  assign binary_d = binary_q +
      ((batch_valid_i && batch_ready_o) ? {2'b00, batch_count_i} : 4'd0);

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      binary_q <= 4'd0;
      gray_o <= 4'd0;
    end else begin
      binary_q <= binary_d;
      gray_o <= binary_d ^ (binary_d >> 1);
    end
  end
endmodule
```

**Why it is incorrect.** A batch of two changes the binary count from zero to two
and the encoded output from `4'b0000` to `4'b0011`. Two crossing bits change,
despite the output being registered and Gray encoded.

**Example.**

```systemverilog
module gray_batch_publisher (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       batch_valid_i,
  input  logic [1:0] batch_count_i,
  output logic       batch_ready_o,
  output logic [3:0] gray_o
);
  logic [1:0] pending_q;
  logic [3:0] binary_q, binary_d;
  assign batch_ready_o = rst_ni && (pending_q == 2'd0);
  assign binary_d = binary_q + ((pending_q != 2'd0) ? 4'd1 : 4'd0);

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      pending_q <= 2'd0;
      binary_q <= 4'd0;
      gray_o <= 4'd0;
    end else begin
      if (batch_valid_i && batch_ready_o) pending_q <= batch_count_i;
      else if (pending_q != 2'd0) pending_q <= pending_q - 2'd1;
      binary_q <= binary_d;
      gray_o <= binary_d ^ (binary_d >> 1);
    end
  end
endmodule
```

The corrected source advances by one or holds on every publication, including
the modulo-16 wrap, and accounts for all accepted events before accepting the next
batch. It does not establish receiver synchronization, absence of wrap ambiguity,
or analog metastability reliability. See
[SV-PIT-077](sv-common-pitfalls.md#sv-pit-077) for the distinct destination-checker
failure.

**Technical basis:** [AMD UG1344, XPM_CDC_GRAY][ref-amd-ug1344-xpm-cdc-gray] documents a registered encoding
and adjacent-count input requirements for that macro. Its lossless/sampling restrictions are specific to its
documented profile. a dual-clock FIFO with Gray-coded pointers documents unit pointer increments,
power-of-two depth, delayed remote pointers, physical constraints, and restricted reset behavior. The batch
adapter and the general publication contract here are original integration examples.

---

<a id="sv-rtl-056"></a>

### SV-RTL-056: Isolate inactive datapaths under an explicit transaction contract

**Applicability:** RTL that introduces operand isolation or selectively disables
computation to reduce switching activity.

**Requirement:** The design MUST identify when each operand is required and which
values, state updates, exceptions, and completion events remain observable. An
isolation control MUST preserve accepted operands until their last required use,
including cycles with input backpressure, output backpressure, or no new request.
Reset, cancellation, error detection, and test behavior MUST remain consistent with
the block contract. Suppression intended to stop an arithmetic cone's input activity
MUST act at that cone's operand boundary; qualifying only its result is insufficient
evidence of input isolation.

The selected implementation MUST be checked for the intended isolation and resource
mapping. A power-reduction claim requires comparable activity and implementation
evidence under [SV-RTL-048](#sv-rtl-048), including the workload, measurement interval,
and annotation coverage. A mux or enable in RTL is not a measured power saving.
Secret-dependent controls also require the analysis in
[SV-SEC-018](sv-compliance.md#sv-sec-018).

**Rationale:** A request qualifier describes a transaction boundary; it does not
necessarily describe the lifetime of computation already in progress. Isolation can
also add logic, change mapping, or move switching to another cone.

**Acceptance evidence:** An operand-use/lifetime contract; functional comparisons for
active, idle, stalled, completed, and cancelled transactions as applicable; target
mapping and switching-activity review; comparable PPA results for any saving claimed.

**Examples.**

**Context for the correct pattern.** Module-body alternatives for a combinational,
unsigned 16-by-16 multiplier with a 32-bit result. `use_i` is a known Boolean;
when low, the result must be zero and the multiplier operand nets must be constant
zero after combinational settling. There is no accepted or in-flight transaction
inside this example. Operand isolation for a stateful operation is addressed in
[SV-PIT-083](sv-common-pitfalls.md#sv-pit-083).

**Counterexample.**

```systemverilog
logic [31:0] lhs_operand;
logic [31:0] rhs_operand;
logic [31:0] raw_product;
assign lhs_operand = {16'd0, lhs_i};
assign rhs_operand = {16'd0, rhs_i};
assign raw_product = lhs_operand * rhs_operand;
assign product_o = use_i ? raw_product : 32'd0;
```

**Why it is incorrect.** The result obeys the zero-output convention, but input changes
still reach the RTL multiplier while `use_i` is low. The output mux does not meet the
stated operand-isolation contract. A synthesis tool might independently transform
this circuit; that possibility is not evidence that the intended boundary is isolated.

**Example.**

```systemverilog
logic [31:0] lhs_operand;
logic [31:0] rhs_operand;
assign lhs_operand = use_i ? {16'd0, lhs_i} : 32'd0;
assign rhs_operand = use_i ? {16'd0, rhs_i} : 32'd0;
assign product_o = lhs_operand * rhs_operand;
```

The source-level multiplier operands are now constant during the inactive interval.
The explicit extensions retain the full unsigned product. This fragment establishes
the stated RTL behavior; it does not establish a silicon power result, absence of
transient glitches, or preservation of a particular DSP mapping.

**Technical basis:** [AMD UG949, Gate Clock or Data Paths][ref-amd-ug949-gate-clock-or-data-paths]
and [Altera Design Recommendations, disabling unused CRC
computation][ref-altera-design-recommendations-disabling-unused-crc-c]
motivate activity suppression. [AMD UG907, Netlist Element Activity][ref-amd-ug907-netlist-element-activity]
explains activity annotation and unmatched-net limitations. The transaction obligations
and example above are this guide's engineering policy and original adaptation.

---

## Quick review checklist

Before accepting a change, identify the changed contract, affected parameters,
clock/reset signals, external effects, and checkers observing those effects. Then consult
the [pitfalls catalog](sv-common-pitfalls.md). For arithmetic changes, start with
intermediate widths; for pipeline changes, start with conservation, ordering, cancellation,
and deadlines. Complete gates belong to the [assurance guide](sv-compliance.md).

---

<a id="sources"></a>

## Sources and adaptation decisions

**Consultation date:** 4 December 2026. The obligations and identifiers were defined for
this guide. The sources below support the principles and provide access to their
original formulations; their authors do not endorse this proposal. This is an English
synthesis and adaptation with its own controls, examples, and evidence criteria.

### How the references were combined

| Topic | Decision in this guide | Adaptation rationale |
| --- | --- | --- |
| Formatting | Two spaces, 100 columns, and consistent naming. | Follows lowRISC/Google RTL guidance rather than importing C formatting. |
| Units in names | Explicit unit before direction/state; spelling follows identifier category. | Adapts CSTYLE-002 and lowRISC constant guidance. Omitting bit units is limited to documented structural widths. |
| Structs and flow | Payload/metadata together; `valid` and `ready` outside the boundary payload. | Preserves a transfer unit; an internal stored token may group validity with its state. |
| RTL interfaces | Permitted with modports, capability tests, and boundary adaptation. | lowRISC discourages them; Google records practical difficulties. Adoption is conditional on a validated flow. |
| Reset | Explicit policy per domain and target. | lowRISC active-low asynchronous reset does not become a universal FPGA/ASIC requirement. |
| Parameters | Reuse with an admissible domain and qualified configurations. | Generalization includes boundary, latency, resource, and generate-effect verification. |
| Pipeline | Distinguish fixed delay, enabled cycles, and elastic flow. | Stage changes affect observable properties even when the ports do not change. |
| UVM | Methodology proportional to the block. | The lowRISC DV guide assumes UVM; this guide's verification obligations are independent of that choice. |
| SVA | Small passive assertions close to the contract. | Auditable macros are permitted without requiring OpenTitan macro dependencies. |
| Refactoring | Preserve a declared contract and measure the result. | A syntax change alone does not establish netlist equivalence or PPA improvement. |
| Security | Specific weaknesses, confirmed CVEs, and a threat model. | Style alone does not establish isolation, physical resistance, or absence of vulnerabilities. |
| FPGA resources | Conditional gates for RAM/ROM/DSP/SRL, startup, control sets, and constraints. | Adapts AMD and Altera/Intel guidance to the actual resource dependency while preserving functional requirements. |
| ASIC integration | Deliver reset, memory, and constraint assumptions with the IP. | NVDLA illustrates why process, corner, and technology profile must be explicit. |
| Debug and trace | Separate contracts for observation, transport, and execution control. | The three debug blocks illustrate the boundary; delivery, quiescence, and coherence need their own verification. |

SystemVerilog.dev and the AMIQ article provide complementary motivation for design
patterns and maintainability. Their code was not imported as an executable reference:
the accompanied complete examples were authored and assessed separately.

<a id="s01"></a>

### S01, IEEE and Accellera: language

[IEEE 1800-2023](https://standards.ieee.org/ieee/1800/7743/) and the
[Accellera/IEEE catalog](https://www.accellera.org/downloads/ieee).
The official page confirms the edition, scope, and replacement of 1800-2017. The complete
standard text is not redistributed, and this guide does not claim a complete
clause-by-clause mapping. Adoption requires the selected edition's LRM and the actual
capabilities of the chosen tools.

<a id="s02"></a>

### S02, lowRISC: RTL

Verilog Coding Style Guide. Supports RTL conventions, types, processes, reset, FSMs, and assertions. The
interface caution and project-specific reset choice are addressed explicitly.

<a id="s03"></a>

### S03, Google: style, contracts, and flow

[Google Verilog Style Guide](https://google.github.io/styleguide/verilogguide.html),
with versioned source.
Supports readability, types, interfaces, composition, and separation of payload from
flow control. A project's ready/valid semantics must be compared with the external
protocol; a local interface is not presumed to implement AXI.

<a id="s04"></a>

### S04, lowRISC: verification

SystemVerilog Coding Style Guide for Design Verification. Supports DV organization, randomization handling,
interfaces/clocking blocks, passive monitors, and assertions. Infrastructure-specific lowRISC obligations
are adapted to this guide's scope.

<a id="s05"></a>

### S05, SystemVerilog.dev: design patterns

[Common Design Patterns/Practices, chapter 4](https://systemverilog.dev/4.html).
Used to compare package organization, FSMs, and ready/valid. The material is educational;
it does not replace the LRM or the selected protocol specification.

<a id="s06"></a>

### S06, AMIQ EDA: maintenance and refactoring

[Tom Anderson, Refactoring Tactics for Cleaner RTL and Faster Simulation in Verilog and
SystemVerilog][ref-tom-anderson-refactoring-tactics-for-cleaner-rtl-and],
published 2 October 2025. Contributes to modularization, parameterization, and technology
isolation. This guide requires measured consequences and the appropriate functional
relationship instead of promising an automatic performance gain.

<a id="s07"></a>

### S07, Verible

[Lint documentation](https://chipsalliance.github.io/verible/verilog_lint.html).
Source for rule and waiver options; the active rule list must match the version pinned
by the project. Verible was not executed in the recorded delivery.

<a id="s08"></a>

### S08, Verilator

[Input Languages](https://verilator.org/guide/latest/languages.html) and
[execution options](https://verilator.org/guide/latest/exe_verilator.html).
Consulted for two-state semantics, supported features, and assertions. `latest` pages
are moving references; the actual executed identity appears in the examples' report.

<a id="s09"></a>

### S09, AMD: synthesis and FPGA resources

[Vivado Synthesis UG901, Coding Guidelines](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/Coding-Guidelines).
The consulted page displayed edition 2026.2 dated 20 November 2026. It supports the need
to match inference, RAM, DSP, reset, and attributes to the target and flow. The examples
were not synthesized with Vivado.

<a id="s10"></a>

### S10, Intel/Altera: reset and synchronization

[IP Component Reset Behavior, oneAPI 2023-1][ref-ip-component-reset-behavior-oneapi-2023-1]
and Quartus Prime Design Assistant rule RES-50002, “Asynchronous Reset Is Insufficiently Synchronized”.
Integration references for synchronized release and synchronizer structure. These are
flow-specific examples; every ASIC/FPGA requires analysis of its own target.

<a id="s11"></a>

### S11, Rule structure and units

The [C guides](../c/README.md) organize coding, architecture, documentation, pitfalls, compliance
and formal testing separately. [CSTYLE-002](../c/c-code-standard.md#cstyle-002) uses explicit units.
SV-RTL-051 applies that convention to hardware signal names, including direction and signal role.

<a id="s12"></a>

### S12, AMD: methodology, resources, and constraints

[UltraFast Design Methodology Guide, UG949](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Introduction),
consulted edition 2026.2, released 11 November 2026. The review specifically consulted
[control sets](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Reducing-Control-Sets),
[reset and enable priority][ref-reset-and-enable-priority],
[DSP inference][ref-dsp-inference],
[read-register fanout][ref-amd-ug949-checking-for-multi-fanout-on-the-output-of],
[delay lines](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Coding-Shift-Registers-and-Delay-Lines),
[startup](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Controlling-and-Synchronizing-Device-Startup),
[precedence over `set_max_delay`][ref-precedence-over-set-max-delay],
[input delays](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Defining-Input-Delays),
and [output delays](https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Defining-Output-Delays).

These are adapted in SV-RTL-038/044/047/054 and the conditional FPGA gates. Resource
advice depends on the device family and contract; it does not require removal of reset
or one update priority throughout all RTL. `en-US` URLs are moving references: a project
adopting the profile must also freeze the edition actually used. Vivado was not executed
in this review.

<a id="s13"></a>

### S13, Altera/Intel: inferred memory and collision behavior

[Quartus Prime Pro Edition User Guide: Design Recommendations, ID
683082][ref-quartus-prime-pro-edition-user-guide-design-recommen],
version 25.1; the consulted page displayed 13 May 2026. The review examined
[read-during-write and `no_rw_check`][ref-quartus-prime-pro-edition-user-guide-design-recommen],
[synchronous memories][ref-synchronous-memories],
[unsupported reset/control conditions][ref-unsupported-reset-control-conditions],
and [ROM inference][ref-rom-inference].

Behavior permitted by attributes and primitives must be compared with the wrapper's
contract. `no_rw_check` motivates the review in SV-RTL-044; it does not authorize ignoring
observable collision results or future effects. Quartus was not executed in this review.

<a id="s14"></a>

### S14, NVIDIA NVDLA: IP integration contract

[NVDLA Hardware Architectural Specification, Integrator's Manual, v2](https://nvdla.org/hw/v2/integration_guide.html).
Integration reference consulted on 4 December 2026, without a commit pin for the published
page. It makes reset policy, clocks, memory-model separation, and adaptation of constraints
to integration process/corner explicit.

The adopted principle is to make IP integration assumptions visible. The project's use
of asynchronous reset with synchronized release also illustrates why FPGA inference
advice must not be imposed indiscriminately on ASICs. NVDLA RTL was not evaluated and
its flow was not executed.

<a id="s15"></a>

### S15, Arm: AXI handshake obligations

[AMBA AXI and ACE Protocol Specification, ARM IHI 0022H.c][ref-amba-axi-and-ace-protocol-specification-arm-ihi-0022],
issue H.c, 26 January 2021, covers AXI4, AXI4-Lite and their documented extensions.
Section A3.2 supports the obligations
for `VALID`, stability, and handshake acceptance.

The guide uses those obligations in SV-ARC-010/036 and bridge review. An internal timeout
does not add cancellation to the protocol. The product's selected edition and AXI subset
remain part of its contract; a local ready/valid interface does not automatically inherit
every AXI requirement.

<a id="s16"></a>

### S16, Debug organization and integration

| Component | Contract to review |
| --- | --- |
| Breakpoint comparator | Separate address matching from the controller decision to halt. |
| Debug registers | Specify sample age, temporal validity, reset and sticky history. |
| Instruction trace | Identify valid events, group payload fields and specify transport capacity. |

[SV-ARC-031 through SV-ARC-036](sv-module-architecture.md#observability-and-debug) give the acceptance
criteria for composing these blocks. Source inspection alone supplies no simulation or proof evidence.
The [pitfalls catalog](sv-common-pitfalls.md#debug-header-case-study) illustrates a misleading block header.

### Reference attribution and licenses

The lowRISC guides are published under
[Creative Commons Attribution 4.0 International][ref-creative-commons-attribution-4-0-international].
The Google guide is available under
[Creative Commons Attribution 3.0 Unported](https://creativecommons.org/licenses/by/3.0/).
Credits: lowRISC and contributors; Google and contributors. This English adaptation is
reorganized and extended with original rules and examples; it is not an official
publication of those organizations. Preserve these credits and license links when
integrating the material. A future license decision for the destination repository does
not replace the source licenses. IEEE text and other external standards are not
redistributed.

Specific CWE/CVE, formal-verification, and sector-standard sources appear beside the
relevant statements in their respective guides, keeping evidence close to its use.

---

## Terminology

| Term | Meaning in this guide |
| --- | --- |
| RTL | Digital description in terms of register transfers and combinational logic. |
| Payload | Data and semantic metadata belonging to a transfer. |
| Backpressure | A consumer's mechanism for postponing a transfer without losing the offered item. |
| Throughput | Rate of completed transfers under declared conditions. |
| Latency | Interval between precisely defined input and output events. |
| CDC / RDC | Crossing between clock / reset domains. |
| SVA | SystemVerilog Assertions. |
| BMC | Bounded search for a counterexample in a model. |
| Vacuity | A property passes without exercising its relevant triggering condition. |
| Assumption | A justified constraint on the environment/model. |
| PPA | Power, performance, and area evaluated for an identified target and conditions. |
| DFT | Resources introduced for manufacturing test or diagnosis. |
| Zeroization | Elimination of sensitive contents under a defined contract and threat model. |
| Waiver | A specific, justified, reviewed exception to a control or diagnostic. |

[ref-dave-rich-s-opposite-direction-example]: https://api.stackexchange.com/2.3/questions/70171508/answers?site=stackoverflow&filter=withbody
[ref-dave-rich-s-explanation-of-reduction-expression-cont]: https://verificationacademy.com/forums/t/expression-bit-length-and-associativity/51613
[ref-yosyshq-0-66-binary-operators]: https://yosyshq.readthedocs.io/projects/yosys/en/v0.66/cell/word_binary.html
[ref-gisselquist-s-concrete-sign-change-failure]: https://zipcpu.com/dsp/2020/07/28/down-sampler.html
[ref-arm-cmsis-dsp-v1-17-1-fir-documentation]: https://arm-software.github.io/CMSIS-DSP/v1.17.1/group__FIR.html
[ref-amd-pg149-convergent-rounding-version-7-2]: https://docs.amd.com/r/en-US/pg149-fir-compiler/Convergent-Rounding
[ref-altera-quartus-prime-pro-25-1-use-synchronous-pulse]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/use-synchronous-pulse-generators
[ref-google-use-logic-for-synthesis]: https://google.github.io/styleguide/verilogguide.html#use-logic-for-synthesis
[ref-microchip-s-polarfire-power-up-guide-ds60001676m]: https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/ProductDocuments/UserGuides/Microchip_PolarFire_FPGA_and_PolarFire_SoC_FPGA_Power_Up_and_Reset_User_Guide_VC.pdf
[ref-amd-ug949-issues-when-trying-to-eliminate-reset-in-h]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Issues-When-Trying-to-Eliminate-Reset-in-HDL-Code
[ref-altera-avoid-asynchronous-clock-division]: https://docs.altera.com/r/docs/683082/25.1.1/quartus-prime-pro-edition-user-guide-design-recommendations/avoid-asynchronous-clock-division?contentId=yy3RTJ5zASTXMLtRcDdfmQ
[ref-altera-parameterizable-macros-v24-3-glitchless-clock]: https://docs.altera.com/r/docs/772350/24.3/parameterizable-macros-for-altera-fpgas-user-guide/glitchless-clock-mux-parameterizable-macro-ipm_cdc_glitchless_clk_mux
[ref-amd-ug572-revision-1-11-bufgctrl]: https://docs.amd.com/r/en-US/ug572-ultrascale-clocking/BUFGCTRL
[ref-cdc-report-rules]: https://docs.amd.com/r/en-US/ug906-vivado-design-analysis/Understanding-the-Clock-Domain-Crossings-Report-Rules
[ref-altera-wp-01082-understanding-metastability-in-fpgas]: https://community.altera.com/t5/s/jgyke29768/attachments/jgyke29768/fpga-device/49242/1/wp-01082-quartus-ii-metastability.pdf
[ref-quartus-synchronizer-activity-semantics]: https://docs.altera.com/r/docs/683082/25.1.1/quartus-prime-pro-edition-user-guide-design-recommendations/synchronizer-data-toggle-rate-in-mtbf-calculation?contentId=KrosmhDqcAPU1q5_PG08Zw
[ref-build-reliable-and-efficient-reset-networks-with-a-c]: https://dvcon-proceedings.org/wp-content/uploads/build-reliable-and-efficient-reset-networks-with-a-comprehensive-reset-domain-crossing-verification-solution.pdf
[ref-show-ahead-explanation]: https://www.fpgarelated.com/showthread/comp.arch.fpga/1806-1.php
[ref-unsigned-difference-discussion]: https://web.archive.org/web/20250524185218/https://stackoverflow.com/questions/2061245/how-to-subtract-two-unsigned-ints-with-wrap-around-or-overflow
[ref-dagobah-s-mixed-width-ram-discussion]: https://web.archive.org/web/20260417153929/https://community.altera.com/discussions/quartus-prime/quartus-20-1-1-se-crashes-on-elaboration-of-dual-port-ram-vhdl-template/327557
[ref-amd-ug1292-v2024-1-p-4]: https://docs.amd.com/api/khub/documents/l0_DOS3th0gXOZ8T2szPnA/content
[ref-ug903-multicycle-paths]: https://docs.amd.com/r/en-US/ug903-vivado-using-constraints/Multicycle-Paths
[ref-yosyshq-s-mapping-discussion]: https://yosyshq.discourse.group/t/gate-count-instability-from-functionally-equivalent-rtl/99
[ref-amd-ug907-netlist-element-activity]: https://docs.amd.com/r/2026.1-English/ug907-vivado-power-analysis-optimization/Netlist-Element-Activity?contentId=kzLPLf8DPtFacTRZe2SV~g
[ref-ug835-read-saif]: https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/read_saif?contentId=XtxXCqj5FNO08pO8LJGrnA
[ref-amd-ug901-2026-2-keep]: https://docs.amd.com/r/en-US/ug901-vivado-synthesis/KEEP?contentId=Y0kFH9RNNp9aNZnbW1zeEQ
[ref-amd-ug1388-2026-2-reduce-the-number-of-control-sets]: https://docs.amd.com/r/en-US/ug1388-acap-system-integration-validation-methodology/Reduce-the-Number-of-Control-Sets?contentId=Au8XLMBeTniODDz~HHRHcA
[ref-altera-hyperflex-handbook-25-1-1-retiming-restrictio]: https://docs.altera.com/r/docs/683353/25.1.1/hyperflex-architecture-high-performance-design-handbook/retiming-restrictions-and-workarounds
[ref-amd-ug949-checking-for-multi-fanout-on-the-output-of]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Checking-for-Multi-Fanout-on-the-Output-of-Read-Data-Registers
[ref-amd-ug1344-xpm-cdc-gray]: https://docs.amd.com/r/en-US/ug1344-versal-architecture-libraries/XPM_CDC_GRAY
[ref-amd-ug949-gate-clock-or-data-paths]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Gate-Clock-or-Data-Paths
[ref-altera-design-recommendations-disabling-unused-crc-c]: https://docs.altera.com/r/docs/683082/25.1.1/quartus-prime-pro-edition-user-guide-design-recommendations/save-power-by-disabling-crc-blocks-when-not-in-use?contentId=6TO8YzQUclSw6UZwkXbFNw
[ref-tom-anderson-refactoring-tactics-for-cleaner-rtl-and]: https://eda.amiq.com/articles/code-refactoring-verilog-systemverilog
[ref-ip-component-reset-behavior-oneapi-2023-1]: https://web.archive.org/web/20260317164739/https://www.intel.com/content/www/us/en/docs/oneapi/programming-guide/2023-1/ip-component-reset-behavior.html
[ref-reset-and-enable-priority]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Reset-and-Clock-Enable-Precedence
[ref-dsp-inference]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Coding-for-Optimal-DSP-and-Arithmetic-Inference
[ref-precedence-over-set-max-delay]: https://docs.amd.com/r/en-US/ug949-vivado-design-methodology/Clock-Exceptions-Precedence-Over-set_max_delay
[ref-quartus-prime-pro-edition-user-guide-design-recommen]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/check-read-during-write-behavior
[ref-synchronous-memories]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/use-synchronous-memory-blocks
[ref-unsupported-reset-control-conditions]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/avoid-unsupported-reset-and-control-conditions
[ref-rom-inference]: https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/inferring-rom-functions-from-hdl-code
[ref-amba-axi-and-ace-protocol-specification-arm-ihi-0022]: https://documentation-service.arm.com/static/602a9df190ee6824a1e02b98
[ref-creative-commons-attribution-4-0-international]: https://creativecommons.org/licenses/by/4.0/

[ref-nxp-um10204-revision-7-0]: https://community.nxp.com/pwmxy87654/attachments/pwmxy87654/other/18306/1/UM10204_I2CSpec.pdf

<!-- EOF -->

