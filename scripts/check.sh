#!/usr/bin/env bash
# Exercise the shared install with disposable homes, including spaces in paths.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD

for script in install/symlink.sh scripts/check.sh scripts/tmux-sessionizer \
              scripts/herdr/herdr-project scripts/herdr/herdr-tag ws/ws; do
  /bin/bash -n "$script"
done
sh -n scripts/herdr/herdr-nav
for script in zsh/.zshrc zsh/functions/*.zsh; do
  zsh -fn "$script"
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'echo "Check failed at line $LINENO: $BASH_COMMAND" >&2' ERR

for scenario in fresh migration; do
  echo "Checking $scenario on $(uname -s)"
  export HOME="$tmp/$scenario home"
  mkdir -p "$HOME/works/personal"
  ln -s "$root" "$HOME/works/personal/dotfiles"
  if [[ $scenario == migration ]]; then
    ln -s "$root/zsh/.zshrc" "$HOME/.zshrc"
    ln -s "$root/git/.gitconfig" "$HOME/.gitconfig"
  fi

  /bin/bash install/symlink.sh > "$tmp/install.log"
  for file in .gitconfig .zshrc .env_variables; do
    [[ -f "$HOME/$file" && ! -L "$HOME/$file" ]]
  done
  [[ "$HOME/.zshrc.shared" -ef zsh/.zshrc ]]
  [[ "$HOME/.gitconfig.shared" -ef git/.gitconfig ]]
  "$HOME/.local/bin/ws" --help >/dev/null

  # Simulate local edits and a second install.
  echo 'export LOCAL_SETTING=preserved' >> "$HOME/.zshrc"
  git config --file "$HOME/.gitconfig" test.local preserved
  echo 'export LOCAL_ENV=preserved' > "$HOME/.env_variables"
  /bin/bash install/symlink.sh >> "$tmp/install.log"
  [[ $(git config --file "$HOME/.gitconfig" --includes test.local) == preserved ]]
  [[ $(git config --file "$HOME/.gitconfig" --includes core.pager) == delta ]]

  # Exercise compaudit without a terminal. The private temp home contains
  # an insecure completion directory on fresh installs and a safe one on migration.
  completions="$HOME/.asdf/completions"
  mkdir -p "$completions"
  echo '#compdef dotfiles-test' > "$completions/_dotfiles_test"
  if [[ $scenario == fresh ]]; then
    chmod 0777 "$completions"
    expected=skipped
  else
    chmod 0755 "$completions"
    expected=_dotfiles_test
  fi

  # Let the isolated Zsh expand these variables, with no inherited credentials.
  # shellcheck disable=SC2016
  env -i HOME="$HOME" PATH=/usr/bin:/bin TERM=xterm-256color "$(command -v zsh)" -fic '
    source "$HOME/.zshrc" || exit 1
    (( $+functions[compdef] )) ||
      { print -u2 "Completion initialization failed"; exit 1; }
    [[ ${_comps[dotfiles-test]:-skipped} == "$1" ]] ||
      { print -u2 "Unexpected completion registration, expected $1"; exit 1; }
    (( $+functions[p] && $+functions[gco] && $+functions[ws] )) ||
      { print -u2 "Missing shared shell helpers"; exit 1; }
    [[ $LOCAL_SETTING == preserved && $LOCAL_ENV == preserved ]] ||
      { print -u2 "Local settings lost after reinstall"; exit 1; }
    [[ -z $NODE_EXTRA_CA_CERTS && -z $CURL_CA_BUNDLE ]] ||
      { print -u2 "Unexpected certificate overrides in a clean home"; exit 1; }
  ' zsh "$expected" </dev/null 2>"$tmp/zsh.log" || { cat "$tmp/zsh.log" >&2; exit 1; }
  if [[ -s "$tmp/zsh.log" ]]; then
    cat "$tmp/zsh.log" >&2
    exit 1
  fi
done
echo "Shared dotfiles checks passed on $(uname -s)"
