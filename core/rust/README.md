<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Rust development guides

[Engineering standards](../README.md)

The tool profiles and execution records below describe the configurations in which the examples were checked.
Run the [documentation checks][local-checks] when changing these guides.

| Guide | Content |
| --- | --- |
| [Rust Code Standard](rust-code-standard.md) | Naming, formatting, errors, ownership, unsafe, security, performance, and verification. |
| [Common Rust Pitfalls](rust-common-pitfalls.md) | 56 failure scenarios with prevention controls, external references, and local examples. |
| [Rust Module Architecture](rust-module-architecture.md) | Crate boundaries, ports, lifecycle, ABI, build, and release examples. |

Start with the language and profile contract in the standard. Use the grouped rule indexes to locate
requirements, examples and related failure scenarios. Each guide supplies its own Rust explanations;
shared engineering topics do not require consulting another language's standard.

The standard contains 90 implementation and source-presentation controls, 18 performance controls and
18 restricted-facility entries. The [naming and source presentation
section](rust-code-standard.md#naming-and-source-presentation-controls)
details naming by construct, acronyms, units, API verbs, test names, column budgets, blank lines, indentation,
line breaks, imports, comments, literals and file organization. Each control includes local examples.
The architecture guide contains 34 controls. Complete named examples cover bounded allocation, composition,
raw-input safety and reference/candidate comparison. Contextual and failure fragments are labeled and must
not be treated as standalone executable tests.

The [allocation, scheduling and configuration controls](rust-code-standard.md#rust-085) deepen raw vector
ownership, partial initialization, wake registration, atomic outcomes, nullable callbacks and Cargo resolution.
Each has a failure scenario and a verification design. The [allocation
regression](rust-code-standard.md#allocation-regression)
provides six host tests and explicitly identifies native, concurrency and unsafe-tool evidence still required.

For a first crate, document ownership at one public API, exercise its error path and run `cargo test`
from that crate's root. Add the unsafe and FFI controls when the crate owns such a boundary.
The complete guide examples are Markdown blocks. Copy the named files into a matching Cargo workspace to
repeat their checks. The local documentation workflow checks the Markdown.

Define the compiler profile for the crate under review. Record which checks ran. See the standard's
[example validation record](rust-code-standard.md#example-validation-record) for the checks performed on
extracted examples and their limitations.

## Review example

A parser that only inspects a buffer can take a borrowed slice. Cloning a nonempty buffer allocates space
for a copy. When a parsed value must outlive its input, document
which fields take ownership and why. [Ownership and cloning](rust-code-standard.md#rust-009)

**Counterexample.** The extra allocation copies every byte to read one.

```rust
/// Return the first byte of the borrowed slice, or `None` when it is empty.
fn first_byte(input: &[u8]) -> Option<u8> {
    input.to_vec().first().copied()
}
```

**Example.** Borrow the slice and copy only the selected byte. Both functions return `None` for an empty input.

```rust
/// Return the first byte of the borrowed slice, or `None` when it is empty.
fn first_byte(input: &[u8]) -> Option<u8> {
    input.first().copied()
}
```

[local-checks]: ../../README.md#run-the-checks

<!-- EOF -->

