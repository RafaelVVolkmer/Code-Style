-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Run the same quality gates in a checkout and in GitHub Actions.
-- @return nil: exits on the first failed check.
local function main()
   local platform = dofile("scripts/lib/platform.lua")
   local lua = arg[-1] or "lua"
   platform.run({ "reuse", "lint" })
   platform.run({ "ec", "-disable-indentation", "-exclude", "^LICENSE$" })
   for _, check in ipairs({
      "eof",
      "markdown",
      "guides",
      "spelling",
      "links",
      "automation",
      "lua",
   }) do
      platform.run({ lua, "scripts/check/" .. check .. ".lua" })
   end
   local suites = { "commits", "git_policy", "hooks", "commit_links" }
   for _, suite in ipairs(suites) do
      platform.run({
         lua,
         "tests/automation/workspace/" .. suite .. "_test.lua",
      })
   end
end

return main()

-- EOF

