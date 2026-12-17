-- on_attach/capabilities are applied to all servers via vim.lsp.config("*")
-- in plugins/configs/lspconfig.lua; server definitions come from nvim-lspconfig's lsp/ dir.
vim.lsp.enable { "html", "cssls", "clangd", "bashls", "pyright" }
