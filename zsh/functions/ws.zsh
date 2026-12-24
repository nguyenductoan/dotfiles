# ws — git worktree tasks (ws/ws). In herdr it opens tabs; elsewhere it cds. The script can't change this shell's folder, so it
# writes the folder to go to into $WS_CD_FILE and this wrapper does the cd.
function ws() {
  local cd_file dir rc
  cd_file=$(mktemp) || return
  WS_CD_FILE="$cd_file" command ws "$@"
  rc=$?
  dir=$(<"$cd_file")
  rm -f "$cd_file"
  [[ -n "$dir" ]] && cd "$dir"
  return rc
}
