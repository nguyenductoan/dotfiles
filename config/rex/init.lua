local prefix = "ctrl+a"
local function tmux(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

-- your bindings
tmux("ctrl+a", "pane.send_key", { key = "ctrl+a" }) -- send the prefix (line 11)
tmux("r", "client.config.reload") -- reload the config (line 23)
tmux("c", "client.tab.new") -- new tab (line 26)
tmux("shift+\\", "pane.split", { direction = "right" }) -- split side by side (line 29)
tmux("-", "pane.split", { direction = "down" }) -- split top and bottom (line 30)
tmux("l", "session.switch") -- pick a session (line 44)
tmux("j", "session.next") -- next session (line 46)
tmux("k", "session.previous") -- previous session (line 47)
tmux("n", "client.tab.next") -- next session (line 46)
tmux("p", "client.tab.previous") -- previous session (line 47)
tmux(",", "client.tab.rename")
tmux("shift+h", "pane.resize", { direction = "left" }) -- resize left (line 62)
tmux("shift+j", "pane.resize", { direction = "down" }) -- resize down (line 63)
tmux("shift+k", "pane.resize", { direction = "up" }) -- resize up (line 64)
tmux("shift+l", "pane.resize", { direction = "right" }) -- resize right (line 65)
tmux("shift+w", "pane.new_floating") -- a popup (line 153)
tmux("x", "pane.close") -- close pane
tmux("f", "pane.new_floating") -- a popup (line 163)
tmux("m", "pane.minimize_floating")
tmux("[", "pane.copy_mode.enter")
tmux("b", "client.sidebar.toggle")

-- keys you press without the prefix
rex.bind("ctrl+z", "pane.zoom") -- zoom (line 36)
rex.bind("ctrl+i", "pane.send_key", { key = "shift+b" }) -- send B (line 55)
rex.bind("ctrl+shift+left", "client.tab.move.backward") -- move the tab back (line 69)
rex.bind("ctrl+shift+right", "client.tab.move.forward") -- move the tab forward (line 70)

rex.bind("ctrl+h", "pane.focus", { direction = "left" }) -- pane left
rex.bind("ctrl+l", "pane.focus", { direction = "right" }) -- pane right
rex.bind("ctrl+j", "pane.focus", { direction = "down" }) -- pane down
rex.bind("ctrl+k", "pane.focus", { direction = "up" }) -- pane up

