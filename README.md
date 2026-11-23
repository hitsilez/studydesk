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
