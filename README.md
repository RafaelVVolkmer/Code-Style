<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Code Style

This repository holds coding style guides in Markdown.

## Run the checks

On Ubuntu 24.04 x86-64, install Git, Lua 5.4, Python 3.12 with
`venv`, Node.js 24.13 or newer with npm, Rust with Cargo, curl,
tar and unzip. Run these commands from the repository root.

```sh
lua5.4 scripts/setup.lua
export PATH="$PWD/.cache/bin:$PWD/.cache/quality/bin:$PATH"
export CODE_STYLE_LUA=lua5.4 CODE_STYLE_LUAC=luac5.4
lua5.4 scripts/check/all.lua
```

The setup script verifies release archives by SHA-256. It also installs
the Lua complexity analyzer from the pinned libmemalloc revision.
The analyzer reads the limits in `tools/analysis/c/gates.json`.

| Command | Checks |
| --- | --- |
| `lua scripts/check/markdown.lua` | Markdown syntax and fenced Mermaid diagrams |
| `lua scripts/check/spelling.lua` | English prose with Vale, CSpell, codespell and typos |
| `lua scripts/check/links.lua` | Links and local anchors. Add `--offline` to check local files |
| `lua scripts/check/automation.lua` | YAML syntax and GitHub Actions workflows |
| `lua scripts/check/lua.lua` | Lua syntax, structure, complexity, function documentation, Selene, StyLua and LuaLS |

The scripts include tracked and new files and honor Git ignore rules.
Markdown, Lua, YAML and other commentable configuration files end with an
EOF comment and a blank line. Edit the lists in `tools/lint/spell/dictionary`
and run `lua tools/lint/spell/dictionary/generate.lua` to update the vocabulary.

## License

The guides and their tooling use the [MIT license](LICENSE).

<!-- EOF -->

