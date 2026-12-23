# studydesk: notes for AI assistants

Owner is a beginner: give one small copy-paste command at a time, explain it simply, and back up a file before editing it (cp file file.before-name; these backups are git-ignored). Never rewrite whole files without asking.

## What it is
Arch Linux + Hyprland 0.57 (config in Lua) + Quickshell (QML) on a ThinkPad T460 (2 cores, 1366x768). Keep animations light.

## Layout
- quickshell/  all QML (shell.qml, Sidebar.qml, one *Page.qml per Settings page, Bar*.qml, GoalsPanel.qml)
- bin/  helper scripts (theme, keybinds, bindlist, defaultapps, gamecast, streampack, streamoverlay, walsync)
- hypr/  hyprland.lua; keybinds.conf is turned into keybinds.lua by bin/keybinds
- themes/, wallpapers/ (images are git-ignored), state/ (runtime files, git-ignored), elifouts/ (copy of the elifouts Space bar)
- install.sh rebuilds everything on a fresh Arch

## Everyday commands
- Restart the shell: pkill -x qs; (qs -p ~/studydesk/quickshell >/dev/null 2>&1 &)
- Read its log: qs -p ~/studydesk/quickshell log | tail -25
- Reload Hyprland: hyprctl reload

## Style
Blueprint look: thin 1px borders, grid, glass boxes. Colours only from the Colors singleton (bg, surface, fg, muted, accent, warn, alert) so every theme works. Font: JetBrainsMono Nerd Font. Every clickable thing needs a hover effect.

## Adding a Settings page
1. Create XPage.qml (a ColumnLayout with: property bool keyboardActive: false, and a PageTitle).
2. Register it in quickshell/qmldir (every component must be listed).
3. Add its key to the order list in BOTH Sidebar.qml and shell.qml, an entry in the Sidebar groups, and a block in shell.qml (visible: root.page === "key").

## Gotchas learned the hard way
- Hyprland 0.57 only accepts Lua dispatchers: hyprctl dispatch "hl.dsp.focus({ workspace = 2 })". The old syntax fails.
- Inside a MouseArea, ListView.view is null: use the list id.
- Long pasted blocks get cut off: split big files in parts of about 100 lines (cat > f.new, then cat >>, then mv).
- OBS cannot use the Intel QSV encoder here: use FFmpeg VAAPI H.264.
- Window capture in OBS goes stale when the phone window restarts: reselect it.
- Do not commit wallpapers or anything in state/.
