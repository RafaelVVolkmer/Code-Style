<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Haskell Compliance and Assurance

Use this guide to determine whether evidence satisfies the local Haskell controls. Scope each
conformance claim to the functions, build and properties actually checked.

<details>
<summary><strong>On this page</strong></summary>

- [Acceptance controls](#acceptance-controls)
  - [HCOMP-001: Record the effective build and rule evidence](#hcomp-001)
  - [HCOMP-002: Apply the declared warning and analysis profile](#hcomp-002)
  - [HCOMP-003: Make deviations reviewable](#hcomp-003)
- [Verification matrix](#verification-matrix)
- [Commands and source revisions](#commands-and-source-revisions)

</details>

---

## Acceptance controls

---

<a id="hcomp-001"></a>

### HCOMP-001: Record the effective build and rule evidence

**MUST · reviewed changes.** Record source revision, dirty inputs if present, GHC/base versions, language,
extensions, dependencies, tool configurations and the applicable control IDs. Give each control a disposition:
pass, fail, not applicable or an approved exception. Missing evidence remains unresolved.
For [HSTYLE-LIQUID-001](haskell-code-standard.md#hstyle-liquid-001), retain a complete owned-file and function
inventory with contracts, checked bodies, source digests, effective Liquid Haskell options and per-function
dispositions. Include local/inferred functions through their enclosing definitions and source spans. Reconcile
new, changed and existing functions against that inventory before asserting full coverage.

**Reason and examples:** Conforming: attach the exact warning/test logs and review the exposed API changes.
Nonconforming: cite a successful formatter run for partiality, termination or FFI ownership.

**Verification and limit:** Compare records with the build plan and source diff. This guide does not add a
machine-readable conformance engine; reviewers own the rule-to-evidence assessment.

---

<a id="hcomp-002"></a>

### HCOMP-002: Apply the declared warning and analysis profile

**MUST · builds.** Declare warning flags per component. The reference library uses
`-Wall -Wcompat -Wincomplete-uni-patterns -Werror` .
Its executable and test components use `-Wall -Werror`. Record these differences. Assess proposed
diagnostics on GHC 9.4.7 before changing the profile; do not imply that `-Wall` enables every warning.

**Reason and examples:** Conforming: add a warning with its expected failure case and compatible source changes.
Nonconforming: claim `-Wpartial-fields` or `-Wmissing-export-lists` is active merely because it appears in Kowainik.

**Verification and limit:** Inspect effective command lines. Candidate additions include those two flags and
`-Wincomplete-record-updates`; these are review suggestions, not configured gates. Warnings do not prove totality.

---

<a id="hcomp-003"></a>

### HCOMP-003: Make deviations reviewable

**MUST · exceptions to any Haskell control.** Record rule ID, affected symbols/profile, reason, alternative
evidence, residual risk, owner, reviewer and expiry or removal condition in the change review. A `SHOULD`
alternative needs its reason; a `MUST` deviation needs explicit acceptance under the
engineering decision procedure.

**Reason and examples:** Conforming: an HLint hint is suppressed for a documented strictness requirement,
with a regression. Nonconforming: disable the linter for the whole tree to avoid one finding.

**Verification and limit:** Review suppression scope and expiration. No exception may label a timeout,
unsupported construct or failed proof as success. If the accepted property changes, update its contract.
The whole-tree refinement requirement cannot receive a module-role or visibility exemption. A recorded gap
for an unsupported function remains incomplete; alternative tests cannot relabel that function as
Liquid Haskell audited.

---

## Verification matrix

| Evidence | Controls it supports | Implemented coverage and limits |
| --- | --- | --- |
| Fourmolu 0.21.0.0 | HSTYLE-FORMAT-001 | Configured layout; no semantic assurance |
| HLint 3.10 | HSTYLE-IMPORT-001, HSTYLE-PARTIAL-001 | Suggestions according to hints; review semantic changes and exceptions |
| GHC 9.4.7 | HSTYLE-LANG-001, HSTYLE-API-001, HSTYLE-PARTIAL-001 | Type checking and selected warnings; incomplete coverage of partiality |
| Engine regressions | HSTYLE-ERROR-001, HSTYLE-NUM-001, HSTYLE-PROTOCOL-001 | Record each executed case, its inputs and its expected result |
| Liquid Haskell | HSTYLE-LIQUID-001, HTEST-005 | Reconcile every owned function with its refinement result |
| Lean audit and kernel replay | HMOD-003 | Required theorem closure under its admitted axioms and semantics |
| Haddock rendering | HDOC-001 through HDOC-003 | Record the rendering command and review the generated pages |
| Mathematical comment review | HSTYLE-MATH-001, HDOC-004 | Required above every Haskell theorem/property; compare formula, refinement and evidence manually |
| QuickCheck / Hedgehog | HTEST-001 through HTEST-003 | Run the selected property tests with the dependencies declared by the package |
| Review and runtime measurements | Core termination, resource contracts and FFI | Record measurements or FFI tests for the applicable boundary |

---

## Commands and source revisions

With the format, lint and test tools installed, check a Cabal package from its root:

```sh
fourmolu --mode check src
hlint src
cabal test
```

Run component tests and refinement checks separately in the adopting package. Record the Cabal flags and
which modules the plugin checked. A full-function audit also needs a source inventory and explicit results
for local and generated definitions. The [local checks](../../README.md#run-the-checks) cover the guides.

Tool sources, consulted 2026-10-15:

| Source | Relevant sections and revision |
| --- | --- |
| [Fourmolu configuration](https://fourmolu.github.io/config/) | Option definitions; local version 0.21.0.0 and local YAML are authoritative |
| HLint 3.10 manual | Hints, configuration and ignoring hints |
| [GHC warnings](https://downloads.haskell.org/ghc/9.4.7/docs/users_guide/using-warnings.html) | Version 9.4.7, individual warnings and groups |
| Local toolchain lock | Binary identities and digests |
| Engine environment | GHC/Cabal execution profile, CN and Liquid Haskell revisions |

<!-- EOF -->

