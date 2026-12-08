<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Lean development guides

[Engineering standards](../README.md)

The tool profiles and execution records below describe the configurations in which the examples were checked.
Run the [documentation checks][local-checks] when changing these guides.

Use these guides for definitions, proofs, audit metaprograms and executable models. Mathlib's style, naming
and documentation conventions supply the editorial base. The Lean 4.35.0 reference defines semantics;
local controls define accepted evidence. See the [source register](lean-code-standard.md#sources).

The code standard requires a
[mathematical statement immediately above every theorem](lean-code-standard.md#lstyle-math-001),
including existing, private, auxiliary and generated results. The comment must give domains, quantifiers,
hypotheses and conclusion. Review its agreement with the Lean proposition separately from proof validity.

| Guide | Responsibility |
| --- | --- |
| [Lean code standard](lean-code-standard.md) | Names, declarations, proof structure, arithmetic, axioms and trust |
| [Lean documentation](lean-documentation.md) | Module summaries, definitions, theorems, hypotheses and examples |
| [Common Lean pitfalls](lean-common-pitfalls.md) | Proof, specification and execution failures with conditional CWE mappings |
| [Lean module architecture](lean-module-architecture.md) | Model, tests, audit, imports and maintenance |
| [Lean compliance and assurance](lean-compliance.md) | Profiles, actual tool coverage, deviations and acceptance |
| [Lean proof validation](test/lean-tests-formal.md) | Statement review, transitive audit, replay and negative controls |

For a first proof, identify the state and observation in the requirement. Replace the transition with a
deliberately wrong one and check that the theorem fails. In the adopting Lake package, record the root,
allowed axioms and replay command. The mathematical comment should explain what a state or hypothesis
represents so the reader can compare it with the formal statement.

The reference profile uses Lean 4.35.0 and its bundled libraries. Mathlib supplies naming and documentation
conventions. FlexibleLinter supplies review criteria. An axiom audit can allow `propext`, `Quot.sound`
and `Classical.choice` and check their use transitively. Run the declaration audit and then `lake check` in
the Lake package to replay the proofs. Use the [local checks][local-checks] for the Markdown.

## Review example

For a theorem about a state transition, state the precondition, transition and observable result above
the declaration. A comment that repeats the theorem name gives a reviewer no way to compare the proof with
the intended contract. [Mathematical statements](lean-code-standard.md#lstyle-math-001)

Both alternatives use the same transition. A refused update must preserve the previous value.

```lean
/-- Store the incoming natural number when the Boolean flag permits an update. -/
def nextValue (old incoming : Nat) (accept : Bool) : Nat :=
  if accept then incoming else old
```

**Counterexample.** Reflexivity proves this statement even if the transition always accepts the input.

```lean
/-- Mathematical statement: For all natural numbers `old` and `incoming`, evaluating the same refused call twice gives equal values. -/
theorem nextValue_eq_self (old incoming : Nat) :
    nextValue old incoming false = nextValue old incoming false := rfl
```

**Example.** The right side names the value the caller expects. Changing the refused branch to
`incoming` breaks the theorem for arbitrary inputs.

```lean
/-- Mathematical statement: For all natural numbers `old` and `incoming`, refusing the update preserves `old`. -/
theorem nextValue_of_false (old incoming : Nat) :
    nextValue old incoming false = old := rfl
```

[local-checks]: ../../README.md#run-the-checks

<!-- EOF -->

