-- Servers are enabled only when their binary exists, so a missing tool never errors.
-- Install the missing ones with: brew bundle --file=~/.dotfiles/editors/nvim/Brewfile
local servers = {
  terraformls = "terraform-ls",
  vtsls = "vtsls",
  basedpyright = "basedpyright-langserver",
  ruff = "ruff",
  bashls = "bash-language-server",
  yamlls = "yaml-language-server",
  lua_ls = "lua-language-server",
  gopls = "gopls",
}

vim.lsp.config("lua_ls", { settings = { Lua = { runtime = { version = "LuaJIT" }, diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } } } })
vim.lsp.config("yamlls", { settings = { yaml = { keyStorage = "none", format = { enable = false } } } })
vim.lsp.config("ruff", { on_attach = function(c) c.server_capabilities.hoverProvider = false end })

for name, bin in pairs(servers) do
  if vim.fn.executable(bin) == 1 then vim.lsp.enable(name) end
end

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { severity = { min = vim.diagnostic.severity.WARN }, spacing = 2 },
  signs = true,
  float = { border = "rounded", source = true },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(a)
    local m = function(k, f, d) vim.keymap.set("n", k, f, { buffer = a.buf, desc = d }) end
    m("gd", vim.lsp.buf.definition, "Definition")
    m("gD", vim.lsp.buf.declaration, "Declaration")
    -- defaults already give: K hover, grr refs, gri impl, grn rename, gra code action, gO symbols
    local c = vim.lsp.get_client_by_id(a.data.client_id)
    -- Built-in completion: popup appears as you type. <C-n>/<C-p> move, <C-y> accepts, <C-e> closes.
    if c and c:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, c.id, a.buf, { autotrigger = true })
      vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, { buffer = a.buf, desc = "Trigger completion" })
    end
    if c and c:supports_method("textDocument/inlayHint") then vim.lsp.inlay_hint.enable(true, { bufnr = a.buf }) end
  end,
})
