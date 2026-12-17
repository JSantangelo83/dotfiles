-- Replacement for NvChad v2.0's nvchad.lsp + nvchad.signature, which use APIs
-- deprecated/removed in nvim 0.11+ (vim.lsp.with, sign_define for diagnostics,
-- get_active_clients, make_position_params without encoding).
-- Same behaviour: diagnostic icons, bordered hover/signature, signature popup
-- while typing after a trigger character.

local M = {}

local sev = vim.diagnostic.severity
vim.diagnostic.config {
  virtual_text = { prefix = "" },
  signs = {
    text = {
      [sev.ERROR] = "󰅙",
      [sev.WARN] = "",
      [sev.INFO] = "󰋼",
      [sev.HINT] = "󰌵",
    },
    numhl = {
      [sev.ERROR] = "DiagnosticSignError",
      [sev.WARN] = "DiagnosticSignWarn",
      [sev.INFO] = "DiagnosticSignInfo",
      [sev.HINT] = "DiagnosticSignHint",
    },
  },
  underline = true,
  update_in_insert = false,
}

-- bordered hover / signature help (vim.lsp.with is deprecated)
local hover, signature_help = vim.lsp.buf.hover, vim.lsp.buf.signature_help
vim.lsp.buf.hover = function(opts)
  return hover(vim.tbl_extend("keep", opts or {}, { border = "single" }))
end
vim.lsp.buf.signature_help = function(opts)
  return signature_help(vim.tbl_extend("keep", opts or {}, { border = "single", focusable = false, focus = false }))
end

-- bordered :LspInfo window (only exists in older lspconfig)
local ok, win = pcall(require, "lspconfig.ui.windows")
if ok and win.default_opts then
  local default_opts = win.default_opts
  win.default_opts = function(options)
    local opts = default_opts(options)
    opts.border = "single"
    return opts
  end
end

local function triggered(bufnr)
  local line = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2])
  local cur, prev = line:sub(-1), line:sub(-2, -2)
  for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr, method = "textDocument/signatureHelp" }) do
    local triggers = (client.server_capabilities.signatureHelpProvider or {}).triggerCharacters or {}
    for _, c in ipairs(triggers) do
      if cur == c or (cur == " " and prev == c) then
        return true
      end
    end
  end
  return false
end

M.signature_setup = function(client, bufnr)
  local config = require("core.utils").load_config().ui.lsp.signature
  if config.disabled or not client.server_capabilities.signatureHelpProvider then
    return
  end
  local group = vim.api.nvim_create_augroup("LspSignature" .. bufnr, { clear = true })
  vim.api.nvim_create_autocmd("TextChangedI", {
    group = group,
    buffer = bufnr,
    callback = function()
      if triggered(bufnr) then
        vim.lsp.buf.signature_help { silent = config.silent, anchor_bias = "above" }
      end
    end,
  })
end

return M
