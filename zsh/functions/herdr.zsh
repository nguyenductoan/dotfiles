# New herdr spaces start with a default tag (scripts/herdr/herdr-tag; change it with prefix+t).
# Runs in the background and leaves spaces that already have a tag alone.
if [[ -o interactive && -n $HERDR_WORKSPACE_ID && -z $TMUX && -x ~/.local/bin/herdr-tag ]]; then
  ( ~/.local/bin/herdr-tag --default &>/dev/null & )
fi
