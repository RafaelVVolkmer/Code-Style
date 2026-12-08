-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Check the rule anchors and paired examples in the RTL guides.
-- @return nil: exits on a missing anchor, duplicate ID or incomplete pair.
local function main()
   local files = dofile("scripts/lib/artifacts.lua")
   local git = dofile("scripts/lib/git.lua").new(files.platform, ".")
   local seen, total = {}, 0
   -- Published rule IDs start at 001 in each group.
   local published = {
      ARC = 47,
      COMP = 18,
      DOC = 32,
      FV = 19,
      PIT = 175,
      RTL = 56,
      SEC = 33,
      VER = 33,
   }

   --- Require two populated alternatives in their documented order.
   -- @param rule table|nil: numbered section completed by the reader.
   -- @return nil: exits on an incomplete teaching pair.
   local function finish(rule)
      if rule then
         assert(rule.count == 2, rule.id .. ": incomplete example pair")
      end
   end

   --- Register a numbered section and verify that its stable ID is reachable.
   -- @param id string: published rule or scenario ID.
   -- @param source string: Markdown document containing the section.
   -- @return table: state for the pair in this section.
   local function begin_rule(id, source)
      assert(not seen[id], "duplicate rule: " .. id)
      local anchor = id:lower()
      assert(
         source:find('<a id="' .. anchor .. '"></a>', 1, true),
         id .. ": missing anchor"
      )
      assert(
         source:find("](#" .. anchor .. ")", 1, true),
         id .. ": missing index entry"
      )
      seen[id] = true
      total = total + 1
      return { id = id, count = 0 }
   end

   --- Check one guide without interpreting headings or labels inside examples.
   -- @param path string: path to a SystemVerilog guide.
   -- @return nil: exits on an invalid example.
   local function check_guide(path)
      local source = files.read(path)
      local rule, fence, pending, populated
      local labels = { ["**Counterexample.**"] = 1, ["**Example.**"] = 2 }

      --- Count a labeled block when its closing fence is reached.
      -- @param line string: current source line.
      -- @return nil: updates the active fence and its content.
      local function read_fence(line)
         local closing = line:match("^%s*([`~]+)%s*$")
         if closing and closing:sub(1, #fence) == fence then
            if pending then
               assert(populated, rule.id .. ": empty example")
               rule.count = rule.count + 1
            end
            pending, populated, fence = nil, nil, nil
         elseif line:match("%S") then
            populated = true
         end
      end

      --- Read section headings and the two labels outside code fences.
      -- @param line string: a Markdown line outside a fenced block.
      -- @return nil: updates section state.
      local function read_text(line)
         if line:match("^###? ") then
            finish(rule)
            local id = line:match("^### (SV%-%u+%-%d+): ")
            rule = id and begin_rule(id, source)
         elseif rule and labels[line] then
            assert(
               labels[line] == rule.count + 1,
               rule.id .. ": wrong example order"
            )
            pending = true
         else
            assert(
               not pending or line:match("^%s*$"),
               path .. ": expected fenced code"
            )
         end
      end

      for line in source:gmatch("([^\n]*)\n") do
         if fence then
            read_fence(line)
         else
            fence = line:match("^ ? ? ?(```+)") or line:match("^ ? ? ?(~~~+)")
            if not fence then
               read_text(line)
            end
         end
      end
      assert(not fence, path .. ": unclosed code fence")
      finish(rule)
   end

   for _, path in ipairs(assert(git.working_files())) do
      if path:match("^core/system%-verilog/.*sv%-[^/]+%.md$") then
         check_guide(path)
      end
   end
   for group, last in pairs(published) do
      for number = 1, last do
         local id = string.format("SV-%s-%03d", group, number)
         assert(seen[id], "missing published rule: " .. id)
      end
   end
   print(
      string.format(
         "SystemVerilog: %d pairs, %d labeled examples.",
         total,
         total * 2
      )
   )
end

return main()

-- EOF

