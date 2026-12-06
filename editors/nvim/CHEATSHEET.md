# Neovim cheatsheet

Native config: `vim.pack` + built-in LSP + built-in completion (Neovim 0.12+). No distro.

**Leader is `Space`.** Press `Space` (or `g`, `z`, `[`, `]`, `Ctrl-w`, `"`, `'`) and wait: mini.clue shows what can follow.

Setup on a new machine:

```bash
up                                                      # main Brewfile includes the LSPs, formatters, tree-sitter CLI
dot symlinks apply                                      # ~/.config/nvim -> editors/nvim
nvim                                                    # first launch installs plugins + parsers
```

Update plugins: `:lua vim.pack.update()` (review, then `:w` to apply). Lockfile: `nvim-pack-lock.json`.

---

## 1. Modes

| Mode | Enter | Leave |
|------|-------|-------|
| Normal | default | — |
| Insert | `i` before / `a` after / `o` new line below / `O` above / `I` `A` line start/end | `Esc` |
| Visual | `v` char / `V` line / `Ctrl-v` block | `Esc` |
| Command | `:` | `Esc` / `Enter` |

Live in Normal mode. Insert is only for typing text.

## 2. Moving

| Keys | Move |
|------|------|
| `h j k l` | left / down / up / right (prefix a count: `5j`) |
| `w` / `b` / `e` | next word / back / end of word (`W B E` = whitespace-separated) |
| `0` / `^` / `$` | line start / first non-blank / line end |
| `f{c}` / `t{c}` | to / till char on line; `;` repeat, `,` reverse |
| `gg` / `G` / `42G` | top / bottom / line 42 |
| `{` / `}` | previous / next paragraph |
| `%` | matching bracket |
| `Ctrl-d` / `Ctrl-u` | half page down / up |
| `/text` `n` `N` | search, next, previous (`Esc` clears highlight) |
| `*` | search word under cursor |
| `Ctrl-o` / `Ctrl-i` | jump back / forward (after `gd`, searches, etc.) |

## 3. Editing: operator + motion / text object

Grammar: **operator** + **motion or text object**. Learn this once, it multiplies.

| Operator | | Text object | |
|---|---|---|---|
| `d` | delete | `iw` / `aw` | inner / a word |
| `c` | change (delete + insert) | `i"` / `a"` | inside / around quotes |
| `y` | yank (copy) | `i(` `i{` `i[` | inside brackets |
| `>` `<` | indent | `ip` | paragraph |
| `gc` | toggle comment | `it` | inside HTML tag |

Examples: `ciw` change word · `di(` empty parens · `ya"` copy quoted string · `dap` delete paragraph · `gcip` comment paragraph · `gcc` comment line.

| Keys | Action |
|------|--------|
| `dd` / `cc` / `yy` | delete / change / yank line |
| `p` / `P` | paste after / before |
| `x` | delete char |
| `u` / `Ctrl-r` | undo / redo (undo persists across sessions) |
| `.` | **repeat last change** |
| `J` / `K` (Visual) | move selected lines down / up |

## 4. Completion (built-in)

Popup appears as you type in LSP buffers.

| Keys (Insert) | Action |
|------|--------|
| `Ctrl-n` / `Ctrl-p` | next / previous item |
| `Ctrl-y` | accept |
| `Ctrl-e` | close menu |
| `Ctrl-Space` | open menu manually |
| `Tab` / `Shift-Tab` | jump between snippet fields |
| `Ctrl-s` | signature help |
| `Ctrl-x Ctrl-f` | complete file path |

## 5. Find (fzf-lua)

### Files by name

| Keys | Action |
|------|--------|
| `Space Space` | all project files (respects `.gitignore`) |
| `Space fo` | recently opened files |
| `Space fb` | open buffers |
| `Space fg` | git changed files |

Matching is fuzzy: `usrctl` finds `user_controller.go`. Refine with:
`'word` exact · `^src` starts with · `.go$` ends with · `!test` exclude · combine with spaces: `.go$ !_test handler`.

### Content

| Keys | Action |
|------|--------|
| `Space /` | live grep the whole project (ripgrep, regex: `func \w+Handler`) |
| `Space fw` | grep word under cursor (Visual: the selection) |
| `Space fs` | symbols in current file (LSP) |
| `Space fd` | workspace diagnostics |
| `/text` | search current file (`n` / `N` next / prev, `*` word under cursor) |

