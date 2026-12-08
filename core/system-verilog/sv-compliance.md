<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# SystemVerilog Compliance and Assurance

[SystemVerilog development guides](README.md)

This guide defines acceptance requirements and the evidence needed to support claims
about an implementation. It covers configuration control, dynamic verification,
assertions, security, and the applicability of external standards. Formal methods and
the SymbiYosys flow are covered in [sv-tests-formal.md](test/sv-tests-formal.md).
Detailed recurring-failure analyses, CWE mappings, and CVE case studies belong
in [sv-common-pitfalls.md](sv-common-pitfalls.md).

An assessment applies to an identified configuration: revision, parameters, defines,
top, dependencies, tools, constraints, and target. A conformance claim must identify
the requirements assessed, the methods used, the results, and unresolved findings.
This collection proposes an engineering policy; product certification requires its
own applicable assessment and evidence.

Normative terms and the exception process are defined once in
[sv-code-standard.md](sv-code-standard.md#governance). Conditional rules apply
when the feature or risk exists. A not-applicable decision requires a concrete
reason, such as a combinational block with no clock, state, or confidential data.

**Example convention.** Every numbered rule contains a concrete incorrect/correct
code pair, with a short explanation of the violation and its correction. Incorrect
examples are deliberately noncompliant and must not be adopted as production code.
SystemVerilog examples
are scoped fragments unless declared complete. Configuration and evidence examples
are original project formats, not schemas prescribed by ISO, IEC, IEEE, or CENELEC.
Names and values in them are illustrative. `NOT_RUN` and `not_assessed` deliberately
avoid inventing execution results. The [example runs](#delivery-evidence) identify the
configurations and limits of the recorded checks.

Adapt the inline examples to the design under review. The [language index](README.md#evidence)
summarizes the tool profiles and scope of the reported checks.

<a id="rule-index"></a>

<details>
<summary><strong>On this page</strong></summary>

- [Navigation](#navigation)
- [Acceptance controls](#acceptance-controls)
- [Profile-specific gates](#profile-specific-gates)
  - [Conditional FPGA implementation gates](#conditional-fpga-implementation-gates)
  - [Incremental verification flow](#incremental-verification-flow)
- [External standards and applicability](#external-standards-and-applicability)
  - [Language, verification, and IP exchange](#language-verification-and-ip-exchange)
  - [Verification and validation: IEEE 1012-2024](#verification-and-validation-ieee-1012-2024)
  - [Systems engineering, requirements, and architecture](#systems-engineering-requirements-and-architecture)
  - [Automotive functional safety: ISO 26262](#automotive-functional-safety-iso-26262)
  - [General functional safety: IEC 61508](#general-functional-safety-iec-61508)
  - [Railway applications: EN 50126 and EN 50129](#railway-applications-en-50126-and-en-50129)
  - [Industrial cybersecurity: IEC and EN IEC 62443](#industrial-cybersecurity-iec-and-en-iec-62443)
  - [Automotive cybersecurity: ISO/SAE 21434](#automotive-cybersecurity-isosae-21434)
  - [Security evaluation: ISO/IEC 15408](#security-evaluation-isoiec-15408)
  - [Nuclear instrumentation and control: IEC 62566](#nuclear-instrumentation-and-control-iec-62566)
  - [Airborne electronic hardware: ED-80/DO-254](#airborne-electronic-hardware-ed-80do-254)
  - [Turning references into an auditable project mapping](#turning-references-into-an-auditable-project-mapping)
- [Dynamic verification and assertions](#dynamic-verification-and-assertions)
- [Hardware security requirements](#hardware-security-requirements)
- [Evidence records](#evidence-records)
  - [Verification campaign manifest](#verification-campaign-manifest)
  - [Example channel traceability](#example-channel-traceability)
  - [Exception record](#exception-record)
- [Evidence from scoped example runs](#evidence-from-scoped-example-runs)
  - [Preserved historical evidence](#preserved-historical-evidence)

<details>
<summary>Acceptance controls</summary>

- [SV-COMP-001: Limit every claim to the assessed object](#sv-comp-001)
- [SV-COMP-002: Freeze the baseline and all build inputs](#sv-comp-002)
- [SV-COMP-003: Link requirements to observable effects](#sv-comp-003)
- [SV-COMP-004: Qualify supported configurations](#sv-comp-004)
- [SV-COMP-005: Block material defects and control waivers](#sv-comp-005)
- [SV-COMP-006: Qualify the verification infrastructure](#sv-comp-006)
- [SV-COMP-007: Distinguish failure, inconclusive, and not run](#sv-comp-007)
- [SV-COMP-008: Apply independence appropriate to risk](#sv-comp-008)
- [SV-COMP-009: Keep coverage claims tied to their measurements](#sv-comp-009)
- [SV-COMP-010: Verify implementation and effective constraints](#sv-comp-010)
- [SV-COMP-011: Preserve correspondence between models](#sv-comp-011)
- [SV-COMP-012: Select change verification by impact](#sv-comp-012)
- [SV-COMP-013: Control provenance and the supply chain](#sv-comp-013)
- [SV-COMP-014: Distinguish functional safety and security](#sv-comp-014)
- [SV-COMP-015: Adopt external standards by applicability](#sv-comp-015)
- [SV-COMP-016: Deliver residual risks and integration obligations](#sv-comp-016)
- [SV-COMP-017: Preserve sufficient and accessible evidence](#sv-comp-017)
- [SV-COMP-018: Close a release with explicit outstanding work](#sv-comp-018)

</details>

<details>
<summary>Dynamic verification and assertions</summary>

- [Planning and incremental development](#planning-and-incremental-development)
- [SV-VER-001: Maintain a traceable verification plan](#sv-ver-001)
- [SV-VER-002: Verify at the level where the risk occurs](#sv-ver-002)
- [SV-VER-003: Verify incrementally](#sv-ver-003)
- [SV-VER-004: Exercise supported parameter sets](#sv-ver-004)
- [SV-VER-005: Verify reset with work in progress](#sv-ver-005)
- [Testbenches that observe and check](#testbenches-that-observe-and-check)
- [SV-VER-006: Use an independent reference model](#sv-ver-006)
- [SV-VER-007: Compare accepted transactions](#sv-ver-007)
- [SV-VER-008: Treat randomization failure as test failure](#sv-ver-008)
- [SV-VER-009: Preserve complete reproduction information](#sv-ver-009)
- [SV-VER-010: Define race-free driving and sampling](#sv-ver-010)
- [SV-VER-011: Bound waits and control test termination](#sv-ver-011)
- [SV-VER-012: Choose a methodology proportionate to complexity](#sv-ver-012)
- [SV-VER-013: Separate coverage collection from error detection](#sv-ver-013)
- [Assertions close to contracts](#assertions-close-to-contracts)
- [SV-VER-014: Keep properties small and identifiable](#sv-ver-014)
- [SV-VER-015: Make sampling and implication explicit](#sv-ver-015)
- [SV-VER-016: Check reset independently of disabled properties](#sv-ver-016)
- [SV-VER-017: Guard temporal history](#sv-ver-017)
- [SV-VER-018: Check unknown values under their qualifiers](#sv-ver-018)
- [SV-VER-019: Qualify the language features used by each tool](#sv-ver-019)
- [Verification qualification and regressions](#verification-qualification-and-regressions)
- [SV-VER-020: Demonstrate that required assertions are enabled](#sv-ver-020)
- [SV-VER-021: Keep evidence from different stages distinct](#sv-ver-021)
- [SV-VER-022: Assess the environment's defect-detection power](#sv-ver-022)
- [SV-VER-023: Declare the fault-injection model](#sv-ver-023)
- [SV-VER-024: Close verification against requirements and gaps](#sv-ver-024)
- [Verification-infrastructure contracts](#verification-infrastructure-contracts)
- [SV-VER-025: Declare subroutine lifetime and arguments explicitly](#sv-ver-025)
- [SV-VER-026: Validate plusargs against a configuration contract](#sv-ver-026)
- [SV-VER-027: Own random streams and preserve their replay contract](#sv-ver-027)
- [SV-VER-028: Give register models access and prediction contracts](#sv-ver-028)
- [SV-VER-029: Qualify physical-time resolution and conversion](#sv-ver-029)
- [SV-VER-030: Qualify foreign-model boundaries and state conversion](#sv-ver-030)
- [SV-VER-031: Preserve inherited verification-phase obligations](#sv-ver-031)
- [Complete example: a passive ready/valid protocol checker](#complete-example-a-passive-readyvalid-protocol-checker)
- [Complete example: a fixed one-cycle delay](#complete-example-a-fixed-one-cycle-delay)
- [Recommended gates by change type](#recommended-gates-by-change-type)
- [SV-VER-032: Define assertion attempt ownership and match selection](#sv-ver-032)
- [SV-VER-033: Give performance measurements an observable contract](#sv-ver-033)

</details>

<details>
<summary>Hardware security requirements</summary>

- [SV-SEC-001: Define assets, trust boundaries, and the attacker](#sv-sec-001)
- [SV-SEC-002: Make authorization complete and deny by default](#sv-sec-002)
- [SV-SEC-003: Establish a secure reset and initialization state](#sv-sec-003)
- [SV-SEC-004: Authorize before the protected effect](#sv-sec-004)
- [SV-SEC-005: Preserve security metadata with its transaction](#sv-sec-005)
- [SV-SEC-006: Check the entire address range without overflow](#sv-sec-006)
- [SV-SEC-007: Specify CSR permissions and read side effects](#sv-sec-007)
- [SV-SEC-008: Define lock persistence and authorized unlocking](#sv-sec-008)
- [SV-SEC-009: Authorize each debug capability by lifecycle](#sv-sec-009)
- [SV-SEC-010: Include DFT and test paths in the security boundary](#sv-sec-010)
- [SV-SEC-011: Inventory every copy of a secret](#sv-sec-011)
- [SV-SEC-012: Give zeroization a complete temporal contract](#sv-sec-012)
- [SV-SEC-013: Define safe behavior for invalid security states](#sv-sec-013)
- [SV-SEC-014: Treat unknowns as verification evidence, not protection](#sv-sec-014)
- [SV-SEC-015: Cross security decisions atomically with their data](#sv-sec-015)
- [SV-SEC-016: Reestablish security across power and retention transitions](#sv-sec-016)
- [SV-SEC-017: Specify permitted digital information flow](#sv-sec-017)
- [SV-SEC-018: Assess physical side channels using physical evidence](#sv-sec-018)
- [SV-SEC-019: Bound the fault-injection claim](#sv-sec-019)
- [SV-SEC-020: Preserve and verify countermeasures after implementation](#sv-sec-020)
- [SV-SEC-021: Qualify entropy and cryptographic randomness](#sv-sec-021)
- [SV-SEC-022: Bound resource exhaustion and incomplete operations](#sv-sec-022)
- [SV-SEC-023: Cover microarchitectural state across context changes](#sv-sec-023)
- [SV-SEC-024: Qualify security-relevant configuration variants](#sv-sec-024)
- [SV-SEC-025: Exercise both authorized and denied security paths](#sv-sec-025)
- [SV-SEC-026: Keep evidence levels and limitations explicit](#sv-sec-026)
- [SV-SEC-027: Control provenance and authenticated updates](#sv-sec-027)
- [SV-SEC-028: Turn applicable findings into regression obligations](#sv-sec-028)
- [SV-SEC-029: Keep nonce and IV allocation within the key lifetime](#sv-sec-029)
- [SV-SEC-030: Decode security-control encodings by their exact meaning](#sv-sec-030)
- [SV-SEC-031: Verify alert delivery and the health of its transport](#sv-sec-031)
- [SV-SEC-032: Commit authenticated plaintext only after verification](#sv-sec-032)
- [SV-SEC-033: Qualify protected configuration update protocols](#sv-sec-033)

</details>

</details>

---

## Navigation

- [Acceptance controls](#acceptance)
- [Profile-specific gates](#gates)
- [External standards and applicability](#external-standards)
- [Dynamic verification and assertions](#dynamic-verification)
- [Hardware security](#hardware-security)
- [Evidence records](#evidence-records)
- [Evidence from scoped example runs](#delivery-evidence)

---

<a id="acceptance"></a>

## Acceptance controls

---

<a id="sv-comp-001"></a>

### SV-COMP-001: Limit every claim to the assessed object

**Applicability:** All profiles.

**Requirement:** Every conformance, portability, security, or proof claim MUST
identify the product/block, revision, configuration, and assessed requirements.
Labels such as IEEE conformance, ASIL readiness, or formal verification MUST have
an explicit scope and supporting evidence.

**Rationale:** Language conformance, functional correctness, and approval of a
regulated development process are different claims.

**Acceptance evidence:** A release record containing the objective, scope,
exclusions, results, and a competent approval authority.

**Example, scoped claim record (YAML).** This record is deliberately incomplete
until the referenced assessment has been performed.

**Counterexample.**

```yaml
claim:
  object: every_configuration
  certification: "ISO 26262 certified"
  evidence: lint.log
```

**Why this is incorrect:** A lint log for one configuration cannot support certification of every configuration.

**Example.**

```yaml
claim:
  object: stream_pipeline
  revision: REQUIRED_COMMIT
  configuration: {Stages: 3, PayloadWidth: 38}
  requirements: [REQ_STREAM_ORDER, REQ_STREAM_RESET]
  method: assertion_and_scoreboard_simulation
  result: NOT_RUN
  excludes: [physical_timing, four_state_analysis, sector_certification]
```

**Why this is correct:** The corrected record identifies the assessed object, configuration, method, and
exclusions; its unexecuted result stays visible.

**Technical basis:** [S01](sv-code-standard.md#s01) and
[IEEE 1012-2024](#std-ieee-1012). The rule is this collection's policy.

---

<a id="sv-comp-002"></a>

### SV-COMP-002: Freeze the baseline and all build inputs

**Applicability:** All profiles.

**Requirement:** The baseline MUST identify sources, generators, generator inputs,
libraries, PDK/FPGA family when applicable, tools, options, seed, parameters,
constraints, and hashes. Nonportable absolute paths MUST be replaced by controlled
inputs or published prerequisites.

**Rationale:** Reproducing a commit is insufficient when a frontend, library, or
generator has changed.

**Acceptance evidence:** A manifest and a clean-environment build, with artifact
differences or residual nondeterminism recorded.

**Example, hash the selected inputs (Python).** Run from the project root after
the filelist, tool lock, parameter file, and constraints have been finalized.

**Counterexample.**

```python
from pathlib import Path
import json
import os
import subprocess
# This generated file is consumed by the build and can differ for the same HEAD.
Path("parameters.json").write_text(json.dumps({
    "Stages": int(os.environ.get("PIPELINE_STAGES", "1"))}))
revision = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True)
Path("build-inputs.txt").write_text(revision)
```

**Why this is incorrect:** The environment-generated parameter file can change without changing HEAD. Recording
the commit alone therefore does not identify the effective configuration used by this build.

**Example.**

```python
from hashlib import sha256
from pathlib import Path
inputs = [Path("rtl/top.sv"), Path("files.f"), Path("tools.lock"),
          Path("parameters.json"), Path("constraints/top.sdc")]
lines = [f"{sha256(p.read_bytes()).hexdigest()}  {p.as_posix()}" for p in inputs]
Path("build-inputs.sha256").write_text("\n".join(lines) + "\n")
```

**Why this is correct:** The corrected inventory hashes the selected build inputs. The complete baseline must also
record the external tools and target prerequisites specified by the rule.

**Technical basis:** [S02](sv-code-standard.md#s02),
[S03](sv-code-standard.md#s03), and the supporting-process profile in
[ISO 26262-8](#std-iso-26262).

---

<a id="sv-comp-003"></a>

### SV-COMP-003: Link requirements to observable effects

**Applicability:** All profiles.

**Requirement:** Every verifiable requirement MUST identify its interface/effect,
implementation, checker/test/proof, and acceptance criterion. Timing requirements
MUST state units and assumptions; security requirements MUST identify the asset
and adversary.

**Rationale:** A property must observe the effect covered by the requirement.

**Acceptance evidence:** Bidirectional traceability, review of requirements without
checkers, checkers without requirements, and unreachable property antecedents.

**Example, requirement-tagged SVA.** In a synchronous checker with one-bit
`valid`, `ready`, and an associated packed `payload`, reset aborts the obligation.

**Counterexample.**

```systemverilog
// This does not observe payload preservation while an offer is stalled.
a_req_stream_hold: assert property (@(posedge clk_i)
  disable iff (!rst_ni) valid |-> valid);
```

**Why this is incorrect:** The implication is a tautology and can pass while the producer changes the stalled payload.

**Example.**

```systemverilog
// REQ_STREAM_HOLD: an unaccepted offer persists until the next sample.
a_req_stream_hold: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  valid && !ready |=> valid && $stable(payload));
c_req_stream_hold_exercised: cover property (@(posedge clk_i)
  disable iff (!rst_ni) valid && !ready);
```

**Why this is correct:** The corrected assertion checks next-sample persistence and payload stability; the cover
records whether the stall condition is reachable.

**Technical basis:** [S04](sv-code-standard.md#s04) and
[ISO/IEC/IEEE 29148](#std-requirements).

---

<a id="sv-comp-004"></a>

### SV-COMP-004: Qualify supported configurations

**Applicability:** All profiles.

**Requirement:** The support catalogue MUST identify assessed combinations,
excluded domains, and any justified generalization method. Minimum/maximum values,
non-power-of-two values, and options that change generate branches MUST be selected
according to risk.

**Rationale:** Elaboration variants can produce different circuits; evidence for a
default configuration has a specific scope.

**Acceptance evidence:** A configuration-by-gate matrix with unexecuted entries
visible. An empty cell MUST NOT be interpreted as approval.

**Example, explicit configuration matrix (YAML).** The maximum is a project
decision, not the maximum representable value of a parameter type.

**Counterexample.**

```yaml
tested_configuration: {Stages: 1}
tested_result: PASS
supported_stages: "0..8"
qualification_basis: "The default test passed."
```

**Why this is incorrect:** One default configuration is presented as evidence for bypass, non-power-of-two, and
maximum variants that were not assessed.

**Example.**

```yaml
configurations:
  - {id: bypass, parameters: {Stages: 0}, simulation: NOT_RUN, formal: NOT_RUN}
  - {id: minimum_storage, parameters: {Stages: 1}, simulation: NOT_RUN, formal: NOT_RUN}
  - {id: non_power_of_two, parameters: {Stages: 3}, simulation: NOT_RUN, formal: NOT_RUN}
  - {id: supported_maximum, parameters: {Stages: 8}, simulation: NOT_RUN, formal: NOT_RUN}
unsupported: {Stages: "outside 0..8"}
```

**Why this is correct:** The corrected matrix lists representative elaboration branches and keeps each unexecuted
gate explicitly NOT_RUN.

**Technical basis:** [S01](sv-code-standard.md#s01) and
[S04](sv-code-standard.md#s04).

---

<a id="sv-comp-005"></a>

### SV-COMP-005: Block material defects and control waivers

**Applicability:** All profiles.

**Requirement:** Unexpected latches, multiple drivers, failed assertions,
unintentional truncation, combinational loops, relevant CDC/RDC errors, and genuine
counterexamples MUST block the applicable gate until corrected or resolved by a
formally recorded technical decision. Waivers MUST have minimal scope and an
expiry or reevaluation condition.

**Rationale:** A waiver must preserve detection outside the justified exception.

**Acceptance evidence:** An inventory by rule, file/signal, and rationale, reviewed
when the tool or affected logic cone changes.

**Example, narrowly scoped waiver record (YAML).** This describes a reviewable
exception and does not suppress a tool warning by itself.

**Counterexample.**

```yaml
waiver:
  diagnostic: "*"
  object: "**"
  rationale: "Keep the build green."
  status: approved
```

**Why this is incorrect:** An unrestricted waiver hides unrelated diagnostics and supplies neither a technical
rationale nor a bounded review scope.

**Example.**

```yaml
waiver:
  id: DV_WVR_001
  diagnostic: SYNCASYNCNET
  object: stream_checker.rst_ni
  rationale: "Asynchronous history reset is also sampled by passive assertions."
  owner: verification_owner
  review_required_on: [tool_change, reset_contract_change, checker_change]
  status: proposed
```

**Why this is correct:** The corrected proposal identifies one diagnostic, object, rationale, owner, and
conditions that trigger reassessment.

**Technical basis:** [S07](sv-code-standard.md#s07),
[S08](sv-code-standard.md#s08). Recurring diagnostic failures are catalogued in
[common pitfalls](sv-common-pitfalls.md).

---

<a id="sv-comp-006"></a>

### SV-COMP-006: Qualify the verification infrastructure

**Applicability:** All profiles.

**Requirement:** Required checkers MUST be enabled, and their failures MUST reach
the job status. Changes to a simulator, parser, formal tool, or script MUST run
appropriate capability fixtures and at least one controlled negative check.

**Rationale:** The infrastructure must demonstrate both acceptance and rejection
for the capabilities on which the project relies.

**Acceptance evidence:** Expected passing/failing logs, executed-test counts, and
unsupported-feature reports.

**Example, verify failure identity and status propagation (Python).** The project
fixture runner writes exactly one JSON result to stdout, preserves the tool log,
and returns 0 for PASS, 1 for an identified assertion failure, or another code for
an infrastructure error. It must classify crashes and unsupported features
separately. This is a required wrapper contract, not a universal simulator format.

**Counterexample.**

```python
import subprocess
negative = subprocess.run(["./run_fixture", "checker_negative"], check=False)
if negative.returncode != 0:
    print("Checker qualification passed")
```

**Why this is incorrect:** Any nonzero exit, including a crash, license failure, or unsupported feature, is
accepted as successful detection.

**Example.**

```python
import json
import subprocess
def qualify_fixture(name, expected_status, expected_code, expected_assertion):
    run = subprocess.run(["./run_fixture", name], text=True,
                         capture_output=True, check=False)
    result = json.loads(run.stdout)  # Missing or malformed evidence fails closed.
    observed = (result["status"], run.returncode, result.get("assertion"))
    expected = (expected_status, expected_code, expected_assertion)
    if observed != expected:
        raise SystemExit(f"Fixture qualification failed: {name}: {observed}")

qualify_fixture("checker_positive", "PASS", 0, None)
qualify_fixture("checker_negative", "FAIL_ASSERT", 1, "a_negative_control")
```

**Why this is correct:** The corrected wrapper checks the expected assertion identity and normalized status in
addition to the process exit code.

**Technical basis:** [S07](sv-code-standard.md#s07),
[S08](sv-code-standard.md#s08), and the applicable tool-confidence process.

---

<a id="sv-comp-007"></a>

### SV-COMP-007: Distinguish failure, inconclusive, and not run

**Applicability:** All profiles.

**Requirement:** Reports MUST distinguish `pass`, `fail`, `inconclusive`,
`not_run`, and `not_applicable`. Timeout, missing license, incompatible parser, or
missing solver MUST NOT count as success. A proof with inconsistent assumptions
MUST be rejected as evidence.

**Rationale:** Process exit status and property status require separate interpretation.

**Acceptance evidence:** Result parsing that preserves original status and logs,
with partial conclusions reviewed.

**Example, explicit status classification (Python).** The caller has already
parsed the engine's status and separately checked assumption consistency.

**Counterexample.**

```python
def classify(engine_status, executed, assumptions_consistent):
    return "fail" if engine_status == "FAIL" else "pass"
```

**Why this is incorrect:** The classifier promotes TIMEOUT, UNKNOWN, and unexecuted work to pass and ignores
contradictory assumptions.

**Example.**

```python
def classify(engine_status, executed, assumptions_consistent):
    if not executed:
        return "not_run"
    if not assumptions_consistent:
        return "fail"
    return {"PASS": "pass", "FAIL": "fail",
            "TIMEOUT": "inconclusive", "UNKNOWN": "inconclusive"}.get(
                engine_status, "inconclusive")
```

**Why this is correct:** The corrected classifier preserves not-run and inconclusive outcomes and refuses an
inconsistent-assumption result.

**Technical basis:** [S08](sv-code-standard.md#s08) and
[formal-result interpretation](test/sv-tests-formal.md#sv-fv-004).

---

<a id="sv-comp-008"></a>

### SV-COMP-008: Apply independence appropriate to risk

**Applicability:** All profiles.

**Requirement:** Critical requirements, formal assumptions, constraints, and
reference models MUST be reviewed by someone able to evaluate the errors they may
conceal. The degree of independence MUST follow the product profile and MUST NOT
be replaced by an arbitrary approval count.

**Rationale:** Independence must address shared misunderstandings and conflicts of
responsibility, not only organizational labels.

**Acceptance evidence:** Review records, resolved findings, and a rationale for
the chosen independence method.

**Example, review responsibility record (YAML).** Product policy determines
whether technical, managerial, and financial independence are required.

**Counterexample.**

```yaml
review:
  artifact: formal/reset_assumptions.sv
  author_identity: engineer_17
  reviewer_identity: engineer_17
  independence_required: true
  status: independently_approved
```

**Why this is incorrect:** The same person is labeled as an independent reviewer without meeting the required
independence plan.

**Example.**

```yaml
review:
  artifact: formal/reset_assumptions.sv
  author_role: rtl_designer
  reviewer_role: independent_verification_engineer
  checks: [environment_justification, reachability, reset_release, proof_scope]
  independence_basis: project_assurance_plan
  unresolved_findings: []
  assessment_status: not_assessed
```

**Why this is correct:** The corrected record identifies separate responsibilities and an explicit independence
basis; assignment of a role still needs review under that plan.

**Technical basis:** [IEEE 1012-2024](#std-ieee-1012) and the selected sector profile.

---

<a id="sv-comp-009"></a>

### SV-COMP-009: Keep coverage claims tied to their measurements

**Applicability:** DV, SECURE.

**Requirement:** Coverage targets MUST identify denominator, exclusions,
configuration, aggregation, and addressed risk. Code, functional, assertion, and
fault coverage MUST remain distinguishable. A percentage MUST identify the
campaign that produced it.

An aggregate MUST preserve the scope of the requirement. Merging bins across
replicated instances cannot discharge an obligation that applies to each instance.
Record type/instance aggregation, sampling guards, bin-construction inputs, weights,
and the effective reporting options. A guard that prevents sampling does not remove
an inapplicable bin; exclusions must be justified against the frozen configuration.
Qualify the gate with complementary instance holes and configuration-specific bin
inventories. See [SV-PIT-124](sv-common-pitfalls.md#sv-pit-124) and
[SV-PIT-125](sv-common-pitfalls.md#sv-pit-125). The source distinction is illustrated
by [Cadence's merged-versus-instance discussion][ref-cadence-s-merged-versus-instance-discussion]
and the [UCIS aggregation model][ref-ucis-aggregation-model].

**Rationale:** Observing execution or visiting a bin is different from checking
the required effect; the verification model may omit a requirement.

**Acceptance evidence:** Coverage linked to the test plan, reviewed holes, and
relevant mutation survivors when mutation is used.

**Example, coverage metadata (YAML).** Counts remain unset until measured.

**Counterexample.**

```yaml
coverage:
  percentage: 100
  model: unspecified
  denominator: unspecified
  excluded_bins: hidden
  conclusion: every_requirement_verified
```

**Why this is incorrect:** The percentage has no inspectable denominator or exclusions and is incorrectly
generalized to all requirements.

**Example.**

```yaml
coverage:
  kind: functional
  model: fifo_events_v2
  configuration: fifo_depth_3
  denominator: [empty, full, simultaneous_push_pop, reset_nonempty]
  exclusions: []
  observed_bins: null
  campaign_id: null
  status: NOT_RUN
```

**Why this is correct:** The corrected record names the coverage model, configuration, bins, exclusions, and
campaign status.

**Technical basis:** [S04](sv-code-standard.md#s04).

---

<a id="sv-comp-010"></a>

### SV-COMP-010: Verify implementation and effective constraints

**Applicability:** ASIC, FPGA.

**Requirement:** The release profile MUST require the synthesis, equivalence,
timing, CDC/RDC, power-intent, and DFT analyses relevant to the target. Every timing
exception MUST have a functional rationale and checked endpoints. Review MUST
consider effective constraints after precedence, collection expansion, and loading
all project files.

**Rationale:** Functional RTL evidence has no authority over unexamined physical
implementation requirements.

**Acceptance evidence:** Reports for applicable corners/modes, unconstrained
paths, DFT effects, and resolved netlist differences. FPGA profiles MUST also check
inferred resources, reset/enables, startup, and minimum/maximum I/O budgets under
the [conditional gates](#fpga-gates). Empty collections and unexpected endpoint
changes MUST be resolved before acceptance.

**Example, constrain a reviewed port set (Vivado Tcl fragment).** The numerical
budget below is illustrative and must come from the real interface timing analysis.

**Counterexample.**

```tcl
# The misspelled port pattern can select no endpoints.
set data_ports [get_ports -quiet {dtaa_i[*]}]
set_input_delay -clock [get_clocks sample_clk] -max 2.1 $data_ports
```

**Why this is incorrect:** The constraint script never verifies its endpoint selection and omits the required
minimum-delay model.

**Example.**

```tcl
set data_ports [get_ports -quiet {data_i[*]}]
if {[llength $data_ports] != 8} { error "Unexpected input endpoint set" }
set_input_delay -clock [get_clocks sample_clk] -min 0.3 $data_ports
set_input_delay -clock [get_clocks sample_clk] -max 2.1 $data_ports
report_exceptions -file reports/exceptions.rpt
report_timing_summary -file reports/timing_summary.rpt
```

**Why this is correct:** The corrected example rejects an unexpected endpoint set, specifies minimum and maximum
delays, and emits reports for implementation review.

**Technical basis:** [S09](sv-code-standard.md#s09),
[S10](sv-code-standard.md#s10), and [S12](sv-code-standard.md#s12).

---

<a id="sv-comp-011"></a>

### SV-COMP-011: Preserve correspondence between models

**Applicability:** All profiles.

**Requirement:** Memory, clock, reset, CDC, and black-box models MUST state their
abstractions and how they preserve the assessed properties. Differences between
simulation, formal analysis, and synthesis MUST be evaluated rather than hidden
behind defines that simplify functionality.

**Rationale:** A property is meaningful only for a model that represents its
relevant implementation behavior.

**Acceptance evidence:** A model table, limitations, review, and appropriate
equivalence or integration checks.

**Example, memory-model contract (YAML).** The same observable contract is
required from the simulation model and the selected macro wrapper.

**Counterexample.**

```yaml
simulation_model:
  same_address_read_write: new_data
implementation_macro:
  same_address_read_write: old_data
correspondence:
  status: approved
  reason: "Both memories have the same dimensions."
```

**Why this is incorrect:** Equal dimensions do not reconcile an observable collision-policy mismatch.

**Example.**

```yaml
memory_contract:
  read_latency_cycles: 1
  same_address_read_write: old_data
  output_reset_value: 0
  array_reset: retained
  formal_abstraction: symbolic_array_with_same_contract
  implementation_wrapper: technology_ram
  correspondence_status: NOT_RUN
```

**Why this is correct:** The corrected contract selects one observable memory policy and requires the abstraction
and implementation wrapper to be assessed against it.

**Technical basis:** [S01](sv-code-standard.md#s01) and
[S09](sv-code-standard.md#s09).

---

<a id="sv-comp-012"></a>

### SV-COMP-012: Select change verification by impact

**Applicability:** All profiles.

**Requirement:** Every change MUST identify affected contracts, configurations,
properties, constraints, and consumers. A latency, reset, or error-semantics change
MUST include integration analysis regardless of diff size. Contracts, extracted
reference documentation, and RTL-derived diagrams MUST accompany the functional
revision.

**Rationale:** The affected behavior determines the verification work.

**Acceptance evidence:** An impact record and regression selection, with baseline
comparison when preservation is claimed. Documentation inventory, configuration,
freshness, and publication gates are in
[SV-DOC-024 through SV-DOC-031](sv-documentation.md#sv-doc-024) and the
[documentation flow](sv-documentation.md#documentation-flow).

**Example, impact-driven job selection (Python fragment).** `changes` is a set
produced by a reviewed change-impact record, not an inferred list from filenames.

**Counterexample.**

```python
jobs = {"elaborate", "lint"}
if "reset_contract" in changes:
    jobs = {"docs_inventory"}  # The affected reset behavior is never exercised.
```

**Why this is incorrect:** The selected gates discard functional and reset-specific checks precisely when reset
semantics change.

**Example.**

```python
jobs = {"elaborate", "lint", "docs_inventory"}
if "reset_contract" in changes:
    jobs |= {"reset_regression", "rdc_review", "reset_constraints"}
if "latency" in changes:
    jobs |= {"pipeline_scoreboard", "deadline_checks", "integration_regression"}
if "memory_semantics" in changes:
    jobs |= {"memory_contract", "macro_correspondence"}
```

**Why this is correct:** The corrected selection adds checks driven by reset, latency, and memory-contract impact
while retaining the baseline gates.

---

<a id="sv-comp-013"></a>

### SV-COMP-013: Control provenance and the supply chain

**Applicability:** All profiles.

**Requirement:** IP, scripts, embedded firmware, libraries, and tools MUST have
recorded origin, license, and version. External dependencies MUST be assessed before
use and frozen for release. Known vulnerabilities MUST receive an applicability
assessment.

**Rationale:** A toolchain vulnerability and a hardware vulnerability affect
different objects and require different responses.

**Acceptance evidence:** A component inventory, reviewed dependency changes, and
integrity checks for published artifacts.

**Example, verify a pinned dependency archive (Python fragment).** The expected
digest comes from the reviewed lock record, not from the same download being checked.

**Counterexample.**

```python
from pathlib import Path
archive = Path("vendor/ip_bundle.tar.gz")
if not archive.exists():
    raise SystemExit("Dependency missing")
# Any archive with this filename is accepted for the release.
```

**Why this is incorrect:** Existence and filename do not establish which dependency contents entered the build.

**Example.**

```python
from hashlib import sha256
from pathlib import Path
archive = Path("vendor/ip_bundle.tar.gz")
expected = dependency_lock["ip_bundle"]["sha256"]
if sha256(archive.read_bytes()).hexdigest() != expected:
    raise SystemExit("Dependency digest mismatch")
```

**Why this is correct:** The corrected comparison checks the archive against a digest in the controlled dependency
lock; provenance review remains part of the full rule.

---

<a id="sv-comp-014"></a>

### SV-COMP-014: Distinguish functional safety and security

**Applicability:** Safety, SECURE.

**Requirement:** The project MUST evaluate random/systematic failures and
adversarial actions according to its requirements while keeping their models
distinct. Safety mechanisms that expand debug or bypass access MUST receive a
security review. Protections that can block indefinitely MUST receive an
availability and safety review.

**Rationale:** Accidental and attacker-controlled faults have different assumptions
about location, timing, and correlation.

**Acceptance evidence:** Analysis of mechanism interactions and checks of degraded
and recovery modes.

**Example, separate requirements for one countermeasure (YAML).** Integrity
levels are assigned by their respective analyses, not translated between standards.

**Counterexample.**

```yaml
mechanism: redundant_command_decode
safety_fault_test: passed
security_assessment: waived
reason: "Random-fault detection proves malicious-command resistance."
```

**Why this is incorrect:** Evidence for a selected random-fault model does not establish authorization or
resistance to a maliciously chosen input/fault.

**Example.**

```yaml
mechanism: redundant_command_decode
safety:
  standard: ISO_26262_5_2018
  requirement: detect_assessed_random_faults_before_hazard
security:
  standard: ISO_SAE_21434_2021
  requirement: reject_unauthorized_or_fault_injected_privileged_commands
interaction_review: debug_bypass_and_denial_of_service
```

**Why this is correct:** The corrected record allocates separate safety and security requirements and requires an
interaction review.

**Technical basis:** [ISO 26262](#std-iso-26262) and
[ISO/SAE 21434](#std-iso-sae-21434).

---

<a id="sv-comp-015"></a>

### SV-COMP-015: Adopt external standards by applicability

**Applicability:** Products with contractual or regulatory assurance requirements.

**Requirement:** Sector standards MUST have an adopted edition, contractual scope,
applicable clauses, and an evidence plan approved by the product's responsible
authority. This collection MUST NOT be represented as equivalent to a safety,
process, or certification standard. Drafts, amendments, national adoptions, and
withdrawn editions MUST have their status resolved in the baseline.

**Rationale:** A standard reference becomes actionable through an applicability
decision and a reviewed requirement-to-evidence mapping.

**Acceptance evidence:** An applicability matrix, identified gaps, integrator
responsibilities, official references, and authorized access to adopted texts.

**Example, applicability entry (YAML).** Clause selection is intentionally
unresolved until the adopted full text has been reviewed.

**Counterexample.**

```yaml
standards:
  - ISO
  - IEEE
  - EN
compliance: complete
evidence: style_lint.log
```

**Why this is incorrect:** Organization names are not standard designations, and the record has no edition, scope,
applicability assessment, or clause mapping.

**Example.**

```yaml
standard:
  identifier: "ISO 26262-5:2018"
  profile: automotive_functional_safety
  item: brake_interface_controller
  applicability: assessment_required
  applicable_clauses: []
  clause_mapping_status: NOT_ASSESSED
  responsible_role: functional_safety_manager
  evidence_plan: assurance/hardware_safety_plan.md
```

**Why this is correct:** The corrected example selects an identified edition and item, assigns responsibility, and
keeps clause assessment explicitly incomplete.

---

<a id="sv-comp-016"></a>

### SV-COMP-016: Deliver residual risks and integration obligations

**Applicability:** All profiles.

**Requirement:** The delivery MUST state the assumptions the integrator must
satisfy, including reset, clocks, permissions, traffic, PVT, power, and debug
access. Transferring an obligation to another block MUST preserve its visibility
and ownership.

**Rationale:** Composition requires a real owner for every environmental assumption.

**Acceptance evidence:** An integration manual and an assumption/guarantee matrix
with ownership and validation method.

**Example, integration obligation record (YAML).** Reset synchronization is an
implementation obligation, not a Boolean assumption that replaces physical analysis.

**Counterexample.**

```yaml
reset_integration:
  requirement: "Connect rst_ni."
  owner: unspecified
  release_timing: unspecified
  evidence: []
```

**Why this is incorrect:** The integrator is given no reset-release obligation, responsible owner, or evidence target.

**Example.**

```yaml
obligation:
  id: ENV_RESET_RELEASE
  owner: soc_integrator
  statement: "Deassert local reset synchronously to clk_i using the qualified primitive."
  consumers: [stream_pipeline]
  evidence: [reset_structure_review, rdc_report, recovery_removal_analysis]
  status: not_assessed
```

**Why this is correct:** The corrected obligation identifies the clock domain, qualified reset-release mechanism,
consumer, owner, and required evidence.

---

<a id="sv-comp-017"></a>

### SV-COMP-017: Preserve sufficient and accessible evidence

**Applicability:** All profiles.

**Requirement:** Accepted results MUST retain command, configuration, status, log,
hash, and requirement linkage. Waveforms and counterexamples MUST be retained as
needed for reproduction. Public fixtures MUST NOT contain real secrets.

**Rationale:** Evidence must support reproduction while respecting artifact access
and confidentiality requirements.

**Acceptance evidence:** An evidence index, a reproduction check, and an artifact
access policy.

**Example, retain a run and its result (Python).** `command` is a validated list
of arguments and `configuration_id` identifies the frozen inputs.

**Counterexample.**

```python
import subprocess
subprocess.run(command, stdout=subprocess.DEVNULL,
               stderr=subprocess.DEVNULL, check=False)
print("Regression finished")
```

**Why this is incorrect:** The command discards diagnostic evidence and does not retain its configuration or
actual exit status.

**Example.**

```python
import json
import subprocess
from pathlib import Path
with Path("run.log").open("w") as log:
    result = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, check=False)
Path("run.json").write_text(json.dumps({
    "argv": command, "configuration": configuration_id,
    "exit_code": result.returncode, "log": "run.log"}, indent=2))
```

**Why this is correct:** The corrected implementation preserves the combined log and a machine-readable record of
arguments, configuration, and return code.

---

<a id="sv-comp-018"></a>

### SV-COMP-018: Close a release with explicit outstanding work

**Applicability:** All profiles.

**Requirement:** Acceptance MUST identify satisfied requirements, accepted risks,
inconclusive results, unexecuted work, and changes from the baseline. Defect
regressions MUST fail on the affected revision and pass after correction when
that comparison is feasible.

**Rationale:** A release needs an auditable conclusion and limits; specification
errors can remain outside the properties that were written.

**Acceptance evidence:** A final checklist reviewed by the assigned responsible
roles, with certification claims supported by their own assessments.

**Example, fail closed on incomplete mandatory gates (Python).** Any explicitly
accepted exception must be resolved through the separate waiver process first.

**Counterexample.**

```python
# An absent or inconclusive required gate is silently ignored.
if all(status != "fail" for status in results.values()):
    print("Release approved")
```

**Why this is incorrect:** An empty result set passes, and `not_run` or inconclusive values do not block release.

**Example.**

```python
required = {"elaboration", "lint", "simulation", "formal_reset"}
unclosed = {name: results.get(name, "not_run") for name in required
            if results.get(name) != "pass"}
if unclosed:
    raise SystemExit(f"Release gates remain open: {unclosed}")
```

**Why this is correct:** The corrected gate enumerates required work and requires an explicit pass for every
mandatory result.

---

<a id="gates"></a>

## Profile-specific gates

The baseline selects the required gates and their responsible owners. Applicability
comes from the product and its risks: for example, independent clock domains require
a CDC assessment. Tool capabilities must be checked against the versions actually used.

| Stage | Question addressed | Evidence and limits |
| --- | --- | --- |
| Parsing/elaboration | Are types, hierarchy, parameters, and language features accepted? | slang/pyslang or the selected frontend; this is not behavioral proof. |
| Style lint | Are mechanical conventions satisfied? | Verible and project rules; style checks do not cover every semantic defect. |
| Semantic lint | Are drivers, widths, constructs, or paths suspicious? | Verilator or a suitable lint tool, with specific waivers. |
| Block simulation | Do exercised cases satisfy the contract? | Directed/random tests, scoreboard, and enabled SVA; record seeds and timeout. |
| Integration simulation | Do neighboring blocks satisfy each other's assumptions? | Cross-block reset, traffic, concurrency, ordering, and error handling. |
| Four-state analysis | Do X/Z or initialization dependencies affect decisions? | A simulator/model that preserves the relevant semantics. |
| Formal verification | Do properties hold in the declared model and configurations? | [Formal flow](test/sv-tests-formal.md), reviewed assumptions, and non-vacuity. |
| Mutation | Does the environment detect selected defects? | Declared population, filters, and survivors; not a count of all possible defects. |
| Synthesis/equivalence | Does the transformation preserve the intended observable relation? | Explicit constraints, libraries, memory models, encoding, and reference. |
| CDC/RDC | Are crossings and independent resets implemented correctly? | Structure, protocol, reconvergence, and physical obligations. |
| STA/implementation | Does timing close for the assessed modes/corners? | Real clocks, I/O budgets, exceptions, setup/hold/recovery/removal, and unconstrained paths. |
| Security/fault analysis | Does protection cover the declared adversary/fault model? | Properties, negative tests, netlist inspection, and physical evaluation when required. |

Capability references: [Verible](https://chipsalliance.github.io/verible/verilog_lint.html),
[slang](https://www.sv-lang.com/user-manual.html),
[Verilator](https://verilator.org/guide/latest/languages.html), and
[OpenTitan signoff](https://opentitan.org/book/doc/project_governance/checklist/index.html).
These are tool/methodology references; sector-specific tool qualification remains a
separate applicability decision.

<a id="fpga-gates"></a>

### Conditional FPGA implementation gates

The baseline MUST identify family/device, tool version/options, and assessed
configurations. Reset choice remains subject to the contract and
[SV-RTL-037/038](sv-code-standard.md#sv-rtl-037). Unreset datapaths require evidence
that invalid data is unobservable, including retained confidential information.

| Resource or change | Required profile evidence |
| --- | --- |
| RAM, ROM, DSP, or delay line whose budget depends on a dedicated resource | Report of the inferred resource/configuration; absorbed/external registers, widths, latency, enables, initialization, collisions, and bypass logic. General logic is acceptable when intentional and within the contract/budget. |
| Reset, enable, and post-configuration startup | Control policy/priority, safe domain release, available stable clocks, and first permitted functional event. Check control sets/packing where relevant; preserve required reset effects. |
| Timed external interface | Reference clock/edge, minimum/maximum input/output delays, value provenance, clock-path budget, and setup/hold results. Negative delays may be valid. DDR and source-synchronous interfaces need their specific models. |
| CDC and timing exceptions | Effective-path/constraint reports, ignored or overridden exceptions, generated clocks, endpoints, and unconstrained paths. Preserve required delay/skew bounds after clock-group/false-path exceptions. |

Resource guidance is target-dependent: [AMD UG949, S12](sv-code-standard.md#s12) and
[Altera Quartus 683082, S13](sv-code-standard.md#s13). Other STA tools require their
own command and precedence qualification. ASIC profiles select their own libraries,
corners, macros, and analyses; [NVDLA, S14](sv-code-standard.md#s14) illustrates why
IP reference constraints require integration review. A Yosys/netlistsvg schematic
does not establish mapping to the chosen FPGA or physical timing closure.

### Incremental verification flow

1. Specify boundaries, acceptance events, and reset/error behavior.
2. Write short invariant checkers before or alongside the RTL.
3. Exercise a directed normal case and its relevant boundaries.
4. Add concurrency, stalls, parameter extremes, and contract-negative inputs.
5. Establish suitable properties and validate their environmental assumptions.
6. Integrate and check clocks, resets, arbitration, and deadlines across blocks.
7. Reassess evidence whenever an interface or microarchitecture changes.

A quick change regression can combine elaboration, lint, smoke tests, and affected
tests/proofs. Larger campaigns can expand seeds, configurations, and implementation
analysis. Selection remains risk-based; a reset change requires reset analysis in
its own review, even if a larger campaign is scheduled later.

---

<a id="external-standards"></a>

## External standards and applicability

**Catalogue verification date:** 4 December 2026. References below use official
standards-body catalogues or the issuing aviation authority. Public scope, edition,
and status information was reviewed. This is a project-level applicability mapping,
not a claim that every clause of every full standard was available or assessed.
Projects MUST review their adopted authorized texts before completing clause-level
conformance records. No unverified clause number is asserted here.

ISO, IEC, and IEEE identify international standards organizations. EN identifies a
European Standard; a national prefix such as BS EN identifies its national adoption.
The exact adopted designation, amendments, corrigenda, contractual role, and status
belong in the baseline. Similar titles do not establish identical editions.
The status of a draft does not make it a published replacement.

### Language, verification, and IP exchange

<a id="std-ieee-language"></a>

| Reference and official source | Applicability to this collection | Controls and expected evidence |
| --- | --- | --- |
| [IEEE 1800-2023, SystemVerilog](https://standards.ieee.org/ieee/1800/7743/) | Language syntax and semantics. A project may deliberately qualify an older supported subset. | SV-RTL-001/011/015/024; SV-VER-019. Record language mode, feature qualification, and frontend behavior. |
| [IEEE 1800.2-2020, UVM](https://www.accellera.org/downloads/ieee) | Conditional on using standardized UVM. | SV-VER-012/019/025. Pin implementation/version, supported features, and testbench architecture. |
| [IEEE 1801-2024, Unified Power Format](https://www.accellera.org/downloads/ieee) | Conditional on UPF-based power intent. | SV-COMP-010/011; SV-SEC-016. Deliver power states, isolation/retention strategy, and power-aware evidence. |
| [IEEE 1685-2022, IP-XACT](https://www.accellera.org/downloads/ieee) | Conditional on IP-XACT packaging, integration, or generator interchange. | SV-ARC-025/030; SV-DOC-007/015. Validate component metadata, address maps, parameters, and generated products. |
| [IEEE 1735-2023, encryption and management of electronic design IP](https://www.accellera.org/downloads/ieee) | A recommended practice relevant to protected IP delivery and supported EDA flows. | SV-COMP-013; SV-SEC-027. Record protection format, tool support, provenance, and threat-model limits. It does not certify the delivered circuit's security. |

The Accellera catalogue also lists IEC adoptions such as IEC 62530:2021 and
IEC 62530-2:2021. These MUST NOT silently replace a selected IEEE edition:
the adopted text and feature baseline must be compared explicitly.

<a id="std-ieee-1012"></a>

### Verification and validation: IEEE 1012-2024

[IEEE 1012-2024](https://standards.ieee.org/ieee/1012/7324/) covers verification and
validation processes for systems, software, and hardware, including interfaces and
associated information. The IEEE catalogue identifies it as active, superseding
1012-2016; its publication date is 22 August 2025 despite the 2024 designation.

Use this reference when the project adopts its V&V process requirements. The local
mapping is SV-COMP-001/003/006/008/017/018 and SV-VER-001/021/024: planned activities,
review independence, requirement linkage, evidence retention, and closure. The
project's adopted integrity levels and activities must come from its assessment;
they are not interchangeable with ASIL, SIL, or an aviation assurance level.

### Systems engineering, requirements, and architecture

<a id="std-system-lifecycle"></a>

**[ISO/IEC/IEEE 15288:2023](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/08/17/81702.html), System life
cycle processes.** Apply when the project adopts its systems-engineering process
framework. SV-COMP-002/012/016/018 and SV-ARC-025/030 support baseline control,
integration obligations, change impact, and delivery. Expected project evidence
includes lifecycle responsibilities, interfaces between organizations, technical
reviews, and controlled outputs. This standard does not prescribe a particular RTL
methodology or tool.

<a id="std-requirements"></a>

**[ISO/IEC/IEEE 29148:2018](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/07/20/72089.html), Requirements
engineering.** Relevant to the processes and information used to develop system
and hardware/software requirements. The catalogue lists the 2018 edition as
published and confirmed in 2024, with a draft successor under development.
Map to SV-COMP-003, SV-ARC-002, SV-DOC-003/006, and SV-VER-001: measurable contracts,
acceptance events, units, assumptions, and traceability. A requirements matrix is
a useful work product, not by itself a complete conformance assessment.

<a id="std-architecture"></a>

**[ISO/IEC/IEEE 42010:2022](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/07/43/74393.html), Architecture
description.** Relevant when describing the system's architecture and its views,
concerns, and relationships. Map to SV-ARC-001/002/025/030 and SV-DOC-009/013:
record responsibilities, interface contracts, viewpoints, and consistency between
models. Its subject is the architecture description; it does not establish that
the described RTL implementation is correct or select a particular notation.

<a id="std-iso-26262"></a>

### Automotive functional safety: ISO 26262

Apply the ISO 26262 profile when the product's automotive safety scope requires it.
The catalogue still identifies the editions below as published, with draft revisions
under development. Freeze the contracted editions and reassess amendments or
replacements at release.

| Reference | Relevant scope | Local controls and project evidence |
| --- | --- | --- |
| [ISO 26262-5:2018](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/06/83/68387.html) | Hardware development, including programmable elements such as ASICs, FPGAs, and PLDs. | SV-COMP-003/010/014/016; SV-VER-005/023. Hardware safety requirements, architecture, safety analyses, required hardware metrics, integration verification, and a safety manual. |
| [ISO 26262-8:2018](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/06/83/68390.html) | Supporting processes. | SV-COMP-002/005/006/008/012/013/017. Configuration/change control, tool-confidence assessment as applicable, reviews, and controlled evidence. |
| [ISO 26262-11:2018](https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/06/96/69604.html) | Guidance for applying ISO 26262 to semiconductors. | SV-RTL-038/042/044; SV-COMP-010/014; SV-VER-023. Semiconductor-specific assumptions, failure mechanisms, and diagnostic reasoning. It is guidance, not a separate IP certificate. |

The complete applicable lifecycle may also require other parts of ISO 26262,
including management, system-level development, and safety analyses. Neither
formal proof nor code coverage directly supplies random-hardware-failure metrics.
An ASIL claim requires the allocated safety requirements and relevant work products;
this guide assigns no ASIL to an example or tool.

<a id="std-iec-61508"></a>

### General functional safety: IEC 61508

[IEC 61508-2:2010](https://webstore.iec.ch/en/publication/5516) concerns requirements
for electrical/electronic/programmable electronic safety-related systems. The
reference edition reviewed here is the 2010 second edition. Verify the applicable
part set and its publication status when freezing the project baseline; a forecast
date is not publication evidence.

Adoption requires the relevant lifecycle context, including
[IEC 61508-1:2010](https://webstore.iec.ch/en/publication/5515). Software and
development-tool obligations may make
[IEC 61508-3:2010](https://webstore.iec.ch/en/publication/5517) applicable as well.
Do not classify synthesizable HDL as ordinary application software solely from its
source-file form; assess the programmable-hardware development route in the adopted
texts and project plan.

Map to SV-COMP-006/008/010/014/015/016 and SV-VER-023: defined safety functions,
systematic development measures, hardware fault analysis, diagnostic behavior,
tool confidence where required, and integration evidence. SIL and achieved safety
integrity remain properties of the assessed safety functions and implementation,
not labels inferred from the number of assertions.

<a id="std-en-railway"></a>

### Railway applications: EN 50126 and EN 50129

| Reference and official national catalogue | Applicability | Local controls and expected evidence |
| --- | --- | --- |
| [EN 50126-1:2017+A1:2024, catalogued as BS EN 50126-1:2017+A1:2024](https://knowledge.bsigroup.com/products/railway-applications-the-specification-and-demonstration-of-reliability-availability-maintainability-and-safety-rams-generic-rams-process-1) | Railway reliability, availability, maintainability, and safety lifecycle. | SV-COMP-003/008/014/016/018. RAMS requirements, allocation, responsibilities, lifecycle records, and integration assumptions. |
| [EN 50129:2018 with AC:2019-04, catalogued by BSI](https://knowledge.bsigroup.com/products/railway-applications-communication-signalling-and-processing-systems-safety-related-electronic-systems-for-signalling-1) | Safety-related electronic systems for railway signalling. | SV-COMP-003/010/015/016/018; SV-VER-023. Safety requirements, technical justification, configuration control, and evidence for the applicable safety case. |

The EN 50129 catalogue entry was marked current and under review. A separately
listed draft for public comment is not used here as a published replacement.
The national adoption and its amendments/corrigenda must be identified explicitly.
This profile applies to the relevant railway application; it is not a default
requirement for every FPGA peripheral.

<a id="std-iec-62443"></a>

### Industrial cybersecurity: IEC and EN IEC 62443

[IEC 62443-4-1:2018](https://webstore.iec.ch/en/publication/33615) defines secure
product development lifecycle requirements for industrial automation/control
products, including hardware, software, and firmware. Its European adoption is
listed as [EN IEC 62443-4-1:2018][ref-en-iec-62443-4-1-2018].
Map to SV-COMP-013/014/017 and SV-SEC-001/024/027/028: threat model, secure development,
verification, defect response, maintenance, and retirement responsibilities.

[IEC 62443-4-2:2019](https://webstore.iec.ch/en/publication/34421), including the
catalogued 2022 corrigendum, addresses technical security requirements for IACS
components. Map to SV-SEC-002/004/007/009/017/022/025/026: access control, integrity,
confidentiality, availability, and their evidence. The component security-capability
level is distinct from a target or achieved system security level; it cannot be
assigned by counting local rules satisfied.

Select the appropriate system/integration requirements separately. Secure-development
process adoption and technical component conformance are different assessments.

<a id="std-iso-sae-21434"></a>

### Automotive cybersecurity: ISO/SAE 21434

[ISO/SAE 21434:2021][iso-sae-21434] addresses cybersecurity
risk management across the road-vehicle E/E lifecycle. Use it where the automotive
cybersecurity scope requires it, alongside the separate functional-safety analysis.
Map to SV-SEC-001/002/009/024/027/028 and SV-COMP-014: threat/risk analysis,
cybersecurity requirements, debug policy, lifecycle transitions, supplier
responsibilities, and post-development vulnerability handling.

The local security controls support an implementation evidence plan. They do not
constitute the complete vehicle-level cybersecurity management process.

<a id="std-common-criteria"></a>

### Security evaluation: ISO/IEC 15408

[ISO/IEC 15408-1:2026][iso-iec-15408-1] is the published fifth
edition of the introduction and general model for IT security evaluation. The ISO
catalogue identifies the 2022 edition as withdrawn. Adopt the required parts and
evaluation-method framework for the actual scheme, target, and assurance claim.

Map to SV-COMP-001/015/016 and SV-SEC-001/017/025/026: define the target of evaluation,
security problem, assumptions, security requirements, and evidence boundary. An RTL
block may contribute to a target of evaluation; successful local proofs do not
independently establish an evaluation assurance level or product certificate.

<a id="std-iec-nuclear"></a>

### Nuclear instrumentation and control: IEC 62566

[IEC 62566:2012](https://webstore.iec.ch/en/publication/7211) specifically addresses
HDL-programmed integrated circuits for nuclear power plant I&C systems performing
category A functions. It is particularly relevant to HDL-based programmable devices
when that sector profile is applicable.

Map to SV-COMP-002/003/006/008/010/015/016 and SV-VER-001/019/024: development process,
requirements, qualified language/tool usage, independent review, verification, and
integration constraints. Its sector and category must be established by the system
assessment; this reference does not impose nuclear requirements on general RTL.

<a id="std-airborne"></a>

### Airborne electronic hardware: ED-80/DO-254

[FAA `AC 20-152A`][ref-faa-ac-20-152a],
issued 7 October 2022 and listed as active, recognizes EUROCAE ED-80 and RTCA DO-254
(2000) and supplements their airborne electronic hardware guidance. These are not
EN standards; the authority's adopted means of compliance and objectives must be
identified separately.

Map to SV-COMP-003/006/008/013/015/017/018 and SV-VER-001/024: planning, requirements,
design assurance, COTS IP assessment, verification, configuration, and problem
reporting. The hardware assurance level and applicable objectives are determined
by the airborne system assessment. The AC does not supply single-event-effects
susceptibility evidence.

### Turning references into an auditable project mapping

For every adopted reference, record: designation/edition, amendments/corrigenda,
profile, applicable clauses, local requirements, work products, responsible owner,
verification method, result, gaps, and approval. A local-rule link is a starting
point for this assessment, not a claim of clause-by-clause equivalence.

```yaml
standard_mapping:
  reference: "IEEE 1012-2024"
  adopted_by: project_verification_plan
  scope: controller_hardware_and_interfaces
  full_text_review: required
  clause_mapping: []
  related_local_rules: [SV-COMP-003, SV-COMP-008, SV-VER-001, SV-VER-024]
  work_products: [requirements_matrix, verification_plan, review_records, closure_report]
  assessment_status: not_assessed
```

MITRE CWE/CVE, lowRISC/Google style guides, vendor coding recommendations, and
OpenTitan methodology have separate roles as taxonomies, case studies, or engineering
guidance. They MUST NOT be relabelled as ISO/IEC/IEEE/EN certification schemes.
Organizational assessments also do not prove circuit correctness. A mathematical
theorem requires a demonstrated connection to finite-width operations and the actual
RTL before it can support an implementation claim; see the [formal guide](test/sv-tests-formal.md).

---

<a id="dynamic-verification"></a>

## Dynamic verification and assertions

The SV-VER rules define verification obligations independently of UVM adoption and
complement formal analysis. Each SVA example has a particular clock, reset, and
transaction contract that must be preserved when integrated.

### Planning and incremental development

---

<a id="sv-ver-001"></a>

### SV-VER-001: Maintain a traceable verification plan

**Rule, MUST.** Every block must have a plan linking requirement, scenario,
checker/property, coverage, and completion criterion. Its contract must define
clock, reset, acceptance events, latency, capacity, ordering, errors, cancellation,
and invalid-value behavior. Non-applicable requirements need a rationale.

**Rationale.** A successful run supports only the behavior actually observed and
checked.

**Evidence.** A completed matrix, joint design/verification review, and failure-to-
requirement linkage. Markdown plus structured data is sufficient when it supports
the required traceability. See [OpenTitan DV methodology][ref-opentitan-dv-methodology].

**Example, one plan entry (YAML).** These fields define a required test, not its result.

**Counterexample.**

```yaml
test: random_fifo_traffic
requirement: unspecified
checker: none
acceptance: "The test reached its last line."
```

**Why this is incorrect:** The plan cannot connect a requirement to an observed effect or a defect detector.

**Example.**

```yaml
requirement: REQ_FIFO_ORDER
observable: output_handshake_payload
scenario: interleaved_push_pop_with_stalls
checker: fifo_sequence_scoreboard
coverage: [empty_to_nonempty, full_to_nonfull, simultaneous_push_pop]
acceptance: no_loss_duplication_or_reordering_under_declared_flush_policy
status: NOT_RUN
```

**Why this is correct:** The corrected plan identifies the requirement, observable, scenario, checker, coverage
targets, and acceptance condition.

---

<a id="sv-ver-002"></a>

### SV-VER-002: Verify at the level where the risk occurs

**Rule, MUST.** Blocks containing storage, arbitration, CDC, parameterized
arithmetic, error states, or backpressure must have local verification. Integration
must check composition, wiring, reset, concurrency, and real configurations. Block
checkers SHOULD be reused at integration.

**Rationale.** Local controllability makes boundary conditions accessible;
integration adds obligations not present in an isolated block.

**Evidence.** Applicable empty/full/simultaneous-operation cases, arithmetic limits,
invalid states, and separate composition checks.

**Example, local FIFO invariant and boundary reachability.** `Depth >= 1`,
`occupancy` has enough bits for `Depth`, and these are sampled state observations.

**Counterexample.**

```systemverilog
// This top-level check does not observe the FIFO's full/empty boundaries.
a_boot_only: assert property (@(posedge clk_i)
  disable iff (!rst_ni) boot_complete |-> system_alive);
```

**Why this is incorrect:** A system-alive observation can pass while a local FIFO violates its occupancy contract.

**Example.**

```systemverilog
a_occupancy_bound: assert property (@(posedge clk_i)
  disable iff (!rst_ni) occupancy <= Depth);
c_empty: cover property (@(posedge clk_i)
  disable iff (!rst_ni) occupancy == 0);
c_full: cover property (@(posedge clk_i)
  disable iff (!rst_ni) occupancy == Depth);
```

**Why this is correct:** The corrected block-level invariant and boundary covers observe the FIFO state where the
selected risk occurs.

---

<a id="sv-ver-003"></a>

### SV-VER-003: Verify incrementally

**Rule, MUST.** A functional change must include its checkers and tests before
acceptance. A defect correction must add a regression that fails on the affected
revision and passes on the correction, unless inability to make that comparison is
documented. Short assertions SHOULD be developed alongside the RTL.

**Rationale.** Specification, implementation, and verification evolve together.

**Evidence.** Reviewed changed requirements, defect regression, suite result, and
risk-based expansion of the regression scope.

**Example, verify a defect regression against two revisions (Python).**
`run_regression` is the project's isolated-checkout runner. It returns a structured
result, preserves each log and configuration, and distinguishes a detected defect
from build, license, timeout, or execution errors. The failure identifier below
must match the intended defect detector.

**Counterexample.**

```python
after = run_regression(revision=corrected_commit, test="reset_during_stall")
if after["status"] == "PASS":
    print("This test demonstrably detects the original defect")
```

**Why this is incorrect:** Passing only on the fixed revision does not demonstrate that the test detects the
original defect.

**Example.**

```python
before = run_regression(revision=affected_commit, test="reset_during_stall")
after = run_regression(revision=corrected_commit, test="reset_during_stall")
if (before["status"] != "FAIL_CHECK" or
        before["check"] != "reset_flush_accounting" or
        after["status"] != "PASS"):
    raise SystemExit("The regression did not establish the intended distinction")
```

**Why this is correct:** The corrected comparison requires the intended defect check to fail on the affected
revision and the corrected revision to pass.

---

<a id="sv-ver-004"></a>

### SV-VER-004: Exercise supported parameter sets

**Rule, MUST.** The plan must enumerate supported parameter sets and their
dependencies. Exercise supported minima/maxima, depth one, non-power-of-two values,
odd widths, and bypass modes when allowed. Reject forbidden combinations before
accepting the build.

For search, count, and encoding primitives, configuration selection MUST also exercise semantic result boundaries:
no match, first and last match, multiple matches, and all-zero/all-one words as applicable. Include widths on each
supported side of a representation transition where feasible, rather than testing only different values within one
`$clog2` class. Check the documented empty-result contract independently of ordinary priority and index-range
checks; see [SV-PIT-147](sv-common-pitfalls.md#sv-pit-147).

**Rationale.** One elaboration does not qualify the generated family. A simulation
`initial $fatal` is not a portable synthesis-time rejection mechanism.

**Evidence.** Configuration matrix, elaboration per configuration, and rationale
for selected cases. See [OpenTitan supported-parameter signoff][ref-opentitan-supported-parameter-signoff].

**Example, validate and exercise a selected configuration matrix (Python).**
`run_configuration` is the project's runner for the pinned elaboration, checker,
and regression flow. It returns a structured status and preserves each case's logs.
The three selected cases exercise several boundary and generate-branch classes;
the project must justify any additional combinations needed by its risk analysis.

**Counterexample.**

```python
result = run_configuration(width=32, depth=16, stages=1)
if result["status"] == "PASS":
    supported = {"width": "1..64", "depth": "1..32", "stages": [0, 1, 3]}
```

**Why this is incorrect:** One configuration cannot establish the claimed boundary and generate-branch coverage.

**Example.**

```python
def validate_configuration(width, depth, stages):
    if not 1 <= width <= 64:
        raise ValueError("Width must be in 1..64")
    if not 1 <= depth <= 32:
        raise ValueError("Depth must be in 1..32")
    if stages not in (0, 1, 3):
        raise ValueError("Unsupported pipeline configuration")

cases = [(1, 1, 0), (7, 3, 1), (64, 32, 3)]
for width, depth, stages in cases:
    validate_configuration(width, depth, stages)
    result = run_configuration(width=width, depth=depth, stages=stages)
    if result["status"] != "PASS":
        raise SystemExit(f"Configuration failed: {(width, depth, stages)}: {result}")
```

**Why this is correct:** The corrected example rejects unsupported values and selects multiple boundary/branch
configurations for the declared regression; it does not claim exhaustive coverage.

---

<a id="sv-ver-005"></a>

### SV-VER-005: Verify reset with work in progress

**Rule, MUST.** Regressions must check initialization, active-operation reset,
nonempty queues, recovery, and independent resets where present. RTL, model, and
scoreboard must share the same outstanding-transaction policy. Stopped clocks,
partial reset, and retention must be covered when specified.

**Rationale.** The scoreboard must implement the promised reset contract explicitly.

**Evidence.** Reset under traffic and reconciliation against the specified
cancellation or retention policy.

**Example, accounting for a contract that explicitly flushes queued items.**
This monitor fragment assumes a packed-value queue `expected` and unsigned counters;
reset suppresses transfers. It is unsuitable for a retention contract.

**Counterexample.**

```systemverilog
// The queue is populated on input handshakes, but it is never flushed on reset.
if (rst_ni && out_valid && out_ready) begin
  reference_payload = expected.pop_front();
  if (out_payload !== reference_payload) $fatal(1, "Payload mismatch");
end
```

**Why this is incorrect:** This monitor retains expectations for items that the declared DUT reset contract
cancels. After reset it can compare a new output against a stale, legally discarded transaction.

**Example.**

```systemverilog
if (!rst_ni) begin
  flushed += expected.size();
  expected.delete();
end else begin
  // Normal enqueue/dequeue accounting is performed here.
end
// At an accounting checkpoint, every accepted item must have a disposition.
if (accepted != delivered + flushed + expected.size()) begin
  $fatal(1, "Outstanding-transaction accounting mismatch");
end
```

**Why this is correct:** The corrected scoreboard applies the DUT's flushing reset policy, records the discarded
items, and reconciles accepted work. This accounting equation alone does not require a drained queue; final test
termination has the separate obligation in SV-VER-011.

---

### Testbenches that observe and check

---

<a id="sv-ver-006"></a>

### SV-VER-006: Use an independent reference model

**Rule, MUST.** Expected results must follow the specification. The reference
model must not mechanically duplicate RTL bit slicing, state-machine structure, or
implementation code. A wider mathematical representation and explicit quantization
SHOULD be used for fixed-point arithmetic.

**Rationale.** Independence requires a credible way for the model and DUT to
disagree; it does not require a different programming language.

**Evidence.** Review sign, width, rounding, saturation, overflow, division by zero,
and independently calculated known cases as applicable.

**Example, mathematical signed eight-bit saturating addition (Python).** Python
integers preserve the full intermediate sum; input range is checked independently.

**Counterexample.**

```python
def signed_saturating_add8(a, b):
    wrapped = ((a + b + 128) % 256) - 128
    return min(127, max(-128, wrapped))
```

**Why this is incorrect:** The oracle wraps the intermediate before saturation, reproducing an eight-bit DUT
overflow instead of modeling the mathematical sum.

**Example.**

```python
def signed_saturating_add8(a, b):
    if not (-128 <= a <= 127 and -128 <= b <= 127):
        raise ValueError("Inputs are outside the signed eight-bit domain")
    return min(127, max(-128, a + b))
```

**Why this is correct:** The corrected model uses unbounded integer arithmetic first, then applies the signed
eight-bit saturation contract.

---

<a id="sv-ver-007"></a>

### SV-VER-007: Compare accepted transactions

**Rule, MUST.** Ready/valid monitors and scoreboards must record a transfer only
at the contractual edge where `valid && ready` holds. Compare complete payload,
order, identity, and relevant metadata. Out-of-order protocols need identifier
matching and detection of collisions, unsolicited responses, loss, and duplication.

A response search that merely finds a matching value does not demonstrate
unique retirement. Remove or mark exactly one outstanding item for each accepted
completion, and check remaining items against their own completion contract.
Repeated equal payloads are an essential negative-test case because data equality
can conceal loss or duplication. State whether same-edge acceptance may be
retired immediately or only on a later edge; enqueue/dequeue ordering must follow
that latency contract. See [SV-PIT-146](sv-common-pitfalls.md#sv-pit-146).

**Rationale.** Monitoring must reflect what the interface accepted.

**Evidence.** Consecutive traffic, long stalls, first/last-word stalls, intermittent
producers/consumers, and end-of-test queue reconciliation.

When a monitor publishes class handles, retained observations MUST remain
immutable for their documented lifetime. Publish a new object, or copy at an
explicit ownership boundary before later mutation; specify deep-copy or
immutable-sharing behavior for nested handles. Consumers that need to modify
an observation must own a suitable copy. The packed-value queue example below
already avoids object aliasing. Exercise two different publications and confirm
that the first retained observation remains unchanged; see
[SV-PIT-109](sv-common-pitfalls.md#sv-pit-109). The language ownership basis is
[Dave Rich's analysis-FIFO explanation][ref-dave-rich-s-analysis-fifo-explanation].

The predictor MUST implement the contract's ordering when configuration and data
are accepted at the same sampling boundary. Independent analysis callback arrival
order is not an architectural priority. Collect a complete monitor snapshot for
that boundary, or use explicit epoch/identity correlation and a completion rule
that establishes which observations are present before applying the model.
A queue preserves observations but does not by itself resolve cross-source order
or prove that an optional update is absent. Arbitrary delays and replacing UVM
`write` functions with tasks are not ordering contracts. Qualify both callback
arrival permutations while preserving the same observed transactions. See
[Dave Rich's conditional collection advice][ref-dave-rich-s-conditional-collection-advice]
and the [configuration/data symptom report][ref-configuration-data-symptom-report].
The latter describes a failure scenario rather than an authoritative resolution.

See [SV-PIT-126](sv-common-pitfalls.md#sv-pit-126) for a scoped complete-epoch example.

**Example, an in-order monitor at the agreed sampling point.** `expected` is a
queue of packed payload values; enqueue precedes dequeue to permit zero-latency
bypass. Reset handling follows SV-VER-005.

**Counterexample.**

```systemverilog
if (in_valid) expected.push_back(in_payload);
if (out_valid) begin
  reference_payload = expected.pop_front();
  if (out_payload !== reference_payload) $fatal(1, "Mismatch");
end
```

**Why this is incorrect:** Counting valid alone duplicates stalled offers and can consume an output before the
receiver accepts it.

**Example.**

```systemverilog
if (in_valid && in_ready) expected.push_back(in_payload);
if (out_valid && out_ready) begin
  if (expected.size() == 0) $fatal(1, "Unsolicited output");
  reference_payload = expected.pop_front();
  if (out_payload !== reference_payload) $fatal(1, "Payload or order mismatch");
end
```

**Why this is correct:** The corrected monitor updates its queue only on actual input/output handshakes and
detects an unsolicited output.

---

<a id="sv-ver-008"></a>

### SV-VER-008: Treat randomization failure as test failure

**Rule, MUST.** Check `randomize()` and essential configuration operations in
normal control flow. Failure must terminate the case or mark it unambiguously
failed. Side-effecting calls MUST NOT be placed inside an assertion.

A randomized operation MUST identify its variable set and active constraints.
Selected-member object randomization holds the other members fixed while retaining
active object constraints; scalar `std::randomize` does not import those constraints.
Review inline name lookup explicitly with `local::` where the caller owns the
binding, and do not assume a user function supplies a backward-solvable relation.
Keep specification-derived postconditions separate from solver success. A deliberately
infeasible feasibility probe is a documented negative test with an expected result;
ordinary stimulus-generation failure still follows the failure policy above.
See [SV-PIT-129](sv-common-pitfalls.md#sv-pit-129),
[SV-PIT-130](sv-common-pitfalls.md#sv-pit-130), and
[SV-PIT-131](sv-common-pitfalls.md#sv-pit-131). The semantic distinctions are supported
by [Rich/Ajeetha on randomization scope][ref-rich-ajeetha-on-randomization-scope],
[TAM1 on active object constraints][ref-tam1-on-active-object-constraints],
and [Rich/Timi on function solution boundaries][ref-rich-timi-on-function-solution-boundaries].

A cyclic-stimulus guarantee MUST name the complete value whose repetition is
forbidden. Separate `randc` fields and unpacked-array elements have separate
cyclic histories; cycling each field does not guarantee coverage of their joint
tuples. Use one qualified packed cyclic value for a small fixed tuple, or an
explicitly reviewed schedule, and check joint coverage independently. Keep object
identity and the constrained solution domain stable for any claimed cycle.
See [SV-PIT-162](sv-common-pitfalls.md#sv-pit-162) and
[Rich's per-element explanation][ref-rich-s-per-element-explanation].

**Rationale.** Disabling assertions must preserve stimulus generation and
initialization. See [Google, code within assertions and void casts][ref-google-code-within-assertions-and-void-casts].

**Evidence.** A controlled unsatisfiable-constraint case must report failure and
propagate a failing job status.

A successful solve establishes only the constraints as actually written. Review
width, sign, array-size and reduction bounds in those constraints, and independently
check specification-derived postconditions where arithmetic mistakes could admit
invalid stimulus. A wrapped `.sum()` can satisfy a modular equality despite an
incorrect mathematical total; see [SV-PIT-112](sv-common-pitfalls.md#sv-pit-112).
Do not fix this by discarding successful-but-unexpected cases without explaining
and correcting the stimulus contract.

**Example, checked randomization.** `item` is a constructed randomizable class
handle. A UVM environment should use its established fatal-reporting mechanism.

**Counterexample.**

```systemverilog
void'(item.randomize());
driver.send(item);
```

**Why this is incorrect:** Discarding the randomization result can send an old or invalid object after a
constraint failure.

**Example.**

```systemverilog
if (!item.randomize()) begin
  $fatal(1, "Transaction randomization failed");
end
driver.send(item);
```

**Why this is correct:** The corrected code checks the operation directly and terminates the test before sending
an invalid transaction.

---

<a id="sv-ver-009"></a>

### SV-VER-009: Preserve complete reproduction information

**Rule, MUST.** Every run must record RTL/testbench revision, tests, parameters,
macros, seed, tool/library versions, relevant options, and result. Failed cases must
retain a log and command or reproduction manifest; a useful waveform window SHOULD
be retained.

**Rationale.** A seed alone does not preserve object construction, solver behavior,
or thread scheduling across revisions.

**Evidence.** A documented rerun of at least one historical failure in its frozen
configuration. Identify directed, randomized, formal, and mutation artifacts.

**Example, reproduction manifest (JSON).** The values are placeholders for a
future run, not reported results.

**Counterexample.**

```json
{"seed": 42, "result": "passed_on_my_machine"}
```

**Why this is incorrect:** A seed alone does not identify the RTL/DV revision, elaboration, command line, or tool
behavior that produced a result.

**Example.**

```json
{
  "rtl_revision": "REQUIRED", "dv_revision": "REQUIRED",
  "top": "tb_examples", "parameters": {"Stages": 3},
  "argv": ["./build/Vtb_examples", "+seed=42"],
  "defines": [], "tool_identity": "REQUIRED",
  "campaign_kind": "simulation", "status": "NOT_RUN"
}
```

**Why this is correct:** The corrected record preserves those reproduction inputs and keeps an unexecuted campaign
marked NOT_RUN.

---

<a id="sv-ver-010"></a>

### SV-VER-010: Define race-free driving and sampling

**Rule, MUST.** Synchronous drivers and monitors must declare when they drive and
sample. Interfaces and clocking blocks with explicit skews SHOULD encapsulate the
convention. Correctness MUST NOT depend on incidental ordering of processes in the
same scheduling region and edge; arbitrary delays do not establish that contract.

A cocotb monitor MUST distinguish an edge notification from settled observation
at the end of the current time step. Under its documented event-driven model,
`RisingEdge` can resume before downstream HDL reacts; `ReadOnly` observes the end
of that time step and does not permit writes. It does not advance through a physical
propagation delay. Specify whether the monitor observes source launch, same-step
settlement, or destination acceptance, and select legal drive/sample phases for
that contract. Verilator's quiescent-cycle behavior differs from event-driven
callback timing, so a passing result on one backend does not establish the other.
Use the [versioned cocotb timing model](https://docs.cocotb.org/en/v2.0.0/timing_model.html)
and qualify the project's selected release. Maintainer discussions of
read-only writes and
settlement versus delayed propagation
explain the failure mechanisms; their historical workarounds are not prescribed.
Do not add an arbitrary timer solely to make a race disappear.

**Rationale.** The monitor's sampling event must match the protocol's event.

**Evidence.** Reviewed interface, consistent clocking-block use, and consecutive
transfer checks. See lowRISC DV, interfaces and clocking blocks.

**Example, a clocking block inside an existing testbench interface.** The driver
uses `drv_cb` events and clocking outputs; pre-edge inputs represent the handshake
sample before DUT NBA updates.

**Counterexample.**

```systemverilog
// A DUT always_ff block can sample this signal on the same event.
always @(posedge clk_i) begin
  valid = next_valid;
  payload = next_payload;
end
```

**Why this is incorrect:** Blocking testbench updates in the DUT sampling event create an active-region ordering race.

**Example.**

```systemverilog
clocking drv_cb @(posedge clk_i);
  default input #1step output #0;
  input ready;
  output valid, payload;
endclocking : drv_cb
```

**Why this is correct:** The corrected interface declares clocking-block sampling/driving skew; the driver must
access signals through that clocking block.

---

<a id="sv-ver-011"></a>

### SV-VER-011: Bound waits and control test termination

**Rule, MUST.** Progress waits must have a bound or diagnostic watchdog. Test
completion must check outstanding work, accumulated errors, and required process
termination. `disable fork` and `wait fork` must be isolated from unrelated threads.

**Rationale.** Timeout must identify the pending operation, and completion must
represent the complete intended test.

**Evidence.** Missing-response, delayed-thread, and deliberate-outstanding-work
cases. See lowRISC DV
and [Google, wait and fork](https://google.github.io/styleguide/verilogguide.html#wait-and-fork).

If successful test completion requires every accepted operation to finish,
explicitly decide how pending concurrent-assertion obligations affect that
completion. A weak unbounded consequent may remain incomplete at simulation
end; use a qualified strong sequence or independently reconciled outstanding
state where the contract requires completion. Preserve a watchdog, qualify
normal end-of-run failure reporting, and treat external termination as a
separate result. This policy does not invent a response deadline or establish
formal liveness. See [SV-PIT-105](sv-common-pitfalls.md#sv-pit-105) and the authored
[strong-completion explanation][ref-strong-completion-explanation].

An isolation boundary for `disable fork` or `wait fork` must be an actual child
process with the intended descendants. Naming a textual block alone does not
establish that ownership. Include an observer started before the timeout race in
the cancellation qualification, and specify cleanup for owned resources. See
[SV-PIT-113](sv-common-pitfalls.md#sv-pit-113) and
[Dave Rich's process-isolation explanation][ref-dave-rich-s-process-isolation-explanation].

Cancellation cleanup MUST also reconcile acquired resources. Keep permits or
transaction ownership with a surviving controller, or require cooperative abort
that reaches a demonstrated release path. Check both that the next user can
acquire and that cleanup did not duplicate the permit. Process isolation alone
does not execute a cancelled worker's later release statements; see
[SV-PIT-149](sv-common-pitfalls.md#sv-pit-149). Stopping a simulation process must
not be treated as rollback of an accepted DUT operation.

Define the wait's communication contract: next notification, current-slot
notification, persistent state, or consumption of one retained item. An event's
triggered state is not a count and does not retain completed work across time
slots. Use a qualified counted channel when pending items must survive a late
consumer, and separately specify capacity, cancellation, and end-of-test drain.
A consuming mailbox does not implement broadcast. See
[SV-PIT-121](sv-common-pitfalls.md#sv-pit-121) and
[Dave Rich's event discussion][ref-dave-rich-s-event-discussion].

A fatal error or watchdog exit MUST retain useful pending-work diagnostics even
when the normal end-of-test phases do not run. Use a reporting path qualified for
the selected UVM version and exit action, such as a bounded, side-effect-controlled
abort hook; do not rely solely on `extract_phase` or `report_phase`. Diagnostic
collection must preserve the failure classification and must not turn a timeout
into a successful completion. The historical [Accellera fatal-exit discussion][ref-accellera-fatal-exit-discussion]
provides the failure example. Its phase-jump and severity-action alternatives are
not adopted as universal remedies. Check both normal completion and forced failure
in the actual runner.

**Example, make an inclusive deadline a single sampled decision.** Call this task
after request acceptance. A monitor clocking block samples `response_valid` and
`response_ready`; a response accepted on the 100th subsequent sample is in time.
The same process decides response versus timeout, avoiding a fork scheduling race.

**Counterexample.**

```systemverilog
task automatic wait_for_response();
  do @(bus_if.mon_cb);
  while (!(bus_if.mon_cb.response_valid && bus_if.mon_cb.response_ready));
endtask : wait_for_response
```

**Why this is incorrect:** The wait never terminates or reports its pending operation when the response is
permanently absent.

**Example.**

```systemverilog
localparam int unsigned ResponseLimitCycles = 100;
task automatic wait_for_response();
  bit response_seen;
  response_seen = 1'b0;
  for (int unsigned waited_cycles = 1;
       waited_cycles <= ResponseLimitCycles; waited_cycles++) begin
    @(bus_if.mon_cb);
    if (bus_if.mon_cb.response_valid && bus_if.mon_cb.response_ready) begin
      response_seen = 1'b1;
      break;
    end
  end
  if (!response_seen) begin
    $fatal(1, "Response timeout after %0d cycles", ResponseLimitCycles);
  end
endtask : wait_for_response
```

**Why this is correct:** The corrected loop examines each permitted sample, accepts a response on the inclusive
deadline, and reports a bounded failure.

---

<a id="sv-ver-012"></a>

### SV-VER-012: Choose a methodology proportionate to complexity

**Rule, SHOULD.** Use a simple self-checking testbench for a small block when it
satisfies the plan and reuse needs. UVM MAY be adopted when reusable agents,
concurrency, RAL, configuration, or integration justify its infrastructure. UVM
does not replace reference models, assertions, coverage, or termination criteria.

When UVM sequences receive responses, the driver MUST preserve both sequence
identity and transaction identity independently of payload copying. For a separate
response object, use the selected library's `set_id_info(request)` contract before
routing the response. Distinguish request acquisition, request acknowledgment, and
protocol-response completion: a pipelined driver can acknowledge a request before
the final response exists. Pair `get_next_item` with the required `item_done`;
`get` already acknowledges and must not receive an additional `item_done`.
Reset cancellation must account for whether a request was actually acquired.
Exercise overlapping sequences, multiple outstanding requests, and reordered
responses where the protocol permits them. Check response matching, bounded queues,
and completion; increasing a queue limit does not correct lost identity or an
unconsumed-response contract. These obligations follow the selected
Accellera UVM sequencer-interface APIs,
with practical context from [cgales on response creation and identity][ref-cgales-on-response-creation-and-identity]
and the [reset/acquisition discussion][ref-reset-acquisition-discussion].
The [2011 acknowledgment discussion](https://web.archive.org/web/20250715044251/https://forums.accellera.org/topic/338-seq_item_portput_responsersp/)
is historical context, not a substitute for the API contract of the pinned library.

**Evidence.** A methodology rationale by block class. With UVM, separate driver,
monitor, sequence, configuration, and scoreboard; use the factory for objects that
participate in overrides and check critical return values. References:
[Accellera UVM](https://www.accellera.org/downloads/standards/uvm),
[IEEE 1800.2](#std-ieee-language), and lowRISC DV.

When an optional power, reset or transport service would otherwise duplicate a
large scenario hierarchy, prefer a common service contract with a concrete
implementation selected before dependent components are constructed. Validate
that the selected backend and elaborated build support the test's required
capabilities. An intentional no-op service for ordinary functional testing must
not be reported as exercising a real power transition. See
[SV-VER-031](#sv-ver-031) for lifecycle obligations. This is a scoped adaptation of
Tukel, Sasselli and Guthrie's Qualcomm-affiliated
[dependency-injection study][ref-dependency-injection-study],
not a requirement to adopt UVM or their particular inheritance tree.

**Example, a small combinational block's self-checking test.** This fragment is
inside a timed testbench with four-bit `a`, `b` and five-bit `sum`; the testbench
declares its timeunit/timeprecision, and the DUT computes an unsigned full sum.

**Counterexample.**

```systemverilog
initial begin
  a = 4'd0;
  b = 4'd0;
  #1ns;
  $finish;  // No result check, despite a four-bit-adder verification goal.
end
```

**Why this is incorrect:** A small testbench still needs a checker and relevant input coverage; merely running a
stimulus is insufficient.

**Example.**

```systemverilog
initial begin
  for (int unsigned x = 0; x < 16; x++) begin
    for (int unsigned y = 0; y < 16; y++) begin
      a = 4'(x);
      b = 4'(y);
      #1ns;
      if (sum !== 5'(x + y)) $fatal(1, "Adder mismatch");
    end
  end
end
```

**Why this is correct:** The corrected compact testbench checks all input pairs for its stated small combinational
domain without requiring unrelated methodology infrastructure.

---

<a id="sv-ver-013"></a>

### SV-VER-013: Separate coverage collection from error detection

**Rule, MUST.** Illegal behavior must fail a checker, assertion, or comparison
even when coverage collection is disabled. `illegal_bins` must not be the only
detector. Functional coverage SHOULD be sampled from monitors, with crosses linked
to risks in the plan.

**Rationale.** Measuring occurrence and deciding correctness are separate duties.
See lowRISC DV, functional coverage.

**Evidence.** The same negative case must fail with coverage enabled and disabled.

Coverage triggered by a temporal property MUST use the intended sampled
transaction, including its qualifiers. Pass explicit sampled inputs into a
coverage-sampling method or use the documented monitor snapshot; a method that
rereads interface state does not inherit the property's samples. Qualification
must include same-edge updates that distinguish those observations. See
[SV-PIT-107](sv-common-pitfalls.md#sv-pit-107) and Dave Rich's
[coverage sampling boundary](https://verificationacademy.com/forums/t/coverage-sampling-race-condition/30154/2).

Coverage-model construction, sample qualification, and temporal cancellation
MUST have separate contracts. `iff` is a sampling guard; it is not a dynamic bin
exclusion or an assumed reset-abort mechanism for a transition history. For a
reset-sensitive temporal coverage goal, use an explicitly qualified temporal
checker or monitor state that implements the required cancellation. Include a
reset-straddling attempted transition in qualification. The historical
[SV-EC discussion involving language specialists](https://www.accellera.org/images/eda/sv-ec/8501.html)
records the distinction and recommends simple transition bins; it is not cited
as a replacement for the selected IEEE 1800 edition. Keep constructor-time
configuration stable and review bins per profile; see
[SV-PIT-124](sv-common-pitfalls.md#sv-pit-124). Retain per-instance evidence when the
requirement demands it; see [SV-PIT-125](sv-common-pitfalls.md#sv-pit-125).

**Example, an independent legality assertion.** The monitor separately samples
coverage, while `legal_opcode` defines the allowed command set.

**Counterexample.**

```systemverilog
always @(posedge clk_i) begin
  if (rst_ni && command_valid && command_ready && coverage_enabled) begin
    assert (legal_opcode) else $fatal(1, "Illegal opcode");
    opcode_coverage.sample(opcode);
  end
end
```

**Why this is incorrect:** Turning coverage off also disables the legality check, even though the functional
requirement still applies.

**Example.**

```systemverilog
a_accepted_opcode_legal: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  command_valid && command_ready |-> legal_opcode);
always @(posedge clk_i) begin
  if (rst_ni && command_valid && command_ready && coverage_enabled)
    opcode_coverage.sample(opcode);
end
```

**Why this is correct:** The corrected assertion is independent of the coverage-enable setting; optional coverage
collection has its own condition.

---

### Assertions close to contracts

---

<a id="sv-ver-014"></a>

### SV-VER-014: Keep properties small and identifiable

**Rule, MUST.** Every property must have a stable name, motivating contract,
identifiable clock, and reset policy. Independent guarantees SHOULD use short
assertions. Bound checkers must be passive and receive DUT signals through input
ports; they must not drive or force the DUT.

**Rationale.** Separate guarantees give focused diagnostics and ownership.

**Evidence.** Directed failure of each guarantee family and checked block/integration
connections. References: lowRISC SVA
and [OpenTitan formal](https://opentitan.org/book/hw/formal/).

**Example, separate ready/valid obligations.** Both properties use the same
sampling edge and reset-abort contract.

**Counterexample.**

```systemverilog
a_everything: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (valid && !ready) |=> (valid && $stable(payload) &&
                       occupancy <= Depth && !error_o));
```

**Why this is incorrect:** Unrelated occupancy and error obligations are checked only after a stall, and a failure
does not identify the violated obligation clearly.

**Example.**

```systemverilog
a_valid_persists: assert property (@(posedge clk_i)
  disable iff (!rst_ni) valid && !ready |=> valid);
a_payload_stable: assert property (@(posedge clk_i)
  disable iff (!rst_ni) valid && !ready |=> $stable(payload));
```

**Why this is correct:** The corrected hold check is split into named persistence and payload properties. Other
obligations need their own appropriately triggered properties.

---

<a id="sv-ver-015"></a>

### SV-VER-015: Make sampling and implication explicit

**Rule, MUST.** SVA review must check the sampling edge, RTL update region, and
the difference between `|->` and `|=>`. A value registered by an NBA at the current
edge must not be confused with the pre-update sample at that edge.

For sampled edge functions, distinguish a single bit, a vector's least
significant bit, and an aggregate Boolean condition. `$rose(vector)` and
`$fell(vector)` inspect the least significant bit. For a known mask's zero-to-nonzero
transition, use `$rose(|mask)` with valid history and independent known-value checks;
this is not a detector for every newly asserted bit while the mask is already
nonzero. See [SV-PIT-076](sv-common-pitfalls.md#sv-pit-076) and the
[sampled-function reference](https://symbiyosys.readthedocs.io/en/latest/verilog.html#systemverilog-functions).

Assertion cancellation MUST use the event semantics of the interface contract.
Ordinary `disable iff` uses an unsampled asynchronous condition; a clock-sampled
reset contract may require a qualified expression such as
`disable iff ($sampled(!rst_ni))`. Conversely, a genuinely asynchronous abort
requires asynchronous observation. Include a between-edge reset pulse and a
reset sampled active in the checker qualification. See
[SV-PIT-155](sv-common-pitfalls.md#sv-pit-155),
[Ben Cohen's explanation](https://verificationacademy.com/forums/t/regarding-disable-iff/50484/3),
and the [Doulos SVA Q&A, page 2](https://www.doulos.com/media/whbl2ydq/2409-27-qalog_sva_expert_in_one_hour.pdf).

**Rationale.** The temporal relation must match the specified latency.

**Evidence.** A short timing table and a run with changing input each cycle.
Reference: [YosysHQ AP109](https://yosyshq.readthedocs.io/projects/ap109/en/latest/index.html).

Concurrent-assertion failure diagnostics MUST report the samples that
actually determined the result; use `$sampled` for those signal values in an
action block. Pure helper functions that operate on a property's sampled data
MUST receive that data through explicit arguments instead of rereading hidden
external state. These rules distinguish sampled operands from later procedural
execution; they do not make every subroutine call safe or change immediate
assertion semantics. Check an NBA update on the same edge to expose the
boundary. See [SV-PIT-106](sv-common-pitfalls.md#sv-pit-106),
[SV-PIT-107](sv-common-pitfalls.md#sv-pit-107), and
[SV-VER-032](#sv-ver-032). Technical explanations are
[Dave Rich on action-block operands][ref-dave-rich-on-action-block-operands]
and [Ben Cohen on helper evaluation](https://verificationacademy.com/forums/t/sva-evaluation/33470/2).

Each implication antecedent MUST represent a condition, not an event whose
occurrence the property is intended to require. If an accepted operation must
produce an intermediate event and then a response, require both in the
consequent sequence or in separately justified obligations. An inner
implication can pass vacuously when that intermediate event is absent. Merely
merging the intermediate event into the outer antecedent preserves this gap.
See [SV-PIT-139](sv-common-pitfalls.md#sv-pit-139) and
[Cohen's nested-implication explanation](https://verificationacademy.com/forums/t/nested-implication/30950).

**Example, enabled one-cycle register.** At the next sample, `data_q` reflects
the input sampled with `load_i`; reset aborts the attempted implication.

**Counterexample.**

```systemverilog
a_loaded_value_visible_now: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  load_i |-> data_q == data_i);
```

**Why this is incorrect:** For a nonblocking registered load, the same sampled edge observes the previous register
value rather than the value just scheduled for storage.

**Example.**

```systemverilog
a_loaded_value_visible_next_sample: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  load_i |=> data_q == $past(data_i));
```

**Why this is correct:** The corrected nonoverlapping implication compares the next sampled register with the
input sampled at the load event.

---

<a id="sv-ver-016"></a>

### SV-VER-016: Check reset independently of disabled properties

**Rule, MUST.** `disable iff` must match the property's abort policy. Properties
disabled during reset do not provide reset evidence. Reset, safe state, and
restart need their own checks. If unknown reset values can disable assertions,
an independent known-value check is required.

**Rationale.** `disable iff` normally evaluates its expression asynchronously;
it is not automatically a historical clock sample. See
[YosysHQ AP109](https://yosyshq.readthedocs.io/projects/ap109/en/latest/index.html).

**Evidence.** Reset between edges, around legally permitted edges, and during a
pending attempt. These checks do not replace physical recovery/removal or RDC.

**Example, a synchronous-reset output contract.** Reset sampled low clears
`valid_q` after that edge, observable at the next sample. The known-reset check
requires a four-state-capable execution model.

**Counterexample.**

```systemverilog
a_reset_clears_valid: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  !rst_ni |=> !valid_q);
```

**Why this is incorrect:** The property is disabled whenever its reset antecedent holds, so it never checks the
reset effect.

**Example.**

```systemverilog
a_reset_known: assert property (@(posedge clk_i) !$isunknown(rst_ni));
a_reset_clears_valid: assert property (@(posedge clk_i)
  !rst_ni |=> !valid_q);
```

**Why this is correct:** The corrected synchronous-reset obligation stays active during reset, and a separate
assertion checks that reset itself is known.

---

<a id="sv-ver-017"></a>

### SV-VER-017: Guard temporal history

**Rule, MUST.** `$past` and equivalent history must be guarded before samples
exist and across reset. An N-cycle history requires N valid samples in the correct
domain. `disable iff` MUST NOT be assumed to reinitialize `$past` history.

For gated `$past(expression, N, enable)`, count the previous eligible samples
at which the sampled gate is true, not N ordinary clock cycles. A current-cycle
gate is not evidence that N prior gated samples exist. The validity monitor
MUST accumulate enough samples selected by the same gate, clock, and reset
epoch; explicitly account for whether a selected sample occurs at reset.
Sparse enables and reset between eligible samples belong in the checker test.
The gate does not automatically clear the sampled-value history. See
[Rich and Cohen on gated history](https://verificationacademy.com/forums/t/past-with-gating-signal-assertion/46542).

**Rationale.** The monitor must distinguish initialization from established history.

**Evidence.** First post-reset cycle, consecutive resets, and subsequent release.
See [SBY formal extensions](https://yosyshq.readthedocs.io/projects/sby/en/latest/verilog.html)
and the complete fixed-delay checker below.

**Example, one-sample validity guard.** This checker requires an observed reset
before checking and uses asynchronous clearing to invalidate history between edges.

**Counterexample.**

```systemverilog
a_one_cycle_value: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  out_data == $past(in_data));
```

**Why this is incorrect:** The first active sample can consult history from before a valid operational observation
or from the previous reset epoch.

**Example.**

```systemverilog
logic past_valid_q;
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) past_valid_q <= 1'b0;
  else past_valid_q <= 1'b1;
end
a_one_cycle_value: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  past_valid_q |-> out_data == $past(in_data));
```

**Why this is correct:** The corrected monitor enables the historical comparison only after its reset-qualified
history-valid state is established.

---

<a id="sv-ver-018"></a>

### SV-VER-018: Check unknown values under their qualifiers

**Rule, MUST.** Acceptance, access, security, and progress controls need an X/Z
policy and checkers suited to the engine. Check payload when its qualifier makes
it meaningful. Two-state execution must not be reported as four-state X propagation.

**Rationale.** Validity determines which data is semantically relevant; control
knownness is a separate obligation.

**Evidence.** Initialization/X analysis appropriate to the tool. `===` and
`$isunknown` do not convert a two-state engine into a four-state one. See
[Verilator language support](https://verilator.org/guide/latest/languages.html).

**Example, four-state-capable interface checks.** These are simulation properties
for a model that actually preserves X/Z.

**Counterexample.**

```systemverilog
// The contract allows uninitialized payload while valid is low.
a_all_payload_always_known: assert property (@(posedge clk_i)
  disable iff (!rst_ni) !$isunknown(payload));
```

**Why this is incorrect:** The checker rejects permitted invalid payload values and does not establish that the
channel controls themselves are known.

**Example.**

```systemverilog
a_controls_known: assert property (@(posedge clk_i)
  disable iff (!rst_ni) !$isunknown({valid, ready}));
a_valid_payload_known: assert property (@(posedge clk_i)
  disable iff (!rst_ni) valid |-> !$isunknown(payload));
```

**Why this is correct:** The corrected checks apply knownness to controls and to payload only when its validity
qualifier requires meaningful data.

---

<a id="sv-ver-019"></a>

### SV-VER-019: Qualify the language features used by each tool

**Rule, MUST.** The tool matrix must state support for interfaces, clocking
blocks, classes/UVM, `bind`, temporal SVA, coverage, multiple clocks, and X/Z.
Unsupported constructs must fail configuration or use a validated alternative;
they must not disappear silently.

**Evidence.** Capability cases that fail when a property is violated. Parser
acceptance alone is insufficient. SVA support documented for SBY's Verific frontend
must not be attributed automatically to `read_verilog`:
[SBY frontend documentation](https://yosyshq.readthedocs.io/projects/sby/en/latest/verific.html).

Qualify X-propagation modes with the actual coding patterns in the project,
including unknown enables, indexed writes, conditional expressions, and the
selected memory models. Merely enabling an option does not establish its treatment
of every construct. [Dan Joyce's 2017 ESNUG field report](https://www.deepchip.com/items/0577-01.html)
describes an indexed-write limitation in the tools he reviewed at that time; it
motivates a targeted capability fixture, not a claim that a current product retains
that defect. Keep control/address knownness checks under their actual access
qualifiers even when an X-propagation mode is available.

**Example, capability qualification matrix (YAML).** Each required capability
needs both an accepted fixture and a deliberately rejected/violated fixture.

**Counterexample.**

```yaml
frontend: some_simulator
capabilities:
  all_systemverilog: supported
qualification_basis: "One source file parsed."
```

**Why this is incorrect:** A broad language-support claim is inferred without testing the particular type,
temporal, or binding features used by the project.

**Example.**

```yaml
frontend: REQUIRED_TOOL_AND_VERSION
capabilities:
  parameter_type: {positive: type_ok.sv, negative: type_mismatch.sv, status: NOT_RUN}
  temporal_sva: {positive: hold_ok.sv, negative: hold_violation.sv, status: NOT_RUN}
  bind: {positive: bind_ok.sv, negative: bind_missing_target.sv, status: NOT_RUN}
```

**Why this is correct:** The corrected capability plan identifies each required feature and positive/negative
fixtures for the exact frontend version.

---

### Verification qualification and regressions

---

<a id="sv-ver-020"></a>

### SV-VER-020: Demonstrate that required assertions are enabled

**Rule, MUST.** Mandatory regression configurations must enable required
checkers and propagate their failures to the job. Report assertions compiled,
enabled, and, where available, exercised. A controlled negative test SHOULD
demonstrate propagation to CI.

**Rationale.** Checker activation and reporting are part of the trusted test flow.

**Evidence.** Expected negative result and exit status. Infrastructure-negative
fixtures are excluded from production synthesis filelists.

**Example, deliberate assertion failure for infrastructure qualification.** This
complete negative fixture must fail when immediate assertions are enabled; it is
not product RTL. A separate positive fixture and runner check are also required.

**Counterexample.**

```systemverilog
`default_nettype none
module assertion_negative_fixture;
  initial begin
    assert (1'b1);  // This cannot demonstrate that assertion failures propagate.
    $finish;
  end
endmodule : assertion_negative_fixture
`default_nettype wire
```

**Why this is incorrect:** An always-true assertion produces the same apparent success whether the checker is
active or removed.

**Example.**

```systemverilog
`default_nettype none
module assertion_negative_fixture;
  initial begin
    assert (1'b0) else $fatal(1, "Expected checker qualification failure");
  end
endmodule : assertion_negative_fixture
`default_nettype wire
```

**Why this is correct:** The corrected isolated fixture deliberately fails an assertion. Qualification succeeds
only when the outer runner recognizes the expected failure; this is not a product test expected to pass.

---

<a id="sv-ver-021"></a>

### SV-VER-021: Keep evidence from different stages distinct

**Rule, MUST.** Distinguish compilation/elaboration, lint, functional simulation,
formal verification, synthesis, equivalence, CDC/RDC, and STA. Each required stage
must have its own owner and result; success in one does not substitute for another.

**Rationale.** Functional, transformation, structural-crossing, and physical-timing
questions require different evidence. See
[OpenTitan signoff](https://opentitan.org/book/doc/project_governance/checklist/index.html).

**Evidence.** A gate matrix with pass/fail/inconclusive/not-run/not-applicable and
rationales. RTL simulation alone does not establish safe asynchronous crossings.

Where implementation risk calls for gate-level simulation, distinguish a
zero-delay netlist run from a timing-annotated run. Record the netlist, cell models,
SDF corner and annotation coverage, enabled timing checks, exercised clock/reset
modes, and any substituted blocks. A BFM that bypasses initialization or a netlist
with timing checks disabled cannot establish the corresponding initialization or
timing claim. Select focused tests for logic inserted after RTL, interfaces, and
mode transitions. [Dan Joyce's ESNUG case discussion](https://www.deepchip.com/items/0569-01.html)
and [three-model workflow](https://www.deepchip.com/items/0569-02.html) motivate this
risk-based distinction. Their broad exclusivity claims are not adopted: GLS,
equivalence, CDC/RDC and STA retain separate capabilities and limitations.

**Example, distinct gate statuses (YAML).** This is an unexecuted plan.

**Counterexample.**

```yaml
gates:
  lint: {result: pass}
  formal: {result: pass, evidence: lint.log}
  sta: {result: pass, evidence: lint.log}
```

**Why this is incorrect:** A lint result is reused as proof and timing evidence even though those methods were not run.

**Example.**

```yaml
gates:
  elaboration: {owner: rtl, result: NOT_RUN}
  simulation: {owner: dv, result: NOT_RUN}
  formal: {owner: formal, result: NOT_RUN}
  cdc_rdc: {owner: integration, result: NOT_RUN}
  sta: {owner: implementation, result: NOT_RUN}
```

**Why this is correct:** The corrected record keeps each method, owner, and execution result separate.

---

<a id="sv-ver-022"></a>

### SV-VER-022: Assess the environment's defect-detection power

**Rule, SHOULD.** Use risk-selected mutations to assess detection of defects in
acceptance, metadata, updates, boundaries, and timing. Distinguish detected mutants,
relevant survivors, equivalent mutants, and inconclusive results.

Interpret mutation survival against the intended tolerance and property scope.
A perturbation deliberately tolerated by a redundant or recovering design is not
automatically an undetected contract defect. Known-negative qualifications must
include a mutation with a justified observable violation, while positive fault
campaigns establish the behavior required within the admitted fault model. A
stricter timing bound needs its own requirement; do not change the product contract
merely to kill more mutants. Kupferman, Li and Seshia,
[A Theory of Mutations with Applications to Vacuity, Coverage, and Fault Tolerance,
FMCAD 2008, sections I–II](https://people.eecs.berkeley.edu/~sseshia/pubdir/fmcad08-mutations.pdf),
discuss this distinction and an arbiter example. The fault model and verification
mutation population retain separate results under SV-VER-023.

**Rationale.** Detection requires an observable discrepancy, not just execution.
YosysHQ MCY is one possible campaign tool.

**Evidence.** Mutation model, population, filters, results, and action on survivors.
A mutation score does not estimate the fraction of all possible defects detected.

**Example, preserve mutation categories (Python fragment).** `campaign_results`
contains reviewed records; an equivalent mutant has supporting equivalence evidence.

**Counterexample.**

```python
detected = sum(r["exit_code"] != 0 for r in campaign_results)
mutation_score = detected / len(campaign_results)
```

**Why this is incorrect:** Crashes and unsupported mutants are counted as detected defects, while equivalent and
inconclusive cases are not classified.

**Example.**

```python
from collections import Counter
allowed = {"detected", "survived", "equivalent", "inconclusive"}
if any(r["status"] not in allowed for r in campaign_results):
    raise ValueError("Unclassified mutation result")
counts = Counter(r["status"] for r in campaign_results)
survivors = [r["id"] for r in campaign_results if r["status"] == "survived"]
```

**Why this is correct:** The corrected accounting requires explicit result categories and retains surviving
mutation identities for review.

---

<a id="sv-ver-023"></a>

### SV-VER-023: Declare the fault-injection model

**Rule, MUST when fault resistance is required.** Specify sites, duration,
simultaneity, values, clocks, reset behavior, and observations. Check detection,
reaction time, hazardous-output blocking, and recovery or safe lockout. RTL fault
injection and permanent logic mutation must have distinct reports.

**Diagnostic activation and scope.** A campaign MUST distinguish injection arming,
activation by functional traffic, detector response, event collection, and the final
contracted reaction. Injection after a detector tests only the remaining path; it
MUST NOT count as coverage of that detector. Each independent attempt MUST establish
a fresh baseline and satisfy the endpoint's re-arm requirements. For example,
[TI's J784S4 ECC guide][ref-ti-s-j784s4-ecc-guide]
requires additional functional access for some injected events and further setup
between certain tests. [SV-PIT-116](sv-common-pitfalls.md#sv-pit-116) separates these
claims using a deliberately simple parity fixture. No diagnostic-coverage percentage
follows from that illustration.

For a pipeline of encoders, correctors, scrubbers, and other integrity transformations, record raw injected faults
and the errors observable after each transformation separately. Equal post-correction words need not identify
equal raw fault histories, and a correction may add an erroneous bit outside its guaranteed radius. Injecting a
chosen error count at the final data interface does not exercise the same model as injecting that count before an
earlier decoder. [Patel et al., DSN 2019, sections 3.3–4.2][ref-patel-et-al-dsn-2019-sections-3-3-4-2] formalizes
this transformation and its non-injective decoding map. [SV-PIT-173](sv-common-pitfalls.md#sv-pit-173) retains raw
and post-decoding observations in its finite evidence.

**Rationale.** Evidence covers the fault model actually exercised.

**Evidence.** Fault/countermeasure matrix and physical testing where the threat
model and product require it.

For simulation injection, identify net versus variable targets, elaborated
connectivity, and the semantics of force, release, and deposit. A hierarchical
path is not necessarily an isolated injection cut: collapsed nets can spread a
force beyond that port. Releasing a procedurally assigned variable need not
recompute its normal value until another procedural assignment occurs. Qualify
the actual corrupted interval and recovery observation. Restoring a pre-injection
snapshot is insufficient if legitimate state or inputs changed during injection.
See Dave Rich's explanations of
[collapsed-net force propagation](https://verificationacademy.com/forums/t/understanding-force-and-release/37843)
and [release behavior][ref-release-behavior],
including the latter thread's objection to restoring stale values. Keep these
simulator mechanisms distinct from a physical transient-fault model.

**Example, a transient-fault campaign record (YAML).** An execution adapter must
implement this model at qualified injection sites; this record alone injects nothing.

**Counterexample.**

```yaml
fault_campaign:
  experiment: flip_one_state_bit_for_one_cycle
  result: pass
  claim: resistant_to_all_clock_reset_and_voltage_attacks
```

**Why this is incorrect:** The claim extends one logical fault experiment to physical mechanisms and
multiplicities outside its model.

**Example.**

```yaml
fault_model:
  kind: transient_storage_bit_flip
  sites: security_state_register_bits
  simultaneous_faults: 1
  duration_cycles: 1
  clock: clk_i
  reset_policy: no_fault_during_reset
  required_observations: [alarm, protected_commit, recovery_state]
  maximum_reaction_cycles: 2
```

**Why this is correct:** The corrected record defines fault sites, duration, multiplicity, clock/reset
assumptions, observed effects, and reaction limits.

---

<a id="sv-ver-024"></a>

### SV-VER-024: Close verification against requirements and gaps

**Rule, MUST.** Signoff must identify checked requirements, qualified
configurations, functional coverage, uncovered code, unexercised properties,
formal results, and gaps. Exceptions need rationale, scope, owner, review, and
reevaluation criteria. Claims must remain within those results.

**Rationale.** Metrics describe the verification model; specification, environment,
and observability gaps remain separate assessment subjects.

**Evidence.** A release manifest with explicit limits. Percentage targets need
reviewed denominators/exclusions and a risk-based rationale.

**Example, reject closure with unexplained gaps (Python fragment).** Each gap
has an identifier, disposition, owner, and reviewed rationale.

**Counterexample.**

```python
if line_coverage_percent == 100:
    verification_gaps.clear()
    print("Verification closed")
```

**Why this is incorrect:** A measured coverage percentage deletes requirements gaps without resolving them or
assigning reviewed risk dispositions.

**Example.**

```python
for gap in verification_gaps:
    if gap.get("disposition") not in {"resolved", "accepted_risk", "not_applicable"}:
        raise SystemExit(f"Unresolved gap: {gap['id']}")
    if not gap.get("owner") or not gap.get("reviewed_rationale"):
        raise SystemExit(f"Incomplete gap disposition: {gap['id']}")
```

**Why this is correct:** The corrected closure checks each gap for an accepted disposition, owner, and reviewed
rationale.

---

### Verification-infrastructure contracts

---

<a id="sv-ver-025"></a>

### SV-VER-025: Declare subroutine lifetime and arguments explicitly

**Rule, MUST.** Function/task definitions outside classes must declare lifetime;
`automatic` SHOULD be used. Static lifetime or static locals in DV require a
rationale for state retention, overlapping calls, and synchronization. Functions
must declare return type or `void`, except `new` constructors, whose syntax has no
return type. Every argument, including class methods/constructors, must declare
its own type and direction. Direction must match copy, output, or reference intent.

**Rationale.** Argument directions can be inherited. Class methods have automatic
lifetime; a `static` class method belongs to the class but does not make its locals
static. Automatic local storage does not synchronize shared handles, queues, or
interfaces. Copying a handle does not clone the object.

**Evidence.** Declaration review/lint, overlapping-call checks when relevant, and
review of effects on caller/shared objects. RTL purity still follows
[SV-RTL-034](sv-code-standard.md#sv-rtl-034); document effects under
[SV-DOC-021](sv-documentation.md#sv-doc-021).

A child process that needs a loop iteration's identity MUST receive a
separate captured value before deferred execution can observe a later index.
Declaring the loop variable automatic alone does not create a per-child copy;
initialize an automatic declaration in the fork scope or an appropriate
per-iteration enclosing scope before spawning the child. A declaration inside
a child that has already been deferred can capture too late. Keep process
joining/cancellation within its owned scope and independently synchronize shared
objects. See [SV-PIT-108](sv-common-pitfalls.md#sv-pit-108) and Dave Rich's
[fork initialization and lifetime explanation][ref-fork-initialization-and-lifetime-explanation].

A timed task's `output` formal is copied back on return; it is not a live
signal-driving connection. State whether intermediate updates must be visible.
When reference semantics are required, qualify type compatibility, object
lifetime, and concurrent ownership as well as `automatic`. Keep clocked stimulus
on its reviewed interface and sampling convention. See
[SV-PIT-120](sv-common-pitfalls.md#sv-pit-120) and
[StephenH's task-output explanation][ref-stephenh-s-task-output-explanation].

When a DV call must collect diagnostics, sample coverage, or update owned state,
execute it before aggregating its return value into a short-circuit expression.
A prior definite failure can otherwise prevent later required calls. Preserve
intentional guards and do not generalize a definite-false rule to an unknown
logical operand. Also separate ordered effects from expressions that read the
affected state instead of assuming argument-list layout establishes an execution
order. See [SV-PIT-133](sv-common-pitfalls.md#sv-pit-133),
[Steven Sharp's short-circuit explanation](https://www.accellera.org/images/eda/sv-bc/11114.html),
and [Arturo Salz's historical side-effect example](https://www.accellera.org/images/eda/sv-ec/0663.html).
Automatic lifetime does not make these shared effects pure or synchronized.

**Example, explicit independent local storage and reference intent.** Place this
task in a DV module/package; concurrent callers sharing `count` still require
external synchronization.

**Counterexample.**

```systemverilog
task automatic accumulate(ref int unsigned count, amount);
  int unsigned increment;
  increment = amount;
  count += increment;
endtask : accumulate
```

**Why this is incorrect:** The omitted direction on amount inherits ref, exposing a caller variable where a
sampled input argument was intended.

**Example.**

```systemverilog
task automatic accumulate(ref int unsigned count, input int unsigned amount);
  int unsigned increment;
  increment = amount;
  count += increment;
endtask : accumulate
```

**Why this is correct:** The corrected declaration writes ref and input explicitly and uses automatic local state.
Synchronization of a shared referenced count remains the caller's obligation.

**Technical basis.** [Google, lifetime and argument directions](https://google.github.io/styleguide/verilogguide.html)
and lowRISC DV, function declarations.
Requiring every direction is this collection's uniform policy.

---

<a id="sv-ver-026"></a>

### SV-VER-026: Validate plusargs against a configuration contract

**Rule, MUST.** Every project plusarg needs a name, format, domain,
required/default status, duplicate policy, and error policy. The `+name=value`
form SHOULD be used, including Boolean enables. Check parsing/conversion in normal
control flow, validate before narrowing, and log the effective configuration under
the artifact access policy. Side-effecting configuration MUST NOT be inside
`assert` or have a meaningful status discarded with `void'(...)`.

**Rationale.** Optional absence and invalid presence are different. Native
conversion success alone does not guarantee strict whole-string validation or
exact-name matching.

**Evidence.** Absence, valid/domain-invalid values, forbidden negatives, malformed
text, empty values, relevant X/Z, and duplicates. When needed, the launcher must
validate the original arguments and pass a canonical configuration. Errors must
remain observable with assertions disabled; reproduction follows [SV-VER-009](#sv-ver-009).

**Example, strict validation in a Python launcher.** This fragment accepts only
an optional decimal `+seed=` argument, rejects duplicates/unknown arguments, applies
the documented default, validates range before conversion to a 32-bit destination,
and launches with one canonical value. It is an illustrative alternative to the
historical testbench's unqualified native reader.

**Counterexample.**

```python
import subprocess
import sys
seed_arguments = [arg for arg in sys.argv[1:] if arg.startswith("+seed=")]
argument = seed_arguments[-1] if seed_arguments else "+seed=1"
subprocess.run(["./build/Vtb_examples", argument], check=False)
```

**Why this is incorrect:** Unknown arguments are silently discarded, duplicate seeds choose the last value, values
are unvalidated, and a simulator failure is not propagated.

**Example.**

```python
import re
import subprocess
import sys
arguments = sys.argv[1:]
if len(arguments) > 1 or (arguments and re.fullmatch(r"\+seed=[0-9]{1,10}", arguments[0]) is None):
    raise SystemExit("Use at most one +seed=<decimal integer> argument")
seed = int(arguments[0].split("=", 1)[1]) if arguments else 1
if not 0 <= seed <= 0xFFFFFFFF:
    raise SystemExit("Seed is outside 0..4294967295")
print(f"Effective seed: {seed}", flush=True)
raise SystemExit(subprocess.run(["./build/Vtb_examples", f"+seed={seed}"], check=False).returncode)
```

**Why this is correct:** The corrected launcher rejects unknown/duplicate/malformed/out-of-range input, logs the
effective seed, and preserves the simulator exit status.

**Technical basis.** [Google, plusarg assignment and void casts](https://google.github.io/styleguide/verilogguide.html)
and lowRISC DV, code within assertions.
Domain, duplicates, and whole-string validation are project obligations.

---

<a id="sv-ver-027"></a>

### SV-VER-027: Own random streams and preserve their replay contract

**Applicability:** Randomized DV; additional UVM seeding conventions apply only to
the selected UVM profile.

**Rule, MUST.** A randomized campaign must identify which object or process owns
each stimulus stream and how that stream receives its seed. Incidental reseeding
inside a transaction loop MUST NOT restart the stream. Deliberate replay or stream
reset is permitted only when it is part of the test's declared purpose. New reusable
DV SHOULD use the qualified object/process randomization model; legacy `$random`
and `$dist_*` calls require an explicit compatibility exception. `$srandom` MUST
NOT be assumed to be a standard system task.

Record seed assignment together with the reproduction inputs in
[SV-VER-009](#sv-ver-009). Object construction, process creation, random calls, tool
versions, and solver behavior can affect replay. A frozen seed does not guarantee
an identical transaction sequence across changed code or different simulators.
Use the qualified UVM hierarchy-based seeding policy where adopted; assigning the
same root seed independently to every object can create correlated streams.

**Rationale.** A loop can report many successful randomizations while repeatedly
restarting the same sequence. This weakens stimulus diversity without producing a
randomization failure.

**Evidence.** Frozen-profile replay, reviewed stream ownership, explicit seed logs,
and coverage of the intended stimulus space. Check for accidental stream restarts;
do not require every successive random value to differ.

**Context.** advance one explicitly seeded item stream. `item` is a constructed
randomizable object with fixed constraints and no competing caller. `stimulus_seed`
is a validated, recorded per-stream seed. `driver.send` consumes or snapshots the
value before returning and does not change the object's random state. This is an
illustrative DV fragment, not a claim of executed statistical qualification.

**Counterexample.**

```systemverilog
repeat (32) begin
  item.srandom(stimulus_seed);
  if (!item.randomize()) $fatal(1, "Transaction randomization failed");
  driver.send(item);
end
```

**Why this is incorrect:** Every iteration restores the same object RNG state. With
the same constraints and frozen solver profile, the loop restarts the sequence
instead of advancing it.

**Example.**

```systemverilog
item.srandom(stimulus_seed);
repeat (32) begin
  if (!item.randomize()) $fatal(1, "Transaction randomization failed");
  driver.send(item);
end
```

**Why this is correct:** The stream is initialized once and successive successful
calls advance it. Repeated values remain legal outcomes; coverage and independent
stimulus-invariant checks determine whether the campaign exercised its goals.

**Technical basis:** lowRISC DV, forbidden system functions,
[Google, forbidden system functions](https://google.github.io/styleguide/verilogguide.html#forbidden-system-functions),
and [Accellera committee discussion of thread RNG changes](https://www.accellera.org/images/eda/sv-ec/8489.html).
The stream-ownership and replay requirements are this guide's policy.

---

<a id="sv-ver-028"></a>

### SV-VER-028: Give register models access and prediction contracts

**Applicability:** DV using UVM RAL or an equivalent register model.

**Rule, MUST.** Register-model users must distinguish desired state, mirrored
state, and observed DUT state. Declare the access path, access-policy side effects,
prediction owner, reset synchronization, and handling of external writers. A local
model update or model reset MUST NOT be reported as a DUT access or DUT reset.
Frontdoor verification is required for claims about bus decoding and access control;
backdoor setup alone does not exercise those mechanisms.

Operations sharing desired/mirrored state must have an ownership and serialization
policy. A compound `set()`/`update()` sequence is not made atomic merely because
individual register accesses use an internal semaphore. Prefer a direct
`write(status, value, UVM_FRONTDOOR)` for a single write with an explicit value.
Where the compound operation is required, all competing users must honor the same
lock or owner. Define cancellation and recovery before terminating a process that
may own a register operation or lock. Every required access status must be checked.

For reset during an active access, define who owns abort notification, who
unwinds or cancels each sequence/driver operation, and when model state becomes
usable again. Reacquiring a lock after reset is part of recovery qualification.
A model reset, raw process termination, and a framework cancellation API are
different operations; use the pinned implementation's contract and verify the
actual path. The [reported UVM reset case][ref-reported-uvm-reset-case]
motivates this check without establishing a defect in every UVM release. See
[SV-PIT-149](sv-common-pitfalls.md#sv-pit-149).

**Rationale.** Another thread can replace a desired value before it reaches the DUT.
A mirror can also agree with the test's own request while the DUT behaves wrongly.
Automatic and monitor-based prediction must be selected deliberately; multiple
masters and autonomous hardware updates need the corresponding observation model.

**Evidence.** Concurrent accesses, writes from other masters, reset with a pending
access, error status propagation, and applicable volatile/W1C/read-side-effect
tests. Check actual frontdoor observations separately from mirror bookkeeping.

**Context.** serialize a compound desired-state update. These are class-member
fragments for a nonvolatile ordinary RW register. The integration contract requires
a setup sample between choosing a desired value and applying it. `control_reg`,
`csr_vif`, and its monitor clocking block are already configured. Every caller uses
this wrapper and the same lock; there are no autonomous writers in this example.
The selected predictor keeps the mirror valid. Calls are not killed while active;
the test has an independent access watchdog and controlled recovery policy.

**Counterexample.**

```systemverilog
task automatic apply_control(input uvm_reg_data_t value);
  uvm_status_e status;
  control_reg.set(value);
  @(csr_vif.mon_cb);
  control_reg.update(status, UVM_FRONTDOOR);
  if (status != UVM_IS_OK) $fatal(1, "Control-register update failed");
endtask : apply_control
```

**Why this is incorrect:** A second caller can replace the shared desired value
during the wait. The first caller can then complete an update of the second
caller's value, despite requesting a different value.

**Example.**

```systemverilog
semaphore control_access_lock = new(1);
task automatic apply_control(input uvm_reg_data_t value);
  uvm_status_e status;
  control_access_lock.get(1);
  control_reg.set(value);
  @(csr_vif.mon_cb);
  control_reg.update(status, UVM_FRONTDOOR);
  control_access_lock.put(1);
  if (status != UVM_IS_OK) $fatal(1, "Control-register update failed");
endtask : apply_control
```

**Why this is correct:** The same owner protects selection through completion and
releases the wrapper lock before reporting a completed access error. This does
not establish hardware read-modify-write atomicity or protect users bypassing the
wrapper. In a UVM implementation, route failures through the qualified fatal
reporting policy; the fragment uses `$fatal` to make termination explicit.

**Technical basis:** lowRISC DV, RAL usage,
[Accellera UVM 1.2 User's Guide, §§5.2–5.3 and register-model
integration][ref-accellera-uvm-1-2-user-s-guide-5-2-5-3-and-register],
and [Doulos Easier UVM, Register Layer][ref-doulos-easier-uvm-register-layer].
These historical methodology references do not replace qualification of the
project's pinned UVM implementation.

---

<a id="sv-ver-029"></a>

### SV-VER-029: Qualify physical-time resolution and conversion

**Applicability:** Timed DV, behavioral timing models, and simulation infrastructure.

**Rule, MUST.** A scope that introduces physical delays MUST declare its time unit
and precision, or inherit an equivalently explicit and qualified simulation profile.
The effective precision MUST represent the smallest required interval within the
contract's error budget. An explicit `ns` or `ps` literal does not override that
precision. Fractional values MUST retain a suitable representation: a `time` value
is integral in the local time unit, even when `timeprecision` is finer. Use a
`realtime` value or an explicitly scaled integer tick count when fractions matter.

Clock, timeout, and jitter generators MUST reject unintended zero/negative intervals
and check rounding at their supported bounds. A finer global resolution does not
repair a value already rounded in its defining scope or converted to an integer.
Cycle-count contracts remain separate from physical-time contracts under clock
gating, frequency changes, and stopped clocks; see
[SV-RTL-051](sv-code-standard.md#sv-rtl-051).

**Rationale.** A testbench can exercise the wrong frequency or merge distinct events
while all names and unit suffixes look correct.

**Evidence.** Record the effective units/precision and measure emitted intervals in
the selected simulator, including fractional periods and the smallest nonzero
interval. Check the measurement path too: `$time` has integral local-unit resolution;
`$realtime` and explicit conversion are appropriate when fractions are significant.
Do not use a small arbitrary delay to repair the scheduling race covered by
[SV-VER-010](#sv-ver-010).

**Examples.** Each complete DV module is an independent alternative. The contract
requires four half-periods of 3.25 ns, for 13 ns elapsed, and no other process drives
`clk`. The bounded generator makes the time error observable without an infinite
zero-delay loop. It is not an RTL clock-generation implementation.

**Counterexample.**

```systemverilog
module timing_resolution_demo;
  timeunit 1ns;
  timeprecision 1ns;
  localparam realtime HalfPeriodNs = 3.25ns;
  bit clk = 1'b0;

  initial begin
    repeat (4) begin
      #(HalfPeriodNs) clk = ~clk;
    end
    $display("ELAPSED_NS=%0.3f", $realtime);
    $finish;
  end
endmodule : timing_resolution_demo
```

**Why this is incorrect:** The 1 ns precision rounds the requested 3.25 ns interval
to 3 ns. The four intervals total 12 ns rather than the contracted 13 ns.

**Example.**

```systemverilog
module timing_resolution_demo;
  timeunit 1ns;
  timeprecision 10ps;
  localparam realtime HalfPeriodNs = 3.25ns;
  bit clk = 1'b0;

  initial begin
    repeat (4) begin
      #(HalfPeriodNs) clk = ~clk;
    end
    $display("ELAPSED_NS=%0.3f", $realtime);
    $finish;
  end
endmodule : timing_resolution_demo
```

**Why this is correct:** The chosen precision can represent the required interval,
and the `realtime` parameter preserves its fractional local-unit value. Qualification
must still measure the generated waveform in the actual simulator profile.

**Technical basis:** IEEE 1800 time-scope and time-literal semantics; the directly
reviewed primary explanations are Dave Rich's
[clock-period/precision explanation](https://verificationacademy.com/forums/t/generate-a-clock-of-of-exact-200mhz/30574)
and [integral `time` conversion explanation][ref-integral-time-conversion-explanation].
The [Google delay guidance](https://google.github.io/styleguide/verilogguide.html#delays-and-time-units)
supports explicit units. This guide additionally requires qualification of precision;
it does not adopt CORE-V-VERIF's blanket prohibition on local time declarations.

---

<a id="sv-ver-030"></a>

### SV-VER-030: Qualify foreign-model boundaries and state conversion

**Applicability:** DPI-C/VPI and other foreign-language reference-model integration.

**Rule, MUST.** A foreign-model boundary MUST define width, signedness, two-state or
four-state representation, array layout, byte order, argument direction, return/status
meaning, ownership, and lifetime. Compile against the selected simulator's generated
DPI declarations and compatible `svdpi.h`; do not independently guess C prototypes or
reinterpret simulator-owned array storage. Retained handles and buffers need an explicit
ownership and release contract. A reference model's algorithm and this adapter are
separate verification objects.

An adapter MUST reject inadmissible X/Z values **before** converting them to two-state
arguments, or preserve them with a qualified four-state representation and documented
model behavior. Imports marked `pure` MUST satisfy the language's side-effect and
dependency restrictions; callbacks, simulation scope, time-consuming tasks, shared
host state, and concurrent calls require their appropriate import/calling convention
and synchronization contract. Prefer explicit arguments over hidden hierarchical reads.

For callback-driven or mixed-language adapters, qualify the scheduling boundary
on each supported simulator/backend combination as well as the data representation.
Where used, exercise reentrant callbacks, force/release updates, and termination
from a callback; record the required visibility and cleanup behavior. A historical
backend symptom does not establish a current defect or justify an unconditional
workaround. The cocotb maintainer discussion of callback reentrancy
illustrates why source analysis, a minimal reproducer, and versioned qualification
must accompany claims about SV/VHDL procedural-interface behavior. Keep this
adapter evidence distinct from RTL correctness under SV-VER-021.

**Rationale.** A correct C algorithm can agree with a broken DUT after the adapter
silently removes unknown bits, changes widths, or reads stale shared host state.

**Evidence.** Cross-boundary known-answer tests, width/sign extremes, unknown-input
rejection in a four-state simulator, repeated and concurrent calls as applicable,
and an identified generated-header/host-compiler/runtime build. Two-state simulation
alone cannot establish the unknown-input check. Dynamic host-memory analysis belongs
to the host-code campaign and does not prove the RTL.

**Examples.** These package/module-body alternatives wrap an externally supplied
stateless C population-count function. Its contract accepts one known 32-bit word and
returns a value from 0 through 32. `c_dpi_popcount` is a required implementation
dependency, not supplied by this fragment. The checked wrapper is called after a
monitor has sampled the accepted payload; sampling is governed by SV-VER-010.

**Counterexample.**

```systemverilog
typedef bit [31:0] dpi_word_t;
import "DPI-C" pure function int unsigned c_dpi_popcount(input dpi_word_t word);

function automatic int unsigned checked_popcount(input logic [31:0] payload);
  return c_dpi_popcount(dpi_word_t'(payload));
endfunction : checked_popcount
```

**Why this is incorrect:** The cast discards X/Z information before the model sees
the input. A numeric result can therefore hide an inadmissible unknown DUT payload.

**Example.**

```systemverilog
typedef bit [31:0] dpi_word_t;
import "DPI-C" pure function int unsigned c_dpi_popcount(input dpi_word_t word);

function automatic int unsigned checked_popcount(input logic [31:0] payload);
  int unsigned result;
  if ($isunknown(payload)) begin
    $fatal(1, "Unknown payload at the two-state DPI boundary");
  end
  result = c_dpi_popcount(dpi_word_t'(payload));
  if (result > 32) $fatal(1, "Foreign popcount result violates its range");
  return result;
endfunction : checked_popcount
```

**Why this is correct:** The wrapper checks the four-state input before conversion
and validates the foreign result's declared range. This does not by itself establish
the C implementation, ABI, thread safety, or reference-model independence.

**Technical basis:** lowRISC DPI and C connections
and [Verilator's primary DPI documentation][ref-verilator-s-primary-dpi-documentation].
Generated headers, signal access, scope, and header isolation must be qualified for
the actual simulator version. The explicit X/Z adapter obligation is this guide's
application of its state-domain policy, not a claim that Verilator executes four-state
unknown propagation.

---

<a id="sv-ver-031"></a>

### SV-VER-031: Preserve inherited verification-phase obligations

**Applicability:** Class-based DV with inherited lifecycle methods; UVM phase
details apply only when UVM is selected.

**Rule, MUST.** An overridden phase or lifecycle method must preserve its
documented base obligations or record an intentional replacement with equivalent
reviewed behavior. Install configuration and factory overrides before the
construction they affect. Required configuration lookups and interface handles
must be checked before use; only explicitly optional settings may use documented
defaults after a lookup miss.

The order of the base call is part of the contract. For a base `build_phase` that
creates consumers, the derived test must establish their configuration before
calling that base method. A blanket instruction to prepend `super.run_phase` is
unsafe when the base task never returns; the class must define intended concurrent
or replacement behavior. Include inherited connection, checking, shutdown, and
error-reporting work in the review.

**Rationale.** Omitting a base phase can remove a monitor or scoreboard while the
remaining stimulus still runs. A late factory override does not replace objects
already constructed.

**Evidence.** Required-component and connection inventory, effective configuration,
observed factory-selected types, and a negative case proving that the inherited
checker still detects a defect. A successful analysis-port write does not by
itself prove that a required subscriber is connected.

For an injected service, its effective implementation and supported capabilities
belong to this construction evidence. Check the binding before a scenario that
requires it begins; an optional no-op backend cannot discharge a required action.
See [SV-VER-012](#sv-ver-012).

**Context.** configure before a finite base build. This function overrides
`base_test.build_phase` in an existing derived UVM test. The base function creates
`env`, whose agent retrieves `cfg` during its own build; it also installs the
required monitor and scoreboard. `cfg` is a constructed, validated `agent_config`
handle. The example does not claim that arbitrary base phase tasks return.

**Counterexample.**

```systemverilog
function void build_phase(uvm_phase phase);
  uvm_config_db#(agent_config)::set(this, "env.agent", "cfg", cfg);
  // The inherited environment and its checkers are never constructed.
endfunction : build_phase
```

**Why this is incorrect:** The override silently discards the base function's
construction contract. Setting configuration alone does not create its consumers
or verification components.

**Example.**

```systemverilog
function void build_phase(uvm_phase phase);
  if (cfg == null) $fatal(1, "Required agent configuration is missing");
  uvm_config_db#(agent_config)::set(this, "env.agent", "cfg", cfg);
  super.build_phase(phase);
endfunction : build_phase
```

**Why this is correct:** The required configuration is established before the
finite base function creates its environment. Consumers must still check their
own lookup and non-null interface binding. The project's UVM fatal-reporting
policy may replace `$fatal` while preserving a failed test outcome.

**Technical basis:** [Google, phase methods][ref-google-phase-methods],
lowRISC DV, class definitions and factory,
and [Doulos Easier UVM, configuration and phasing guidance][ref-doulos-easier-uvm-register-layer].
Where these house styles differ, the selected project profile must state its
decision without weakening required initialization or checking.

---

### Complete example: a passive ready/valid protocol checker

The module below checks a synchronous channel whose producer holds `valid` and
payload until transfer. It does not check the correspondence between a pipeline's
input and output or conservation inside a block. Those guarantees need an
occupancy model, scoreboard, or additional properties. Reset cancels pending
offers by contract.

```systemverilog
module stream_protocol_sva #(
  parameter int unsigned PayloadWidth = 32
) (
  input logic                    clk_i,
  input logic                    rst_ni,
  input logic                    valid_i,
  input logic                    ready_i,
  input logic [PayloadWidth-1:0] payload_i
);
  initial begin : check_parameters
    if (PayloadWidth < 1) begin
      $fatal(1, "PayloadWidth must be positive");
    end
  end

  // This independent property is not disabled by an unknown reset.
  a_reset_known: assert property (
    @(posedge clk_i) !$isunknown(rst_ni)
  );

  a_control_known: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    !$isunknown({valid_i, ready_i})
  );

  a_payload_known_when_valid: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    valid_i |-> !$isunknown(payload_i)
  );

  a_valid_held_while_stalled: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    (valid_i && !ready_i) |=> valid_i
  );

  a_payload_held_while_stalled: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    (valid_i && !ready_i) |=> $stable(payload_i)
  );

  c_transfer: cover property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    valid_i && ready_i
  );

  c_stall_then_transfer: cover property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    (valid_i && !ready_i) ##1 (valid_i && ready_i)
  );
endmodule : stream_protocol_sva
```

The checker requires `ready` to be known during operation. A protocol that permits
an irrelevant `ready` value in particular states must use its explicit validity
condition. The reset-known assertion starts at the first clock edge, so the
environment must define reset before that edge. These checks observe clocked
samples; reset pulses or X/Z intervals entirely between edges need separate
monitoring. Unknown-value checks require an execution that preserves four-state
semantics. The project configuration must also validate `PayloadWidth > 0` before
relying on a simulation result.

At a formal block boundary, a producer's external obligation may be an input
assumption. Integration must establish that the actual producer satisfies that
obligation. Do not automatically convert every assertion in this module into an
assumption.

### Complete example: a fixed one-cycle delay

This checker applies to an element without backpressure: every sample with
`valid_i` must reappear exactly one cycle later, and reset removes pending validity.
Invalid payload need not be zero. An elastic pipeline can retain data for more
cycles; use its acceptance and delivery contract instead of this fixed `$past`
relationship.

```systemverilog
module one_cycle_delay_sva #(
  parameter int unsigned PayloadWidth = 32
) (
  input logic                    clk_i,
  input logic                    rst_ni,
  input logic                    valid_i,
  input logic [PayloadWidth-1:0] payload_i,
  input logic                    valid_o,
  input logic [PayloadWidth-1:0] payload_o
);
  logic history_valid_q;

  initial begin : check_parameters
    if (PayloadWidth < 1) begin
      $fatal(1, "PayloadWidth must be positive");
    end
  end

  // Verification state only; it does not drive the DUT.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      history_valid_q <= 1'b0;
    end else begin
      history_valid_q <= 1'b1;
    end
  end

  a_reset_known: assert property (
    @(posedge clk_i) !$isunknown(rst_ni)
  );

  a_valid_delay: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    history_valid_q |-> (valid_o == $past(valid_i))
  );

  a_payload_delay: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    (history_valid_q && valid_o) |-> (payload_o == $past(payload_i))
  );

  a_valid_known: assert property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    !$isunknown({valid_i, valid_o})
  );

  c_valid_after_history: cover property (
    @(posedge clk_i) disable iff (rst_ni !== 1'b1)
    history_valid_q && valid_o
  );
endmodule : one_cycle_delay_sva
```

This monitor assumes that the environment applied reset before operation. A formal
proof must state that assumption or model initial state consistently in another
way. The nonblocking update of `history_valid_q` enables historical comparison
only from the second operational sample. This checker does not establish that the
DUT clears `valid_o` during reset; that is an additional obligation under
[SV-VER-016](#sv-ver-016). Reset that can remain active without clock edges needs
verification that does not rely exclusively on `posedge clk_i` properties.

**Checker lint note.** This module uses asynchronous reset in its auxiliary state
and also observes reset in properties. The reviewed Verilator version reports
`SYNCASYNCNET` for that combination. The combination is deliberate in this passive
monitor: the history state must also record reset between samples. Any waiver must
be restricted to the diagnostic, signal, and module concerned. It does not waive
the DUT's reset analysis. Changing the monitor to synchronous reset merely to
remove the diagnostic would change its history behavior.

**Validation of these two examples.** In the recorded 4 December 2026 review,
these modules were extracted literally and passed syntax, type, and elaboration
checks with pyslang 12.2.0 without diagnostics. Verilator lint with assertions
enabled passed for the protocol checker and passed for the delay checker with the
specific `SYNCASYNCNET` waiver above. That review did not execute their temporal
behavior in simulation, prove them formally, or perform four-state analysis.

### Recommended gates by change type

| Change | Minimum evidence to select according to impact |
| --- | --- |
| Documentation or formatting without semantic change | Review, example integrity, and relevant style checks |
| Combinational logic or arithmetic | Elaboration, semantic lint, boundary cases, independent comparison, and formal analysis when appropriate |
| State, FIFO, arbitration, or ready/valid | The preceding checks plus temporal properties, backpressure, concurrency, reset in flight, and reconciliation of outstanding work |
| Parameter, type, or interface | Configuration matrix and affected consumers; updated contracts and monitors |
| Clock, reset, low power, or crossings | Relevant CDC/RDC analysis and constraints, functional verification, and implementation-profile STA |
| FPGA memory/DSP/SRL inference, controls, or I/O | Actual mapped resources/registers, reset/startup behavior, I/O budgets, and effective constraints under the [conditional gates](#fpga-gates) |
| Concurrent function/task or DV plusarg configuration | Lifetime and shared-object effects; valid/invalid configuration, defaults, duplicates, and assertion-independent error handling |
| Debug, CSR, or trace observation | Read side effects, permissions, coherence, and overflow; functional comparison with identical stimuli when noninterfering observation is claimed |
| Refactoring claimed to preserve behavior | Affected regression and equivalence with explicit assumptions and scope |

---

<a id="sv-ver-032"></a>

### SV-VER-032: Define assertion attempt ownership and match selection

**Applicability:** DV, FORMAL.

**Requirement, MUST.** State whether temporal assertion attempts may overlap,
which sampled transaction data each attempt owns, and which sequence matches
create obligations. Retain expected data in property-local variables or a
verified transaction-indexed reference structure. Do not let a later request
overwrite an earlier attempt's expected data.

A ranged antecedent can match at several endpoints within one attempt. Use
`first_match` only when the requirement selects the earliest matching endpoint;
retain all matches when each creates an obligation. It does not prevent new
attempts on later clocking events. Review variable flow through sequence
`or`, `and`, and `intersect`; parallel branches do not implicitly share one
mutable local accumulator. Keep response identity, uniqueness, and progress
checks separate from the selected match's effect.

A successful match does not consume an observed response across overlapping
attempts. Where each accepted request requires a distinct completion, establish
one-to-one ownership with an independent outstanding ledger or a qualified
identity mechanism, and retain a progress obligation for every unretired request.
`first_match` selects within an attempt; it does not reserve that response for
only one attempt. See [SV-PIT-146](sv-common-pitfalls.md#sv-pit-146) and
[Ben Cohen's overlapping-request explanation][ref-ben-cohen-s-overlapping-request-explanation].

Parameter substitution MUST preserve the intended set of sequence matches.
A zero consecutive-repetition count creates an empty sequence, not a sampled
Boolean true; concatenating an empty sequence with `##0` has no match. Review
zero and minimum counts explicitly, including the legality of an antecedent
or consequent after elaboration. Use a separate zero-case checker branch when
the specified bypass behavior requires it. Do not treat frontend acceptance or
a vacuous result as evidence that the zero case checks the intended event.
[Cohen and Cerny's degeneracy discussion](https://systemverilog.us/vf/Degeneracy_1800_2028.pdf)
reviews these distinctions and differing diagnostics. Its proposed future LRM
wording is not an adopted language-standard requirement.

A sequence's match duration MUST match the required observation interval.
An unbounded upper repetition limit permits finite matches, and `strong` requires
a nonempty match rather than persistent truth at every future sample. A required
invariant after an event needs a qualified `always` property or an explicitly
retained checker obligation. Test a violation after the earliest successful
sequence match. See [SV-PIT-163](sv-common-pitfalls.md#sv-pit-163).

Review the endpoint from which every concatenated delay is measured. Nonconsecutive
repetition `[=n]` permits trailing samples where its Boolean operand is false;
goto repetition `[->n]` ends at the counted occurrence. Those choices can change
the latency imposed by a following `##1`, even in a consequent. See
[SV-PIT-164](sv-common-pitfalls.md#sv-pit-164). Neither operator establishes
transaction ownership by itself.

For `condition throughout sequence`, each nonempty matched sequence defines the
observation window, including its ending sample. A plain Boolean sequence operand has a
one-sample match; it does not extend automatically for as long as that Boolean
stays high. If the requirement is simply that every sampled active level implies
a guard, check that implication on every relevant sample. If the ending sample
requires the guard to be false, do not simultaneously include that sample in a
window requiring it true. Define any exclusive ending boundary separately.
See [Cohen's 2019 discussion](https://verificationacademy.com/forums/t/throughout-construct-in-sva/36662)
and [his 2024 operator paper, section 3](https://systemverilog.us/vf/intersect_vs_others_v11_27_24.pdf).
This use of the paper is limited to the sequence extent and ending-sample
inclusion; it does not adopt unrelated examples or establish tool support.

**Rationale.** A checker can impose extra obligations or silently compare the
wrong request even when its edge and implication operator are correct.

**Evidence.** A written per-attempt contract; overlapping requests with distinct
data or tags; traces with several matching endpoints; and negative cases that
distinguish the intended selection from nearby incorrect properties. Qualify
local-variable and sequence-operator support in the selected frontend.

**Context.** first matching response for each accepted tag. Module-body
alternatives. A request captures a four-bit tag. Its first matching response in
the next four samples requires `processed` at the following sample. Multiple
different tags can be outstanding; tag reuse, response uniqueness, and the
four-cycle response deadline have independent checks. Reset cancels outstanding
work. All qualified signals are known. The response search does not itself
establish progress when no matching response occurs.

**Counterexample.**

```systemverilog
logic [3:0] latest_tag_q;
always_ff @(posedge clk_i) begin
  if (request_fire) latest_tag_q <= request_tag;
end
ap_first_response_processed: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
  (request_fire ##[1:4]
    (response_fire && response_tag == latest_tag_q)) |=> processed);
```

**Why this is incorrect:** A later request changes the shared tag while an
earlier attempt is still searching. Every matching endpoint also creates a
consequent, although this contract names only the first matching response.

**Example.**

```systemverilog
property p_first_response_processed;
  logic [3:0] captured_tag;
  @(posedge clk_i) disable iff (!rst_ni)
    first_match((request_fire, captured_tag = request_tag) ##[1:4]
      (response_fire && response_tag == captured_tag)) |=> processed;
endproperty
ap_first_response_processed: assert property (p_first_response_processed);
```

**Why this is correct:** Each attempt retains its sampled tag and explicitly
selects its first matching endpoint. This check supplements the separately
specified identity, duplicate-response, and deadline checks.

**Technical basis:** Dave Rich's explanation of
[overlapping attempts](https://verificationacademy.com/forums/t/assertion-to-check-valid-8-clks-rsp/38735/2),
Ben Cohen's explanation of
[`first_match`](https://verificationacademy.com/forums/t/how-to-use-first-match-in-assertion/35557/4),
and his [SVA-engine paper, especially local-variable flow](https://systemverilog.us/vf/understanding_assertions.pdf).
These authored explanations support the language distinctions; the ownership
policy is this guide's adaptation. They do not establish support in a specific
simulation or formal tool. See [SV-PIT-103](sv-common-pitfalls.md#sv-pit-103) and
[SV-PIT-104](sv-common-pitfalls.md#sv-pit-104).

---

<a id="sv-ver-033"></a>

### SV-VER-033: Give performance measurements an observable contract

**Applicability:** A block or system with a throughput, latency, service-rate or
resource-utilization requirement; simulation, emulation and measured hardware
results must remain separately identified.

**Rule, MUST.** A performance claim MUST identify the measured event, units,
start/stop boundary, clock or timebase, workload, configuration and external
service conditions. Count accepted or completed work at its specified boundary.
Distinguish elapsed cycles from active cycles, offered traffic from delivered
traffic, and per-request latency from aggregate throughput. Define startup,
drain, reset, cancellation, warm-up, partial-window and counter-overflow treatment.
Keep functional checking enabled during performance campaigns.

Compare the measurement with the requirement for that same profile. Preserve
sample counts, distributions and relevant contention cases; an observed average
or percentile does not establish a hard maximum. Quantify measurement overhead
when software markers or instrumentation can perturb the measured path. A change
to the clock, workload, interconnect model or software invalidates an unqualified
comparison. Diagnostic counters need their own event, enable, clear and readout
contract; a counter name alone does not establish its meaning.

**Rationale.** Correct outputs and a favorable metric can coexist with a missed
system service budget when the metric excludes blocked time or measures a
different boundary.

**Evidence.** A reproducible workload and measurement profile; a monitor checked
against hand-countable traces; retained raw counts and validity status; and cases
with stalls, initialization, reset, incomplete windows and the relevant long-delay
conditions. See [SV-PIT-115](sv-common-pitfalls.md#sv-pit-115). Physical frequency,
STA, power and real software scheduling require their corresponding evidence.

**Context.** qualify a fixed throughput record. These complete DV-only modules
gate an independently collected measurement. Profile `1` identifies a documented
clock, configuration, workload and consumer-service pattern. That profile requires
at least four accepted output beats in an eight-edge window and permits at most
one beat per edge. All eight edges, including stalls, belong to the denominator.
`complete_i` identifies a complete, uncancelled record; `overflow_i` identifies
counter overflow. The harness supplies the actual profile ID, and separately
establishes that the monitor and traffic match it. This gate does not manufacture
those facts, run the DUT or establish an unbounded performance guarantee.

**Counterexample.**

```systemverilog
`default_nettype none
module performance_record_gate (
  input  logic       functional_pass_i,
  input  logic       complete_i,
  input  logic       overflow_i,
  input  logic [3:0] profile_id_i,
  input  logic [3:0] elapsed_cycles_i,
  input  logic [3:0] completed_beats_i,
  output logic       evidence_valid_o,
  output logic       requirement_met_o
);
  assign evidence_valid_o = functional_pass_i;
  assign requirement_met_o = evidence_valid_o && completed_beats_i >= 4'd4;
endmodule : performance_record_gate
`default_nettype wire
```

**Why this is incorrect:** Four beats in an incomplete, overflowed, differently
configured or arbitrarily long measurement can pass. Functional correctness alone
does not qualify the performance record.

**Example.**

```systemverilog
`default_nettype none
module performance_record_gate (
  input  logic       functional_pass_i,
  input  logic       complete_i,
  input  logic       overflow_i,
  input  logic [3:0] profile_id_i,
  input  logic [3:0] elapsed_cycles_i,
  input  logic [3:0] completed_beats_i,
  output logic       evidence_valid_o,
  output logic       requirement_met_o
);
  assign evidence_valid_o =
      !$isunknown({functional_pass_i, complete_i, overflow_i, profile_id_i,
                   elapsed_cycles_i, completed_beats_i}) &&
      functional_pass_i && complete_i && !overflow_i &&
      profile_id_i == 4'd1 && elapsed_cycles_i == 4'd8 &&
      completed_beats_i <= elapsed_cycles_i;
  assign requirement_met_o = evidence_valid_o && completed_beats_i >= 4'd4;
endmodule : performance_record_gate
`default_nettype wire
```

**Why this is correct:** The threshold is applied only to a complete, representable
record of the required profile and observation interval. A valid record can still
fail its performance threshold. Unknown rejection requires a four-state execution;
a two-state run cannot demonstrate it.

**Technical basis:** Sasselli, Tukel and Guthrie's Qualcomm-affiliated
[DVCon Europe 2021 performance study][ref-dvcon-europe-2021-performance-study]
uses RTL measurements to test architectural bottlenecks and discusses marker
overhead and traffic-delay sensitivity. NVIDIA's
[NVDLA integration manual, Performance Model](https://nvdla.org/hw/v2/integration_guide.html#performance-model)
states limits of its idealized estimate, while its
[programming guide, Performance debug](https://nvdla.org/hw/v1/ias/programming_guide.html#performance-debug)
describes selected stall/latency counters. The contract and original examples
above are this guide's synthesis, not a company-wide coding mandate.

---

<a id="hardware-security"></a>

## Hardware security requirements

Security requirements are conditional on the assets, exposure, and threat model of
the product. A public LED controller and a production debug interface that can
read keys need different assessments. The rules below define reviewable
requirements; their CWE references classify relevant weaknesses rather than
certifying a design. Recurring failure mechanisms and historical CVE case studies
are maintained in [sv-common-pitfalls.md](sv-common-pitfalls.md#cwe-cve).

The SystemVerilog examples are scoped checker or implementation fragments. Inputs
such as authorization decisions must themselves be trustworthy under the stated
threat model. A property does not establish the correctness of a predicate simply
because that predicate is named `authorized`.

---

<a id="sv-sec-001"></a>

### SV-SEC-001: Define assets, trust boundaries, and the attacker

**Requirement:** A block that handles protected assets MUST identify those assets,
authorized agents and operations, trust boundaries, lifecycle states, attacker
capabilities, and exclusions. Logical malicious requests, compromised privileged
software, debug access, and physical attacks MUST be distinguished. The review
SHOULD include an asset-by-agent-by-operation matrix.

**Example, an original project threat-model record (YAML).** This example makes
physical fault injection a separate, unresolved decision rather than silently
assuming it away.

**Counterexample.**

```yaml
asset: device_key
attacker: none
trust_boundaries: []
reason: "The block is internal to the chip."
security_review: complete
```

**Why this is incorrect:** Internal placement is used to erase host, DMA, debug, and lifecycle trust boundaries
without analyzing their capabilities.

**Example.**

```yaml
asset: device_key
operations:
  crypto_engine: [use]
  host_cpu: []
  authenticated_provisioner: [write_once]
trust_boundaries: [host_bus_to_key_store, debug_to_key_store]
lifecycle: production
attacker:
  controls: [host_bus_requests, request_timing]
  cannot_control: [fused_lifecycle_state]
physical_fault_injection: not_assessed
approval: REQUIRED
```

**Why this is correct:** The corrected threat record names the asset, permitted operations, boundaries, lifecycle,
and assessed/excluded attacker capabilities.

**Basis and evidence:** A reviewed threat model and derived requirements. See the
[OpenTitan secure hardware implementation guidelines][ref-opentitan-secure-hardware-implementation-guidelines].

---

<a id="sv-sec-002"></a>

### SV-SEC-002: Make authorization complete and deny by default

**Requirement:** Protected read, write, execute, observe, and reconfiguration
operations MUST have explicit authorization rules, including DMA, indirect paths,
and debug aliases. Authentication and authorization MUST have distinct owners and
contracts. Unrecognized identities, operations, and states MUST deny access.

**Example, a complete permission decision.** The enum definitions and trusted
identity decoder are outside this fragment. The caller gates the actual effect
with `allow`; an error response alone is insufficient.

**Counterexample.**

```systemverilog
always_comb begin
  allow = 1'b1;
  case (requester_i)
    HostCpu: allow = public_region_i && read_op_i;
    Crypto:  allow = key_region_i && key_use_op_i;
    default: begin end
  endcase
end
```

**Why this is incorrect:** Unknown identities inherit allow=1, and invalid identity/policy state is not rejected.

**Example.**

```systemverilog
always_comb begin
  allow = 1'b0;
  if (identity_valid_i && policy_valid_i) begin
    case (requester_i)
      HostCpu: allow = public_region_i && read_op_i;
      Crypto:  allow = key_region_i && key_use_op_i;
      default: allow = 1'b0;
    endcase
  end
end
```

**Why this is correct:** The corrected decision starts denied, requires valid identity and policy, and grants only
the enumerated operations.

**Basis and evidence:** Permission-matrix tests, deny-path coverage, and observation
of protected effects; [CWE-1262](https://cwe.mitre.org/data/definitions/1262.html).

---

<a id="sv-sec-003"></a>

### SV-SEC-003: Establish a secure reset and initialization state

**Requirement:** Permission, enable, lock, and security-valid controls MUST be known
and safe before the associated asset is accessible. POR, warm reset, and domain
reset behavior MUST be specified. Security MUST NOT depend on software closing an
initially open access window after reset.

**Example, keep access disabled until policy initialization completes.** The
policy loader must be authenticated separately. Reset deassertion follows the
domain's qualified reset strategy.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) policy_valid_q <= 1'b1;
  else if (firmware_lock_i) policy_valid_q <= 1'b0;
end
assign protected_access_en = policy_valid_q;
```

**Why this is incorrect:** The asset is accessible from reset until software closes the window, before a trusted
policy has been initialized.

**Example.**

```systemverilog
always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin
    policy_valid_q <= 1'b0;
  end else if (policy_load_authorized_i && policy_load_done_i) begin
    policy_valid_q <= 1'b1;
  end
end
assign protected_access_en = policy_valid_q && transaction_authorized;
```

**Why this is correct:** The corrected state starts invalid and enables protected access only after authorized
policy completion and transaction authorization.

**Basis and evidence:** Reset/startup tests, arbitrary-initial-state analysis where
applicable, and independent known-value checks;
[CWE-1271](https://cwe.mitre.org/data/definitions/1271.html).

---

<a id="sv-sec-004"></a>

### SV-SEC-004: Authorize before the protected effect

**Requirement:** Authorization MUST precede a confidential read, state update,
pointer advance, or other protected effect. The authorization decision MUST belong
to the same transaction as the effect. A later error response MUST NOT be treated
as reversal of an already executed effect.

**Example, check authorization at commit.** `commit_authorized` is carried with
the committing transaction. This assertion is deliberately not disabled by POR:
a sampled commit during reset must also fail.

**Counterexample.**

```systemverilog
// The response is issued after the potentially protected write edge.
a_late_authorization_check: assert property (@(posedge clk_i)
  response_valid && response_error |-> !protected_write_commit);
```

**Why this is incorrect:** The property can pass because the commit pulse has already disappeared before the
denied response is observed.

**Example.**

```systemverilog
a_write_commit_authorized: assert property (@(posedge clk_i)
  protected_write_commit |-> (por_ni && commit_authorized));

// Add this check in a campaign that preserves four-state semantics.
a_commit_controls_known: assert property (@(posedge clk_i)
  !$isunknown({por_ni, protected_write_commit, commit_authorized}));
```

**Why this is correct:** The corrected property observes authorization from the committing transaction at the
protected commit sample, including a sampled commit during reset.

These sampled checks do not establish the absence of write pulses entirely
between clock edges. Evidence must cover the effect's actual implementation.

**Basis:** [CWE-1280](https://cwe.mitre.org/data/definitions/1280.html) and
[CWE-1264](https://cwe.mitre.org/data/definitions/1264.html).

---

<a id="sv-sec-005"></a>

### SV-SEC-005: Preserve security metadata with its transaction

**Requirement:** Identity, privilege, protection domain, authorization, integrity,
and error metadata needed downstream MUST remain associated with the payload
through buffering, arbitration, stalls, and replay. A packed type improves
structural consistency; temporal association still requires verification.

A protocol bridge MUST preserve the declared security meaning of each identity,
privilege, and operation attribute. Repacking or truncating bits MUST NOT promote
an untrusted request or alias distinct protection domains. Unsupported source
encodings MUST follow an explicit deny/error policy. The review MUST include a
full-field mapping table and tests for each allowed translation and rejected
encoding; equal field width does not establish equal security semantics.

A metadata bit whose meaning is provenance or authority MUST follow the accepted operation's semantic transition,
not merely accompany an unchanged byte pattern. Define which operations may create, copy, clear, or preserve it.
In capability-tagged storage, every overlapping ordinary store clears the affected granule's tag, while a
permitted full capability store copies a trusted source tag atomically with its value; a same-value store is still
an operation with a tag effect. All writers and address aliases must reach that policy. [CHERI ISAv8 section
3.5.2][ref-cheri-isav8-section-3-5-2] provides an original architecture example.
[SV-PIT-172](sv-common-pitfalls.md#sv-pit-172) isolates this semantic invalidation obligation with a toy granule,
not a CHERI implementation.

**Example, one registered transaction bundle.** This is one pipeline storage
element; its surrounding ready/valid logic must preserve the bundle while stalled.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (request_fire) request_q <= request_i;
  // This overwrites metadata even while the stored payload is stalled.
  request_q.write_authorized <= request_i.write_authorized;
end
```

**Why this is incorrect:** The authorization field can advance to a new request while the stored payload still
belongs to an earlier transaction.

**Example.**

```systemverilog
typedef struct packed {
  logic [31:0] data;
  logic [3:0]  requester_id;
  logic [1:0]  protection_domain;
  logic        write_authorized;
  logic        integrity_error;
} secured_request_t;

secured_request_t request_q;
always_ff @(posedge clk_i) begin
  if (request_fire) request_q <= request_i;
end
```

**Why this is correct:** The corrected assignment captures the complete typed transaction on one acceptance event.

**Basis and evidence:** End-to-end metadata comparison, replay/stall tests, and
commit properties; [CWE-1264](https://cwe.mitre.org/data/definitions/1264.html).

Security-attribute translation is further described by
[CWE-1311](https://cwe.mitre.org/data/definitions/1311.html); use
[SV-ARC-008](sv-module-architecture.md#sv-arc-008) for the general semantic-adapter contract.

---

<a id="sv-sec-006"></a>

### SV-SEC-006: Check the entire address range without overflow

**Requirement:** Range protection MUST account for every accessed byte, address
overflow, truncation, alignment, zero length, inclusive/exclusive endpoints, and
overlapping-region priority. A start-address check alone is insufficient for a
multi-byte access. Any translation or widening must preserve the same policy.

For a multi-beat or multi-chunk engine, the checked address MUST describe the actual current effect,
including every increment, translation, and wrap. Checking a stale programmed descriptor address cannot
authorize a later effective address. Verify the correspondence between authorization state and the address
presented to memory for every admitted mode and boundary. For a DMA transfer split into chunks, compare the
address checked for each chunk with the address of its first and last memory effects.

**Example, a half-open region using extended arithmetic.** `AddrBits >= 1`;
`addr_i`, `size_bytes_i`, and `region_lo_i` have `AddrBits` bits, and
`region_hi_exclusive_i` has `AddrBits+1` bits. Alignment is checked separately.

**Counterexample.**

```systemverilog
assign range_allowed =
    (addr_i >= region_lo_i) &&
    ({1'b0, addr_i} < region_hi_exclusive_i);
```

**Why this is incorrect:** Only the first byte is checked; a nonzero transfer can extend past the upper bound or
beyond the address space.

**Example.**

```systemverilog
logic [AddrBits:0] access_start_ext;
logic [AddrBits:0] access_end_ext;
logic [AddrBits:0] address_space_end;

assign access_start_ext = {1'b0, addr_i};
assign access_end_ext = access_start_ext + {1'b0, size_bytes_i};
assign address_space_end = {1'b1, {AddrBits{1'b0}}};
assign range_allowed = (size_bytes_i != '0) &&
    (access_start_ext >= {1'b0, region_lo_i}) &&
    (access_end_ext <= region_hi_exclusive_i) &&
    (access_end_ext <= address_space_end);
```

**Why this is correct:** The corrected check rejects zero length and compares the extended exclusive endpoint
against both the region and address-space limits.

**Basis and evidence:** Boundary and overlap tests plus arithmetic checks.
[CWE-1260](https://cwe.mitre.org/data/definitions/1260.html) concerns overlapping
protected ranges; use it only when overlap is the actual weakness, not as a generic
classification for every address arithmetic error.

---

<a id="sv-sec-007"></a>

### SV-SEC-007: Specify CSR permissions and read side effects

**Requirement:** Each CSR field MUST document read/write permissions, reset value,
side effects, byte enables, reserved-bit behavior, and aliases. A denied write
MUST have no protected effect. A denied read MUST neither expose protected data nor
perform a protected side effect, except an explicitly specified audit action.
Pure observation and destructive read/pop operations MUST be separate contracts.
Concurrent legitimate events must be distinguished from the denied operation.

For a read with a side effect, define the architectural commit event that couples the returned snapshot to its
modification. Response backpressure must not make a later clear discard events absent from that snapshot; see
[SV-PIT-142](sv-common-pitfalls.md#sv-pit-142). Register-description access labels do not by themselves implement
those effects in externally owned storage. [OpenTitan reggen](https://opentitan.org/book/util/reggen/) delegates
the relevant behavior when `hwext` is used; verify the generated signals and the receiving RTL together. Its Type
RC discussion discourages clear-on-read for new interfaces, which is a source-specific design preference rather
than a claim that all existing RC interfaces are invalid.

**Example, separate an observational peek from an authorized pop.** The audit
event carries no secret payload, and `queue_head` is not released on a denied read.

**Counterexample.**

```systemverilog
assign peek_data_o = queue_head;
assign pop_fire = bus_req_valid_i && bus_req_ready_o && pop_address_selected;
assign denied_read_audit = pop_fire && !read_authorized;
```

**Why this is incorrect:** The protected value is exposed and the queue is popped before the authorization result
only records an audit event.

**Example.**

```systemverilog
assign peek_data_o = peek_authorized_i ? queue_head : '0;
assign pop_fire = bus_req_valid_i && bus_req_ready_o &&
    pop_address_selected && read_authorized;
assign denied_read_audit = bus_req_valid_i && bus_req_ready_o &&
    protected_read_selected && !read_authorized;

a_pop_has_permission: assert property (@(posedge clk_i)
  pop_fire |-> read_authorized);
```

**Why this is correct:** The corrected paths gate data exposure and destructive pop separately; a denied-read
audit does not substitute for preventing the protected effect.

**Basis and evidence:** Field-level access tests and side-effect checks;
[OpenTitan register generation](https://opentitan.org/book/util/reggen/index.html)
and [CWE-1262](https://cwe.mitre.org/data/definitions/1262.html).

---

<a id="sv-sec-008"></a>

### SV-SEC-008: Define lock persistence and authorized unlocking

**Requirement:** A protection lock MUST remain asserted until its explicitly
authorized unlock event. Unrelated domain reset, debug, scan, or partial restore
MUST NOT accidentally clear it. If reset is an authorized unlock, the asset MUST
remain inaccessible until policy is safely reestablished.

**Example, a sticky lock whose only unlock is POR.** The environment and power
architecture must justify POR as an authorized reset boundary.

**Counterexample.**

```systemverilog
// In this contract, warm reset is not an authorized unlock event.
always_ff @(posedge clk_i or negedge warm_rst_ni) begin
  if (!warm_rst_ni) lock_q <= 1'b0;
  else             lock_q <= lock_q || lock_set_i;
end
```

**Why this is incorrect:** An unrelated warm reset clears a lock whose declared lifetime ends only at authorized POR.

**Example.**

```systemverilog
always_ff @(posedge clk_i or negedge por_ni) begin
  if (!por_ni) lock_q <= 1'b0;
  else        lock_q <= lock_q || lock_set_i;
end

a_lock_sticky: assert property (@(posedge clk_i)
  disable iff (!por_ni) lock_q |=> lock_q);
```

**Why this is correct:** The corrected implementation and persistence property use the specified POR boundary and
keep the lock monotonic during operation.

**Basis and evidence:** Reset-domain combinations and access checks while policy
reloads; [CWE-1231](https://cwe.mitre.org/data/definitions/1231.html) and
[CWE-1234](https://cwe.mitre.org/data/definitions/1234.html).

---

<a id="sv-sec-009"></a>

### SV-SEC-009: Authorize each debug capability by lifecycle

**Requirement:** Manufacturing, development, production, maintenance, and retired
states MUST define permitted debug capabilities. Halt/resume, step, state change,
reset, memory read/write, and trace access MUST each be covered. Access MUST require
all applicable lifecycle, authentication, session, and capability conditions;
invalid states deny access. A public magic constant is not authentication.
Partial reset, retained authorization, session revocation, and old trace data MUST
have explicit policies.

If key use spans lifecycle, debug, or recovery configurations, the security
architecture MUST specify which configurations may share a key domain and which
require separation. A configuration that relaxes a production defense MUST NOT
silently inherit the production derivation context. Required domain separation
MUST bind authoritative, validated mode and relevant bypass state, together with
purpose, into an unambiguous KDF input. A requester-supplied mode label is not
proof of the active hardware state. The derivation controller MUST capture and
preserve this context with the accepted operation and define revocation or
clearing of earlier keys when modes change. These duties complement access
control and zeroization. See [SV-PIT-159](sv-common-pitfalls.md#sv-pit-159),
[OpenTitan's identity binding](https://opentitan.org/book/doc/security/specs/identities_and_root_keys/),
and Recommendation 4.4 of its
[hardware guidance](https://opentitan.org/book/doc/security/implementation_guidelines/hardware/index.html).

**Example, capability-specific debug authorization.** The lifecycle decoder and
session authenticator are trusted inputs to this fragment and need their own
verification. A persistent root key can be legitimate; an unauthenticated magic
value cannot replace the session protocol.

**Counterexample.**

```systemverilog
assign debug_halt_allowed = lifecycle_debug_allowed_i || session_authenticated_i;
assign debug_mem_write_allowed = debug_halt_allowed;
assign debug_halt_fire = debug_halt_req_i && debug_halt_allowed;
assign debug_mem_write_fire = debug_write_req_i && debug_mem_write_allowed;
```

**Why this is incorrect:** An OR permits either condition to bypass the other, and permission to halt is
incorrectly reused as permission to write memory.

**Example.**

```systemverilog
assign debug_halt_allowed = lifecycle_valid_i && lifecycle_debug_allowed_i &&
    session_authenticated_i && session_live_i && capability_halt_i;
assign debug_mem_write_allowed = lifecycle_valid_i &&
    lifecycle_debug_allowed_i && session_authenticated_i && session_live_i &&
    capability_mem_write_i && target_write_allowed_i;
assign debug_halt_fire = debug_halt_req_i && debug_halt_allowed;
assign debug_mem_write_fire = debug_write_req_i && debug_mem_write_allowed;
```

**Why this is correct:** The corrected decisions require all applicable conditions and evaluate halt and
memory-write capabilities separately.

**Basis and evidence:** Capability/lifecycle matrices and revocation tests;
[CWE-1191](https://cwe.mitre.org/data/definitions/1191.html),
[CWE-1244](https://cwe.mitre.org/data/definitions/1244.html),
[OpenTitan lifecycle](https://opentitan.org/book/doc/security/specs/device_life_cycle/),
[RISC-V debug interfaces](https://opentitan.org/book/hw/ip/rv_dm/doc/interfaces.html),
and [SoC debug control](https://opentitan.org/book/hw/ip/soc_dbg_ctrl/).

---

<a id="sv-sec-010"></a>

### SV-SEC-010: Include DFT and test paths in the security boundary

**Requirement:** Scan, MBIST, test overrides, macro test pins, and production test
access MUST obey an asset-appropriate lifecycle policy. Review MUST include the
post-insertion netlist and relevant macros; functional RTL alone cannot establish
the security of inserted test logic.

**Example, a post-DFT review job specification (YAML).** This is a project job
contract, not syntax for a particular DFT tool. The selected implementation tool
must supply the connectivity and access analysis identified here.

**Counterexample.**

```yaml
job: production_dft_access_review
inputs:
  netlist: rtl/top.sv
excluded_paths: [scan, mbist, test_override, macro_test_pins]
conclusion: post_scan_security_verified
```

**Why this is incorrect:** The review excludes the inserted test paths and uses functional RTL while claiming a
result about the post-scan implementation.

**Example.**

```yaml
job: production_dft_access_review
inputs:
  netlist: build/post_scan.v
  lifecycle_constraints: constraints/production_test.tcl
  protected_elements: security/protected_state.yaml
checks:
  - trace_scan_paths_to_protected_state
  - verify_test_override_authorization
  - inspect_macro_test_pin_tieoffs
result: NOT_RUN
reviewer: REQUIRED
```

**Why this is correct:** The corrected job takes the post-insertion netlist, production lifecycle constraints, and
protected-state inventory, with explicit test-path checks.

**Basis:** [CWE-1191](https://cwe.mitre.org/data/definitions/1191.html) and
[CWE-1234](https://cwe.mitre.org/data/definitions/1234.html).

---

<a id="sv-sec-011"></a>

### SV-SEC-011: Inventory every copy of a secret

**Requirement:** Secret disposal requirements MUST cover registers, pipelines,
queues, SRAM, temporary values, previous versions, and retained copies. Each copy
MUST have an owner and an agreed disposal mechanism: erasure, invalidation, or
cryptographic inaccessibility as justified by the threat model. Clearing one
architectural register does not establish disposal of all copies.

**Example, a secret-copy inventory (YAML).** Invalidating a valid bit is accepted
only if the stated access policy and threat model justify it.

**Counterexample.**

```yaml
secret: session_key
copies:
  - {location: key_store.key_q, disposal: overwrite}
excluded_without_review: [cipher.round_key_q, request_fifo]
all_copies_reviewed: true
```

**Why this is incorrect:** The inventory claims completeness while excluding derived and buffered copies that can
retain the secret.

**Example.**

```yaml
secret: session_key
copies:
  - {location: key_store.key_q, disposal: overwrite, completion: key_zero_ack}
  - {location: cipher.round_key_q, disposal: overwrite, completion: round_keys_zero_ack}
  - {location: request_fifo, disposal: invalidate_and_block_read,
     completion: fifo_invalid_ack, justification: REQUIRED_THREAT_MODEL_LINK}
all_copies_reviewed: false
```

**Why this is correct:** The corrected inventory covers those copies, assigns their disposal/completion
mechanisms, and leaves completeness unapproved until reviewed.

**Basis and evidence:** Inventory-to-implementation traceability and tests for old
copies; [CWE-1239](https://cwe.mitre.org/data/definitions/1239.html).

---

<a id="sv-sec-012"></a>

### SV-SEC-012: Give zeroization a complete temporal contract

**Requirement:** Zeroization MUST specify acceptance, deadline, completion,
interruption, and failure behavior. New ownership and debug access MUST remain
blocked until every required target has completed disposal. Reset, clock gating,
memory errors, and retained storage MUST be included. The mechanism may overwrite
storage or destroy an encryption key when that satisfies the threat model.

Zeroization completion MUST also exclude repopulation by an operation accepted before the wipe. Cancel,
drain-and-discard, or retain a disposal barrier against every relevant writer, and define same-edge wipe/write
priority. Storage disposal and external protocol termination may finish at different times; rearm or ownership
reuse must wait for the conditions its contract needs. A local zero value alone does not discharge late-result
obligations. See [SV-PIT-110](sv-common-pitfalls.md#sv-pit-110). [OpenTitan's key-manager wipe
entry][ref-opentitan-s-key-manager-wipe-entry] and [OTBN interface wipe
behavior][ref-otbn-interface-wipe-behavior] provide distinct concrete examples; their entropy overwrites and
interface exceptions are product-specific.

**Example, separate completion timing from completion contents.**
`WipeMaxCycles >= 1`; only one wipe is outstanding. POR aborts these properties
only if the product establishes that POR independently disposes of the secret or
keeps it inaccessible. Otherwise a monitor must retain the obligation across POR.

**Counterexample.**

```systemverilog
a_wipe_is_complete: assert property (@(posedge clk_i)
  disable iff (!por_ni)
  wipe_done_o |-> !key_valid_q);
```

**Why this is incorrect:** The assertion passes if done never occurs, and clearing validity alone does not check
the required erased contents or other targets.

**Example.**

```systemverilog
a_wipe_finishes: assert property (@(posedge clk_i)
  disable iff (!por_ni)
  wipe_fire_i |-> ##[1:WipeMaxCycles] wipe_done_o);
a_wipe_done_has_all_acks: assert property (@(posedge clk_i)
  disable iff (!por_ni)
  wipe_done_o |-> (key_zero_ack && round_keys_zero_ack && fifo_invalid_ack));
a_wipe_done_has_no_live_key: assert property (@(posedge clk_i)
  disable iff (!por_ni)
  wipe_done_o |-> (!key_valid_q && (key_q == '0)));
```

**Why this is correct:** The corrected set separately checks bounded completion, all required acknowledgments, and
the specified local key contents.

The deadline property alone says nothing about erased contents. The completion
checks alone do not require eventual completion. Physical remanence and analog
leakage require additional evidence.

**Basis:** [CWE-1272](https://cwe.mitre.org/data/definitions/1272.html) and
[CWE-1239](https://cwe.mitre.org/data/definitions/1239.html).

---

<a id="sv-sec-013"></a>

### SV-SEC-013: Define safe behavior for invalid security states

**Requirement:** Invalid encodings in a security-relevant FSM MUST lead to a
specified safe response, including access inhibition and an alarm when required.
The selected encoding and required invalid-state behavior MUST be checked after
synthesis and exercised under the stated fault model. An RTL `default` branch
alone does not prove that synthesis preserves an unreachable-state response.

**Example, explicit safe combinational defaults.** The sequential state register,
alarm persistence, and synthesis preservation policy are separate requirements.

**Counterexample.**

```systemverilog
always_comb begin
  state_d = state_q;
  access_en = 1'b0;
  state_alarm = 1'b0;
  case (state_q)
    Locked: if (unlock_authorized_i) state_d = Active;
    Active: access_en = 1'b1;
    default: begin
      state_d = Active;
      access_en = 1'b1;
    end
  endcase
end
```

**Why this is incorrect:** An invalid encoding opens access and moves the controller into its active state without
authorization.

**Example.**

```systemverilog
always_comb begin
  state_d = Locked;
  access_en = 1'b0;
  state_alarm = 1'b0;
  case (state_q)
    Locked: if (unlock_authorized_i) state_d = Active;
    Active: begin
      state_d = revoke_i ? Locked : Active;
      access_en = !revoke_i;
    end
    default: state_alarm = 1'b1;
  endcase
end
```

**Why this is correct:** The corrected defaults select the locked state, inhibit access, and raise an
invalid-state alarm; implementation preservation still requires the stated post-synthesis evidence.

**Basis:** [CWE-1245](https://cwe.mitre.org/data/definitions/1245.html) and
[OpenTitan security-countermeasure verification][ref-opentitan-security-countermeasure-verification].

---

<a id="sv-sec-014"></a>

### SV-SEC-014: Treat unknowns as verification evidence, not protection

**Requirement:** Security controls MUST have defined safe behavior. An X value,
`casex`, or synthesis don't-care MUST NOT be used as a security mechanism. Relevant
controls MUST be checked for known values, including startup and reset transitions,
using a method that preserves the necessary four-state semantics or explicitly
models arbitrary initial state.

**Example, independent control knownness and effect checks.** The first assertion
is not disabled by the unknown reset it is intended to detect.

**Counterexample.**

```systemverilog
a_security_controls_known: assert property (@(posedge clk_i)
  disable iff ($isunknown({por_ni, policy_valid_q, lock_q, write_commit}))
  !$isunknown({por_ni, policy_valid_q, lock_q, write_commit}));
```

**Why this is incorrect:** The property disables itself exactly when an unknown value should be reported.

**Example.**

```systemverilog
a_security_controls_known: assert property (@(posedge clk_i)
  !$isunknown({por_ni, policy_valid_q, lock_q, write_commit}));
a_write_requires_policy: assert property (@(posedge clk_i)
  write_commit |-> (por_ni && policy_valid_q && write_authorized));
```

**Why this is correct:** The corrected knownness assertion remains active for the relevant sample and checks the
protected effect separately.

**Basis and evidence:** Four-state tests and reset/initial-state review;
[CWE-1271](https://cwe.mitre.org/data/definitions/1271.html).

---

<a id="sv-sec-015"></a>

### SV-SEC-015: Cross security decisions atomically with their data

**Requirement:** CDC/RDC transfer of payload and security metadata MUST preserve
their transaction association. Independently synchronizing each bit of a bundle
is not an atomic-transfer mechanism. Revocation of in-flight transactions MUST have
an explicit policy. Digital formal abstraction does not establish physical
metastability performance.

**Example, use one qualified asynchronous transaction FIFO.**
`qualified_async_fifo` is a project primitive whose CDC, reset, and implementation
constraints have separate evidence; this instance is illustrative, not a supplied
implementation. Its item type includes authorization metadata.

**Counterexample.**

```systemverilog
secured_request_t request_sync1_q;
secured_request_t request_sync2_q;
always_ff @(posedge dst_clk_i) begin
  request_sync1_q <= request_i;
  request_sync2_q <= request_sync1_q;
end
```

**Why this is incorrect:** Two flops on each packed bit do not establish atomic transfer of a changing payload and
its authorization metadata across unrelated clocks.

**Example.**

```systemverilog
qualified_async_fifo #(
  .ItemType(secured_request_t),
  .Depth(4)
) u_request_cdc (
  .wr_clk_i(src_clk_i), .wr_rst_ni(src_rst_ni),
  .wr_valid_i(request_valid_i), .wr_ready_o(request_ready_o),
  .wr_data_i(request_i),
  .rd_clk_i(dst_clk_i), .rd_rst_ni(dst_rst_ni),
  .rd_valid_o(commit_valid), .rd_ready_i(commit_ready),
  .rd_data_o(commit_request)
);
```

**Why this is correct:** The corrected boundary uses one separately qualified asynchronous FIFO whose item
includes the complete security-relevant transaction.

**Basis and evidence:** CDC/RDC structural review, atomicity checks, constraints,
and revocation tests; [CWE-1264](https://cwe.mitre.org/data/definitions/1264.html).

---

<a id="sv-sec-016"></a>

### SV-SEC-016: Reestablish security across power and retention transitions

**Requirement:** The power architecture MUST state which permissions, secrets, and
valid bits survive each transition. Retained state MUST NOT authorize a newly
initialized peer under an obsolete context. Isolation, reset, policy reload, and
recovery sequencing MUST be consistent and verified for the selected power intent.

**Example, require both policy freshness and peer readiness.** Epoch comparison
is meaningful only with a separately defined update and wraparound policy; it does
not replace the power-controller protocol.

**Counterexample.**

```systemverilog
assign protected_access_en = policy_valid_q && transaction_authorized;
```

**Why this is incorrect:** A retained valid bit can enable a newly powered peer before initialization or while the
policy belongs to an obsolete context.

**Example.**

```systemverilog
assign protected_access_en = power_good_i && peer_initialized_i &&
    policy_valid_q && (policy_epoch_q == active_epoch_i) &&
    transaction_authorized;
a_access_has_live_context: assert property (@(posedge clk_i)
  protected_access_en |->
    (power_good_i && peer_initialized_i && policy_valid_q));
```

**Why this is correct:** The corrected gate also requires power, peer initialization, and the active policy epoch;
epoch management and power sequencing remain explicit contracts.

**Basis and evidence:** Power-aware simulation/analysis and retained-state tests;
[CWE-1272](https://cwe.mitre.org/data/definitions/1272.html) where retained sensitive
information is the actual weakness. See the conditional [UPF profile](#std-ieee-language).

---

<a id="sv-sec-017"></a>

### SV-SEC-017: Specify permitted digital information flow

**Requirement:** The security policy MUST state whether observable timing,
ready/valid behavior, occupancy, arbitration, addresses, and error responses may
depend on a secret. Allowed stalls and declassification MUST be explicit.
Confidentiality claims SHOULD use a relational method when one execution cannot
express the required comparison.

**Example, compare two executions' permitted public observations.** A surrounding
harness supplies identical public inputs and independently chosen secrets to
instances A and B. The property intentionally excludes cryptographic result data
that the specification permits to vary with the key.

**Counterexample.**

```systemverilog
// This assumption removes the secret variation the comparison must analyze.
as_same_secret: assume property (@(posedge clk_i) secret_a == secret_b);
a_public_schedule_independent: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  {ready_a, response_valid_a, response_error_a} ==
  {ready_b, response_valid_b, response_error_b});
```

**Why this is incorrect:** Equal-secret assumptions can hide secret-dependent public observations and defeat the
relational confidentiality question.

**Example.**

```systemverilog
a_public_schedule_independent: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  {ready_a, response_valid_a, response_error_a} ==
  {ready_b, response_valid_b, response_error_b});
```

**Why this is correct:** The corrected comparison uses the stated paired harness with equal public inputs and
independently chosen secrets, without this equality assumption.

The paired harness must model shared environmental choices consistently and must
not assume equal secrets. This is a digital observation policy, not evidence of
resistance to power or electromagnetic measurement. The relevant failure analysis
belongs in [sv-common-pitfalls.md](sv-common-pitfalls.md).

---

<a id="sv-sec-018"></a>

### SV-SEC-018: Assess physical side channels using physical evidence

**Requirement:** When the threat model includes power, electromagnetic, or proximity
measurement, the design MUST have an appropriate countermeasure and evaluation
plan. RTL constant latency or a digital noninterference property MUST NOT be
reported as proof of physical side-channel resistance. Placement, implementation,
integration, measurement conditions, and confidence limits MUST be recorded.
Masking is not a universal requirement for every peripheral.

For masking claims, the assessed leakage model MUST specify whether it includes previous/current values at reused
locations and interactions between transitions and glitches. Component security in a model that omits those
effects MUST NOT silently establish security of the composed implementation. Review the logical share roles
carried by registers, wires, buffers, and ports across cycles and invocation boundaries, including allowed
correlations between input sharings. A clearing or separation strategy must be justified for that selected model
and preserved in the assessed implementation. [Cassiers and
Standaert](https://doi.org/10.46586/tches.v2021.i2.136-158), section 3 and Figure 2, distinguish one-execution and
repeated-execution transition conditions. [SV-PIT-166](sv-common-pitfalls.md#sv-pit-166) isolates one
register-boundary failure without claiming physical masking security.

**Example, an evaluation campaign record (YAML).** The measurement method and
threshold must be selected and justified by the evaluator before collecting the
claimed evidence.

**Counterexample.**

```yaml
evidence:
  constant_latency_formal: PASS
  power_measurements: NOT_RUN
  electromagnetic_measurements: NOT_RUN
claim: physical_side_channel_resistance_proved
```

**Why this is incorrect:** A digital latency result is generalized to unmeasured physical leakage mechanisms.

**Example.**

```yaml
campaign: key_use_power_leakage
target: REQUIRED_BOARD_AND_SILICON_REVISION
netlist_hash: REQUIRED
placement_hash: REQUIRED
method: REQUIRED_EVALUATION_METHOD
operating_conditions: REQUIRED_VOLTAGE_TEMPERATURE_CLOCK
sample_count: null
acceptance_criterion: REQUIRED_PREDECLARED_CRITERION
result: NOT_RUN
limitations: []
```

**Why this is correct:** The corrected campaign identifies the physical target, implementation, operating
conditions, method, and predeclared acceptance criterion, with execution status visible.

**Basis:** [CWE-1300](https://cwe.mitre.org/data/definitions/1300.html), which concerns
physical side channels.

---

<a id="sv-sec-019"></a>

### SV-SEC-019: Bound the fault-injection claim

**Requirement:** A fault-injection campaign MUST identify sites, duration,
multiplicity, independence assumptions, and the electrical/clock/reset mechanisms
represented. Each covered fault MUST have a specified response. Evidence for one
logical bit flip MUST NOT be generalized to every physical glitch.

Where fault attacks and confidentiality are in scope, a campaign MUST assess whether the combined public response
conditions its accepted results on secret-dependent fault effectiveness. Correctness of every released result
alone does not discharge that obligation. Identify the distribution of masks and other randomness, the public
observations, and the fault operators and sites; compare the actual combined observation under the admitted secret
assignments. Independence of each partial detector considered separately does not imply independence of their
joint distribution or their OR-combined release decision. [SV-PIT-165](sv-common-pitfalls.md#sv-pit-165) gives an
original finite witness. The original [SIFA countermeasure
analysis](https://doi.org/10.13154/tches.v2020.i3.508-543), sections 2.4–2.7 and 5.1–5.2, and [Hadžić et
al.][ref-had-i-et-al], sections 3.1 and 3.4, supply the technical basis; their circuit models and sufficient
conditions are not universal physical fault guarantees.

**Example, an explicit logical fault model (YAML).** This record deliberately
limits its claim to a transient, single-site digital model.

**Counterexample.**

```yaml
fault_model:
  representation: one_logical_bit_flip
  duration_cycles: 1
claim:
  covers: [all_voltage_glitches, all_clock_glitches, arbitrary_multiple_faults]
```

**Why this is incorrect:** The coverage claim is broader than the selected logical fault sites, duration, and
multiplicity.

**Example.**

```yaml
fault_model:
  representation: logical_state_bit_flip
  targets: [control.state_q, policy.lock_q]
  duration_cycles: 1
  simultaneous_sites: 1
  injection_window: active_operation
  required_response: inhibit_protected_effect_and_raise_alarm
exclusions: [multi_site_faults, analog_clock_glitches, permanent_faults]
result: NOT_RUN
```

**Why this is correct:** The corrected model states its actual sites, transient single-site scope, required
response, and excluded mechanisms.

**Basis:** [CWE-1247](https://cwe.mitre.org/data/definitions/1247.html) and the
[OpenTitan countermeasure verification framework][ref-opentitan-security-countermeasure-verification].

---

<a id="sv-sec-020"></a>

### SV-SEC-020: Preserve and verify countermeasures after implementation

**Requirement:** Redundancy, encoding distance, ECC/parity, and alarm paths MUST
retain their required structure and effectiveness in the final assessed
implementation. Duplicated RTL does not by itself establish physical independence.
Alarm generation and the protected response MUST both be checked. Error-detection
codes MUST NOT be presented as authentication against arbitrary malicious changes.

An end-to-end integrity claim MUST identify the fields and fault sites covered
on each side of an adapter or memory boundary. If the assessed fault model
includes a later address-selection fault, a valid data codeword MUST NOT alone
establish that the response belongs to the requested location. The design MUST
preserve and protect the required request identity through the point of use and
verify that modeled misdirection cannot release a successful wrong-location
response. Apply the same analysis separately to write addresses, byte enables,
operation attributes, and downstream decoding. See
[SV-PIT-157](sv-common-pitfalls.md#sv-pit-157) and OpenTitan's
[ROM address countermeasure](https://opentitan.org/book/hw/ip/rom_ctrl/doc/interfaces.html).

A fault-resistance argument that counts logical sites MUST be reconnected to the actual post-optimization sites
and fanout in the assessed netlist. Combining two functionally identical nodes can make one physical fault reach
both logical uses assumed separate by the proof. Functional equivalence alone does not preserve that fault
multiplicity. [Hadžić et al., section 4.1][ref-had-i-et-al] report a masked-circuit example in which synthesis
merged repeated negations and changed the modeled SIFA behavior. This is evidence for a specific transformation
risk, not a claim that every optimization or tool revision has that defect. Preservation attributes alone are not
final structural or fault evidence.

**Example, connect detection to a bounded safe response.** A separate netlist
review must establish that the intended independent detection paths survived
synthesis and implementation.

**Counterexample.**

```systemverilog
a_countermeasure_effective: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  integrity_alarm_i |=> alert_o);
```

**Why this is incorrect:** Alarm visibility alone allows the protected commit to occur despite detection.

**Example.**

```systemverilog
a_countermeasure_blocks_commit: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  integrity_alarm_i |-> !protected_commit);
a_alarm_becomes_visible: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  integrity_alarm_i |=> alert_o);
```

**Why this is correct:** The corrected obligations check the contracted same-sample commit inhibition and the
separately timed alert, alongside the required implementation review.

The same-cycle inhibition and one-cycle alert latency are requirements of this
example, not universal alarm timing. Check reset-time behavior independently.

**Basis:** [OpenTitan secure hardware guidelines][ref-opentitan-secure-hardware-implementation-guidelines]
and [countermeasure verification](https://opentitan.org/book/doc/contributing/dv/sec_cm_dv_framework/index.html).

---

<a id="sv-sec-021"></a>

### SV-SEC-021: Qualify entropy and cryptographic randomness

**Requirement:** Production cryptographic randomness MUST have defined entropy
sources, conditioning, DRBG initialization when used, health testing, and failure
behavior. A predictable fallback MUST NOT silently replace a failed entropy
source. LFSRs, counters, and `$urandom` are not cryptographic entropy sources.
A suitable DRBG can be used under its specified seeding and security conditions.

The distribution contract MUST identify each consumer and its accepted consumption
event. When an algorithm or countermeasure requires independent or fresh material,
broadcast, buffering, retry, and arbitration MUST NOT duplicate a consumed value
across uses that require independence. Intentional sharing needs a documented
cryptographic rationale. Entropy quality, allocation freshness, and nonce/IV
uniqueness are separate properties; see [SV-SEC-029](#sv-sec-029).

Where an entropy interface carries a quality or operating-mode qualifier, consumption MUST retain and interpret
that qualifier according to the consumer's approved policy. Transport validity and a passing health indication
alone MUST NOT silently authorize a production use that requires a different qualified mode. A mode flag is not
independent proof of entropy quality or product certification. [OpenTitan ENTROPY_SRC, Modes of Operation and
FIPS/CC Compliant Mode][ref-opentitan-entropy-src-modes-of-operation-and-fips-cc] documents both multiple source
modes and an output classification signal; this guide does not adopt every source mode for every consumer.

**Example, gate consumption on validity and health.** These interface signals are
outputs of a separately assessed entropy subsystem; gating alone does not establish
entropy quality.

**Counterexample.**

```systemverilog
assign entropy_ready_o = consumer_ready_i;
assign entropy_fire = entropy_valid_i && entropy_ready_o;
assign random_consumer_valid_o = entropy_valid_i;
```

**Why this is incorrect:** Valid data is consumed even after the entropy subsystem reports a failed health condition.

**Example.**

```systemverilog
assign entropy_ready_o = consumer_ready_i && entropy_health_ok_i;
assign entropy_fire = entropy_valid_i && entropy_ready_o;
assign random_consumer_valid_o = entropy_valid_i && entropy_health_ok_i;
a_no_entropy_use_after_health_failure: assert property (@(posedge clk_i)
  !entropy_health_ok_i |-> !entropy_fire);
```

**Why this is correct:** The corrected handshake suppresses consumption and consumer validity when the assessed
entropy subsystem is unhealthy.

**Basis and evidence:** Entropy-source characterization and health/failure tests;
[CWE-1241](https://cwe.mitre.org/data/definitions/1241.html) and
[NIST `SP 800-90B`](https://csrc.nist.gov/pubs/sp/800/90/b/final).

Consumer-allocation review is supported by [OpenTitan recommendation 12][ref-opentitan-recommendation-12]; review
intentional reuse under the selected algorithm/countermeasure.

---

<a id="sv-sec-022"></a>

### SV-SEC-022: Bound resource exhaustion and incomplete operations

**Requirement:** Security-relevant resources MUST have limits and defined behavior
for incomplete requests, saturation, stalled peers, peer reset, and arbitration
contention. Timeout and cancellation MUST reconcile side effects and outstanding
transactions. A denial-of-service claim MUST NOT assume an attacker cooperates by
eventually releasing the contested resource.

**Example, require internal progress independent of response consumption.** The
block supports one outstanding request; `RequestLimitCycles >= 1`. Completion or
cancellation releases its internal resource even when an external receiver stalls.
Cancellation safety and response buffering are separate obligations. The release
property allows a same-cycle replacement request; otherwise the next sampled
occupancy must be zero.

**Counterexample.**

```systemverilog
// The adversary is allowed to stall the receiver in this threat model.
as_receiver_always_cooperates: assume property (@(posedge clk_i) response_ready_i);
a_internal_work_is_bounded: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  request_fire |-> ##[1:RequestLimitCycles] operation_complete);
```

**Why this is incorrect:** The progress analysis excludes the adversarial backpressure that the
resource-exhaustion requirement must tolerate.

**Example.**

```systemverilog
a_internal_work_is_bounded: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  request_fire |-> ##[1:RequestLimitCycles]
    (operation_complete || operation_cancelled));
a_resource_count_bounded: assert property (@(posedge clk_i)
  disable iff (!rst_ni) outstanding_count <= MaxOutstanding);
a_terminal_event_releases_resource: assert property (@(posedge clk_i)
  disable iff (!rst_ni)
  (operation_complete || operation_cancelled) && !request_fire
    |=> (outstanding_count == 0));
```

**Why this is correct:** The corrected obligations bound internal completion/cancellation and resource release
without assuming that the external receiver always cooperates.

**Basis and evidence:** Adversarial traffic, resource accounting, and bounded
progress checks. [CWE-1245](https://cwe.mitre.org/data/definitions/1245.html) is
relevant only when an improper FSM is the actual cause.

---

<a id="sv-sec-023"></a>

### SV-SEC-023: Cover microarchitectural state across context changes

**Requirement:** CPUs, speculative engines, and shared accelerators MUST define
flush, cancellation, and context-change behavior for every state that can affect
future observations. Architectural cancellation alone does not establish removal
of cache, predictor, queue, or other microarchitectural effects.

When partitioning is used to enforce isolation, the reviewed boundary MUST
include hit qualification, victim selection, and replacement-state updates.
Private accesses in one protection domain MUST NOT change the declared observable
replacement behavior of another unless the information-flow policy explicitly
permits it. Capacity allocation or ownership-tag checks alone do not establish
this property. Use paired histories with identical public stimuli and varied
private activity; also assess coherence, resizing, and shared scheduling state.
The [DAWG research](https://commit.csail.mit.edu/papers/2018/kiriansky-micro18-dawg.pdf)
separates cache metadata isolation from remaining API-completion timing channels.
[SV-PIT-158](sv-common-pitfalls.md#sv-pit-158) gives a reduced replacement witness.

**Example, qualify a shared buffer entry by context and epoch.** Epoch management
must prevent stale entries from becoming valid after wraparound. This fragment
does not establish that timing, replacement state, or other shared structures are
independent of the previous owner.

**Counterexample.**

```systemverilog
assign entry_hit = entry_valid_q && (entry_tag_q == request_tag_i);
```

**Why this is incorrect:** A matching address tag can expose a retained entry belonging to another context or epoch.

**Example.**

```systemverilog
assign entry_hit = entry_valid_q &&
    (entry_context_q == active_context_i) &&
    (entry_epoch_q == active_epoch_i) &&
    (entry_tag_q == request_tag_i);
a_buffer_response_has_current_owner: assert property (@(posedge clk_i)
  response_from_entry |-> entry_hit);
```

**Why this is correct:** The corrected hit requires the active owner and epoch as well as validity and tag; other
shared microarchitectural observations still need their own policy.

**Basis and evidence:** Context-transition tests and an observation model covering
architectural and microarchitectural effects;
[CWE-1342](https://cwe.mitre.org/data/definitions/1342.html).

---

<a id="sv-sec-024"></a>

### SV-SEC-024: Qualify security-relevant configuration variants

**Requirement:** Parameters, generate branches, and macros that alter security
behavior MUST have an assessed support matrix. Production configuration MUST
prevent accidental disabling of required authorization, bounds, or zeroization.
Default values, edge configurations, instantiated properties, and resulting
netlists MUST be reviewed together.

**Example, reject an unapproved production configuration before elaboration
(Python).** This configuration check supplements RTL and implementation evidence.

**Counterexample.**

```python
def validate_security_profile(config):
    if config["profile"] != "production":
        return
    required = ("EnableAuthorization", "EnableBoundsCheck", "EnableZeroization")
    if any(config["parameters"].get(name) is not True for name in required):
        raise ValueError("Production controls are disabled")
```

**Why this is incorrect:** A misspelled or unknown profile such as `production` with the letter c omitted silently
bypasses the production-control checks.

**Example.**

```python
def validate_security_profile(config):
    profile = config["profile"]
    if profile not in {"production", "development", "manufacturing"}:
        raise ValueError("unsupported security profile: " + str(profile))
    if profile != "production":
        return
    required = ("EnableAuthorization", "EnableBoundsCheck", "EnableZeroization")
    missing = [name for name in required if config["parameters"].get(name) is not True]
    if missing:
        raise ValueError("production controls disabled or absent: " + ", ".join(missing))
```

**Why this is correct:** The corrected validator rejects profiles outside the declared set before applying the
profile-specific requirements.

**Evidence:** Configuration-to-requirement traceability, rejected-configuration
tests, and assessed elaborated variants.

---

<a id="sv-sec-025"></a>

### SV-SEC-025: Exercise both authorized and denied security paths

**Requirement:** Security verification MUST cover allowed, denied, boundary, and
revocation cases. Assumptions MUST NOT exclude the modeled attacker. Reachability
and meaningful observation MUST be checked; timeout and unknown results are not
proof. Mutation of a protection SHOULD demonstrate that the intended check can
detect its removal or corruption.

**Example, an effect property with both permission paths reachable.** The
environment may constrain a request to be well formed, but must not assume every
request is authorized.

**Counterexample.**

```systemverilog
as_all_requests_authorized: assume property (@(posedge clk_i)
  request_fire |-> transaction_authorized);
a_commit_requires_authorization: assert property (@(posedge clk_i)
  protected_commit |-> transaction_authorized);
```

**Why this is incorrect:** The environment removes unauthorized requests, so the property cannot establish
protection against the modeled attacker.

**Example.**

```systemverilog
a_commit_requires_authorization: assert property (@(posedge clk_i)
  protected_commit |-> transaction_authorized);
c_authorized_request: cover property (@(posedge clk_i)
  request_fire && transaction_authorized);
c_denied_request: cover property (@(posedge clk_i)
  request_fire && !transaction_authorized);
```

**Why this is correct:** The corrected harness leaves the denied path available, checks the effect, and covers
both authorized and denied requests.

**Evidence:** Reachability results, negative tests, assumption review, and a
detected protection mutation under the assessed configuration.

---

<a id="sv-sec-026"></a>

### SV-SEC-026: Keep evidence levels and limitations explicit

**Requirement:** Security claims MUST distinguish lint, simulation, formal,
CDC/RDC, synthesis, STA, netlist inspection, physical evaluation, and silicon
evidence. Every requirement MUST identify the method, assumptions, configuration,
and limits. Zero warnings, complete measured coverage, or one formal result alone
does not establish the absence of vulnerabilities.

**Example, evidence separated by method (YAML).** No result is inferred from
another row.

**Counterexample.**

```yaml
requirement: REQ_DEBUG_PRODUCTION_AUTH
evidence:
  lint: {status: PASS}
  formal_authorization: {status: PASS, source: lint}
  post_scan_access_review: {status: PASS, source: lint}
  physical_fault_evaluation: {status: PASS, source: lint}
```

**Why this is incorrect:** Results from distinct methods are fabricated from one lint result, without the
corresponding models or evaluations.

**Example.**

```yaml
requirement: REQ_DEBUG_PRODUCTION_AUTH
evidence:
  rtl_simulation: {status: NOT_RUN, configuration: prod_debug}
  formal_authorization: {status: NOT_RUN, assumptions: []}
  post_scan_access_review: {status: NOT_RUN}
  physical_fault_evaluation: {status: not_assessed}
claim_approved: false
```

**Why this is correct:** The corrected record assigns independent statuses and configurations to each method and
leaves the overall claim unapproved.

**Basis:** The scoped claim and V&V rules in
[SV-COMP-001](#sv-comp-001), [SV-COMP-007](#sv-comp-007), and
[IEEE 1012](#std-ieee-1012).

---

<a id="sv-sec-027"></a>

### SV-SEC-027: Control provenance and authenticated updates

**Requirement:** Security-relevant IP, generators, ROMs, microcode, libraries, and
toolchains MUST have controlled provenance, versions, licenses, parameters,
patches, and hashes. Post-fabrication update mechanisms MUST define authentication,
rollback policy, and failure recovery. An EDA-tool vulnerability MUST NOT
automatically be classified as a vulnerability in every circuit processed by it.

**Example, an update commit property.** The manifest authenticator, image digest
check, and monotonic version policy need independent requirements and evidence.
Any authorized recovery exception must be modeled explicitly rather than bypassing
this property silently.

**Counterexample.**

```systemverilog
a_update_commit_is_trusted: assert property (@(posedge clk_i)
  update_commit |-> image_digest_matches);
```

**Why this is incorrect:** An internally consistent digest does not identify an authorized signer or enforce
target and rollback policy.

**Example.**

```systemverilog
a_update_commit_is_authenticated: assert property (@(posedge clk_i)
  update_commit |-> (manifest_authenticated && image_digest_matches &&
                    version_allowed && target_partition_allowed));
```

**Why this is correct:** The corrected commit obligation requires authenticated metadata, matching image contents,
an allowed version, and the permitted target partition.

**Basis and evidence:** Dependency manifests, authenticated-update tests, and
rollback/recovery scenarios;
[CWE-1310](https://cwe.mitre.org/data/definitions/1310.html).

---

<a id="sv-sec-028"></a>

### SV-SEC-028: Turn applicable findings into regression obligations

**Requirement:** An applicable security finding MUST produce a corrected
requirement and a regression tied to the affected configuration. The original CVE
record, the local applicability decision, and the CWE root-cause classification
MUST remain distinct. When a reproducible affected implementation is available,
the regression SHOULD fail on that version and pass on the corrected version.

**Example, a vulnerability regression record (YAML).** Fill the published CVE
identifier only after applicability is established; this template asserts no
vulnerability in the supplied RTL.

**Counterexample.**

```yaml
finding_id: PROJECT_SECURITY_017
affected_configuration: unspecified
regression: none
status: closed
closure_basis: "A similar block was patched."
```

**Why this is incorrect:** The finding is closed without establishing applicability or detecting the defect in the
affected configuration.

**Example.**

```yaml
finding_id: PROJECT_SECURITY_017
external_cve: null
applicability: under_review
root_cause_cwe: null
affected_configuration: REQUIRED
corrected_requirement: REQ_DEBUG_REVOKE_BEFORE_COMMIT
regression: tests/security/debug_revoke_in_flight
affected_revision_result: NOT_RUN
corrected_revision_result: NOT_RUN
reviewer: REQUIRED
```

**Why this is correct:** The corrected record connects applicability, requirement, regression, and affected/fixed
revision results; missing evidence remains NOT_RUN.

**Evidence:** Reviewed applicability, the corrected contract, and reproducible
regression artifacts. Historical examples and recurring weaknesses are catalogued
in [sv-common-pitfalls.md](sv-common-pitfalls.md#cwe-cve).

---

<a id="sv-sec-029"></a>

### SV-SEC-029: Keep nonce and IV allocation within the key lifetime

**Applicability:** Cryptographic operations whose selected algorithm or protocol imposes nonce/IV uniqueness,
collision, or unpredictability requirements.

**Requirement:** The cryptographic contract MUST distinguish nonce/IV requirements from entropy quality. It MUST
identify the allocation owner, key context, construction, invocation limits, and behavior on reset, power loss,
key reload, counter exhaustion, cancellation, and concurrent consumers. A reset or a new software key identifier
MUST NOT be treated as proof that the cryptographic key is fresh. When safe allocation state cannot be restored,
the affected operation MUST remain blocked until the recovery contract establishes a fresh key or another
construction permitted by the selected algorithm. An allocated nonce MUST NOT be silently recycled after a
cancelled invocation. Deterministic counters MAY be appropriate for uniqueness; they are not entropy sources.
Randomized constructions MUST justify their collision bound and permitted number of invocations.

**Example, a per-key deterministic allocation contract.** The configuration below is a project policy record, not
an implementation of a key manager. The selected algorithm must supply the complete IV format and any additional
limits. Parallel instances include devices or engines that share the same cryptographic key.

**Counterexample.**

```yaml
key_after_reset: reload_previous_key
nonce_counter_after_reset: 0
counter_exhaustion: wrap_to_zero
parallel_instances: use_same_key_and_counter_start
```

**Why this is incorrect:** The same key and allocation sequence are reused after reset, at wrap, and by parallel
instances. A healthy random source elsewhere in the system does not repair that reuse.

**Example.**

```yaml
nonce_contract:
  allocation_owner: key_context_manager
  construction: selected_algorithm_deterministic_iv_profile
  key_after_reset: block_encryption_until_fresh_key_is_established
  old_key_reload: forbid_unless_safe_nonce_state_is_restored
  counter_exhaustion: stop_acceptance_and_require_rekey
  parallel_instances: disjoint_assessed_nonce_namespaces
  allocation_event: accepted_encryption_invocation
  cancelled_invocation: do_not_recycle_allocated_nonce
validation:
  scenarios: [reset_with_live_key, old_key_reload, last_nonce, exhaustion,
              simultaneous_consumers, power_loss_during_state_persistence]
  status: NOT_RUN
```

**Why this is correct:** The policy preserves allocation across the cryptographic key's actual lifetime and makes
failure recovery explicit. Freshness is an obligation of the assessed key-establishment mechanism, not an
unchecked caller assertion. Safe persistent reservation of nonce ranges can be an alternative to rekeying when the
chosen algorithm and crash-recovery design permit it.

**Basis and evidence:** [NIST SP 800-38D][ref-nist-sp-800-38d], Sections 8 and 9.1, supplies a concrete GCM
requirement and recovery example; it does not make GCM's exact IV rules universal. [OpenTitan secure hardware
guidelines][ref-opentitan-secure-hardware-implementation-guidelines], recommendation 12, motivates review of reuse
and consumers. Check allocation traces, key establishment/reload, invocation budgets, and persistence
interruption. See [SV-PIT-063](sv-common-pitfalls.md#sv-pit-063). These examples do not implement or certify a
cryptographic primitive.

---

<a id="sv-sec-030"></a>

### SV-SEC-030: Decode security-control encodings by their exact meaning

**Applicability:** Interfaces or storage that use encoded permission, lifecycle, inhibit, or alarm values.

**Requirement:** An encoded control MUST have documented valid codewords, invalid-value behavior, and reset
encoding. Consumers MUST use the declared decoding operation; nonzero tests, single-bit selection, and ordinary
Boolean operators MUST NOT replace codeword interpretation. Invalid values MUST produce the safe behavior
appropriate to the signal's role: denying a permission and asserting an inhibit are different polarities. When the
fault model requires encoded controls, the complete transfer, synchronization, decoding, and physical preservation
strategy MUST be assessed; merely widening a Boolean does not provide fault resistance.

**Example, a permission decoder.** `permission_code_i` is a four-bit control in the local domain, using `0101` for
enabled and `1010` for disabled. `operation_requested_i` is a known local-domain request satisfying the receiving
clock's sampling contract. The fragment demonstrates only the codeword interpretation. The transport, physical
implementation, and fault resistance require separate qualification.

**Counterexample.**

```systemverilog
// Both valid codewords are nonzero.
assign protected_enable_o = operation_requested_i && permission_code_i;
```

**Why this is incorrect:** Both the enable and disable codewords evaluate as Boolean true. Many invalid values
also enable the protected operation.

**Example.**

```systemverilog
always_comb begin
  protected_enable_o = 1'b0;
  permission_code_error_o = 1'b0;
  case (permission_code_i)
    4'b0101: protected_enable_o = operation_requested_i;
    4'b1010: ;
    default: permission_code_error_o = 1'b1;
  endcase
end
```

**Why this is correct:** Only the declared enabled code permits the operation, and invalid encodings produce a
diagnostic. The exact `case` also selects the default for X/Z-containing controls in simulation. That behavior
does not establish protection against physical metastability or glitches, and the downstream diagnostic response
remains part of the contract.

**Basis and evidence:** [OpenTitan lifecycle controls][ref-opentitan-lifecycle-controls] provide an example of
exact multibit meanings. This guide does not require OpenTitan's encodings for every project. Exercise all
codewords, X/Z where relevant, reset and transition behavior, chosen fault sites, and the qualified
implementation. See [SV-PIT-064](sv-common-pitfalls.md#sv-pit-064) and SV-SEC-013/014/019/020.

---

<a id="sv-sec-031"></a>

### SV-SEC-031: Verify alert delivery and the health of its transport

**Applicability:** Security-relevant fault, alarm, escalation, and monitoring channels.

**Requirement:** An alert contract MUST identify capture, retention, delivery, acknowledgement, event coalescing,
local protective action, response bounds, and recovery. It MUST address absent, stuck, duplicated, and unsolicited
responses; configuration MUST be protected from untrusted modification. Where the threat model includes a disabled
or manipulated transport, the design MUST provide and verify a suitable health mechanism. Bounds MUST use declared
clocks and account for allowed reset, clock gating, power transitions, and channel reinitialization. A visible
source alarm alone MUST NOT be reported as proof that the destination received or acted on it.

**Existing response obligations.** When the contract bounds response from the
first unhandled fault, later events MUST NOT extend that episode's deadline.
A status clear MUST NOT masquerade as the required response. Define what a
reaction acknowledgment proves, whether simultaneous new events start another
episode, and how the bound remains meaningful if the monitored block's clock or
power fails. [ST TN1222, sections 1–2][ref-st-tn1222-sections-1-2]
illustrates why fault bookkeeping and a supervisor's expected response differ.
The deadline-reload error is shown in [SV-PIT-117](sv-common-pitfalls.md#sv-pit-117).

**Clock-loss diagnostics.** A monitor intended to detect a stopped clock MUST
age its deadline on a timebase available under that fault, and its fault consumer
must also remain operational. A differently named clock derived from the same
failed source does not establish independence. Review heartbeat sampling/alias
limits, startup, intentional gating, reference tolerance, detection latency, and
common-cause limitations. [SV-PIT-145](sv-common-pitfalls.md#sv-pit-145) provides a
bounded illustration; OpenTitan clock measurements
separate reference-based observation from source-clock operation.

**Example, observers for one outstanding alert.** `fault_event_i` is a local event. The source retains
`alert_pending_o` until a one-cycle local-domain acknowledgement; events that occur while pending may coalesce,
but a new `fault_event_i` takes set precedence over acknowledgement at the same sample and therefore keeps pending
asserted on the next sample. Pending resets low. `local_escalation_o` is sticky for the episode. `MaxAckCycles` is
4 in this illustration and must be qualified for the selected implementation. The inclusive `##[0:MaxAckCycles]`
window covers offsets 0 through 4: five sampled points. A registered timeout response can first be observed at
offset 4 after four unacknowledged pending-state updates. These properties do not implement the transport or its
health checker; asynchronous or differential channels need their assessed primitives. Reset-time behavior is
checked separately.

**Counterexample.**

```systemverilog
// Sole checker for a channel that promises acknowledged delivery.
a_alert_visible: assert property (@(posedge clk_i) disable iff (!rst_ni)
  fault_event_i |=> alert_pending_o);
```

**Why this is incorrect:** The property permits an alert to disappear without delivery, an acknowledgement with no
owner, or indefinite waiting on a failed path.

**Example.**

```systemverilog
a_alert_visible: assert property (@(posedge clk_i) disable iff (!rst_ni)
  fault_event_i |=> alert_pending_o);
a_hold_alert: assert property (@(posedge clk_i) disable iff (!rst_ni)
  alert_pending_o && !alert_ack_i |=> alert_pending_o);
a_ack_has_owner: assert property (@(posedge clk_i) disable iff (!rst_ni)
  alert_ack_i |-> alert_pending_o);
a_bounded_alert_response: assert property (@(posedge clk_i) disable iff (!rst_ni)
  alert_pending_o |-> ##[0:MaxAckCycles]
    (alert_ack_i || local_escalation_o));
```

**Why this is correct:** The checks separately address visibility, retention, acknowledgement ownership, and
bounded delivery or local escalation. The bounded obligation is started at every sampled pending level, so an
acknowledgement concurrent with a new fault cannot hide a new episode merely because pending never falls. Local
escalation is an allowed safe response to a broken channel; it is not evidence of remote delivery. The
independently reviewed clock/reset and health mechanisms must make the bound meaningful.

**Basis and evidence:** [OpenTitan alert handler theory][ref-opentitan-alert-handler-theory], sections on
differential signaling, ping testing, and low-power management, illustrates a qualified project-specific
mechanism. [CWE-1320](https://cwe.mitre.org/data/definitions/1320.html) concerns improper protection of outbound
alerts/configuration; it is not an automatic classification for every lost pulse. Inject absent/stuck/spurious
acknowledgements, transport errors, and specified power transitions; retain evidence for the local and remote
responses. See [SV-PIT-065](sv-common-pitfalls.md#sv-pit-065). Use a frontend qualified for the shown SVA sequence
syntax.

---

<a id="sv-sec-032"></a>

### SV-SEC-032: Commit authenticated plaintext only after verification

**Applicability:** Authenticated-decryption interfaces and their consumers.

**Requirement:** Provisional plaintext MUST remain in a defined quarantine until authentication of the complete
protected message succeeds. It MUST NOT cause an architectural update, command, DMA write to an untrusted or
committed destination, or other protected effect before that decision. The verification result MUST be correlated
with the message, key context, and relevant associated data. Failure, mismatch, reset, abort, overflow, and
incomplete messages MUST have explicit discard and disposal behavior. An implementation that exposes provisional
data inside a larger trusted boundary MUST preserve its untrusted status and prove that consumers cannot commit
effects before validation. Gating only the last beat of an already released stream does not satisfy this
requirement.

**Example, release of one complete bounded message.** The complete plaintext is already in a private buffer. Its
descriptor/data and matching authentication result are retained through output backpressure and retired together
on accepted release or disposal. A held result is invalidated before the next descriptor becomes valid. A
descriptor ID is not reused while an older completion can arrive or remain asserted, including after cancellation.
Reset and abort must drain or invalidate outstanding engine results before new admission, or use an assessed
epoch/generation mechanism that rejects stale completions. This fragment relies on that external lifetime
controller and does not implement it. The authenticated result is produced by a separately assessed engine for the
entire message and associated data. `authentication_done_i` and `authentication_pass_i` are held results, not
pulses. Known-control checks and reset/abort/disposal logic are separate obligations. The example is a release
gate, not a cryptographic implementation.

**Counterexample.**

```systemverilog
assign plaintext_valid_o = quarantined_message_valid_i;
assign plaintext_data_o = quarantined_message_data_i;
assign authentication_error_o = authentication_done_i && !authentication_pass_i;
```

**Why this is incorrect:** The consumer receives plaintext before the final authentication decision. A later error
cannot undo a command or memory effect that the consumer already committed.

**Example.**

```systemverilog
assign message_verified = authentication_done_i && authentication_pass_i &&
    (authentication_message_id_i == buffered_message_id_i) &&
    (authentication_key_context_i == buffered_key_context_i);
assign plaintext_valid_o = quarantined_message_valid_i && message_verified;
assign plaintext_data_o = plaintext_valid_o ? quarantined_message_data_i : '0;
assign authentication_error_o = authentication_done_i && !message_verified;
assign quarantine_discard_o = authentication_error_o;
```

**Why this is correct:** The complete message becomes observable only under its retained, correlated successful
result; failure or descriptor mismatch requests disposal. A streamed design must provide equivalent whole-message
quarantine or a justified trusted provisional-data boundary. This fragment relies on the stated storage, result
lifetime, and engine contract.

**Basis and evidence:** [NIST SP 800-38D][ref-nist-sp-800-38d], Section 5.2.2 and Algorithm 5 in Section 7.2,
defines authenticated decryption as plaintext on successful verification or failure otherwise. The
quarantine/commit architecture is this guide's engineering adaptation. Exercise bad/missing/truncated tags, wrong
message or key context, backpressure, partial messages, reset and abort, and attempted early downstream effects.
See [SV-PIT-066](sv-common-pitfalls.md#sv-pit-066) and SV-SEC-004/005/011/012.

---

<a id="sv-sec-033"></a>

### SV-SEC-033: Qualify protected configuration update protocols

**Applicability:** Security or safety profiles adopting redundant, shadowed, or
multi-step updates for critical control registers.

**Requirement, MUST.** Specify what each protected-update mechanism detects and
the fault model it addresses. The functional consumer MUST use committed state.
Define staging, write comparison, ownership, read side effects on update phase,
byte enables, interruption, reset, storage-error response, and mismatch recovery.
The commit point must retain access-control and lifecycle restrictions.

Use the approved storage/checking primitive and preserve its physical assumptions
through implementation. A two-write protocol alone is not evidence of fault
resistance. Redundant data that share a faulty reset, decode, or write path require
the corresponding common-cause assessment. Update errors and storage errors can
have different severity; route both to their defined owners.

**Rationale.** A software-visible register can appear correctly protected while
the functional datapath observes its uncommitted copy or an integration path skips
the intended protocol.

**Evidence.** First write alone, matching/mismatching second writes, intervening
reads, multiple writers, access denial, reset in each phase, and the specified
storage-fault/error response. See [SV-PIT-093](sv-common-pitfalls.md#sv-pit-093)
for ownership and [SV-SEC-020](#sv-sec-020) for implementation preservation.

**Context.** functional two-write commit protocol. Module-body alternatives for
a 32-bit ordinary RW configuration register. One upstream owner has already
serialized and authorized full-word writes; reads and writes are mutually exclusive
accepted events. A read restarts the two-write sequence. The defined reset value
is zero. Inputs are known at accepted events. `update_error_o` is a one-cycle event
that a separate status owner retains. These examples isolate commit behavior;
the correction does not implement redundant fault-resistant storage, independent
reset routing, a bus access controller, or a physical countermeasure.

**Counterexample.**

```systemverilog
always_ff @(posedge clk_i) begin
  if (!rst_ni) begin
    committed_value_o <= '0;
    update_error_o <= 1'b0;
  end else begin
    update_error_o <= 1'b0;
    if (write_event_i) committed_value_o <= write_value_i;
  end
end
```

**Why this is incorrect:** A first write changes the functional value immediately,
so no second matching write is required by the hardware.

**Example.**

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
    if (read_event_i) begin
      phase_q <= 1'b0;
      staged_q <= committed_value_o;
    end else if (write_event_i) begin
      if (!phase_q) begin
        staged_q <= write_value_i;
        phase_q <= 1'b1;
      end else begin
        phase_q <= 1'b0;
        if (write_value_i == staged_q) committed_value_o <= write_value_i;
        else begin
          staged_q <= committed_value_o;
          update_error_o <= 1'b1;
        end
      end
    end
  end
end
```

**Why this is correct:** The defined consumer value changes only after the second
matching write. A mismatch preserves it and emits an error; a read restarts the
sequence. Integration must still provide exclusive ownership and the adopted
storage protection. Do not present this functional teaching fragment as a substitute
for a qualified security primitive.

**Technical basis:** [OpenTitan reggen, Shadow Registers][ref-opentitan-reggen-shadow-registers],
especially the programmer's model and design integration. That design documents
the cost and limited fault scope of shadowing; it does not recommend applying it
indiscriminately to every register. This guide's example is original and omits its
complementary redundant storage implementation.

---

<a id="evidence-records"></a>

## Evidence records

### Verification campaign manifest

```yaml
schema_version: 1
record_kind: verification_campaign
status: not_run
source_commit: REQUIRED
top: REQUIRED
profile: RTL-PORTABLE
parameters: {}
defines: []
filelist: REQUIRED
tool_versions: {}
commands: []
seeds: []
requirements: []
assertions_enabled: null
assumptions: []
waivers: []
results: []
evidence_hashes: {}
reviewer: REQUIRED
```

`REQUIRED` is a completion marker, not a valid assessment result. Null fields and
unexecuted activities must remain visible until the responsible owner supplies the
evidence. Reusing a manifest for a different top requires review of its parameters,
assumptions, and all other configuration-dependent fields.

### Example channel traceability

| Requirement | Observation | Appropriate evidence | Limit |
| --- | --- | --- | --- |
| REQ-HOLD | Valid and payload persist under stall | Local SVA with explicit reset semantics | Does not establish conservation inside the block |
| REQ-ORDER | Each output corresponds to the next accepted item | Scoreboard and ordering property | Must model permitted flush and reordering |
| REQ-CAPACITY | Occupancy remains within 0..Capacity | Invariant and full/empty/simultaneous-operation cases | One execution bound does not generalize parameters |
| REQ-RESET | Safe outputs and reconciled outstanding work | Independent reset checks and reset-in-flight tests | Clearing valid does not imply zeroization |
| REQ-AUTH | Protected effect has authorization from the same transaction | Commit-point SVA, negative tests, and preserved metadata | Transient or physical effects may need another model |

### Exception record

```yaml
waiver_id: REQUIRED
rule_id: SV-RTL-050
tool_diagnostic: REQUIRED
scope:
  file: REQUIRED
  module: REQUIRED
  signal_or_property: REQUIRED
reason: REQUIRED
alternative_evidence: []
owner: REQUIRED
reviewer: REQUIRED
revisit_when: REQUIRED
status: proposed
```

A waiver for a specific diagnostic does not waive the corresponding functional
requirement. For example, a reset observed by synchronous checker properties and
asynchronous auxiliary state does not justify omitting RDC analysis of the
production design.

---

<a id="delivery-evidence"></a>

## Evidence from scoped example runs

The specialist forum review recorded fourteen supplied-context SV frontend checks, all with zero
diagnostics, and scoped task/event, FIFO, accumulator, and predictor-ordering
simulations. The incorrect variants demonstrate their specified failure modes.
The four coverage alternatives remain **runtime NOT_QUALIFIED / NOT_RUN** because
the local capability attempt reports `COVERIGN`; no percentages were measured.
These runs cover the stated finite simulations. Formal proof, physical checks, four-state simulation,
full UVM execution and coverage merging require separate evidence.

### Preserved historical evidence

The vendor practice review recorded sixteen supplied-context SV frontend checks and two Python gate
examples, with scoped measurement, process-cleanup, diagnostic, timing-helper,
and arithmetic simulations. The corrected array reduction passes its finite
campaign; the local simulator's incorrect outer-cast variant remains
`NOT_QUALIFIED` against the independently confirmed reduction typing. The run did not cover physical
behavior or formal proof.

The integration review recorded supplied-context frontend checks for 44 SV alternatives and
retained finite bus, numerical, object-ownership, disposal, and completion witnesses.
The deferred-loop negative remains `NOT_QUALIFIED` on the recorded simulator;
passing its positive case does not establish detection of its incorrect version.
Record syntax acceptance, finite execution and formal proof separately.

The pipeline simulation covers zero, one, and three stages with data, metadata,
stalls, and reset in flight. The memory was exercised in the explicitly recorded
configuration. Those results do not qualify the entire parameter space or certify
a product against an external standard.

The two complete SVA checkers above were parsed, type checked, elaborated, and
linted as recorded. They were not executed in a dedicated temporal campaign. The
short rule examples, including security properties, are fragments for adaptation
and review unless a validation record identifies a specific execution. An explicit
example under every rule is an editorial coverage claim, not a claim that every
fragment is a standalone tested program.

The formal examples have a separate status in
[sv-tests-formal.md](test/sv-tests-formal.md). A delivered `.sby` configuration is not
evidence that a proof engine ran. BMC, induction/prove, and cover results remain
`NOT_RUN` unless an actual campaign supplies them.

The [documentation example](sv-documentation.md#documentation-flow) used Sphinx, inventory checks,
`read_slang`, Yosys `prep` and netlistsvg. A later documentation build checked the inventory and existing
SVG hashes. It did not repeat synthesis. A schematic establishes netlist structure for the selected configuration.

The [source register](sv-code-standard.md#sources-and-adaptation-decisions) records the adoption decisions.

Public catalogue
review establishes the cited standards' identities and advertised scope; it is
not an assessment of every normative clause in the complete licensed standards.

[ref-cadence-s-merged-versus-instance-discussion]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/49532/how-to-merge-coverage-for-each-instances-of-the-agents
[ref-ucis-aggregation-model]: https://www.accellera.org/images/downloads/standards/ucis/UCIS_Version_1.0_Final_June-2012.pdf
[ref-en-iec-62443-4-1-2018]: https://knowledge.bsigroup.com/products/security-for-industrial-automation-and-control-systems-secure-product-development-lifecycle-requirements
[ref-faa-ac-20-152a]: https://www.faa.gov/regulations_policies/advisory_circulars/index.cfm/go/document.information/documentID/1041323
[ref-opentitan-dv-methodology]: https://opentitan.org/book/doc/contributing/dv/methodology/index.html
[ref-opentitan-supported-parameter-signoff]: https://opentitan.org/book/doc/project_governance/checklist/index.html#doc_integration_d2
[ref-dave-rich-s-analysis-fifo-explanation]: https://verificationacademy.com/forums/t/will-this-still-cause-overriding-issues-if-the-sent-class-handle-is-stored-in-analysis-fifo/42160/2
[ref-dave-rich-s-conditional-collection-advice]: https://verificationacademy.com/forums/t/uvm-analysis-imp-decl-write-function-ordering/37110
[ref-configuration-data-symptom-report]: https://verificationacademy.com/forums/t/concurrent-transactions-in-uvm-scoreboard/39172
[ref-rich-ajeetha-on-randomization-scope]: https://web.archive.org/web/20250806000310/https://forums.accellera.org/topic/1235-stdrandomize-vs-randomize-vs-thisrandomize-and-scope/
[ref-tam1-on-active-object-constraints]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/36379/sv-constraint-solver-issue
[ref-rich-timi-on-function-solution-boundaries]: https://verificationacademy.com/forums/t/system-verilog-randomization-inconsistency-in-lrm/35875
[ref-rich-s-per-element-explanation]: https://verificationacademy.com/forums/t/iteration-of-elements-in-an-array-declared-as-randc/51565/2
[ref-google-code-within-assertions-and-void-casts]: https://google.github.io/styleguide/verilogguide.html#code-within-asserts
[ref-strong-completion-explanation]: https://verificationacademy.com/forums/t/checking-sequences-directly-in-sva-or-is-it-better-to-use-auxillary-code/41598
[ref-dave-rich-s-process-isolation-explanation]: https://verificationacademy.com/forums/t/disabling-all-the-threads-called-in-a-fork-join/29250
[ref-dave-rich-s-event-discussion]: https://verificationacademy.com/forums/t/what-difference-between-event-and-wait-event-triggered/30742/2
[ref-accellera-fatal-exit-discussion]: https://web.archive.org/web/20240425135528/https://forums.accellera.org/topic/1029-how-to-execute-code-in-a-component-after-a-uvm_fatal/
[ref-cgales-on-response-creation-and-identity]: https://verificationacademy.com/forums/t/casting-the-drivers-response-item-into-request-item/39921
[ref-reset-acquisition-discussion]: https://verificationacademy.com/forums/t/how-long-is-get-next-item-thread-active/37664
[ref-dependency-injection-study]: https://dvcon-proceedings.org/wp-content/uploads/using-dependency-injection-design-pattern-in-power-aware-tests.pdf.pdf
[ref-dave-rich-on-action-block-operands]: https://verificationacademy.com/forums/t/i-dont-understand-these-sentences-about-concurrent-assertion-and-simulation-event/40313/4
[ref-ti-s-j784s4-ecc-guide]: https://software-dl.ti.com/jacinto7/esd/processor-sdk-rtos-j784s4/11_02_00_06/exports/docs/sdl/sdl_docs/userguide/j784s4/modules/ecc.html
[ref-patel-et-al-dsn-2019-sections-3-3-4-2]: https://people.inf.ethz.ch/omutlu/pub/understanding-and-modeling-in-DRAM-ECC_dsn19.pdf
[ref-release-behavior]: https://verificationacademy.com/forums/t/why-force-release-is-not-working-as-expected-while-having-always-comb-in-design/42555
[ref-fork-initialization-and-lifetime-explanation]: https://verificationacademy.com/forums/t/fork-join-none-in-a-loop-correct-place-to-initialize-local-copy-of-loop/31800/2
[ref-stephenh-s-task-output-explanation]: https://community.cadence.com/cadence_technology_forums/f/functional-verification/55605/systemverilog-task-output-signal-does-not-have-correct-value/1387946
[ref-reported-uvm-reset-case]: https://verificationacademy.com/forums/t/how-are-registers-supposed-to-deal-with-resets-in-uvm-2020/51540
[ref-accellera-uvm-1-2-user-s-guide-5-2-5-3-and-register]: https://www.accellera.org/images/downloads/standards/uvm/uvm_users_guide_1.2.pdf
[ref-doulos-easier-uvm-register-layer]: https://www.doulos.com/knowhow/systemverilog/uvm/easier-uvm/easier-uvm-coding-guidelines/summary-of-the-easier-uvm-coding-guidelines
[ref-integral-time-conversion-explanation]: https://verificationacademy.com/forums/t/using-time-as-the-unit-of-a-parameter/48443
[ref-verilator-s-primary-dpi-documentation]: https://verilator.org/guide/latest/connecting.html#direct-programming-interface-dpi
[ref-google-phase-methods]: https://google.github.io/styleguide/verilogguide.html#uvm-phase-super-convention
[ref-ben-cohen-s-overlapping-request-explanation]: https://verificationacademy.com/forums/t/sva-how-to-solve-false-pass-of-same-consequent-condition-used-for-back-to-back-antecedent/39275/5
[ref-dvcon-europe-2021-performance-study]: https://dvcon-proceedings.org/wp-content/uploads/method-for-early-performance-verification-of-hardware-accelerated-embedded-processor-systems-in-rtl-simulation-paper.pdf
[ref-opentitan-secure-hardware-implementation-guidelines]: https://opentitan.org/book/doc/security/implementation_guidelines/hardware/index.html
[ref-cheri-isav8-section-3-5-2]: https://www.cl.cam.ac.uk/techreports/UCAM-CL-TR-951.pdf
[ref-opentitan-s-key-manager-wipe-entry]: https://opentitan.org/book/hw/ip/keymgr/doc/theory_of_operation.html#invalid-entry-wiping
[ref-otbn-interface-wipe-behavior]: https://opentitan.org/book/hw/ip/otbn/doc/theory_of_operation.html
[ref-opentitan-security-countermeasure-verification]: https://opentitan.org/book/doc/contributing/dv/sec_cm_dv_framework/index.html
[ref-had-i-et-al]: https://link.springer.com/article/10.1007/s11334-022-00448-4
[ref-opentitan-entropy-src-modes-of-operation-and-fips-cc]: https://opentitan.org/book/hw/ip/entropy_src/doc/theory_of_operation.html
[ref-opentitan-recommendation-12]: https://opentitan.org/book/doc/security/implementation_guidelines/hardware/index.html#recommendation-12-entropy-concerns
[ref-nist-sp-800-38d]: https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-38d.pdf
[ref-opentitan-lifecycle-controls]: https://opentitan.org/book/hw/ip/lc_ctrl/doc/theory_of_operation.html#life-cycle-decoded-outputs-and-controls
[ref-st-tn1222-sections-1-2]: https://www.st.com/resource/en/technical_note/dm00235503-how-to-inject-fake-fault-in-the-fccu-stmicroelectronics.pdf
[ref-opentitan-alert-handler-theory]: https://opentitan.org/book/hw/top_earlgrey/ip_autogen/alert_handler/doc/theory_of_operation.html
[ref-opentitan-reggen-shadow-registers]: https://opentitan.org/book/util/reggen/index.html#shadow-registers

[iso-sae-21434]: https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/07/09/70918.html
[iso-iec-15408-1]: https://committee.iso.org/cms/live/live/en/sites/isoorg/contents/data/standard/08/81/88134.html

<!-- EOF -->

