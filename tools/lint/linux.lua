-- SPDX-FileCopyrightText: 2026 Rafael V. Volkmer <rafael.v.volkmer@gmail.com>
-- SPDX-License-Identifier: MIT

--- Return verified Linux x86-64 release archives for the repository checks.
-- @return table: command names, release coordinates and SHA-256 digests.
local function releases()
   return {
      {
         name = "actionlint",
         release = "rhysd/actionlint/releases/download/v1.7.12",
         file = "actionlint_1.7.12_linux_amd64.tar.gz",
         executable = "actionlint",
         sha256 = "8aca8db96f1b94770f1b0d72b6dddcb1"
            .. "ebb8123cb3712530b08cc387b349a3d8",
      },
      {
         name = "ec",
         release = "editorconfig-checker/editorconfig-checker"
            .. "/releases/download/v3.11.2",
         file = "ec-linux-amd64.tar.gz",
         executable = "bin/ec-linux-amd64",
         sha256 = "bc815e5b3b1891a0ee9e1242fe347531"
            .. "2655f8b0f4c4a79510be0a009294571a",
      },
      {
         name = "gitleaks",
         release = "gitleaks/gitleaks/releases/download/v8.30.1",
         file = "gitleaks_8.30.1_linux_x64.tar.gz",
         executable = "gitleaks",
         sha256 = "551f6fc83ea457d62a0d98237cbad105"
            .. "af8d557003051f41f3e7ca7b3f2470eb",
      },
      {
         name = "lychee",
         release = "lycheeverse/lychee/releases/download/lychee-v0.24.1",
         file = "lychee-x86_64-unknown-linux-gnu.tar.gz",
         executable = "lychee-x86_64-unknown-linux-gnu/lychee",
         sha256 = "3ecad9a6e5ec42efaa9cdbdbad2406fd"
            .. "eef11ee38f7774aaf038f981d3248684",
      },
      {
         name = "typos",
         release = "crate-ci/typos/releases/download/v1.46.0",
         file = "typos-v1.46.0-x86_64-unknown-linux-musl.tar.gz",
         executable = "typos",
         sha256 = "c62a626df385c96574743fd4974aeb27"
            .. "1a41a67d080a0398e36e1a42782f614a",
      },
      {
         name = "vale",
         release = "vale-cli/vale/releases/download/v3.18.0",
         file = "vale_3.18.0_Linux_64-bit.tar.gz",
         executable = "vale",
         sha256 = "a6f71a75a12fe689345b754f2412b903"
            .. "67fe33648abb7d200fa19eaadc2dbf6d",
      },
      {
         name = "stylua",
         release = "JohnnyMorganz/StyLua/releases/download/v2.5.2",
         file = "stylua-linux-x86_64.zip",
         executable = "stylua",
         sha256 = "bcb0d855e91f102f28a370e850f8566b"
            .. "3b44b79e6274d806ea5246837c0fd5ab",
      },
      {
         name = "lua-language-server",
         release = "LuaLS/lua-language-server/releases/download/3.19.1",
         file = "lua-language-server-3.19.1-linux-x64.tar.gz",
         executable = "bin/lua-language-server",
         sha256 = "e9235d2d72ef55bc41cf8c99cda2ed64"
            .. "777682024b4bb81f5dea425060c5cbb8",
      },
      {
         name = "zizmor",
         release = "zizmorcore/zizmor/releases/download/v1.29.0",
         file = "zizmor-x86_64-unknown-linux-gnu.tar.gz",
         executable = "zizmor",
         sha256 = "dd96df044a6e8538d5f423790f453bdd"
            .. "03d49e5b2bcc38214acc41a2f1297839",
      },
   }
end

return releases()

-- EOF

