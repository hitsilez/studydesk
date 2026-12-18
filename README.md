# studydesk

A calm, fast Hyprland desktop for studying on a ThinkPad T460, drawn in an engineering-blueprint style.
Built with Hyprland and Quickshell. Four themes: Light, Black, Aura, Entertainment.

## Rebuild on a fresh Arch machine

    sudo pacman -S --needed git
    git clone https://github.com/hitsilez/studydesk ~/studydesk
    ~/studydesk/install.sh

Log out and back in when it finishes, then run `gh auth login`.

## Keys

| Key | Action |
| --- | --- |
| SUPER + Space | Launcher |
| SUPER + S | Settings (themes, wallpapers, Wi-Fi, Bluetooth, time, default apps) |
| SUPER + Escape | Power menu |
| SUPER + L | Lock screen |
| SUPER + Q | Terminal |
| SUPER + G | Group windows as tabs; SUPER + ] and [ switch tabs |
| SUPER + F1 to F6 | Mute, volume down, volume up, microphone mute, brightness down, brightness up |
| Print / Shift + Print | Screenshot of the screen / of an area |

## Commands

- `bin/theme <black|light|aura|entertainment>` switches the theme
- `bin/wallpaper <file>` sets the wallpaper for the current theme
- `bin/sheet <theme>` draws a blueprint-sheet wallpaper

Wallpapers live in `wallpapers/<theme>/`. Add your own pictures there and pick them in Settings.

## Top bar

Settings, Top bar lets you choose between three bars:

- **Blueprint**: the original studydesk bar, the lightest option.
- **Space lite**: a bracketed pill with a glowing workspace star, no background work.
- **Space full**: the Space bar from elifouts/Dotfiles, with hover menus, a music panel, timer, colour picker, screenshots and screen recording.

The choice is stored in `state/bar` (`blueprint`, `space` or `elifouts`).

## Phone mirroring

Settings, Phone mirroring shows your phone with scrcpy. Pick LOW, MEDIUM or HIGH quality, or press DESKTOP MODE for a wide, resizable desktop-style window.

## Bluetooth

Settings, Bluetooth has a switch to make the laptop visible to other devices. The installer also sets `AlwaysPairable = true` in `/etc/bluetooth/main.conf`.

## Credits

The Space top bar in `elifouts/` comes from [elifouts/Dotfiles](https://github.com/elifouts/Dotfiles). It is copied with small changes so it works in studydesk: helper paths point to the Space folder, the capture and colour picker scripts are found inside studydesk, and the clock follows the 12/24-hour switch in Settings. Thanks to elifouts for publishing it.

## Goals

Press SUPER + SHIFT + N to open the goals panel under the top bar, and press it again (or Escape) to close it.

- Write a goal in the box at the bottom and press Enter. Type a number in the min box first to give the goal a countdown timer.
- Click the square box to tick a goal as done. The x deletes it.
- A goal with a timer has play and reset buttons. The time turns yellow and blinks with 20 seconds left, and you get a notification when it runs out.
- Click the arrow next to a goal to add steps under it. Each step can be ticked and has its own stopwatch that counts the time you spend on it.
- The stopwatch at the top of the panel times the whole session.

Your goals are saved in `state/goals.json`, which is not uploaded to GitHub.
