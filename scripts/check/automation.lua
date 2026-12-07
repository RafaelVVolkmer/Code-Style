-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Check all YAML sources and the workflows interpreted by GitHub Actions.
-- @return nil: exits on the first failed check.
local function main()
   local platform = dofile("scripts/lib/platform.lua")
   local git = dofile("scripts/lib/git.lua").new(platform, ".")
   local yaml, workflows = {}, {}

   for _, path in ipairs(assert(git.working_files())) do
      if path:match("%.ya?ml$") then
         yaml[#yaml + 1] = "./" .. path
         if path:match("^%.github/workflows/[^/]+$") then
            workflows[#workflows + 1] = "./" .. path
         end
      end
   end
   platform.run_batched({
      "yamllint",
      "--strict",
      "-c",
      "tools/lint/code/yaml/yamllint.yml",
   }, yaml)
   platform.run_batched({
      "actionlint",
      "-config-file",
      "tools/lint/code/actions/actionlint.yaml",
   }, workflows)
   if #workflows > 0 then
      platform.run({ "zizmor", "--offline", ".github/workflows" })
   end
end

return main()

-- EOF

