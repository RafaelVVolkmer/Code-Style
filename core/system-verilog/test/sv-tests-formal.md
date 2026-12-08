<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog Formal Verification

[SystemVerilog development guides](../README.md)

Use this guide to define properties, prepare formal environments, and interpret
results within the model actually analyzed. It complements the
[coding standard](../sv-code-standard.md), [architecture contracts](../sv-module-architecture.md),
and [verification/acceptance criteria](../sv-compliance.md). Normative force, profiles,
and exceptions follow the coding standard's common governance.

A proof establishes a property of an identified configuration and model. Specification,
RTL translation, environment assumptions, and physical boundaries still need review.
These are project controls, with no claim of product certification or that every
example property has already been proved. Recurring failure scenarios are maintained
in [common pitfalls](../sv-common-pitfalls.md); this guide states proof obligations and
provides a local incorrect/correct teaching pair under each rule.

Every rule has **Examples** contrasting an incorrect pattern with its correction. Incorrect snippets demonstrate
the stated defect
and MUST NOT enter accepted harnesses or result-processing scripts. New fragments
are illustrative and have no execution claim. A correct infrastructure-negative
fixture deliberately violates a property so the qualification gate can verify its
detection; that expected failure is distinct from a product approval. Concurrent
SVA fragments require a frontend qualified for the specific syntax;
they are not automatically supported by the native `read_verilog -formal -sv` path.
The [complete register example](#symbiyosys) records parsing, lint, bounded checking, induction and cover
for one eight-bit instance.

For source revisions and adoption decisions, see the
[technical sources](../sv-code-standard.md#sources-and-adaptation-decisions).

Adapt the inline examples to the design under review. The [language index](../README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

- [Navigation](#navigation)
- [Formal rules](#formal-rules)
- [Frontend selection and assertion semantics](#frontend-selection-and-assertion-semantics)
- [Independent SymbiYosys example](#independent-symbiyosys-example)
  - [Contract and obligation](#contract-and-obligation)
  - [Task configuration](#task-configuration)
- [Lean, Rocq/Coq, and RTL refinement](#lean-rocqcoq-and-rtl-refinement)
- [Equivalence with EQY](#equivalence-with-eqy)
- [Acceptance and result records](#acceptance-and-result-records)

<details>
<summary>Formal rules</summary>

- [SV-FV-001: Identify the proof model](#sv-fv-001)
- [SV-FV-002: Separate assert, assume, and cover](#sv-fv-002)
- [SV-FV-003: Check nonvacuity and assumption consistency](#sv-fv-003)
- [SV-FV-004: Distinguish bounded analysis from unbounded proof](#sv-fv-004)
- [SV-FV-005: Separate safety, progress, and fairness](#sv-fv-005)
- [SV-FV-006: Include initial state and reset in the contract](#sv-fv-006)
- [SV-FV-007: Compose demonstrated contracts](#sv-fv-007)
- [SV-FV-008: State the scope of parameterized proofs](#sv-fv-008)
- [SV-FV-009: Define observables for equivalence](#sv-fv-009)
- [SV-FV-010: Bound the formal evidence claim](#sv-fv-010)
- [SV-FV-011: Define checker sampling and history](#sv-fv-011)
- [SV-FV-012: Preserve the obligation through abstraction](#sv-fv-012)
- [SV-FV-013: Prove inductive strengthening lemmas](#sv-fv-013)
- [SV-FV-014: Check the proof flow's detection capability](#sv-fv-014)
- [SV-FV-015: Qualify frontend features](#sv-fv-015)
- [SV-FV-016: Connect mathematical theorems to the circuit](#sv-fv-016)
- [SV-FV-017: Model security observations across executions](#sv-fv-017)
- [SV-FV-018: Make results auditable and reproducible](#sv-fv-018)
- [SV-FV-019: Qualify the formal clock and event model](#sv-fv-019)

</details>

</details>

---

## Navigation

- [Formal rules](#formal-rules)
- [Frontend selection and assertion semantics](#frontends)
- [Independent SymbiYosys example](#symbiyosys)
- [Lean, Rocq/Coq, and RTL refinement](#refinement)
- [Equivalence with EQY](#eqy)
- [Acceptance and result records](#acceptance)

---

<a id="formal-rules"></a>

## Formal rules

---

<a id="sv-fv-001"></a>

### SV-FV-001: Identify the proof model

**Requirement, MUST.** Every formal task identifies top, revision, filelist,
parameters, defines, clocks, resets, initial conditions, abstractions, blackboxes,
properties, assumptions, tools, frontends, and versions. Memories, technology cells,
and external components have justified models. The result accompanies this manifest.

**Rationale.** The proof's applicability depends on how the formal model represents
the delivered implementation and its relevant behavior.

**Evidence.** Reproducible manifest and review of formal-model/RTL differences.
Formal-only macros preserve the functional obligation being established.

**Context.** a manifest for the accompanying, unexecuted proof configuration.

**Counterexample.**

```yaml
top: hold_register
sources: [hold_register.sv]
parameters: {Width: 8}
tool_versions: latest
result: PASS
claim: all_register_properties_proved
```

The manifest selects only the DUT, omits the harness and property set, and leaves tool
identity moving. It cannot establish which obligation was checked. Identify the complete
model and retain an unexecuted result until the recorded campaign runs.

The pending revision fields must be filled before a campaign is accepted.

**Example.**

```yaml
top: hold_register_formal
sources: [hold_register.sv, hold_register_formal.sv]
parameters: {Width: 8}
clock: {signal: clk_i, edge: rising, model: single_clock}
reset: {signal: rst_ni, active: low, kind: synchronous}
initial_state: unconstrained_dut
assumptions: [reset_at_first_sample]
blackboxes: []
frontend: read_verilog_-formal_-sv
source_revision: pending_campaign
tool_versions: pending_campaign
result: NOT_RUN
```

---

<a id="sv-fv-002"></a>

### SV-FV-002: Separate assert, assume, and cover

**Requirement, MUST.** Use `assert` for guarantees, `assume` for justified external
conditions, and `cover` for reachability witnesses. Every assumption has a contract
origin and owner. Assumptions MUST NOT impose the guarantee itself, require correct
DUT outputs, or exclude invalid inputs that the block is required to handle.

**Rationale.** Assumptions restrict the explored executions. Covers establish the
existence of a witness; assertions express universal obligations over the admitted
model. See [SBY formal extensions](https://yosyshq.readthedocs.io/projects/sby/en/latest/verilog.html).

**Evidence.** Assumption table identifying controlled signals, external agent,
justification, and integration-validation method.

**Context.** one synchronous consumer/producer harness fragment.

**Counterexample.**

```systemverilog
// The DUT owns these outputs, but its required behavior is assumed.
aa_output_hold: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  out_valid_o && !out_ready_i |=> out_valid_o && $stable(out_payload_o)
);
ap_output_hold: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  out_valid_o && !out_ready_i |=> out_valid_o && $stable(out_payload_o)
);
```

The assumption removes precisely the executions that would violate the guarantee, making
the matching assertion circular. Constrain only justified environment behavior; assert
DUT-owned guarantees and cover admitted work.

The environment owns `in_valid_i`/`in_payload_i`; the DUT owns
`out_valid_o`/`out_payload_o`.

**Example.**

```systemverilog
aa_input_hold: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  in_valid_i && !in_ready_o |=> in_valid_i && $stable(in_payload_i)
);
ap_output_hold: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  out_valid_o && !out_ready_i |=> out_valid_o && $stable(out_payload_o)
);
cp_output_transfer: cover property (
  @(posedge clk_i) rst_ni && out_valid_o && out_ready_i
);
```

---

<a id="sv-fv-003"></a>

### SV-FV-003: Check nonvacuity and assumption consistency

**Requirement, MUST.** Relevant conditional properties have evidence that their
activation conditions are reachable. Under the proof's same assumptions, the
environment demonstrates reset release, accepted work, and relevant operating states.
Review assumption consistency and whether the selected abstraction retains each
behavior to be checked.

Consistency review MUST include the actual engine-specific lowered model and initialization constraints, not
only source-level assumptions. A cover produced by a different preparation flow does not establish
nonvacuity of the proof model. Contradictory initialization constraints can yield a false PASS in a SAT
strategy. Record the exact tool revision and affected strategy. Adding an unjustified initial value to
obtain a result changes the modeled design and does not repair the qualification argument.

**Rationale.** An implication's useful interpretation depends on the existence of
admitted executions exercising its antecedent.

**Evidence.** Covers, vacuity analysis, and investigation of missing witnesses.
Antecedent coverage supplements assumption review. A cover unreached within a bound
has that bounded status rather than an unbounded unreachability conclusion.

For a multistage property, also seek a witness through the required
intermediate and final events. A reachable outer antecedent does not show
that a nested antecedent ever matched. Witnesses supplement the proof and
assumption review; one successful trace does not establish universal
correctness. [YosysHQ AP120](https://yosyshq.readthedocs.io/projects/ap120/en/latest/)
distinguishes weak-precondition covers from complete witnesses. Its examples
use a named frontend flow and do not establish all-SVA support in every SBY
installation.

**Context.** reach both normal operation and the checked stall antecedent.

**Counterexample.**

```systemverilog
// A one-cycle pipeline is required to accept and forward real work.
aa_no_requests: assume property (@(posedge clk_i) !in_valid_i);
ap_forward: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  in_valid_i && in_ready_o |=> out_valid_o
);
```

The no-request assumption prevents the forwarding antecedent from occurring, so a
passing implication provides no exercised transfer obligation. Remove that unjustified
restriction and require reset-release, acceptance, and relevant stall witnesses under
the final assumption set.

These covers belong to the same harness and assumption set as the hold assertion.

**Example.**

```systemverilog
cp_operating: cover property (@(posedge clk_i) rst_ni);
cp_input_accepted: cover property (
  @(posedge clk_i) rst_ni && in_valid_i && in_ready_o
);
cp_stalled_offer: cover property (
  @(posedge clk_i) rst_ni && out_valid_o && !out_ready_i
);
```

---

<a id="sv-fv-004"></a>

### SV-FV-004: Distinguish bounded analysis from unbounded proof

**Requirement, MUST.** Reports distinguish counterexample, no counterexample up
to bound K, proved property, reached cover, proved unreachability, inconclusive,
and execution error. Depth is expressed in the tool's units and related to model
clocks. Timeout, UNKNOWN, and failed induction MUST NOT be recorded as approval.

**Rationale.** Bounded model checking explores its configured window. An unbounded
claim requires a suitable complete method for the model/property. A failed induction
step alone does not establish a reachable defect from the specified reset state.
See [SBY reference](https://yosyshq.readthedocs.io/projects/sby/en/latest/reference.html)
and [formal extensions](https://yosyshq.readthedocs.io/projects/sby/en/latest/verilog.html).

Classify a failing trace by its engine phase before interpreting its first
state. An induction-step witness can begin outside the reset-reachable set; it is
not automatically a design counterexample. Conversely, do not assume the suspect
state away without proving the required invariant. Record the base-case and
induction outcomes separately. The [YosysHQ VCD/reset discussion][ref-yosyshq-vcd-reset-discussion]
illustrates this distinction. Optimized-away signals also explain some sparse
traces; preserve the transformed model and its logs when interpreting a waveform.

**Evidence.** Final tool status, mode, bound, assumptions, logs, and traces. Reserve
“proved” for an actual completed proof within its recorded scope.

**Context.** an interpretation record for a hypothetical bounded run.

**Counterexample.**

```yaml
example_only: true
mode: bmc
depth: 20
raw_status: PASS
conclusion: proved_for_all_future_cycles
unbounded_proof: true
```

A bounded pass excludes counterexamples only within the explored bound. Record that
bounded conclusion and reserve an unbounded claim for an actually completed proof using
an appropriate method.

This is an illustration, not a result obtained for a delivered design.

**Example.**

```yaml
example_only: true
mode: bmc
depth: 20
depth_unit: tool_transition_step
raw_status: PASS
conclusion: no_counterexample_within_20_steps
unbounded_proof: false
```

---

<a id="sv-fv-005"></a>

### SV-FV-005: Separate safety, progress, and fairness

**Requirement, MUST.** Distinguish safety guarantees, such as authorized delivery,
from progress, such as completion of every accepted request. Bounded properties
specify whether they count clock cycles, enabled cycles, or service opportunities.
Unbounded progress states any required fairness assumptions.

**Rationale.** Progress combines internal scheduling obligations with explicit
external-service conditions. Those responsibilities remain separately reviewed.
See [YosysHQ AP109](https://yosyshq.readthedocs.io/projects/ap109/en/latest/index.html).

**Evidence.** Admitted arbitrary stalls, justification of each bound, and execution
of a suitable formal mode. Response identity, ordering, and absence of unsolicited
responses are additional properties beyond a deadline check.

For a bound expressed in service-event occurrences, separately establish that
the event recurs while progress is required. A counter bound alone can hold
forever when the event never happens. Use a proved recurrence guarantee or a
justified external-service assumption; include its dependency in the composed
proof. Simic and Baddam's Qualcomm
[DVCon US 2025 liveness study, Section II.A](https://dvcon-proceedings.org/wp-content/uploads/1098.pdf)
illustrates this decomposition. Its ranged notation is explicitly explanatory
shorthand for strong eventuality; do not copy it as an interchangeable weak SVA
sequence. A service-event bound is not automatically a wall-clock deadline.

**Context.** bounded response for a single-outstanding-operation contract.

**Counterexample.**

```systemverilog
// Claimed conclusion: every accepted request completes within eight cycles.
ap_response_deadline: assert property (
  @(posedge clk_i) response_fire |-> response_authorized
);
```

A design that never responds can satisfy this authorization property. Keep the safety
check and add a separately specified progress obligation with a justified bound and
external-service assumptions.

The specification promises completion within eight `clk_i` edges after acceptance, with
no cancellation except reset and no dependency on unconstrained external service.

**Example.**

```systemverilog
ap_authorized_delivery: assert property (
  @(posedge clk_i) response_fire |-> response_authorized
);
ap_response_deadline: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  request_fire |-> ##[1:8] response_fire
);
```

---

<a id="sv-fv-006"></a>

### SV-FV-006: Include initial state and reset in the contract

**Requirement, MUST.** Initial state is free or constrained according to the actual
contract. Reset assumptions specify polarity, duration, clock relationship, and
whether reset can reoccur. Unreset data may remain symbolic, protected by its validity
conditions. `disable iff` expresses checker activation; reset state itself requires
an explicit verification obligation.

**Rationale.** Proof scope includes startup and any admitted subsequent resets,
including retained or initially unknown data.

**Evidence.** Relevant cold, operational, and partial-reset tasks; safe-state checks
remain active over the intervals they are intended to examine.

**Context.** synchronous reset check with free later resets.

**Counterexample.**

```systemverilog
ap_reset_result: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  !rst_ni |=> data_o == '0
);
```

The property is disabled whenever its reset antecedent would be active, so it never
checks the reset effect. Use valid history and an independent reset-result obligation
that remains active for that transition.

This procedural fragment uses the Yosys formal history contract inside a single-clock
harness; `data_o` is the DUT's reset-to-zero output.

**Example.**

```systemverilog
logic past_valid_q;
initial past_valid_q = 1'b0; // Verification history only; not DUT initialization.
always @(posedge clk_i) begin
  past_valid_q <= 1'b1;
  if (!past_valid_q) assume (!rst_ni);
  if (past_valid_q && !$past(rst_ni)) begin
    assert (data_o == '0);
  end
end
```

---

<a id="sv-fv-007"></a>

### SV-FV-007: Compose demonstrated contracts

**Requirement, MUST.** Every assumption about another block is discharged by a
demonstrated guarantee of that block or a controlled platform requirement. Composition
reviews dependency cycles among assumptions. Input stability under stall may be a
consumer assumption and must be a producer guarantee at the connected boundary.

A previously proved implication from child input assumptions to child output
guarantees MUST NOT become an unconditional output assumption while proving
those same input assumptions at the parent boundary. With the child logic
retained, such an assumption can constrain its inputs and hide the integration
defect. Either preserve the independent parent-input obligation with concrete
child guarantees still asserted, or use a justified abstraction with the
concrete output driver removed and the guarantee restricted to its proved
input domain. Record the actual cut and the dependencies of each discharged
obligation. See [SV-PIT-138](../sv-common-pitfalls.md#sv-pit-138) and
[Gisselquist's correction](https://zipcpu.com/formal/2018/12/18/skynet.html).

When composition uses circular dependencies, document the specific sound proof
rule, independently established initial conditions, and the temporal dependency
that closes its induction argument. Mutual current-cycle implications alone
do not establish either guarantee. Check the lowered assumption timing:
[Sankur's circular-composition walkthrough](https://osankur.github.io/formal-verification-blog/sby-circular.html)
shows why a preparation option can change that timing. Its tool setting is not
a universal recipe for making arbitrary circular contracts sound.

When importing separately proved operation or method contracts, establish the
semantics of the combinations permitted within one physical clock cycle. Record
which arguments/observations refer to the pre-state, which refer to an earlier
logical operation, and which combinations are disallowed. A per-method proof does
not by itself establish serializability of every simultaneous call pattern. Use
an explicit joint transition, a demonstrated ordering/linearization argument, or
a justified scheduling restriction. Bourgeat et al.,
[Making Concurrent Hardware Verification Sequential, PLDI 2025, pages
228:3–228:4][ref-making-concurrent-hardware-verification-sequential-p],
explain this issue and solve it within their specific language restrictions.
This guide adopts the composition obligation, not a universal ban on concurrent
SystemVerilog updates. Existing next-state and ordered-observation rules remain
applicable.

**Rationale.** An integration-level argument establishes that the component contracts
can hold together, including progress dependencies.

**Evidence.** Producer/consumer assume-guarantee matrix, connection checks, and
progress properties at the level containing each dependency cycle.

**Context.** the same property used at two separately scoped boundaries.

**Counterexample.**

```systemverilog
// Producer proof: assumes its own promised output behavior.
aa_producer_output: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid && !ready |=> valid && $stable(payload)
);
// Consumer proof: assumes the same behavior, with no producer guarantee proved.
aa_consumer_input: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid && !ready |=> valid && $stable(payload)
);
```

Both sides rely on the same behavior without any owner proving it. Establish the
producer guarantee first, then discharge the separately scoped consumer assumption using
that guarantee and the integration connection.

Place the first statement in the producer proof and the second in the consumer proof.
The integration must identify both as the same connected channel contract.

**Example.**

```systemverilog
// Producer proof: the producer owns this guarantee.
ap_producer_hold: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid && !ready |=> valid && $stable(payload)
);
// Consumer proof: justified by the producer's separately demonstrated guarantee.
aa_consumer_input: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  valid && !ready |=> valid && $stable(payload)
);
```

---

<a id="sv-fv-008"></a>

### SV-FV-008: State the scope of parameterized proofs

**Requirement, MUST.** Declare configurations actually proved. Generalization
requires a validated mathematical argument, a supported parameterized proof method,
or explicitly scoped decomposition. An individual elaboration establishes only its
own configuration unless that additional argument is supplied.

A representative-port, bank, lane, or component proof MUST name the symmetry or
other reduction that covers omitted cases. Define how the renaming acts on inputs,
outputs, state, assumptions and property instances, and establish the required
transition and initial-state correspondence. Index priorities, reset preferences,
topology, and per-instance parameters can distinguish superficially identical
instances. Check each justified orbit representative, or every instance if no
valid reduction has been established. Preserve any fairness assumptions needed by
the actual theorem. See [SV-PIT-169](../sv-common-pitfalls.md#sv-pit-169) and
[Clarke, Filkorn and Jha, CAV 1993, sections 2–5][ref-clarke-filkorn-and-jha-cav-1993-sections-2-5].

**Rationale.** Parameters may change structure, widths, and state encodings, including
corner cases such as non-power-of-two depths.

**Evidence.** Per-configuration proof matrix and explicit exclusions. Symmetry or
symbolic-index reductions identify their bounds, invariance, and preservation argument.

**Context.** separate elaboration tasks.

**Counterexample.**

```ini
[tasks]
width8
width16

[script]
read_verilog -formal -sv parameterized_harness.sv
prep -top parameterized_harness
```

Task names do not override parameters; both tasks can elaborate the same default-width
circuit. Apply each parameter before preparing the top and report the result only for
that actual elaboration.

This SBY fragment assumes an accompanying `parameterized_harness` whose `Width`
parameter consistently configures DUT and checks.

**Example.**

```ini
[tasks]
width8
width16

[script]
read_verilog -formal -sv parameterized_harness.sv
width8: chparam -set Width 8 parameterized_harness
width16: chparam -set Width 16 parameterized_harness
prep -top parameterized_harness
```

---

<a id="sv-fv-009"></a>

### SV-FV-009: Define observables for equivalence

**Requirement, MUST when equivalence supports a change.** Fix reference/candidate
revisions, legal inputs, initial states, comparison points, and X/don't-care semantics.
Latency changes and retiming need an explicit temporal correspondence. Declare
unproved partitions and blackboxes.

Name the actual relation implemented by the engine. Safe-replacement refinement
can be directional: every candidate behavior is admitted by the reference, without
the reverse being true. Record which design is gold/reference and which is gate/
candidate, and how each treats uninitialized state and undefined values. Swapping
them, replacing undefined values, or imposing an initialization/reset sequence
changes the claim and requires justification against the original contract. A
reference value treated as unconstrained must not hide an observable obligation.

A debug-observation noninterference comparison uses the same functional stimuli and
corresponding initial states, varying only the observation/instrumentation in scope.
Specify how inputs are coupled by cycle/event and which functional effects are
compared, including applicable memory, interrupt, and external effects. Observer-only
outputs may have a separate projection without excluding a functional effect.

The relation MUST identify cycle-by-cycle equivalence, a defined latency alignment,
or *stuttering* alignment of steps without observable events. Stuttering is admissible
only when the contract permits the timing difference; observable deadlines, timers,
and handshakes remain part of the comparison. Halt, step, reset, and state-changing
reads have their own contracts.

Approval MUST account for the cells and partitions actually modeled. A switch
that ignores cells without a solver model is an abstraction decision, not a fix
that supplies the missing behavior. Resolve the model, flatten supported hierarchy,
or discharge an explicit abstraction contract before extending the result to the
complete design. Preserve skipped-cell diagnostics and the selected comparison
inventory. The [YosysHQ hierarchical equivalence discussion][ref-yosyshq-hierarchical-equivalence-discussion]
and its missing-model handling change
show why this matters. Also record the exact relation: [`equiv_induct`][ref-equiv-induct]
documents non-divergence after a specified interval of matching observations.
Initial correspondence and the promised observation window remain separate
obligations; a successful command alone does not establish them.

Review the match and cutpoint inventory when synthesis changes generated names or commutative input
assignments. An autogenerated temporary identifier is not a semantic correspondence between independently
optimized designs. Renaming, flattening, or changing partition boundaries is a scoped modeling choice:
retain the resulting comparison inventory and ensure that required effects remain compared instead of
forcing misleading name matches.

**Rationale.** Equivalence establishes preservation against a reference; reference
correctness against the specification remains a separate obligation.
See [YosysHQ EQY](https://yosyshq.readthedocs.io/projects/eqy/en/latest/).

**Evidence.** Per-partition results, correspondence rules, and abstraction review.
Debug comparisons specify capture/read modes, backpressure/overflow, and covered
effects. Simulation-trace comparison is reported as dynamic evidence. The harness
and engine are qualified for the selected temporal relation.

**Context.** cycle-by-cycle output comparison.

**Counterexample.**

```systemverilog
// The contract qualifies payload with valid, but valid outputs are not compared.
ap_payload_equivalent: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  reference_payload == candidate_payload
);
```

Identical payload bits can hide a missing or extra valid transaction, while arbitrary
invalid payloads can create irrelevant mismatches. Compare validity and then compare
payload under the contract's validity qualifier.

The enclosing miter connects the same inputs and corresponding reset state to both
implementations. Data is compared only when the reference output is valid.

**Example.**

```systemverilog
ap_valid_equivalent: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  reference_valid == candidate_valid
);
ap_payload_equivalent: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  reference_valid |-> reference_payload == candidate_payload
);
```

**Additional technical basis:** [YosysHQ EQY, Equivalence and
X-Propagation][ref-yosyshq-eqy-equivalence-and-x-propagation] documents its directional safe-replacement relation
and different gold/gate value semantics; another engine needs its own documented interpretation.

---

<a id="sv-fv-010"></a>

### SV-FV-010: Bound the formal evidence claim

**Requirement, MUST.** The conclusion names its property, model, and established
assumptions. Physical claims about metastability, setup/hold, supply integrity,
emissions, consumption, or attack resistance require evidence for the relevant
physical model. Confidentiality, integrity, and noninterference properties identify
the adversary and its observables.

**Rationale.** The model's boundary determines which logical or physical behaviors
are included in the proof.

**Evidence.** Final scope statement, relevant CDC/RDC/STA analyses, and required
physical tests. A solver certificate supports the formal problem submitted to it.

**Context.** explicitly separated analysis records.

**Counterexample.**

```yaml
model: synchronous_boolean_rtl
formal_result: PASS
separate_obligations:
  metastability_and_cdc: proved_by_boolean_solver
  setup_hold_timing: PASS
  physical_side_channels: PASS
```

The synchronous Boolean model does not contain the physical phenomena behind these
additional claims. Keep the logical property result separate and require appropriate
evidence for CDC, timing, reset crossings, and physical channels.

This planned evidence record contains no completed proof claim.

**Example.**

```yaml
claim: fifo_preserves_accepted_transaction_order
model: synchronous_boolean_rtl
formal_result: NOT_RUN
separate_obligations:
  metastability_and_cdc: NOT_RUN
  reset_domain_crossing: NOT_RUN
  setup_hold_timing: NOT_RUN
  physical_side_channels: NOT_RUN
```

---

<a id="sv-fv-011"></a>

### SV-FV-011: Define checker sampling and history

**Requirement, MUST.** Every property identifies clock, sampling instant, reset,
and minimum history. `$past` is guarded until valid history exists. Translating
concurrent properties into auxiliary state and immediate assertions preserves the
same temporal relationship, including overlapped versus nonoverlapped implication.

For gated sampled-value functions, minimum history is measured in the
function's eligible prior samples; it is not necessarily elapsed clock
cycles. See [SV-VER-017](../sv-compliance.md#sv-ver-017).

The cancellation model also preserves whether reset or abort acts between
clock samples or only on a selected edge. Translating an asynchronous
`disable iff` into a synchronous observer, or the reverse, changes which
in-flight obligations survive a pulse. Qualify that distinction with the actual
assertion frontend and event model; acceptance of the source syntax does not
establish it. See [SV-PIT-155](../sv-common-pitfalls.md#sv-pit-155) and
[SV-VER-015](../sv-compliance.md#sv-ver-015).

**Rationale.** Correct alignment relates the sampled antecedent to the intended
state update. In Yosys formal clocked blocks, `$past` has no defined initial value;
see [formal extensions](https://yosyshq.readthedocs.io/projects/sby/en/latest/verilog.html).

**Evidence.** Sampling timeline and positive/negative cases, including the first
edge, reset reapplication, and activation at the explored window boundary.

**Context.** one-step load relation.

**Counterexample.**

```systemverilog
// DUT data_o is updated by a nonblocking assignment on this same edge.
always @(posedge clk_i) begin
  if (rst_ni && load_i) begin
    assert (data_o == data_i);
  end
end
```

The immediate assertion samples the old output while comparing the current input,
imposing a zero-cycle relation on a register. Compare the present output with the
previously sampled load/input and guard access to that history.

`past_valid_q` is initialized to zero only in the harness, then set after each sampled
edge. The DUT uses synchronous reset.

**Example.**

```systemverilog
always @(posedge clk_i) begin
  past_valid_q <= 1'b1;
  if (past_valid_q && $past(rst_ni) && $past(load_i)) begin
    assert (data_o == $past(data_i));
  end
end
```

---

<a id="sv-fv-012"></a>

### SV-FV-012: Preserve the obligation through abstraction

**Requirement, MUST.** Every abstraction documents added and removed behaviors.
Symbolic memory responses, cone cuts, and blackboxes require an argument that the
result still supports the intended property.

A symbolic-memory abstraction MUST retain valid address-domain and watched-location semantics. A five-word
memory with a three-bit address has representable values outside its storage. Constrain those addresses only
when the external contract excludes them; otherwise retain and check the required invalid-access behavior.
Bounding an internal watched-location selector to implemented storage can legitimately scope a
valid-location property; this is distinct from constraining actual DUT/environment inputs, and it does not
discharge invalid-access obligations. An arbitrary watched location must keep its identity across the trace
when that identity is essential to the proof (`anyconst` rather than an independently changing `anyseq`).
For an out-of-range access, the [SBY formal extensions][ref-sby-formal-extensions] document the
symbolic-value distinction. Neither reading constitutes a local proof run.

For a safety overapproximation, output constraints MUST admit every legal concrete response, not merely leave some
input/output trace satisfiable. Combining individually plausible constraints can silently exclude an entire legal
input case. In the multiplier abstraction displayed in [Gisselquist's 2020 filter
account][ref-gisselquist-s-2020-filter-account], an unconditional operand-sign XOR constraint conflicts with a
zero-product constraint for zero times a negative operand. This is a direct deduction from those displayed
constraints, not a claim about all multiplier abstractions or a solver defect. For an exact, sufficiently wide
signed product, handle zero operands before applying the nonzero-product sign relation; truncated or overflowing
arithmetic needs its own relation. Partition boundary cases and check that their concrete outcomes remain
admitted. A cover of one ordinary transaction does not discharge this obligation.

The harness MUST distinguish a symbolic selector's time stability from a
constraint's domain. An assumption about `items[watched_index]` constrains that
selected item; `anyconst` does not automatically apply the assumption to every
item. If the external contract requires every input lane or entry to be legal,
express that full input-domain condition, for example with generated assumptions
for a finite domain. Keep watched-item assertions scoped to their justified
assumptions. Yosys `allconst`/`allseq` provide different quantifier behavior and
require separate backend qualification; they are not standard SystemVerilog
attributes. See [SV-PIT-156](../sv-common-pitfalls.md#sv-pit-156) and the
[Yosys 0.70 formal-extension semantics][ref-yosys-0-70-formal-extension-semantics].

When proof coverage or core extraction guides reduction, the final retained set
MUST be demonstrated sufficient as a whole. Several different sufficient cores
may exist; intersecting them, or simultaneously deleting every equation that was
individually dispensable, need not preserve the proof. State the candidate equation
universe, fixed backbone, property set, and whether the result is one core, a minimal
core, a union, or an intersection. Recheck cumulative cuts. See
[SV-PIT-168](../sv-common-pitfalls.md#sv-pit-168) and
[Ghassabani et al., ASE 2017, sections III–IV](https://loonwerks.com/publications/pdf/ghassabani2017ase.pdf).
The local teaching case is combinational; it does not qualify a sequential core
extraction tool or its implementation-level traceability.

**Rationale.** Abstraction direction depends on the property. A conservative
behavioral overapproximation may make a safety proof harder while preserving a
successful conclusion about the concrete implementation.

**Evidence.** Concrete/abstract relationship, remaining obligations, and independent
review. Internal correctness remains a demonstrated obligation rather than an
unjustified harness constraint.

**Context.** an unconstrained data-return abstraction.

**Counterexample.**

```systemverilog
// The real memory may contain arbitrary words, but the harness restricts them.
always_comb begin
  assume (memory_response_data == 32'h0000_0000);
end
```

This removes legal nonzero memory responses and may hide a control defect triggered by
returned data. For the stated control-only safety check, use a justified
overapproximation with unconstrained data and separately modeled protocol timing.

This fragment overapproximates memory contents for a control-only safety check; it does
not establish memory data correctness, protocol timing, or progress.

**Example.**

```systemverilog
(* anyseq *) logic [31:0] abstract_read_data;
// The harness defines and reviews valid/ready timing separately.
assign memory_response_data = abstract_read_data;
// The checked property must be justified under arbitrary returned data.
```

---

<a id="sv-fv-013"></a>

### SV-FV-013: Prove inductive strengthening lemmas

**Requirement, MUST.** Auxiliary invariants used for induction are established in
the initial state and preserved by transitions, or discharged by an already
established contract. An unproved assertion MUST NOT automatically become an assumption.

**Rationale.** A valid invariant justifies restricting an inductive argument to the
relevant state space.

**Evidence.** Lemma dependencies, base/preservation arguments, and an acyclic or
otherwise justified composition of proof obligations.

When an abstract-state counterexample suggests a helper, first establish that
helper from the real initialization and transition model. Preserve the dependency
order in the proof record; an infeasible-looking trace is a hypothesis, not
permission to assume it away. The same
[Qualcomm liveness study, Sections II.B–C](https://dvcon-proceedings.org/wp-content/uploads/1098.pdf)
uses proved helpers before dependent proof nodes. Tool-specific abstraction and
proof-structure facilities require separate qualification.

**Context.** assert an occupancy invariant as a separate obligation.

**Counterexample.**

```systemverilog
// The occupancy bound has not been proved.
aa_occupancy_bound: assume property (
  @(posedge clk_i) disable iff (!rst_ni)
  occupancy_q <= DepthEntries
);
ap_empty_consistent: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  empty_o == (occupancy_q == 0)
);
```

Assuming an unproved internal invariant excludes overflow states instead of establishing
that they are unreachable. Prove the invariant's initial/reset and transition
obligations before using it in a justified decomposition.

`DepthEntries` is positive and `occupancy_q` is sized to represent every value through
that bound.

**Example.**

```systemverilog
ap_occupancy_bound: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  occupancy_q <= DepthEntries
);
ap_empty_consistent: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  empty_o == (occupancy_q == 0)
);
```

Both properties require actual proof. The first may support a later decomposition
only after its reset/transition argument and assumptions are established.

---

<a id="sv-fv-014"></a>

### SV-FV-014: Check the proof flow's detection capability

**Requirement, MUST.** Campaigns used as gates include at least one relevant
negative check: a known violation or isolated controlled mutation that the affected
property is expected to reject. The mutation remains separate from product sources.

Run the relevant known-negative fixture through the same engine, strategy, preprocessing, initialization
policy, and version as the gate. An alternate backend detecting the mutation does not qualify a strategy
that incorrectly passes it. Prefer a mutation with an observable contract violation and preserve both
expected and observed results. A fix in a later tool release requires a new run on the installed executable.

**Rationale.** A detection check establishes that the intended property and selected
flow participate in the result.

**Evidence.** Mutation identity, expected property, observed result, and preservation
of the original sources. Selection addresses a concrete flow risk, rather than
requiring an unlimited mutation campaign.

**Context.** verify an expected negative-task status.

**Counterexample.**

```python
import subprocess

run = subprocess.run(["sby", "-f", "negative_hold.sby", "prove"], check=False)
if run.returncode != 0:
    print("PASS: the property detected the mutation")
```

A tool error, missing solver, or other nonzero exit is not the expected property
failure. Check the isolated negative task's actual status and review its failure
identity; qualification succeeds only when the intended check rejects the controlled
defect.

The isolated fixture must already exist. For this example it contains only the intended
`a_hold_result` assertion, and the failing trace must be reviewed against the controlled
hold violation. A fresh task directory prevents an earlier failure status from being
mistaken for the current run. A tool ERROR or UNKNOWN is not the expected property FAIL.

**Example.**

```python
import subprocess
from pathlib import Path

task_dir = Path("negative_hold_prove")
if task_dir.exists():
    raise SystemExit("Archive the previous task directory before qualification")
run = subprocess.run(["sby", "-f", "negative_hold.sby", "prove"], check=False)
status_path = task_dir / "status"
if not status_path.is_file():
    raise SystemExit(f"No task status was produced; tool exit {run.returncode}")
status = status_path.read_text().strip()
if status != "FAIL":
    raise SystemExit(f"Expected a property failure; got {status}, exit {run.returncode}")
```

---

<a id="sv-fv-015"></a>

### SV-FV-015: Qualify frontend features

**Requirement, MUST.** The formal profile records supported features and effective
semantics for interfaces, structs, arrays, clocks, reset, `bind`, sampled-value
functions, and SVA. It checks preservation of properties through backend translation
as a separate obligation from source parsing.

**Rationale.** Language parsing, elaboration, and engine translation are different
capabilities; version changes can alter their support.

**Evidence.** Small compatibility fixtures, a generated-model assertion inventory,
and failing gates for discarded or unsupported required features. See
[SV-RTL-001](../sv-code-standard.md#sv-rtl-001) and
[SV-RTL-050](../sv-code-standard.md#sv-rtl-050).

**Context.** inspect the prepared assertion inventory.

**Counterexample.**

```text
read_verilog -formal -sv frontend_probe.sv
chformal -remove
prep -top frontend_probe
check
# A clean structural check is reported as successful assertion qualification.
```

Removing formal cells can leave a structurally valid model with no remaining obligation.
Preserve required constructs and verify the expected assertion inventory after the exact
preparation passes.

In the named native-Yosys compatibility fixture, the expected count is two immediate
assertions; the count is specific to that fixture and its passes.

**Example.**

```text
read_verilog -formal -sv frontend_probe.sv
prep -top frontend_probe
select -assert-count 2 t:$assert
```

---

<a id="sv-fv-016"></a>

### SV-FV-016: Connect mathematical theorems to the circuit

**Requirement, MUST.** Proof-assistant models identify finite representation,
transition, observables, and a refinement relation to the delivered RTL. Quantization,
overflow, reset, latency, and handshake effects belong to that correspondence.

Arithmetic invariants used in RTL checkers MUST preserve the mathematical domain
they claim. Widen operands before reconstruction when exact arithmetic is required,
and check any companion bounds. An identity evaluated only modulo an unintended
width can admit an invalid result; see
[SV-PIT-102](../sv-common-pitfalls.md#sv-pit-102).

**Rationale.** Finite-width implementation correctness requires more than correctness
of an algorithm over unbounded integers or real numbers.

**Evidence.** State/signal mapping, translation/generation identity, correspondence
lemmas, and inventory of axioms, admissions, and trusted components.

**Context.** finite arithmetic and the intended representation equation.

**Counterexample.**

```systemverilog
logic [7:0] a_i, b_i;
logic [7:0] sum_o;
// An integer-addition theorem supposedly proves this result has no overflow.
assign sum_o = a_i + b_i;
```

The eight-bit destination wraps a sum such as 255 + 1, whereas unbounded integer
addition yields 256. Establish the finite representation and a wide enough
intermediate/result before claiming correspondence to the mathematical operation.

This RTL fragment and mathematical statement describe the same unsigned nine-bit
addition; the snippet itself supplies no Lean/Rocq proof.

**Example.**

```systemverilog
// Refinement obligation for every a_i,b_i in 0..255:
// unsigned(sum_o) = unsigned(a_i) + unsigned(b_i), with no modulo-256 truncation.
// a_i and b_i are logic [7:0]; sum_o is logic [8:0].
assign sum_o = {1'b0, a_i} + {1'b0, b_i};
```

**Additional technical basis:** [RISC-V M extension version 2.0, snapshot
v20260120][ref-risc-v-m-extension-version-2-0-snapshot-v20260120] is a primary example of an architectural
quotient/remainder identity. The checker-width obligation and example are this guide's engineering derivation.

---

<a id="sv-fv-017"></a>

### SV-FV-017: Model security observations across executions

**Requirement, MUST for noninterference claims.** Define secrets, public inputs,
observable outputs, and permitted declassification. Couple two executions only where
the contract requires equality.

For confidentiality, public requests and adversary-admitted debug commands are
coupled across executions differing in the selected secrets. Adversary-accessible
trace data/addresses, snapshots, errors, interrupts, timing, and progress belong to
the observable projection. Lifecycle, permissions, and declassification delimit
authorized access. The harness MUST NOT assume equality of responses whose
independence is the proof goal.

For the distinct integrity claim that observation preserves operation, use matching
functional inputs and corresponding initial states while varying observation as
specified in [SV-FV-009](#sv-fv-009). State cycle/latency/stuttering alignment explicitly.
Timing-visible confidentiality claims require timing in the observable relation.
`peek`, state-changing reads, and invasive capabilities follow
[SV-SEC-007](../sv-compliance.md#sv-sec-007) and
[SV-SEC-009](../sv-compliance.md#sv-sec-009).

**Rationale.** Confidentiality can require comparing executions with different
secrets, while observation-integrity compares different instrumentation choices.
Each question has its own input coupling and output projection.

**Evidence.** Adversary model, paired execution construction, timing assumptions,
event alignment, observable projection, and actual obtained results. Logical claims
retain their boundary against physical channels outside the model.

**Context.** confidentiality miter fragment.

**Counterexample.**

```systemverilog
// Claimed confidentiality proof, but both executions are forced to use one secret.
aa_equal_secrets: assume property (@(posedge clk_i) secret_a == secret_b);
ap_public_payload_equal: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  response_valid_a |-> response_data_a == response_data_b
);
```

Equalizing secrets removes the comparisons needed to detect secret-dependent public
behavior, and payload comparison alone omits validity leakage. Keep the secrets
independent, couple the required public inputs, and compare the complete declared public
projection.

Two DUT instances share `public_request` and start in corresponding public states. This
contract permits no secret-dependent observable output; their secret inputs remain
independent.

**Example.**

```systemverilog
(* anyseq *) logic [127:0] secret_a, secret_b;
(* anyseq *) logic [7:0] public_request;
// Connect secret_a/public_request to instance A, secret_b/public_request to B.
// Do not constrain secret_a == secret_b or assume response equality.
ap_public_response_equal: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  response_valid_a == response_valid_b
);
ap_public_payload_equal: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  response_valid_a |-> response_data_a == response_data_b
);
```

Additional publicly observable effects require corresponding comparisons; these
response properties alone do not cover every side channel.

---

<a id="sv-fv-018"></a>

### SV-FV-018: Make results auditable and reproducible

**Requirement, MUST.** Preserve source/configuration hashes, versions, commands,
per-task status, logs, and relevant witnesses. Reused results stay linked to the
same configuration or have a documented change-impact argument.

Record effective tool options as well as their input files. In an SBY cover task,
record whether `cover_assert` is enabled and qualify the chosen version, frontend,
engine, and options before claiming assertions were checked during that task.
Cover witnesses remain reachability evidence; safety claims require the separately
recorded safety analysis. Validate the intended assertion-checking behavior with
an expected failing example when the qualified tool profile changes. The
[current option reference](https://symbiyosys.readthedocs.io/en/latest/reference.html#options-section)
and the [formal extensions page][ref-formal-extensions-page]
describe different default expectations; the effective installed configuration
must determine the claim.

**Rationale.** Harness and assumption identity determine the question answered by
a campaign even when RTL bytes are unchanged.

**Evidence.** Reproduction package, campaign comparison, and review owner. Unavailable
tools produce `NOT_RUN` rather than synthetic favorable results.

**Context.** capture the actual return code and status.

**Counterexample.**

```bash
sby -f hold_register.sby prove > prove-console.log 2>&1 || true
printf '%s\n' PASS > result.txt
```

The shell discards the real execution status and writes a favorable result even after a
tool failure. Preserve the command return code, task status, log, and configuration
identity instead of synthesizing success.

This shell fragment runs from the accompanying formal example directory. It records,
rather than invents, the result; the command remains unexecuted in the delivered formal
campaign.

**Example.**

```bash
set +e
sby -f hold_register.sby prove > prove-console.log 2>&1
run_status=$?
printf '%s\n' "$run_status" > prove-exit-code.txt
if test -f hold_register_prove/status; then
  cat hold_register_prove/status
else
  printf '%s\n' 'No task status was produced; inspect the execution log.'
fi
exit "$run_status"
```

---

<a id="sv-fv-019"></a>

### SV-FV-019: Qualify the formal clock and event model

**Requirement, MUST.** Formal tasks must identify every relevant clock edge and
asynchronous event, how the selected frontend represents them, and any assumed
relationship. Distinct clocks, opposite edges, gated clocks, and asynchronous reset
effects MUST NOT silently collapse into a single simultaneous-update model.
For SBY tasks that retain different triggering events, select and qualify
`multiclock on`, or justify an alternative abstraction and its property-specific
correspondence to the implementation.

Do not impose equal phase or frequency on unrelated clocks for convenience. For
related clocks, record the actual generated-clock relationship or its justified
abstraction. Progress assumptions are separate from safety: a free clock may stop
in an unconstrained model, whereas a progress claim may require a reviewed
clock-progress or fairness contract. State whether reset is genuinely asynchronous
in the model or deliberately abstracted to sampled behavior.

**Rationale.** Naming two clock inputs does not establish that the formal flow
preserves their interleavings. A simplified model can omit the event ordering that
causes a defect.

**Evidence.** Reviewed translated event model, qualified frontend/engine options,
reachable independent-edge/reset witnesses, and deliberate event-order defects
detected by the corresponding checks. This evidence complements
[SV-FV-001](#sv-fv-001), [SV-FV-005](#sv-fv-005), and
[SV-FV-006](#sv-fv-006); it does not replace physical CDC/RDC and timing evidence.

**Context.** options for a two-clock safety task. Both fragments belong to the
same `.sby` task with independently clocked read/write state. Its `[script]`,
`[files]`, and engine have been selected separately; reset behavior and allowed
clock relationships are explicit in the harness. The option fragment is not a
complete runnable campaign or an executed proof result.

**Counterexample.**

```ini
[options]
mode prove
depth 40
multiclock off
```

**Why this is incorrect:** For this task, the single-clock abstraction does not
preserve the independent read/write triggering events being claimed. Increasing
the depth does not restore omitted event orderings.

**Example.**

```ini
[options]
mode prove
depth 40
multiclock on
```

**Why this is correct:** The task now requests the frontend's multiple-clock and
asynchronous-logic model. The harness must still preserve admitted interleavings,
qualify clocks/reset handling, and justify progress assumptions. The option alone
does not prove CDC correctness, model analog metastability, or verify a physical
reset tree. Do not interpret an unexecuted configuration as a successful proof.

**Technical basis:** [YosysHQ AP011, clock signals][ref-yosyshq-ap011-clock-signals],
[SBY option reference](https://symbiyosys.readthedocs.io/en/latest/reference.html#options-section),
and [SBY global formal timestep](https://symbiyosys.readthedocs.io/en/latest/verilog.html#global-clock).

---

<a id="frontends"></a>

## Frontend selection and assertion semantics

SymbiYosys/SBY organizes tasks and engines around a model prepared by Yosys. Circuit
and property support depend on the selected toolchain. Record that complete chain
and its qualified language features.

| Path | Adoption criterion |
| --- | --- |
| `read_verilog -formal -sv` | The native frontend documents a SystemVerilog subset. The complete example below uses vectors, simple processes, and immediate assertions. |
| `read_slang` | The slang/sv-elab integration expands RTL elaboration. Separately qualify the verification constructs and their translation to the engine. |
| `verific -sv` | Requires the appropriate distribution/integration. SBY documents a supported concurrent-SVA subset and limitations; qualify the constructs actually used. |

Capabilities and options are described in the
[Yosys frontend reference](https://yosyshq.readthedocs.io/projects/yosys/en/stable/cmd/index_frontends.html),
the sv-elab documentation,
and the [SBY Verific/SVA page](https://yosyshq.readthedocs.io/projects/sby/en/latest/verific.html).
Recent Yosys versions incorporate the slang integration; earlier versions may use
a plugin. Confirm availability and invocation in the installed version.

An SVA checker such as `valid && !ready |=> valid && $stable(payload)` expresses a
useful contract. Use a qualified frontend that supports it, or validate a translation
with explicit history against the same obligation. The model must distinguish the
previous sample from values updated by nonblocking assignments. See the formal
failure catalogue in [sv-common-pitfalls.md](../sv-common-pitfalls.md) for recurring
frontend and sampling mistakes.

---

<a id="symbiyosys"></a>

## Independent SymbiYosys example

The original campaign checked syntax, types and elaboration with pyslang 12.2.0 and ran
Verilator with `--lint-only --timing --assert -Wall`. A separate local run extracted the three
files below and ran SBY v0.65, Yosys 0.66+2 (revision `7d3819c6b`) and Z3 4.15.5.
At `Width=8`, BMC passed to depth 20, induction proved the three assertions, and all three covers
were reached within four steps. Changing the load branch to update unconditionally made
`a_hold_result` fail at step 3. The [quality workflow](../../../.github/workflows/quality.yml)
checks the guide's structure. Use the commands below to repeat the formal run.

Save the following files together in a working directory. The example checks an enabled register with
synchronous reset. Its results apply only to the stated width, clock and reset assumptions.

### Contract and obligation

The configuration is `Width=8`. At a rising edge, active-low reset clears the word;
otherwise `load_i=1` loads `data_i`; otherwise the value is retained. The DUT's initial
state is unconstrained. The harness requires reset at the first edge and leaves its
later reapplication unconstrained. This is a single-clock synchronous model: each
step represents the corresponding transition, without a claim about clock period,
duty cycle, or analog timing.

**Complete file, `hold_register.sv`:**

```systemverilog
`default_nettype none

/** ============================================================================
 *  @brief      Store one word of positive width.
 *
 *  @par Clock and Reset
 *              At the rising edge, active-low synchronous reset clears the word.
 *              Otherwise load samples data_i. A disabled load preserves the word.
 * ========================================================================== */
module hold_register #(
  parameter int unsigned Width = 8
) (
  input logic clk_i,
  input logic rst_ni,
  input logic load_i,
  input logic [Width-1:0] data_i,
  output logic [Width-1:0] data_o
);
  logic [Width-1:0] data_q;

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      data_q <= '0;
    end else if (load_i) begin
      data_q <= data_i;
    end
  end

  assign data_o = data_q;
endmodule : hold_register

`default_nettype wire
```

**Complete file, `hold_register_formal.sv`:**

```systemverilog
`default_nettype none

/** ============================================================================
 *  @brief      Check reset, load and hold for an eight-bit register.
 *
 *  @par Assumptions
 *              Inputs are symbolic. Reset is required at the first rising edge.
 *              Later reset, load and data remain unconstrained.
 *
 *  @par Sampling
 *              The single-clock Yosys model supplies the history used by $past.
 * ========================================================================== */
module hold_register_formal (
  input logic clk_i,
  input logic rst_ni,
  input logic load_i,
  input logic [7:0] data_i
);
  logic [7:0] data_o;
  logic past_valid_q;

  hold_register #(.Width(8)) u_dut (
    .clk_i(clk_i),
    .rst_ni(rst_ni),
    .load_i(load_i),
    .data_i(data_i),
    .data_o(data_o)
  );

  // This initial value belongs only to verification bookkeeping.
  initial past_valid_q = 1'b0;

  always @(posedge clk_i) begin
    past_valid_q <= 1'b1;

    if (!past_valid_q) begin
      a_initial_reset: assume (!rst_ni);
    end

    if (past_valid_q) begin
      if (!$past(rst_ni)) begin
        a_reset_result: assert (data_o == 8'h00);
      end else if ($past(load_i)) begin
        a_load_result: assert (data_o == $past(data_i));
      end else begin
        a_hold_result: assert (data_o == $past(data_o));
      end

      c_loaded_word: cover (rst_ni && data_o == 8'ha5);
      c_held_word: cover (rst_ni && $past(rst_ni) && !$past(load_i) && data_o == 8'ha5);
      c_reset_in_operation: cover (!rst_ni && data_o == 8'ha5);
    end
  end
endmodule : hold_register_formal

`default_nettype wire
```

`past_valid_q` guards the first use of history. Its initialization is verification
bookkeeping, not an assumption that DUT registers already contain zero. The three
assertions cover the distinct priorities of the previous transition. The reset
assertion remains active when checking the effect of reset.

The covers request an observable load, retention, and reset reapplication while data
is present. Review these witnesses together with the assumptions; a reached cover
establishes an admitted execution, not progress for every execution. The
[SBY formal extensions guide](https://yosyshq.readthedocs.io/projects/sby/en/latest/verilog.html)
describes immediate `assert`, `assume`, and `cover`, and history functions.

### Task configuration

**Complete file, `hold_register.sby`:**

```ini
[tasks]
bmc
prove
cover

[options]
bmc: mode bmc
bmc: depth 20
prove: mode prove
prove: depth 20
cover: mode cover
cover: depth 20
timeout 60

[engines]
smtbmc z3

[script]
read_verilog -formal -sv hold_register.sv hold_register_formal.sv
prep -top hold_register_formal

[files]
hold_register.sv
hold_register_formal.sv
```

The configuration uses the `smtbmc` engine with the **Z3** solver and specifies each
mode explicitly. `[files]` supplies the sources and `[script]` prepares the top.
`[tasks]`, task selectors, and mode/depth options follow the
[official SBY reference](https://yosyshq.readthedocs.io/projects/sby/en/latest/reference.html).
SBY, Yosys, `yosys-smtbmc`, and Z3 versions must form a compatible baseline.

In the directory containing the design, harness and task file, run the three tasks.

```sh
sby -f hold_register.sby bmc
sby -f hold_register.sby prove
sby -f hold_register.sby cover
```

`-f` replaces the task's result directory; archive evidence that must be retained
before repeating the command. This option and witness inspection are demonstrated
in the [official tutorial](https://yosyshq.readthedocs.io/projects/sby/en/latest/quickstart.html).
These commands require the tools to be installed. Their presence in this guide does
not establish an execution result.

| Task | Question | Interpretation of an actual favorable result |
| --- | --- | --- |
| `bmc`, depth 20 | Is there a violation within the configured bound? | No counterexample within that window and model. |
| `prove`, depth 20 | Can the engine establish the properties without a time bound? | Only a completed proof supports the unbounded conclusion; depth guides the method. |
| `cover`, depth 20 | Are witnesses for the requested events reachable within the bound? | The covered conditions were reached by admitted executions. |

For the negative control, copy the three files to another directory and change `else if (load_i) begin`
to `else begin` in the design. Repeat the BMC command and inspect the failing assertion and trace.
Classify an induction limitation, resource limit, and tool error separately. Recurring proof-result mistakes are
catalogued in [sv-common-pitfalls.md](../sv-common-pitfalls.md).

---

<a id="refinement"></a>

## Lean, Rocq/Coq, and RTL refinement

Proof assistants can establish properties of arithmetic and abstract state machines.
Lean provides `BitVec` and automation for bit-vector problems, documented in its
[bit-vector reference](https://lean-lang.org/doc/reference/latest/Basic-Types/Bitvectors/).
Axioms and hypotheses remain part of the theorem statement; Rocq/Coq distinguishes
them from definitions in its
[assumptions reference](https://rocq-prover.org/refman/language/core/assumptions.html).

Adoption in this project requires three verifiable correspondences: the mathematical
specification to its finite representation; that representation to the modeled state
transition; and that transition to the identified RTL. For example, signed fixed-point
multiplication requires corresponding intermediate product width, scale reduction,
tie-breaking rule, and saturation behavior. Each belongs to the refinement argument.

Record observables, latency, equivalence/refinement relations, additional axioms, and
independent checks. A hand-written model requires correspondence evidence; an automated
translation adds its translator to the trust argument. **No executed Lean/Rocq integration
or certified theorem is delivered with this example.**

---

<a id="eqy"></a>

## Equivalence with EQY

[EQY](https://yosyshq.readthedocs.io/projects/eqy/en/latest/) performs equivalence checking
with Yosys. Adoption requires a fixed `gold` reference, a `gate` candidate, both source
lists, and the observable relation. The
[official tutorial](https://yosyshq.readthedocs.io/projects/eqy/en/latest/quickstart.html)
describes the section-based configuration and per-partition results.

A refactoring that preserves latency may compare responses in the same cycle. An
added pipeline requires a relation that represents the new latency and preserves
transaction order. Validate any transfer of environmental assumptions to the new
configuration and record the signal/state correspondence explicitly.

The report must identify unproved partitions, black boxes, and X handling. Equivalence
preserves the reference within the checked scope; specification satisfaction requires
its own evidence. **This package includes no executed EQY campaign or qualified
implementation netlist.**

---

<a id="acceptance"></a>

## Acceptance and result records

For a stalled-channel property, the assertion result and the cover result answer separate questions.
Both runs use the same reset model, assumptions and parameter configuration.

```mermaid
flowchart TD
    M["Record model and assumptions"] --> A["Check that data holds during a stall"]
    M --> C["Cover a reachable stall"]
    A --> F["Violation: inspect the counterexample"]
    A --> P["Pass: record proof method or search depth"]
    C --> T["Reached: retain the witness trace"]
    C --> U["Unreached: inspect bounds and assumptions"]
```

A depth-limited search can finish without a violation even when the first stall lies beyond the bound.
A witness establishes reachability. The assertion result supplies the evidence for data stability.
See [SV-FV-003](#sv-fv-003) and [SV-FV-004](#sv-fv-004).

The campaign owner reviews requirements, assumptions, and antecedent reachability
before accepting an engine log. For a failure, preserve the trace and determine
whether it represents admitted system behavior. For `UNKNOWN`, preserve the cause
and the outstanding obligation. For a successful task, verify the property inventory
and configuration hash before recording the conclusion.

```yaml
property_id: HOLD_REGISTER_LOAD_001
requirement: load_samples_data_at_rising_edge
configuration: {width: 8, reset: synchronous_active_low}
initial_state: unconstrained_dut
assumptions: [reset_at_first_sample]
reset_reapplication: unconstrained
frontend: read_verilog_-formal_-sv
engine: smtbmc
solver: z3
mode: prove
depth: 20
source_digest: pending_campaign
result: NOT_RUN
evidence: null
```

This record describes a campaign that has not been run. After execution, replace
pending fields with actual evidence and the reported task status. The configuration
matrix identifies exactly what was included in the campaign. Release criteria are
specified in [sv-compliance.md](../sv-compliance.md).

[ref-yosyshq-vcd-reset-discussion]: https://yosyshq.discourse.group/t/yosys-formal-vcd-trace-dump/102
[ref-making-concurrent-hardware-verification-sequential-p]: https://adam.chlipala.net/papers/FjfjPLDI25/FjfjPLDI25.pdf
[ref-clarke-filkorn-and-jha-cav-1993-sections-2-5]: https://www.cs.cmu.edu/~emc/papers/Conference%20Papers/Exploiting%20Symmetry%20In%20Temporal%20Logic%20Model%20Checking.pdf
[ref-yosyshq-hierarchical-equivalence-discussion]: https://yosyshq.discourse.group/t/equiv-opt-on-hierarchical-designs/152
[ref-equiv-induct]: https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_passes_equiv.html#equiv-induct-proving-equiv-cells-using-temporal-induction
[ref-yosyshq-eqy-equivalence-and-x-propagation]: https://yosyshq.readthedocs.io/projects/eqy/en/latest/xprop.html
[ref-sby-formal-extensions]: https://symbiyosys.readthedocs.io/en/latest/verilog.html
[ref-gisselquist-s-2020-filter-account]: https://zipcpu.com/dsp/2020/07/28/down-sampler.html
[ref-yosys-0-70-formal-extension-semantics]: https://yosyshq.readthedocs.io/projects/yosys/en/v0.70/using_yosys/verilog.html#non-standard-or-systemverilog-features-for-formal-verification
[ref-risc-v-m-extension-version-2-0-snapshot-v20260120]: https://docs.riscv.org/reference/isa/v20260120/unpriv/m-st-ext.html
[ref-formal-extensions-page]: https://symbiyosys.readthedocs.io/en/latest/verilog.html#systemverilog-immediate-assertions
[ref-yosyshq-ap011-clock-signals]: https://yosyshq.readthedocs.io/projects/ap011/en/latest/unexpected.html#clock-signals

<!-- EOF -->

