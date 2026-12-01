local gh = function(r) return "https://github.com/" .. r end

vim.pack.add({
  gh("nvim-mini/mini.icons"),
  gh("ibhagwan/fzf-lua"),
  gh("lewis6991/gitsigns.nvim"),
  gh("stevearc/conform.nvim"),
  gh("neovim/nvim-lspconfig"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
}, { confirm = false })

-- Icons for fzf-lua and anything else that looks for nvim-web-devicons
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Find (fzf + ripgrep are installed via brew)
local fzf = require("fzf-lua")
fzf.setup({ "default-title", winopts = { preview = { layout = "flex" } } })
local map = vim.keymap.set
map("n", "<leader><space>", fzf.files, { desc = "Files" })
map("n", "<leader>/", fzf.live_grep, { desc = "Grep" })
map("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>fr", fzf.resume, { desc = "Resume" })
map("n", "<leader>fo", fzf.oldfiles, { desc = "Recent" })
map("n", "<leader>fd", fzf.diagnostics_workspace, { desc = "Diagnostics" })
map("n", "<leader>fg", fzf.git_status, { desc = "Git changes" })
map("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Symbols" })
map({ "n", "x" }, "<leader>fw", fzf.grep_cword, { desc = "Grep word" })

-- Git: marks for what agents changed, plus hunk actions
require("gitsigns").setup({
  on_attach = function(b)
    local gs = require("gitsigns")
    local m = function(k, f, d) vim.keymap.set("n", k, f, { buffer = b, desc = d }) end
    m("]h", function() gs.nav_hunk("next") end, "Next hunk")
    m("[h", function() gs.nav_hunk("prev") end, "Prev hunk")
    m("<leader>hp", gs.preview_hunk, "Preview hunk")
    m("<leader>hr", gs.reset_hunk, "Reset hunk")
    m("<leader>hb", gs.blame_line, "Blame line")
    m("<leader>hd", gs.diffthis, "Diff vs index")
  end,
})

-- Format on save with whatever is installed; unavailable formatters are skipped.
require("conform").setup({
  notify_on_error = false,
  formatters_by_ft = {
    terraform = { "terraform_fmt" }, ["terraform-vars"] = { "terraform_fmt" }, hcl = { "terraform_fmt" },
    lua = { "stylua" },
    python = { "ruff_fix", "ruff_format" },
    sh = { "shfmt" }, bash = { "shfmt" },
    javascript = { "prettier" }, typescript = { "prettier" }, typescriptreact = { "prettier" },
    json = { "prettier" }, jsonc = { "prettier" }, markdown = { "prettier" },
    -- yaml is left alone on purpose: gitops/CloudFormation diffs stay minimal.
  },
  format_on_save = { timeout_ms = 1500, lsp_format = "fallback" },
})
vim.api.nvim_create_user_command("FormatToggle", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("autoformat " .. (vim.g.disable_autoformat and "off" or "on"))
end, {})

-- Highlighting: bundled parsers always; the rest via nvim-treesitter when tree-sitter CLI exists.
local ts_langs = { "terraform", "hcl", "typescript", "tsx", "javascript", "python", "bash", "yaml", "json", "go", "dockerfile", "toml", "diff", "git_rebase", "gitcommit" }
if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install(ts_langs)
end
vim.api.nvim_create_autocmd("FileType", {
  callback = function(a) pcall(vim.treesitter.start, a.buf) end,
})
