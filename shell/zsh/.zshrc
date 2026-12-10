#!/usr/bin/env zsh
# Uncomment for debuf with `zprof`
# zmodload zsh/zprof

# ZSH Ops
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FCNTL_LOCK
setopt +o nomatch
# setopt autopushd

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)

# Set degit as default tool for Zim modules
zstyle ':zim:zmodule' use 'degit'

# Completion paths (before Zim so completion module picks them up)
fpath=(~/.grok/completions/zsh "$DOTFILES_PATH/shell/zsh/themes" "$DOTFILES_PATH/shell/zsh/completions" "$DOTLY_PATH/shell/zsh/themes" "$DOTLY_PATH/shell/zsh/completions" $fpath)

# Start Zim
source "$ZIM_HOME/init.zsh"

# Async mode for autocompletion
ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_HIGHLIGHT_MAXLENGTH=300

source "$DOTFILES_PATH/shell/init.sh"

export STARSHIP_CONFIG="$DOTFILES_PATH/shell/starship/starship.toml"
eval "$(starship init zsh)"

source "$DOTLY_PATH/shell/zsh/bindings/dot.zsh"
source "$DOTLY_PATH/shell/zsh/bindings/reverse_search.zsh"
source "$DOTFILES_PATH/shell/zsh/key-bindings.zsh"
export PATH="$HOME/.local/bin:$PATH"


# Herd injected PHP 8.4 configuration.
export HERD_PHP_84_INI_SCAN_DIR="/Users/rafix/Library/Application Support/Herd/config/php/84/"


# Herd injected PHP binary.
export PATH="/Users/rafix/Library/Application Support/Herd/bin/":$PATH


# Herd injected PHP 8.3 configuration.
export HERD_PHP_83_INI_SCAN_DIR="/Users/rafix/Library/Application Support/Herd/config/php/83/"


# Herd injected PHP 8.2 configuration.
export HERD_PHP_82_INI_SCAN_DIR="/Users/rafix/Library/Application Support/Herd/config/php/82/"


# Herd injected PHP 8.5 configuration.
export HERD_PHP_85_INI_SCAN_DIR="/Users/rafix/Library/Application Support/Herd/config/php/85/"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/rafix/.lmstudio/bin"
# End of LM Studio CLI section


# Added by Antigravity
export PATH="/Users/rafix/.antigravity/antigravity/bin:$PATH"
export PATH="/opt/homebrew/sbin:$PATH"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# bun completions
[ -s "/Users/rafix/.bun/_bun" ] && source "/Users/rafix/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
# Prefer Cursor agent over Grok's `agent` symlink
export PATH="$HOME/.local/bin:$PATH"
# <<< grok installer <<<

# Entire CLI shell completion (compinit is handled by zimfw/completion)
command -v entire >/dev/null && source <(entire completion zsh)

# mise: put mise-managed tools (node, ...) on PATH
eval "$(mise activate zsh)"
