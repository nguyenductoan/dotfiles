DISABLE_AUTO_UPDATE=true

# OS detection
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  export ZSH=/home/$USER/.oh-my-zsh

  # NVM
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

  # Keychain
  /usr/bin/keychain $HOME/.ssh/personal_id_rsa
  source $HOME/.keychain/$(hostname)-sh

  # IBus input method
  export GTK_IM_MODULE=ibus
  export QT_IM_MODULE=ibus
  export XMODIFIERS=@im=ibus
  export QT4_IM_MODULE=ibus
  export CLUTTER_IM_MODULE=ibus
  export GLFW_IM_MODULE=ibus

  # Conda
  __conda_setup="$('/home/ndt/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
  if [ $? -eq 0 ]; then
    eval "$__conda_setup"
  else
    if [ -f "/home/ndt/anaconda3/etc/profile.d/conda.sh" ]; then
      . "/home/ndt/anaconda3/etc/profile.d/conda.sh"
    else
      export PATH="/home/ndt/anaconda3/bin:$PATH"
    fi
  fi
  unset __conda_setup

elif [[ "$OSTYPE" == "darwin"* ]]; then
  export ZSH=/Users/$USER/.oh-my-zsh
  export PATH=/opt/homebrew/bin:$PATH
  export PATH=/Users/$USER/Library/Python/3.8/bin:$PATH
else
  echo 'Unknown OS!'
fi

# Editor
export EDITOR="nvim"
export LANG=en_US.UTF-8
export GPG_TTY=$(tty)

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

source $HOME/.cargo/env
source $ZSH/oh-my-zsh.sh
source $ZSH/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Prompt
KUBE_PS1_SYMBOL_ENABLE=false
NEWLINE=$'\n'
ret_status="%(?:%{$fg_bold[green]%}➜ :%{$fg_bold[red]%}➜ )"
PROMPT='%{$fg[green]%}%* |%{$fg[green]%}%p %{$fg[cyan]%}$(directory_prompt_info) %{$fg[blue]%}$(git_prompt_info)%{$fg[blue]%}$(kube_ps1)$(aws_prompt_info) ${NEWLINE}${ret_status} %{$reset_color%}'
RPROMPT=''

# Key bindings
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND='rg --files --no-ignore --hidden --follow --glob "!{.git, node_modules}"'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_COMPLETION_TRIGGER=''
bindkey '^I' $fzf_default_completion
bindkey '^T' fzf-completion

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
autoload -Uz compinit && compinit

# npm/yarn
export PATH=$(npm get prefix)/bin:$PATH

# Misc
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
export NODE_EXTRA_CA_CERTS="$HOME/.certs/nscacert.pem"

# Aliases
alias heroku_pe='heroku accounts:set personal'
alias heroku_eh='heroku accounts:set eh'

# granted
export GRANTED_DISABLE_PROMPT=true
alias assume="source $(brew --prefix)/bin/assume"

# Shell functions, one file per topic (prompt, git, claude) in zsh/functions/.
# Must stay after oh-my-zsh: git.zsh replaces the git plugin's `gco` alias.
# ${(%):-%x}:A resolves the ~/.zshrc symlink to this repo, wherever it is cloned.
for f in ${${(%):-%x}:A:h}/functions/*.zsh(N); do source "$f"; done
unset f

# Environment variables and secrets
if [ -f ~/.env_variables ]; then
  source ~/.env_variables
else
  print "404: ~/.env_variables not found."
fi

# Aliases file
if [ -f ~/.zsh_aliases ]; then
  source ~/.zsh_aliases
else
  print "404: ~/.zsh_aliases not found."
fi

# Prevent terminal resize (e.g. tmux zoom) from eating the last output line.
# ZLE miscounts prompt height by 1 when the prompt wraps, so it moves the cursor
# up one row too many on SIGWINCH. The blank line is sacrificed instead of real output.
function _precmd_blank_line() { echo }
add-zsh-hook precmd _precmd_blank_line

bindkey -e   # Use emacs key bindings (standard)
# aikido-endpoint-cert-config-start
# Allow Node.js tooling to trust the SafeChain MITM CA while preserving public roots.
export NODE_EXTRA_CA_CERTS="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-node-combined-ca.pem"
case "${NODE_OPTIONS:-}" in
  *--use-openssl-ca*) unset NODE_USE_SYSTEM_CA ;;
  *) export NODE_USE_SYSTEM_CA=1 ;;
esac
# aikido-endpoint-cert-config-end
# aikido-endpoint-pip-cert-config-start
# Allow Python package managers to trust the SafeChain MITM CA while preserving user-provided roots.
export PIP_CERT="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
export REQUESTS_CA_BUNDLE="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
export POETRY_CERTIFICATES_PYPI_CERT="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
export UV_SYSTEM_CERTS=true
# aikido-endpoint-pip-cert-config-end
# aikido-endpoint-ruby-cert-config-start
# Allow Ruby Bundler to trust the SafeChain MITM CA while preserving public roots.
export BUNDLE_SSL_CA_CERT="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-ruby-combined-ca.pem"
# aikido-endpoint-ruby-cert-config-end
# aikido-endpoint-curl-cert-config-v2-start
# Allow curl and other OpenSSL-linked tools to trust the SafeChain MITM CA while preserving the system roots.
export SSL_CERT_FILE="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-openssl-combined-ca.pem"
export CURL_CA_BUNDLE="/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-openssl-combined-ca.pem"
# aikido-endpoint-curl-cert-config-v2-end
