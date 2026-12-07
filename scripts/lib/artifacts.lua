-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- File and command helpers shared by the document checks.
-- @return table: file and process operations.
local function load_artifacts()
   local exports = {}
   exports.platform = dofile("scripts/lib/platform.lua")

   --- Read a trusted local input and reject read or close failures.
   -- @param path string: input filename; callers enforce size and path policy.
   -- @return string: complete input bytes.
   local function ARTIFACTS_read(path)
      local handle, message = io.open(path, "rb")

      assert(handle, message or ("cannot read " .. path))

      local data, read_error = handle:read("*a")

      if not data then
         handle:close()

         error(read_error)
      end

      local closed, close_error = handle:close()

      assert(closed, close_error)

      return data
   end

   exports.read = ARTIFACTS_read

   --- Execute quoted arguments; propagate command failure to the owner.
   -- @param argv table: executable followed by its arguments.
   -- @return nil: no values.
   local function ARTIFACTS_run(argv)
      local succeeded = exports.platform.command_succeeded(argv)

      assert(succeeded, "command failed: " .. argv[1])
   end

   exports.run = ARTIFACTS_run

   --- Capture stdout from a successful command without terminal newlines.
   -- @param argv table: executable followed by its arguments.
   -- @return string: command output, with trailing CR/LF bytes removed.
   local function ARTIFACTS_output(argv)
      local output = exports.platform.command_output(argv)

      assert(output, "command failed: " .. argv[1])

      return (output:gsub("[\r\n]+$", ""))
   end

   exports.output = ARTIFACTS_output

   --- Create a directory and any missing parents.
   -- @param path string: destination controlled by the caller's path policy.
   -- @return nil: no values.
   local function ARTIFACTS_mkdir(path)
      exports.run({ "mkdir", "-p", "--", path })
   end

   exports.mkdir = ARTIFACTS_mkdir

   --- Write local staging bytes; reject write and close failures.
   -- @param path string: destination with a parent directory.
   -- @param data string: bytes to write, replacing an existing staging file.
   -- @return nil: no values.
   local function ARTIFACTS_write(path, data)
      exports.mkdir(assert(path:match("^(.*)/[^/]+$")))

      local handle, message = io.open(path, "wb")

      assert(handle, message)

      local written, write_error = handle:write(data)

      if not written then
         handle:close()

         error(write_error)
      end

      local closed, close_error = handle:close()

      assert(closed, close_error)
   end

   exports.write = ARTIFACTS_write

   --- Parse supported long options; reject unknown, duplicate or malformed
   -- arguments.
   -- @param arguments table: ordered arguments for the selected operation.
   -- @param allowed table: allowed supplied to this operation.
   -- @return table: supported long options; reject unknown, duplicate or
   -- malformed arguments.
   local function ARTIFACTS_options(arguments, allowed)
      local options = {}

      for _, argument in ipairs(arguments) do
         local key, value = argument:match("^%-%-([%w-]+)=(.+)$")

         if not key then
            key = argument:match("^%-%-([%w-]+)$")
            value = true
         end

         assert(
            key and allowed[key] and options[key] == nil,
            "invalid or duplicate option: " .. argument
         )

         options[key] = value
      end

      return options
   end

   exports.options = ARTIFACTS_options

   return exports
end

return load_artifacts()

-- EOF

