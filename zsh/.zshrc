DISABLE_AUTO_UPDATE=true

# OS detection
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
if [[ "$OSTYPE" == linux* ]]; then
  # NVM
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

  # Keychain
  if (( $+commands[keychain] )) && [[ -f "$HOME/.ssh/personal_id_rsa" ]]; then
    keychain "$HOME/.ssh/personal_id_rsa"
    [[ -r "$HOME/.keychain/$HOST-sh" ]] && source "$HOME/.keychain/$HOST-sh"
  fi

  # IBus input method
  export GTK_IM_MODULE=ibus
  export QT_IM_MODULE=ibus
  export XMODIFIERS=@im=ibus
  export QT4_IM_MODULE=ibus
  export CLUTTER_IM_MODULE=ibus
  export GLFW_IM_MODULE=ibus

  # Conda
  if [[ -x "$HOME/anaconda3/bin/conda" ]] && __conda_setup=$("$HOME/anaconda3/bin/conda" shell.zsh hook 2>/dev/null); then
    eval "$__conda_setup"
  elif [[ -r "$HOME/anaconda3/etc/profile.d/conda.sh" ]]; then
    source "$HOME/anaconda3/etc/profile.d/conda.sh"
  elif [[ -d "$HOME/anaconda3/bin" ]]; then
    export PATH="$HOME/anaconda3/bin:$PATH"
  fi
  unset __conda_setup

elif [[ "$OSTYPE" == "darwin"* ]]; then
  [[ -d /opt/homebrew/bin ]] && export PATH="/opt/homebrew/bin:$PATH"
  [[ -d "$HOME/Library/Python/3.8/bin" ]] && export PATH="$HOME/Library/Python/3.8/bin:$PATH"
else
  echo 'Unknown OS!'
fi

# Editor
export EDITOR="nvim"
export LANG=en_US.UTF-8
[[ -n "$TTY" ]] && export GPG_TTY="$TTY"

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
setopt INC_APPEND_HISTORY        # Write immediately, not on shell exit
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicates first when trimming
setopt HIST_IGNORE_ALL_DUPS      # Delete old entry if new entry is a duplicate
setopt SHARE_HISTORY             # Share history between all sessions

# oh-my-zsh
ZSH_THEME="robbyrussell"
plugins=(git tmux zsh-completions vi-mode history-substring-search fzf docker-compose kubectl asdf kube-ps1)

[[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"
[[ -r "$ZSH/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "$ZSH/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Keep Zsh's default prompt until the Oh My Zsh helpers are available.
if (( $+functions[git_prompt_info] && $+functions[kube_ps1] )); then
  KUBE_PS1_SYMBOL_ENABLE=false
  NEWLINE=$'\n'
  ret_status="%(?:%{$fg_bold[green]%}➜ :%{$fg_bold[red]%}➜ )"
  PROMPT='%{$fg[green]%}%* |%{$fg[green]%}%p %{$fg[cyan]%}$(directory_prompt_info) %{$fg[blue]%}$(git_prompt_info)%{$fg[blue]%}$(kube_ps1)$(aws_prompt_info) ${NEWLINE}${ret_status} %{$reset_color%}'
  RPROMPT=''
fi

# Key bindings
if (( $+widgets[history-substring-search-up] )); then
  bindkey -M vicmd 'k' history-substring-search-up
  bindkey -M vicmd 'j' history-substring-search-down
fi

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND='rg --files --no-ignore --hidden --follow --glob "!{.git, node_modules}"'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_COMPLETION_TRIGGER=''
[[ -n "$fzf_default_completion" ]] && bindkey '^I' "$fzf_default_completion"
(( $+widgets[fzf-completion] )) && bindkey '^T' fzf-completion

# Go
export GOPATH=$HOME/go-workspace
export GOROOT=/usr/local/go
export GOBIN=$GOPATH/bin

# PATH — consolidated
export PATH=$GOROOT/bin:$GOBIN:$PATH
export PATH="$PATH:$HOME/.rvm/bin"
export PATH="$PATH:$HOME/.local/bin"

# asdf
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
fpath=(${ASDF_DATA_DIR:-$HOME/.asdf}/completions $fpath)
autoload -Uz compinit
if [[ -o interactive && -t 0 ]]; then
  compinit
else
  # Without a terminal, skip insecure completion paths instead of prompting.
  compinit -i
fi

# npm/yarn
if (( $+commands[npm] )) && npm_prefix=$(npm get prefix); then
  export PATH="$npm_prefix/bin:$PATH"
fi
unset npm_prefix

# Misc
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
if [[ -z "$NODE_EXTRA_CA_CERTS" && -r "$HOME/.certs/nscacert.pem" ]]; then
  export NODE_EXTRA_CA_CERTS="$HOME/.certs/nscacert.pem"
fi

# Aliases
alias heroku_pe='heroku accounts:set personal'
alias heroku_eh='heroku accounts:set eh'

# granted
export GRANTED_DISABLE_PROMPT=true
(( $+commands[assume] )) && alias assume='source "${commands[assume]}"'

# Shell functions, one file per topic (prompt, git, claude) in zsh/functions/.
# Must stay after oh-my-zsh: git.zsh replaces the git plugin's `gco` alias.
# ${(%):-%x}:A resolves the shared config's symlink to this repo, wherever it is cloned.
autoload -Uz add-zsh-hook
for f in ${${(%):-%x}:A:h}/functions/*.zsh(N); do source "$f"; done
unset f

# Local environment and aliases
[[ -r ~/.env_variables ]] && source ~/.env_variables
[[ -r ~/.zsh_aliases ]] && source ~/.zsh_aliases

bindkey -e   # Use emacs key bindings (standard)
