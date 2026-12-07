-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Require an EOF comment and surrounding blank lines in owned text formats.
-- Part of local and CI verification gates.

--- Run this command within one explicit execution boundary.
-- @return nil: no values.
local function scripts_check_eof_main()
   local release = dofile("scripts/lib/artifacts.lua")
   local git = dofile("scripts/lib/git.lua").new(release.platform, ".")
   local paths = assert(git.working_files(), "cannot list working sources")

   local markers = {
      lua = "-- EOF",
      md = "<!-- EOF -->",
      markdown = "<!-- EOF -->",
      jsonc = "// EOF",
      toml = "# EOF",
      ini = "# EOF",
      yml = "# EOF",
      yaml = "# EOF",
   }
   local dotfiles = {
      [".gitconfig"] = true,
      [".gitmessage"] = true,
      [".gitignore"] = true,
      [".gitattributes"] = true,
      [".editorconfig"] = true,
      [".codespellrc"] = true,
   }
   local failures, checked = 0, 0

   --- Select the final comment for each owned text format.
   -- @param path string: path in the Git working tree.
   -- @return string|nil: required marker for this format.
   local function check_eof_marker(path)
      if path:match("^%.githooks/") then
         return "-- EOF"
      end
      if dotfiles[path:match("[^/]+$")] then
         return "# EOF"
      end
      return markers[path:match("%.([%w]+)$")]
   end

   --- Check the final marker of one owned source file.
   -- @param path string: filesystem path selected by the caller.
   -- @return nil: no values.
   local function check_eof_validateSource(path)
      local marker = check_eof_marker(path)

      if marker then
         local contents = release.read(path)
         local expected = "\n\n" .. marker .. "\n\n"

         checked = checked + 1

         if contents:sub(-#expected) ~= expected then
            io.stderr:write(
               path .. ": expected blank line, EOF comment, blank line\n"
            )

            failures = failures + 1
         end
      end
   end

   for _, path in ipairs(paths) do
      check_eof_validateSource(path)
   end

   print(
      string.format("EOF: %d files checked; %d failures.", checked, failures)
   )
   assert(failures == 0, "EOF convention failed")
end

return scripts_check_eof_main()

-- EOF