Limit `Space /` to some files with ` -- ` + a glob: `TODO -- *.go`.

### Inside any picker

| Keys | Action |
|------|--------|
| `Ctrl-j` / `Ctrl-k` | move down / up |
| `Enter` | open |
| `Ctrl-v` / `Ctrl-s` | open in vertical / horizontal split |
| `Tab` | select multiple |
| `Alt-a` | select / unselect all |
| `Alt-q` | send selected to the quickfix list |
| `Shift-↓` / `Shift-↑` | scroll preview |
| `F1` | show all picker keys |
| `Esc` | close |
| `Space fr` | reopen the last picker where you left it |

### Replace across the project

1. `Space /` and type the text.
2. `Alt-a` then `Alt-q` to send every match to the quickfix list.
3. `:cdo s/old/new/g | update` replaces in each match and saves.

Step through matches instead with `:cnext` / `:cprev` (`:copen` shows the list).

## 6. Files (oil.nvim)

`-` opens the current file's directory as a buffer. Edit it like text: rename a line to rename the file, `dd` to delete, add a line ending in `/` to create a folder. `:w` applies. `Enter` opens, `-` goes up.

## 7. LSP

| Keys | Action |
|------|--------|
| `gd` / `gD` | definition / declaration |
| `grr` | references |
| `gri` | implementation |
| `grt` | type definition |
| `gO` | document symbols |
| `K` | hover docs (`K` again to enter the float) |
| `grn` | rename |
| `gra` | code action (quick fixes, organize imports) |
| `]d` / `[d` | next / previous diagnostic |
| `Space e` | diagnostics for current line |

Format on save is on (Go: goimports + gofumpt · Python: ruff fix + format · TS/JS/JSON/MD: prettier · Terraform: terraform fmt · shell: shfmt · Lua: stylua). YAML is never formatted. `:FormatToggle` turns it off/on.

## 8. Git (gitsigns)

| Keys | Action |
|------|--------|
| `]h` / `[h` | next / previous changed hunk |
| `Space hp` | preview hunk |
| `Space hr` | reset hunk (discard change) |
| `Space hb` | blame line |
| `Space hd` | diff file vs index |

Handy for reviewing what an agent just changed: open the file, `]h` through the hunks.

## 9. Windows and buffers

| Keys | Action |
|------|--------|
| `:vs` / `:sp` | vertical / horizontal split |
| `Ctrl-w h/j/k/l` | move between windows |
| `Ctrl-w q` / `Ctrl-w o` | close window / close all others |
| `Ctrl-^` | toggle last two files |
| `:bd` | close buffer |

## 10. This config's extras

| Keys | Action |
|------|--------|
| `Space w` | write file |
| `Space y` | yank to system clipboard (clipboard is shared anyway) |
| `Space yp` | copy `path:line` (Visual: `path:start-end`) to paste into an agent |
| `Space m` | toggle markdown rendering (on by default in `.md` files) |
| `Esc` | clear search highlight |

Files changed on disk (by an agent) reload automatically.

---

## 7-day practice plan

`:Tutor` first if you have never used Vim (30 min).

| Day | Focus | Practice |
|-----|-------|----------|
| 1 | Modes + moving | Navigate a real file with `hjkl`, `w b e`, `0 $`, `gg G`, `/search`. No arrow keys, no mouse. |
| 2 | Operators | `ciw`, `dd`, `yy p`, `u`, `.`. Rename a variable 5 times by `*` then `ciw` + `n .`. |
| 3 | Text objects | `di(`, `ci"`, `yap`, `gcip`. Edit a function's arguments without Visual mode. |
| 4 | Finding | Open files only with `Space Space`, `Space /`, `Space fo`. Use `-` to create/rename a file. |
| 5 | LSP | In a Go/TS/Python repo: `gd`, `Ctrl-o` back, `grr`, `K`, `grn`, `gra`. Accept completions with `Ctrl-y`. |
| 6 | Git + agents | Let an agent edit a file; review it with `]h` + `Space hp`, revert one with `Space hr`. Send a location with `Space yp`. |
| 7 | Full session | One real task end-to-end in nvim. Whenever stuck, press `Space` and wait. |

Stuck? `:help <topic>` (e.g. `:help ciw`, `:help lsp-defaults`) or `Space` and read the hints.
