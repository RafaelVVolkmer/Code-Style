<!--
SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
SPDX-License-Identifier: MIT
-->

# Code Style

This repository holds coding style guides in Markdown. Each language has its own index under `core/`.

| Language | Guides |
| --- | --- |
| [C](core/c/README.md) | Interfaces, ownership, module boundaries and assurance |
| [Haskell](core/haskell/README.md) | Types, state models, documentation and refinement |
| [Lean](core/lean/README.md) | Proofs, trust assumptions and evidence |
| [Lua](core/lua/README.md) | Automation scripts, comments, modules and performance |
| [Rust](core/rust/README.md) | Ownership, error handling and module boundaries |
| [SystemVerilog](core/system-verilog/README.md) | RTL, block contracts, verification and assurance |

The [engineering index](core/README.md) also covers Git workflow, signing and versioning.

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
the Lua complexity analyzer at the pinned revision.
The analyzer reads the limits in `tools/analysis/c/gates.json`.

| Command | Checks |
| --- | --- |
| `lua scripts/check/markdown.lua` | Markdown syntax and fenced Mermaid diagrams |
| `lua scripts/check/guides.lua` | Published SystemVerilog rule IDs, anchors and paired examples |
| `lua scripts/check/spelling.lua` | English prose with Vale, CSpell, codespell and typos |
| `lua scripts/check/links.lua` | Links and local anchors. Add `--offline` to check local files |
| `lua scripts/check/automation.lua` | YAML syntax and GitHub Actions workflows |
| `lua scripts/check/lua.lua` | Lua syntax, structure, complexity, function documentation, Selene, StyLua and LuaLS |

The scripts include tracked and new files and honor Git ignore rules.
Markdown, Lua, YAML and configuration formats that support comments end with an
EOF comment and a blank line. Edit the lists in `tools/lint/spell/dictionary`
and run `lua tools/lint/spell/dictionary/generate.lua` to update the vocabulary.

## Commits

Enable the hooks and the message template once per clone. Git uses the
name, email and OpenPGP signing key from the contributor's Git settings.

```sh
git config --local include.path ../.gitconfig
git commit -s -S
```

Use a Conventional Commit subject such as `docs(lua): explain indentation`.
Wrap every line at 70 characters. Describe substantive changes under
`Motivation`, `Details` and `Impact`. Leave one blank line between the impact paragraph and the
`Signed-off-by` trailer block.

The pre-commit hook checks the Gitflow branch, signing configuration and
staged whitespace. It scans staged changes with Gitleaks when available.
The commit-msg hook checks the subject, sign-off and prose. The pre-push
hook verifies outgoing signatures and messages. Use `feature/<slug>` for
topic branches. Release tags use signed, annotated `vX.Y.Z` tags.

## License

The guides and their tooling use the [MIT license](LICENSE).

<!-- EOF -->

