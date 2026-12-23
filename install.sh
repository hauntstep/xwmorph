#!/bin/bash
set -e

dir=$(cd "$(dirname "$0")" && pwd)
bk=$HOME/.xwmorph-backup-$(date +%Y%m%d-%H%M%S)

if [ ! -d "$dir/xwmorph" ]; then
  echo "run this from the xwmorph folder"
  exit 1
fi

if [ "$(id -u)" = 0 ]; then
  echo "don't run this as root"
  exit 1
fi

yesno() {
  printf '%s [y/N] ' "$1"
  read -r a
  [ "$a" = y ]
}

backup() {
  if [ -e "$HOME/$1" ]; then
    mkdir -p "$bk/$(dirname "$1")"
    mv "$HOME/$1" "$bk/$1"
    echo "backed up ~/$1"
  fi
  return 0
}

if command -v emerge >/dev/null; then
  if yesno "install dependencies with emerge?"; then
    sudo emerge --ask --noreplace \
      x11-base/xorg-server x11-apps/xinit x11-apps/xrandr \
      x11-apps/xsetroot x11-apps/xset x11-apps/setxkbmap \
      x11-libs/libXft x11-libs/libXinerama x11-drivers/xf86-input-libinput \
      x11-misc/picom x11-misc/rofi x11-misc/feh x11-terms/kitty \
      xfce-base/thunar media-gfx/sxiv media-gfx/maim x11-misc/slop \
      x11-misc/xclip x11-misc/xdotool x11-misc/slock media-sound/playerctl \
      sys-apps/xdg-desktop-portal sys-apps/xdg-desktop-portal-gtk \
      media-gfx/imagemagick media-fonts/jetbrains-mono media-fonts/noto dev-vcs/git
    echo "nvidia users also need nvidia-drivers and nvidia-settings"
    echo "optional: jgmenu (right click menu) and eww (music panel)"
  fi
else
  echo "no emerge here, install the packages from the readme yourself"
fi

echo "copying configs"
(cd "$dir" && find .config .local/bin -type f) | while read -r f; do
  backup "$f"
  mkdir -p "$HOME/$(dirname "$f")"
  cp -p "$dir/$f" "$HOME/$f"
done
chmod +x "$HOME"/.local/bin/* || true
mkdir -p "$HOME/screenshots" "$HOME/Wallpapers"

echo "building xwmorph"
backup xwmorph-wm
cp -r "$dir/xwmorph" "$HOME/xwmorph-wm"
cd "$HOME/xwmorph-wm"
make
sudo make clean install

if yesno "install vcompmgr for zoom? (experimental)"; then
  if [ ! -d "$HOME/vcompmgr" ]; then
    git clone https://codeberg.org/wh1tepearl/vcompmgr.git "$HOME/vcompmgr"
  fi
  cd "$HOME/vcompmgr"
  make
  sudo make install
fi

if yesno "install pywal into ~/.venvs/wal?"; then
  python3 -m venv "$HOME/.venvs/wal"
  "$HOME/.venvs/wal/bin/pip" install pywal16 haishoku
  ln -sf "$HOME/.venvs/wal/bin/wal" "$HOME/.local/bin/wal"
fi

if [ -e "$HOME/.xinitrc" ]; then
  echo "~/.xinitrc already exists, leaving it alone"
else
  cat > "$HOME/.xinitrc" << 'EOF'
export PATH="$HOME/.local/bin:$PATH"
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY
systemctl --user restart xdg-desktop-portal-gtk xdg-desktop-portal
# set your monitors here, names are in xrandr
# xrandr --output DP-1 --mode 2560x1440 --rate 144 --primary --pos 0x0 --output DP-2 --mode 2560x1440 --rate 144 --pos 2560x0
setxkbmap -layout us,ru -option grp:alt_shift_toggle
xset s off
xset s noblank
xset -dpms
[ -f "$HOME/.cache/wal/colors.Xresources" ] && xrdb -merge "$HOME/.cache/wal/colors.Xresources"
[ -f "$HOME/.cache/wal/xwmorph.Xresources" ] && xrdb -merge "$HOME/.cache/wal/xwmorph.Xresources"
[ -f "$HOME/.fehbg" ] && sh "$HOME/.fehbg" &
picom -b
barstatus &
command -v clipd >/dev/null && clipd &
(sleep 2 && invert apply) &
exec xwmorph
EOF
  echo "created ~/.xinitrc"
fi

echo
echo "done"
echo "put a wallpaper in ~/Wallpapers and run: theme ~/Wallpapers/picture.jpg"
echo "set your monitor names in ~/.xinitrc (and in fcp-on / fcp-off if you use nvidia)"
echo "picom config is not included, see the readme"
echo "fish users: fish_add_path ~/.local/bin"
echo "then start with: startx"
echo "backups (if any) are in $bk"
