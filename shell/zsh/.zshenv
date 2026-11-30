# Keep PATH entries unique (first copy wins); repeated entries made PATH long enough to break `uv run`.
typeset -U path PATH

export DOTFILES_PATH="$HOME/.dotfiles"
export DOTLY_PATH="$DOTFILES_PATH/modules/dotly"
export DOTLY_THEME="codely"
export ZIM_HOME="$DOTFILES_PATH/shell/zsh/.zim"

# uv
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/share/uv/tools:$PATH"
export PATH="$HOME/bin:$PATH"

export GPG_TTY=$(tty)
    

alias assume=". assume"
