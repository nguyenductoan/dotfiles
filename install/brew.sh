#!/bin/sh

if test ! $(which brew); then
    echo "Installing homebrew"
    ruby -e "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install)"
fi

echo -e "\n\nInstalling homebrew packages..."
echo "=============================="

formulas=(
    # flags should pass through the the `brew list check`
    ack
    git-delta   # git pager: git/delta.gitconfig
    diffnav     # diff pager with file tree: config/diffnav/config.yml
    fzf
    fd          # project lister for `p` and tmux-sessionizer
    zoxide      # `z`/`zi` frecency jumping (zsh/functions/projects.zsh)
    git
    highlight
    markdown
    neovim/neovim/neovim
    the_silver_searcher
    zsh
    zsh-completions
    zsh-autosuggestions
    zsh-history-substring-search
    tmux
    reattach-to-user-namespace
    wget
    ctags
    python3
    imagemagick

    mysql
    redis
    elasticsearch
)

for formula in "${formulas[@]}"; do
    if brew list "$formula" > /dev/null 2>&1; then
        echo "$formula already installed... skipping."
    else
        brew install $formula
    fi
    echo -e "\n\n"
done

echo "Start mysql service"
brew services start mysql

echo "installing neovim"
pip3 install neovim

echo "installing java"
brew cask install java

echo "installing Oh My Zsh via wget"
sh -c "$(wget https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh -O -)"

# To install useful key bindings and fuzzy completion (fzf):
# "/usr/local" if brew prefix (print the prefix by: brew --prefix)
/usr/local/opt/fzf/install

echo "alias ctags (ref: http://www.gmarik.info/blog/2010/ctags-on-OSX/)
alias ctags="`brew --prefix`/bin/ctags"

