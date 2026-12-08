<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# C development guides

| Guide | Content |
| --- | --- |
| [C Code Standard](c-code-standard.md) | Naming, control flow, ownership, APIs, and review rules. |
| [C Documentation Standard](c-documentation.md) | Complete, annotated construction of private.c, internal.h, public.h, and main.c, with every documentation field. |
| [Common C Pitfalls](c-common-pitfalls.md) | 208 pitfalls with external references and mitigations. |
| [C Module Architecture](c-module-architecture.md) | Module boundaries, public headers, ABI, and build examples. |
| [C Compliance and Assurance](c-compliance.md) | Assessment boundaries, lifecycle evidence, and release acceptance. |
| [C Formal Verification](test/c-tests-formal.md) | Campaign layout, contracts, state and memory models, and proof acceptance. |

For a first module, choose its C edition and target, document one public operation and test what its caller
observes on failure. The [control-flow profile](c-code-standard.md#cstyle-064) requires one normal exit even
in a small function. This simplifies inspection when several resources need cleanup and adds a label and jump
to a trivial helper. Record which rules a project adopts. Compile complete examples in a C build directory
and use the [local checks](../../README.md#run-the-checks) for the documentation.

Use [CSTYLE-022](c-code-standard.md#cstyle-022) for simple branches,
[CSTYLE-279](c-code-standard.md#cstyle-279) for blank-line grouping and
[CSTYLE-280](c-code-standard.md#cstyle-280) for call and result-check adjacency.

The local architecture also defines [application `main.c` scope](c-module-architecture.md#cmod-021):
its own helpers and state are private, its includes may name any needed dependency, and hosted
`main` retains its required entry linkage. [C++ compatible headers](c-module-architecture.md#cmod-019)
own the guarded `extern "C"` block; it is the only permitted explicit `extern` in project-authored
C interfaces. These local rules replace the inherited prohibition of linkage blocks in core headers.

Validate complete programs with GCC, Clang and sanitizers. Check the Clang policy fixtures, pitfall reference
inventory and module boundaries separately. Use a compiler-backed architecture checker to resolve linkage and
visibility. Contextual fragments require the declarations and build profile specified by the rule.

## Review example

A caller retains its last accepted percentage in `*out_pct`. Both helpers borrow the output pointer
for the duration of the call.
On an input above 100, the contract requires `-ERANGE` and preservation of the previous output.
An initial output of 75 and an input of 101 expose the difference. A null output pointer returns `-EINVAL`.
The implementation includes `<errno.h>` and `<stddef.h>`. The caller serializes writes to the output.

**Counterexample.** The function reports failure after changing the caller's state.

```c
/** Store a percentage if the input is in the closed interval from 0 to 100.
 *  @param[in] input_pct Percentage to validate.
 *  @param[out] out_pct Borrowed writable storage for the accepted value.
 *  @return Zero on success, -EINVAL for a null pointer, -ERANGE above 100.
 *  @post An error preserves the caller's last accepted value.
 */
static int percent_store(const unsigned int  input_pct,
                         unsigned int *const out_pct)
{
        int ret = 0;

        if (out_pct == (unsigned int *)(NULL))
        {
                ret = -EINVAL;
                goto function_output;
        }

        *out_pct = input_pct;

        if (input_pct > 100u)
        {
                ret = -ERANGE;
                goto function_output;
        }

function_output:
        return ret;
}
```

**Example.** The assignment occurs only after the range check succeeds.

```c
/** Store a percentage if the input is in the closed interval from 0 to 100.
 *  @param[in] input_pct Percentage to validate.
 *  @param[out] out_pct Borrowed writable storage for the accepted value.
 *  @return Zero on success, -EINVAL for a null pointer, -ERANGE above 100.
 *  @post An error preserves the caller's last accepted value.
 */
static int percent_store(const unsigned int  input_pct,
                         unsigned int *const out_pct)
{
        int ret = 0;

        if (out_pct == (unsigned int *)(NULL))
        {
                ret = -EINVAL;
                goto function_output;
        }

        if (input_pct > 100u)
        {
                ret = -ERANGE;
                goto function_output;
        }

        *out_pct = input_pct;

function_output:
        return ret;
}
```

<!-- EOF -->

