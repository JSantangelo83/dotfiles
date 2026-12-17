-- custom/configs/null-ls.lua

local null_ls = require "null-ls"

local formatting = null_ls.builtins.formatting

local sources = {
   formatting.prettier,
   formatting.stylua,
   -- shellcheck diagnostics come from bashls (none-ls dropped the builtin)
   formatting.shfmt,
}

null_ls.setup {
   debug = true,
   sources = sources,
}
