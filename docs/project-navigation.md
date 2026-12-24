# Project navigation: `z`, `p` and `tmux-sessionizer`

Jump to any project under `~/works` without remembering where it lives. There are four tools, from quickest to most complete:

| Tool | Where | What it does | Finds |
|---|---|---|---|
| `z <name>` / `zi` | shell | `cd` to the best match among folders you've visited | only folders you've `cd`'d into before |
| `p [query]` | shell | fzf picker over every repo, then `cd` into the one you pick | every git repo and worktree under `~/works` |
| `prefix + f` | tmux | fzf picker over every repo, then switch to that project's own tmux session (created if needed) | every git repo and worktree under `~/works` |
| `prefix + f` / `prefix + F` | herdr | same picker in a popup: `f` goes there in the current pane, `F` opens it in a new tab | every git repo and worktree under `~/works` |

Suggested habit: in tmux, use `prefix + f` to open or switch projects, and `z` for quick hops inside the shell. Use `p` when you're outside tmux.

## Files

- `zsh/functions/projects.zsh` starts zoxide and defines `p`. It is loaded automatically by `zsh/.zshrc`, which sources every file in `zsh/functions/`.
- `scripts/tmux-sessionizer` is the project picker plus tmux session switcher.
- `scripts/herdr-project` is the herdr picker, bound in `config/herdr/config.toml`. If the current pane is running something (Neovim, Claude, tmux), `prefix + f` opens a new tab instead. Needs jq.
- `tmux/.tmux.conf` binds `prefix + f` to open the sessionizer in a popup. This replaces tmux's default `prefix + f` (find window).

## Install

```bash
brew install fzf fd zoxide   # also listed in install/brew.sh
install/symlink.sh           # links scripts/tmux-sessionizer -> ~/.local/bin/tmux-sessionizer
exec zsh                     # load z / zi / p in the current shell
tmux source-file ~/.tmux.conf
```

Requires: fzf, fd, zoxide (only for `z`/`zi`), tmux ≥ 3.2 (popups).

## Usage

### `z` and `zi` (zoxide)

zoxide remembers every folder you `cd` into and ranks them by how often and how recently you used them.

```bash
z payroll        # jump to the best match, e.g. ~/works/eh/payroll-service
z eh pay         # several words narrow the match (matched in order along the path)
z -              # back to the previous folder
zi               # fzf picker over remembered folders
zi pay           # picker pre-filled with "pay"
```

zoxide starts empty, so `z` only knows a project after you've visited it once, by any means (`cd`, `p` or the sessionizer).

### `p [query]`

```bash
p                # fzf picker over all repos under ~/works
p dotfiles       # picker pre-filled with "dotfiles"; jumps straight there if it's the only match
```

Projects are shown relative to `~/works` (e.g. `eh/account-provisioning`), so you can search by parent folder too: `p oss/` lists only open-source repos.

### `prefix + f` / `tmux-sessionizer [query]`

1. Pick a project in the popup (Esc cancels).
2. If no tmux session for it exists, one is created, detached, and starts in the project folder.
3. You switch to that session. When you run the script outside tmux, it attaches instead.

Each project keeps its windows, editors and servers in its own session. Switch between projects again with `prefix + f`, or use the existing `prefix + l` (session tree) and `prefix + j` / `prefix + k` (next/previous session).

You can also run it from a plain terminal: `tmux-sessionizer` or `tmux-sessionizer dotfiles`.

## How projects are found

`p` and the sessionizer use the same search:

```bash
fd --hidden --no-ignore --max-depth 4 --prune '^\.git$' ~/works
```

- Any folder up to 4 levels under `~/works` that contains `.git` counts as a project. That covers normal repos (`.git` folder) and git worktrees (`.git` file), so `ws` task worktrees such as `eh/<repo>.worktrees/<branch>` are listed too.
- `--prune` stops at the first `.git`, so folders inside a repo aren't scanned and the search stays fast.
- To search somewhere else, set `PROJECTS_ROOT` (e.g. `export PROJECTS_ROOT=~/code`). Both `p` and the sessionizer read it.

## Session naming

The session is named after the project folder, with `.` and `:` replaced by `_` because tmux reads those as window/pane separators. For example, `eh/my.app` becomes the session `my_app`.

- **Works with `ws`:** `ws --tmux` uses the same naming for its per-repo session, so picking a repo's main checkout in the sessionizer joins the session `ws --tmux` (`prefix + W`) created, and the other way round.
- **Worktrees get their own session:** picking a worktree path creates a separate session named after the worktree folder, not a window in the repo's session. For task windows inside the repo session, use `prefix + W` (`ws --tmux open`) instead.
- **Same-name folders share a session:** two projects whose folders have the same name in different parents (e.g. `eh/foo` and `oss/foo`) map to the same session, `foo`. The second pick switches to the first project's session.
