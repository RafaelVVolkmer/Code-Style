<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog development guides

Use the coding standard to decide what RTL must do, the architecture guide to specify what a block promises its
neighbors, and the pitfalls catalog to recognize failures in an implementation. Each numbered entry includes a
counterexample followed by a corrected example. The six guides follow the roles in the [C guides](../c/README.md).

| Guide | Entries | Where to start |
| --- | ---: | --- |
| [Code standard](sv-code-standard.md) | 56 | Select the language and tool profile, then review widths, processes, clocks and reset. |
| [Documentation](sv-documentation.md) | 32 | Build the contract alongside the package, interface, RTL block, assertions and testbench. |
| [Common pitfalls](sv-common-pitfalls.md) | 175 | Match a symptom to its cause, prevention rule and detection method. |
| [Module architecture](sv-module-architecture.md) | 47 | Specify ownership, latency, backpressure and integration at each interface. |
| [Compliance and assurance](sv-compliance.md) | 84 | Select the applicable controls and record what the evidence establishes. |
| [Formal verification](test/sv-tests-formal.md) | 19 | Define the model, assumptions and properties before interpreting a result. |

For a source-file example, see the [documented ready/valid stage](sv-documentation.md#completed-rtl-module).
Its file header, module contract and section banners follow the C module layout. Its contract identifies
the clock edge, reset behavior and conditions under which a stalled item can advance.

## Follow a review across guides

For a ready/valid channel, document when an item transfers and who holds it during a stall. Review the implementation
against that contract. A producer that changes data while `valid` is high and `ready` is low can replace the pending
item. A producer that holds both the item and `valid` until the accepting clock edge preserves it. The review needs a
stall followed by acceptance to distinguish these behaviors.
[Architecture](sv-module-architecture.md#readyvalid-and-pipelines)

For the verification record, “the assertion passed” alone leaves open whether the design ever stalled. Record the
configuration, the property result and a cover trace that reaches the stall. Follow the formal rule on vacuity and
the compliance guide when deciding which claim the run supports.
[Formal rule SV-FV-003](test/sv-tests-formal.md#sv-fv-003) and [acceptance controls](sv-compliance.md#acceptance).

## Evidence

The guides contain 238 controls and 175 failure scenarios, with 826 labeled examples.
The source review records standalone parsing with pyslang 12.2.0 for the sixteen units in scenarios
SV-PIT-168 through SV-PIT-175. Earlier fixtures have their own tool, configuration and result records. A parsed
fragment, a simulated transaction and a proved property support different claims.

Verilator 5.049 accepted all sixteen units individually with `--lint-only -Wno-fatal`.
Icarus Verilog 14.0 (development build) elaborated thirteen with `-g2012 -t null`.
It requested an explicit cast in the corrected [SV-PIT-170](sv-common-pitfalls.md#sv-pit-170) and
reported unsupported unpacked array parameters in both alternatives for
[SV-PIT-175](sv-common-pitfalls.md#sv-pit-175).

The [register and formal harness](test/sv-tests-formal.md#symbiyosys) include the complete sources and commands
for an eight-bit proof, three covers and a failing hold check. Other references to fixture directories
describe layouts for adopting projects.

Run `lua scripts/check/guides.lua` to check rule anchors and example pairs in the Markdown.
The [source notes](sv-code-standard.md#sources-and-adaptation-decisions) identify the scope of the cited standards.

<!-- EOF -->

