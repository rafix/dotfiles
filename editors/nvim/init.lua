-- Neovim config: native vim.pack + built-in LSP (Neovim 0.12+). No distro.
-- Tuned for: Terraform/AWS, TypeScript, Python, shell, YAML; agents editing files beside nvim.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.o
o.number, o.relativenumber, o.signcolumn, o.cursorline = true, true, "yes", true
o.scrolloff, o.sidescrolloff, o.wrap, o.linebreak = 8, 8, false, true
o.ignorecase, o.smartcase = true, true
o.splitright, o.splitbelow = true, true
o.undofile, o.swapfile = true, false
o.updatetime, o.timeoutlen = 250, 400
o.expandtab, o.shiftwidth, o.tabstop = true, 2, 2
-- termguicolors off: use the terminal's 16 ANSI colors, so nvim follows the Rex theme.
o.termguicolors, o.mouse, o.confirm = false, "a", true
o.inccommand, o.completeopt = "split", "menu,menuone,noselect,fuzzy"
o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.clipboard = "unnamedplus"
o.winborder = "rounded"

-- Agents rewrite files while they are open here: pick up changes quickly and quietly.
o.autoread = true
local aug = vim.api.nvim_create_augroup("user", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  group = aug,
  command = "if mode() !~# '[cr!]' && getcmdwintype() == '' | checktime | endif",
})
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = aug,
  callback = function(a) vim.notify("Reloaded " .. vim.fn.fnamemodify(a.file, ":.") .. " (changed on disk)") end,
})
vim.api.nvim_create_autocmd("TextYankPost", { group = aug, callback = function() vim.hl.on_yank() end })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = aug,
  desc = "Jump to last position",
  callback = function(a)
    local m = vim.api.nvim_buf_get_mark(a.buf, '"')
    if m[1] > 0 and m[1] <= vim.api.nvim_buf_line_count(a.buf) then pcall(vim.api.nvim_win_set_cursor, 0, m) end
  end,
})

vim.filetype.add({
  extension = { tf = "terraform", tfvars = "terraform-vars", hcl = "hcl", gotmpl = "gotmpl" },
  pattern = {
    [".*/%.github/workflows/.*%.ya?ml"] = "yaml.ghactions",
    [".*/docker%-compose[^/]*%.ya?ml"] = "yaml.docker-compose",
    [".*/compose%.ya?ml"] = "yaml.docker-compose",
    [".*/%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    [".*/values[^/]*%.ya?ml"] = "yaml.helm-values",
  },
})

-- No remote-plugin providers in use: skip their health warnings.
for _, p in ipairs({ "node", "perl", "python3", "ruby" }) do vim.g["loaded_" .. p .. "_provider"] = 0 end

local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
map("v", "J", ":m '>+1<cr>gv=gv", { silent = true })
map("v", "K", ":m '<-2<cr>gv=gv", { silent = true })
map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, { desc = "Next diagnostic" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, { desc = "Prev diagnostic" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Hand a location to the agent: "path/from/repo/root:line" (visual: path:start-end).
local function repo_path()
  local abs = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(abs, ".git") or vim.uv.cwd()
  return vim.fs.relpath(root, abs) or abs
end
map("n", "<leader>yp", function()
  local ref = repo_path() .. ":" .. vim.fn.line(".")
  vim.fn.setreg("+", ref); vim.notify(ref)
end, { desc = "Copy path:line" })
map("x", "<leader>yp", function()
  local a, b = vim.fn.line("v"), vim.fn.line(".")
  local ref = ("%s:%d-%d"):format(repo_path(), math.min(a, b), math.max(a, b))
  vim.fn.setreg("+", ref); vim.notify(ref)
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end, { desc = "Copy path:start-end" })

require("plugins")
require("lsp")
