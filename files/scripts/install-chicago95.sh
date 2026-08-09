#!/usr/bin/env bash
set -euo pipefail

TMPDIR="$(mktemp -d)"
git clone --depth=1 https://github.com/grassmunk/Chicago95.git "$TMPDIR/Chicago95"
cd "$TMPDIR/Chicago95"

# Install GTK Theme
install -d -m0755 /usr/share/themes
cp -r Theme/Chicago95 /usr/share/themes/

# Install Icons
install -d -m0755 /usr/share/icons
cp -r Icons/* /usr/share/icons/

# Install Cursors
cp -r Cursors/* /usr/share/icons/

# Rename cursor directories to use spaces (upstream replaced them with underscores, breaking the Makefile)
shopt -s nullglob
for dir in /usr/share/icons/Chicago95_*; do
    if [ -d "$dir" ]; then
        new_dir="${dir//_/ }"
        mv "$dir" "$new_dir"
    fi
done
shopt -u nullglob

# Install Fonts
install -d -m0755 /usr/share/fonts/truetype
cp -r Fonts/vga_font/* /usr/share/fonts/truetype/
fc-cache -f

# Install Sounds
install -d -m0755 /usr/share/sounds
cp -r sounds/Chicago95 /usr/share/sounds/
cp sounds/index.theme /usr/share/sounds/Chicago95/index.theme || true

# Install xfce4-terminal theme
install -d -m0755 /usr/share/xfce4/terminal/colorschemes
cp Extras/Chicago95.theme /usr/share/xfce4/terminal/colorschemes/

# Install panel profile
install -d -m0755 /usr/share/xfce4-panel-profiles/layouts
cp Extras/Chicago95_Panel_Preferences.tar.bz2 /usr/share/xfce4-panel-profiles/layouts/

# Install Backgrounds
install -d -m0755 /usr/share/backgrounds/Chicago95/patterns
install -d -m0755 /usr/share/backgrounds/Chicago95/wallpapers
cp -r Extras/Backgrounds/Patterns/* /usr/share/backgrounds/Chicago95/patterns/ 2>/dev/null || true
cp -r Extras/Backgrounds/Wallpaper/* /usr/share/backgrounds/Chicago95/wallpapers/ 2>/dev/null || true

# Install Plymouth theme
install -d -m0755 /usr/share/plymouth/themes/Chicago95
cp -r Plymouth/Chicago95/* /usr/share/plymouth/themes/Chicago95/ 2>/dev/null || true
install -d -m0755 /usr/share/plymouth/themes/RetroTux
cp -r Plymouth/RetroTux/* /usr/share/plymouth/themes/RetroTux/ 2>/dev/null || true

# Install Chicago95 Plus!
install -d -m0755 /usr/share/chicago95-theme-plus/assets
cp -r Plus/assets/* /usr/share/chicago95-theme-plus/assets/ 2>/dev/null || true
install -d -m0755 /usr/bin
cp Plus/ChicagoPlus.py /usr/bin/ChicagoPlus 2>/dev/null || true
cp Plus/PlusGUI.py /usr/bin/PlusGUI 2>/dev/null || true
chmod +x /usr/bin/ChicagoPlus /usr/bin/PlusGUI 2>/dev/null || true
install -d -m0755 /usr/libexec/chicago95-theme-plus
cp Plus/pluslib.py Plus/plus.glade /usr/libexec/chicago95-theme-plus/ 2>/dev/null || true
install -d -m0755 /usr/share/applications
cp Plus/*.desktop /usr/share/applications/ 2>/dev/null || true
install -d -m0755 /usr/share/mime/packages
cp Plus/chicago95-plus-theme.xml /usr/share/mime/packages/ 2>/dev/null || true

# Install login sound autostart
install -d -m0755 /etc/xdg/autostart
cp sounds/chicago95-startup.desktop /etc/xdg/autostart/ 2>/dev/null || true
if [ -f "Extras/Microsoft Windows 95 Startup Sound.ogg" ]; then
    cp "Extras/Microsoft Windows 95 Startup Sound.ogg" /usr/share/sounds/Chicago95/startup.ogg
fi

# Fix permissions (handle spaces in paths correctly)
find /usr/share/themes/Chicago95 -type f -exec chmod 0644 {} + 2>/dev/null || true
find /usr/share/themes/Chicago95 -type d -exec chmod 0755 {} + 2>/dev/null || true
find /usr/share/icons/ -type d -name "Chicago95*" -exec chmod 0755 {} + 2>/dev/null || true
find /usr/share/icons/ -type f -path "*/Chicago95*/*" -exec chmod 0644 {} + 2>/dev/null || true

rm -rf "$TMPDIR"

# XFCE system-wide defaults
install -d -m0755 /etc/xdg/xfce4/xfconf/xfce-perchannel-xml

cat > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Gtk" type="empty">
    <property name="ThemeName" type="string" value="Chicago95"/>
    <property name="IconThemeName" type="string" value="Chicago95"/>
    <property name="CursorThemeName" type="string" value="Chicago95 Standard Cursors"/>
    <property name="DialogsUseHeader" type="bool" value="false"/>
  </property>
  <property name="Net" type="empty">
    <property name="SoundThemeName" type="string" value="Chicago95"/>
  </property>
</channel>
XML

cat > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Chicago95"/>
  </property>
</channel>
XML

# Flatpak theming workaround
install -d -m0755 /etc/flatpak/overrides
cat > /etc/flatpak/overrides/global <<'INI'
[Context]
filesystems=~/.themes;

[Environment]
GTK_THEME=Chicago95
INI

install -d -m0755 /etc/xdg/autostart
cat > /etc/xdg/autostart/chicago95-flatpak-link.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Chicago95 Flatpak Theme Link
Exec=sh -c 'mkdir -p "$HOME/.themes" && ln -sf /usr/share/themes/Chicago95 "$HOME/.themes/Chicago95"'
NoDisplay=true
X-GNOME-Autostart-enabled=true
DESK

# Ship Chicagofier as an optional runtime convenience tool
install -d -m0755 /usr/local/bin
curl -fsSL https://raw.githubusercontent.com/dominichayesferen/Chicagofier/main/chicagofier.sh \
  -o /usr/local/bin/chicagofier
chmod +x /usr/local/bin/chicagofier
