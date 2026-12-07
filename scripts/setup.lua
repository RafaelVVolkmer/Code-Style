-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Install the project-local quality tools on Linux x86-64.
-- @return nil: exits if a download, integrity check or installation fails.
local function main()
   local files = dofile("scripts/lib/artifacts.lua")
   local run = files.run
   assert(
      files.output({ "uname", "-sm" }) == "Linux x86_64",
      "expected Linux x86-64"
   )
   local root = files.output({ "git", "rev-parse", "--show-toplevel" })
   local cache = root .. "/.cache"
   local bin = cache .. "/bin"
   files.mkdir(bin)
   files.mkdir(cache .. "/tools")

   --- Verify each download before publishing it in the tool cache.
   -- @param url string: HTTPS source URL.
   -- @param path string: cache destination.
   -- @param digest string: expected SHA-256 checksum.
   -- @return nil: exits on download or verification failure.
   local function download(url, path, digest)
      local temp = files.platform.temporary_directory("tools")
      local payload = temp .. "/download"
      run({
         "curl",
         "--fail",
         "--location",
         "--proto",
         "=https",
         "--retry",
         "3",
         "-sS",
         "-o",
         payload,
         url,
      })
      assert(
         files.output({ "sha256sum", payload }):match("^%x+") == digest,
         "checksum mismatch: " .. url
      )
      assert(os.rename(payload, path), "cannot install " .. path)
      files.platform.remove_temporary_directory(temp)
   end

   for _, tool in ipairs(dofile("tools/lint/linux.lua")) do
      local folder = cache .. "/tools/" .. tool.name
      local archive = folder .. "/" .. tool.file
      files.mkdir(folder)
      download(
         "https://github.com/" .. tool.release .. "/" .. tool.file,
         archive,
         tool.sha256
      )
      if tool.file:match("%.zip$") then
         run({ "unzip", "-oq", archive, "-d", folder })
      else
         run({ "tar", "-xf", archive, "-C", folder })
      end
      run({
         "ln",
         "-sf",
         folder .. "/" .. tool.executable,
         bin .. "/" .. tool.name,
      })
   end

   local revision = "b7a21a051e6cc74b25d163485e7d9879ed872476"
   download(
      "https://raw.githubusercontent.com/RafaelVVolkmer/libmemalloc/"
         .. revision
         .. "/tools/analysis/lua/metrics.py",
      cache .. "/tools/lua-metrics.py",
      "b57aabb2fec2eff9a3497987666a976fb7cb8c504b1f7c1238b5857cff760e86"
   )
   run({ "python3.12", "-m", "venv", cache .. "/quality" })
   run({
      cache .. "/quality/bin/pip",
      "install",
      "reuse==6.2.0",
      "yamllint==1.38.0",
      "codespell==2.4.1",
      "lizard==1.17.31",
      "luaparser==4.2.0",
   })
   run({ "npm", "ci", "--ignore-scripts", "--prefix", "tools/lint/code/md" })
   run({
      "npm",
      "install",
      "--global",
      "--ignore-scripts",
      "--prefix",
      cache,
      "cspell@10.1.1",
   })
   run({
      "cargo",
      "install",
      "--version",
      "0.31.0",
      "--locked",
      "--root",
      cache,
      "--no-default-features",
      "--features",
      "selene-lib/lua54",
      "selene",
   })
end

return main()

-- EOF

