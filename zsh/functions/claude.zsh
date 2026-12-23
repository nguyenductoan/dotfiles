# Claude Code helpers. Loaded from zsh/.zshrc.

# _claude_pick_repos — fzf multi-select over the git repos under ~/works (override with
# $PROJECTS_ROOT), most visited first (zoxide). Prints the full path of each picked repo.
# Same picker as `wk repo add`; leaves out *.worktrees folders and the current repo.
function _claude_pick_repos() {
  local root="${${PROJECTS_ROOT:-$HOME/works}:A}" current
  current=$(git rev-parse --show-toplevel 2>/dev/null)
  awk 'NR==FNR { repo[$0]=1; all[++n]=$0; next }
       ($0 in repo) && !seen[$0]++
       END { for (i=1; i<=n; i++) if (!seen[all[i]]) print all[i] }' \
    <(fd --hidden --no-ignore --max-depth 4 --prune '^\.git$' "$root" \
        | sed -E "s|/\.git/?$||; s|^$root/||" \
        | grep -v '\.worktrees/' | grep -vxF "${current#$root/}" | sort) \
    <(zoxide query -l 2>/dev/null | sed -n "s|^$root/||p") \
  | fzf --multi --marker='+ ' --prompt='add repo> ' --layout=reverse --border \
      --header='tab: mark/unmark (several) · enter: add the marked ones, or the highlighted one · esc: cancel' \
      --preview "git -C '$root'/{} branch --show-current; git -C '$root'/{} log --oneline --color -5" \
  | sed "s|^|$root/|"
}

# my-claude-code [--repos] [claude args...] — start Claude Code connected to the Neovim
# (claudecode.nvim) running in a folder with the same name as the current one.
#   - Looks for ~/.claude/ide/nvim_<folder-name>_<n>.port files (written by
#     config/nvim/init.lua) and deletes any whose nvim is no longer running.
#   - None found: starts plain `claude` without an IDE connection.
#   - One found: connects to it via CLAUDE_CODE_SSE_PORT.
#   - Several (multiple nvim instances): fzf picker to choose one.
# --repos: first pick other repos Claude can also see and edit (passed as --add-dir, no
# worktrees; their CLAUDE.md files are loaded too). Esc in the picker cancels.
# All other arguments are passed through to `claude`.
# Named 'my-claude-code' to avoid shadowing the system C compiler (cc -> clang).
function my-claude-code() {
  if (( ${@[(I)--repos]} )); then
    local -a repos
    repos=("${(@f)$(_claude_pick_repos)}")
    [[ -n "$repos" ]] || return 130
    local -x CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1
    set -- "${(@)@:#--repos}" --add-dir "${repos[@]}"   # last: --add-dir takes every word after it
  fi

  local dir_name="${PWD:t}"
  local ide_dir="$HOME/.claude/ide"
  local -a port_files
  port_files=("${ide_dir}"/nvim_${dir_name}_<->\.port(N))   # glob: <-> matches integers

  # Drop orphaned port files: nvim removes its file on VimLeave, which doesn't run when
  # nvim is killed (e.g. tmux session killed). Keep a file only if an nvim process is
  # still listening on its port (-c nvim guards against the port being reused).
  local -a live_files
  local f
  for f in $port_files; do
    if lsof -nP -a -c nvim -iTCP:"$(< $f)" -sTCP:LISTEN >/dev/null 2>&1; then
      live_files+=("$f")
    else
      rm -f "$f"
    fi
  done
  port_files=($live_files)

  if (( ${#port_files} == 0 )); then
    print "cc: no Neovim port file found for directory '${dir_name}' — starting Claude without IDE connection" >&2
    claude "$@"
  elif (( ${#port_files} == 1 )); then
    CLAUDE_CODE_SSE_PORT=$(< "${port_files[1]}") claude "$@"
  else
    # Multiple instances — let user pick with arrow keys
    local chosen
    chosen=$(printf '%s\n' "${port_files[@]}" | fzf \
      --prompt="Select Neovim session> " \
      --height=~10 \
      --layout=reverse \
      --no-info \
      --bind 'enter:accept')
    if [[ -z "$chosen" ]]; then
      print "cc: no selection made — starting Claude without IDE connection" >&2
      claude "$@"
    else
      CLAUDE_CODE_SSE_PORT=$(< "$chosen") claude "$@"
    fi
  fi
}
