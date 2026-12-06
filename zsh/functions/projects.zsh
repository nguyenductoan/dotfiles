# Project navigation helpers. Loaded from zsh/.zshrc (after compinit, which zoxide needs).
# See also scripts/tmux-sessionizer (prefix+f in tmux) to open a project in its own session.
# Docs: docs/project-navigation.md

# zoxide — "smarter cd" that remembers the folders you visit, ranked by frequency + recency.
#   z <part of name>    jump to the best match, e.g. `z payroll`, `z eh pay`
#   zi [query]          fzf picker over remembered folders
# Only knows folders you've visited at least once; use `p` below for any repo.
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# p [query] — fuzzy-pick any git repo (or worktree) under ~/works and cd into it.
# Finds projects you've never visited, so you don't need to remember where they live.
# [query] pre-fills the picker; a single match is picked automatically.
# Override the search root with $PROJECTS_ROOT.
function p() {
  local root="${PROJECTS_ROOT:-$HOME/works}" rel
  rel=$(fd --hidden --no-ignore --max-depth 4 --prune '^\.git$' "$root" \
    | sed -E "s|/\.git/?$||; s|^$root/||" \
    | sort \
    | fzf --prompt='project> ' --select-1 --query="$*") \
  && cd "$root/$rel"
}
