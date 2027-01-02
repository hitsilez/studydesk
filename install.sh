#!/usr/bin/env bash
# studydesk installer: rebuilds the whole setup on a fresh Arch machine.
# Usage: git clone https://github.com/hitsilez/studydesk ~/studydesk && ~/studydesk/install.sh
set -e
S="$(cd "$(dirname "$0")" && pwd)"
if [ "$S" != "$HOME/studydesk" ]; then
  echo "Please place this folder at $HOME/studydesk (the config files expect that path)."
  exit 1
fi

PKGS="hyprland kitty chromium mpv quickshell qt6-wayland hyprlock hypridle swaybg imagemagick grim slurp wl-clipboard libnotify brightnessctl playerctl ttf-jetbrains-mono-nerd git github-cli networkmanager bluez bluez-utils wireplumber upower xdg-utils less polkit wofi dolphin sddm scrcpy zathura zathura-pdf-mupdf mousepad lm_sensors hyprsunset hyprpicker"
bash "$S/bin/banner" || true
echo "==> Installing packages"
ok=0
for try in 1 2 3 4 5; do
    if sudo pacman -S --needed --noconfirm $PKGS; then ok=1; break; fi
    echo "    download failed, retrying ($try of 5) ..."
    sleep 3
done
[ "$ok" = 1 ] || { echo "Package install failed. Check your connection and run install.sh again."; exit 1; }

link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.studydesk-backup-$(date +%Y%m%d-%H%M%S)"
    echo "    backed up the old $2"
  fi
  ln -sf "$1" "$2"
  echo "    linked $2"
}

echo "==> Linking config files"
link "$S/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
link "$S/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"
link "$S/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"

echo "==> Preparing state and theme"
chmod +x "$S"/bin/* "$S"/install.sh
mkdir -p "$S/state" "$HOME/Pictures/Screenshots"
mkdir -p "$HOME/Notes"
echo "==> Downloading wallpapers"
if [ -d "$S/wallpapers/.git" ]; then
  git -C "$S/wallpapers" -c http.version=HTTP/1.1 pull --ff-only || true
else
  rm -rf "$S/wallpapers.tmp"
  if git -c http.version=HTTP/1.1 clone --depth 1 https://github.com/hitsilez/studydesk-wallpapers.git "$S/wallpapers.tmp"; then
    mkdir -p "$S/wallpapers"
    cp -a "$S/wallpapers.tmp/." "$S/wallpapers/"
    rm -rf "$S/wallpapers.tmp"
  else
    echo "    warning: wallpaper download failed; continuing without extra wallpapers"
  fi
fi
mkdir -p "$S"/wallpapers/{aura,black,light,entertainment}
[ -e "$HOME/Pictures/Wallpapers" ] || ln -s "$S/wallpapers" "$HOME/Pictures/Wallpapers"
xdg-mime default org.pwmt.zathura.desktop application/pdf || true
xdg-mime default org.xfce.mousepad.desktop text/plain || true
for pair in "browser chromium.desktop" "video mpv.desktop" "files org.kde.dolphin.desktop"; do
  r=${pair%% *}; a=${pair##* }
  [ -n "$("$S/bin/defaultapps" get "$r" 2>/dev/null)" ] || "$S/bin/defaultapps" set "$r" "$a" || true
done
[ -f "$S/state/theme" ] || echo aura > "$S/state/theme"
[ -f "$S/state/clock12" ] || echo 0 > "$S/state/clock12"
ln -sf "$S/themes/$(cat "$S/state/theme")/colors.css" "$S/waybar/colors.css"
"$S/bin/hyprcolors"

echo "==> System settings (asks for your password)"
systemctl --user mask dunst.service 2>/dev/null || true
sudo systemctl enable --now NetworkManager bluetooth
grep -q "^#AlwaysPairable" /etc/bluetooth/main.conf && {
    sudo sed -i "s/^#AlwaysPairable.*/AlwaysPairable = true/" /etc/bluetooth/main.conf
    sudo systemctl restart bluetooth
}
printf '%s\n' 'polkit.addRule(function(action, subject) {' '    if (action.id == "org.freedesktop.timedate1.set-timezone" && subject.isInGroup("wheel")) {' '        return polkit.Result.YES;' '    }' '});' | sudo tee /etc/polkit-1/rules.d/49-studydesk-timezone.rules >/dev/null
B=/sys/class/power_supply/BAT0/charge_control_end_threshold
[ -e "$B" ] && echo 100 | sudo tee "$B" >/dev/null

echo
echo "==> Login screen theme"
"$S/bin/sddmtheme" install

echo "Done. Log out and back in to start the setup."
echo "Then run: gh auth login   (to back up changes to GitHub)"
