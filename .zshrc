# Pywal colors
(cat ~/.cache/wal/sequences &)

# Plugins
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Autosuggestion color
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#a3a39f"

# History
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt hist_ignore_dups

# Aliases
alias ls='ls --color=auto'
alias ll='ls -la --color=auto'
alias vim='vim'
eval "$(starship init zsh)"
