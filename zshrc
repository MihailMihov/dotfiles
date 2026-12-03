setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS

HISTSIZE=1000000000
SAVEHIST=1000000000

autoload -Uz compinit && compinit

source <(fzf --zsh)

source <(COMPLETE=zsh jj)

source <(direnv hook zsh)

export CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=1
