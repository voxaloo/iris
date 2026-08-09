#!/usr/bin/env bash
set -euo pipefail

TMPDIR="$(mktemp -d)"
git clone --depth=1 https://github.com/grassmunk/Chicago95.git "$TMPDIR/Chicago95"
cd "$TMPDIR/Chicago95"
make install_all
fc-cache -f
rm -rf "$TMPDIR"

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

install -d -m0755 /usr/local/bin
curl -fsSL https://raw.githubusercontent.com/dominichayesferen/Chicagofier/main/chicagofier.sh \
  -o /usr/local/bin/chicagofier
chmod +x /usr/local/bin/chicagofier
