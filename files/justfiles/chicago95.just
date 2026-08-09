apply-chicago95-panel:
    #!/usr/bin/env bash
    set -euo pipefail
    xfce4-panel-profiles load /usr/share/xfce4-panel-profiles/layouts/Chicago95_Panel_Preferences.tar.bz2

enable-chicago95-flatpak-theme:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "$HOME/.themes"
    ln -sf /usr/share/themes/Chicago95 "$HOME/.themes/Chicago95"
    flatpak override --user --filesystem="$HOME/.themes"
    flatpak override --user --env=GTK_THEME=Chicago95
