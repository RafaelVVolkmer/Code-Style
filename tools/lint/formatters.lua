-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Formatter adapters for the shared read-only check entrypoint.
-- {root} expands to the checkout root; the executable is supplied by the
-- caller.

--- Construct this module within its own initialization scope.
-- @return table: this module within its own initialization scope.
local function tools_lint_formatters_loadModule()
   return {
      markdown = {
         arguments = {
            "--config",
            "{root}/tools/lint/code/md/markdownlint.jsonc",
         },
      },

      lua = {
         arguments = {
            "--check",
            "--config-path",
            "{root}/tools/lint/code/lua/stylua.toml",
         },
      },

   }
end

return tools_lint_formatters_loadModule()

-- EOF

