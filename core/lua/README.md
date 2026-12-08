<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Lua development guides

[Engineering standards](../README.md)

The tool profiles and execution records below describe the configurations in which the examples were checked.
Run the [documentation checks][local-checks] when changing these guides.

These guides cover Lua development, including syntax, naming, layout,
spacing, contracts, modules, testing and optimization. Start with the standard,
then use the topic guides for explanations and examples. No C guide is required.

| Guide | Responsibility |
| --- | --- |
| [Lua code standard](lua-code-standard.md) | Names, structure, errors, ownership, performance, and runtime profiles |
| [Lua comments and readable layout](lua-comments.md) | LDoc contracts, blank lines, EOF markers, and source organization |
| [Lua performance and JIT](lua-performance.md) | Profiling, traces, hot loops, allocation, FFI, and benchmarks |
| [Lua module architecture](lua-module-architecture.md) | Dependency direction, interfaces, lifecycle, and composition |
| [Common Lua pitfalls](lua-common-pitfalls.md) | Failure scenarios and regression-test design |

CI runs Lua 5.4. The [effective profile](lua-code-standard.md#repository-profile) links the runtime,
formatter grammar, Selene catalogue and LuaLS configuration. For a first script, document its returned
values and exercise the failure path. The single-exit convention adds a label even to short predicates.
Review its cost when adopting the full style profile. Native bindings and LuaJIT require separate checks.

Follow the [local setup][local-checks], then run `lua5.4 scripts/check/lua.lua` for syntax, formatting,
Selene, LuaLS and complexity. Run `lua scripts/check/eof.lua` for the terminal comment and blank lines.
Keep generated reports and tool caches outside the source tree.

The standard has 78 implementation controls, alongside performance and restricted-facility registers;
the architecture guide has 44 controls and the pitfalls catalogue has 60 scenarios. The
[native boundary controls](lua-code-standard.md#lstyle-073) cover stack and registry ownership, continuations,
coroutine cleanup, LuaJIT allocation/callback lifetimes and syntax qualification. Their linked failure scenarios
give concrete regression designs. The [coroutine fixture](lua-code-standard.md#coroutine-regression) supplies
five executable cleanup cases with separate operation and close errors.
Its authoring record identifies the current Selene catalogue limitation for `coroutine.close`;
runtime execution alone does not qualify that API for checked-in repository Lua.

Formatting does not prove full naming, SESE, or module-boundary conformance.
Review those contracts and preserve regression evidence when migrating an API.

## Review example

For a script that writes a report, check the result of closing the file before reporting success.
A successful write can precede a flush error at close. Return the close result so the caller can report
the failure for the file it opened. [Check every fallible result](lua-code-standard.md#lstyle-044)

**Counterexample.** The caller receives success even when closing the report fails.

```lua
--- Close a report after its final write.
-- @param file file: the owned, open report handle.
-- @return boolean|nil: true on success, or nil and a diagnostic.
local function report_finish(file)
   local ret, diagnostic = true, nil

   file:close()

   ::function_output::
   return ret, diagnostic
end
```

**Example.** Return the close status and diagnostic directly. A test double whose close operation returns
`nil, "flush failed"` distinguishes the two implementations without filling a disk.

```lua
--- Close a report after its final write.
-- @param file file: the owned, open report handle.
-- @return boolean|nil: true on success, or nil and a diagnostic.
local function report_finish(file)
   local ret, diagnostic = file:close()

   ::function_output::
   return ret, diagnostic
end
```

[local-checks]: ../../README.md#run-the-checks

<!-- EOF -->

