local gh = function(r) return "https://github.com/" .. r end

vim.pack.add({
  gh("nvim-mini/mini.icons"),
  gh("nvim-mini/mini.clue"),
  gh("stevearc/oil.nvim"),
  gh("MeanderingProgrammer/render-markdown.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("lewis6991/gitsigns.nvim"),
  gh("stevearc/conform.nvim"),
  gh("neovim/nvim-lspconfig"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
}, { confirm = false })

-- Icons for fzf-lua and anything else that looks for nvim-web-devicons
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Key hints: press <Space>, g, z, [, ], <C-w>, " or ' and wait to see what follows.
local miniclue = require("mini.clue")
miniclue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" }, { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" }, { mode = "x", keys = "g" },
    { mode = "n", keys = "z" }, { mode = "x", keys = "z" },
    { mode = "n", keys = "[" }, { mode = "n", keys = "]" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = "'" }, { mode = "n", keys = "`" },
    { mode = "n", keys = '"' }, { mode = "x", keys = '"' },
    { mode = "i", keys = "<C-r>" }, { mode = "c", keys = "<C-r>" },
    { mode = "i", keys = "<C-x>" },
  },
  clues = {
    { mode = "n", keys = "<Leader>f", desc = "+Find" },
    { mode = "n", keys = "<Leader>h", desc = "+Git hunk" },
    { mode = "n", keys = "<Leader>y", desc = "+Yank" },
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
  window = { delay = 300 },
})

-- Files: "-" opens the current file's directory as an editable buffer (rename/delete by editing text, :w to apply).
require("oil").setup({ view_options = { show_hidden = true } })
vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })

-- Markdown: render headings, tables, code blocks in the buffer; raw text shows on the cursor line.
require("render-markdown").setup({ completions = { lsp = { enabled = true } } })
vim.keymap.set("n", "<leader>m", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle markdown render" })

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
    go = { "goimports", "gofumpt" },
    sh = { "shfmt" }, bash = { "shfmt" },
    javascript = { "prettier" }, typescript = { "prettier" }, typescriptreact = { "prettier" },
    json = { "prettier" }, jsonc = { "prettier" }, markdown = { "prettier" },
    -- yaml is left alone on purpose: gitops/CloudFormation diffs stay minimal.
  },
  format_on_save = function()
    if vim.g.disable_autoformat then return end
    return { timeout_ms = 1500, lsp_format = "fallback" }
  end,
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
