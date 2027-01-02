# Working on these dotfiles

Every change must keep both macOS and Linux usable. Shared features should
work on both. A platform-specific feature may run only on its target OS if
installation and startup still work on the other one.

## Where to make changes

- Start with `install/symlink.sh` to see which files are live. Editing a linked
  file can affect the next shell or application launch on this machine.
- Edit `zsh/.zshrc` and `git/.gitconfig` for shared settings. The installer
  links them as `~/.zshrc.shared` and `~/.gitconfig.shared`. The regular
  `~/.zshrc` and `~/.gitconfig` files load those links and hold local overrides.
  Preserve those files on reinstall. Keep IT-managed settings, certificate
  paths, credentials and personal overrides out of the repo.
- Put shell helpers in `zsh/functions/*.zsh`. They load after Oh My Zsh.
  See `docs/project-navigation.md` for navigation and `ws/README.md` for worktrees.
- Keep macOS integrations such as Hammerspoon and Karabiner separate from
  Linux desktop configs such as i3, Polybar and Rofi. Gate any shared entry
  points that invoke them.

## Portability

- Prefer capability checks (`command -v`, readable files, available widgets).
  For OS differences use `uname -s` in shell scripts or `$OSTYPE` in Zsh.
  Missing optional tools should leave startup quiet and usable.
- Use quoted `$HOME` and paths relative to the script or config. Handle spaces,
  symlinks and different checkout locations. Avoid user-specific absolute paths.
- Keep Bash scripts compatible with macOS `/bin/bash` 3.2 and Linux Bash.
  Keep `/bin/sh` scripts POSIX-compatible. Account for BSD and GNU utility
  differences such as `sed -i`, `stat`, `date` and `readlink` options.
- Make installs safe to repeat. Preserve real files and local edits. Test
  installation in a disposable home so the user's live setup stays untouched.

## Before finishing

1. Run `/bin/bash scripts/check.sh` and `git diff --check`. The checks require
   Git, Bash and Zsh. They cover shared shell syntax, fresh installs, migration
   from direct symlinks, repeat installs, Git includes and Zsh startup.
2. Add a regression check for changed behavior. Test affected applications
   separately when the shell checks do not exercise them. For OS-specific
   changes verify both the target behavior and the other OS's fallback.
3. Report what ran on each OS and any untested behavior. The GitHub Actions
   workflow in `.github/workflows/portability.yml` runs the same checks on
   macOS and Ubuntu for pushes and pull requests. Both jobs should pass.
