-- Personal keybinding overrides loaded after Omarchy's defaults.

-- Keep Cmd+Backspace available to applications. Omarchy normally uses this
-- binding to toggle window transparency.
hl.unbind("SUPER + BACKSPACE")

-- Replace selected preinstalled-app bindings.
hl.unbind("SUPER + SHIFT + O")
o.bind(
  "SUPER + SHIFT + O",
  "Today's note",
  [[omarchy-launch-or-focus today-note "omarchy-launch-tui $HOME/.local/bin/today-note"]]
)

hl.unbind("SUPER + SHIFT + C")
o.bind("SUPER + SHIFT + C", "Calendar", { launch = "thunderbird -calendar" })

hl.unbind("SUPER + SHIFT + D")
o.bind(
  "SUPER + SHIFT + D",
  "Discord",
  [[omarchy-launch-or-focus discord "omarchy-launch-webapp https://discord.com/channels/@me"]]
)

hl.unbind("SUPER + SHIFT + E")
o.bind("SUPER + SHIFT + E", "Email", { launch = "thunderbird -mail" })

-- Personal application bindings.
o.bind("SUPER + SHIFT + T", "Activity", { launch = "xdg-terminal-exec -e btop" })
o.bind(
  "SUPER + SHIFT + Z",
  "Zerve (nvim)",
  [[uwsm-app -- xdg-terminal-exec --dir="$HOME/Documents/2-Areas/zerve" -e nvim]]
)
o.bind(
  "SUPER + ALT + Z",
  "Zerve (Claude Code)",
  [[uwsm-app -- xdg-terminal-exec --dir="$HOME/Documents/2-Areas/zerve" -e claude]]
)
