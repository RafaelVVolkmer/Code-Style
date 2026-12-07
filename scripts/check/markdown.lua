-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Lint Markdown sources and parse the diagrams embedded in their fences.
-- @return nil: exits on the first failed check.
local function main()
   local platform = dofile("scripts/lib/platform.lua")
   local git = dofile("scripts/lib/git.lua").new(platform, ".")
   local files = {}
   for _, path in ipairs(assert(git.working_files())) do
      if path:match("%.md$") or path:match("%.markdown$") then
         files[#files + 1] = path
      end
   end

   local lua = arg[-1] or "lua"
   platform.run_batched({
      lua,
      "scripts/check/format.lua",
      "markdown",
      "tools/lint/code/md/node_modules/.bin/markdownlint",
   }, files)
   platform.run({ lua, "scripts/check/mermaid.lua" })
end

return main()

-- EOF

