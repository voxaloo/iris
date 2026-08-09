# iris &nbsp; [![bluebuild build badge](https://github.com/voxaloo/iris/actions/workflows/build.yml/badge.svg)](https://github.com/voxaloo/iris/actions/workflows/build.yml)

fedora xfce with chicago95, helium browser, and some flatpaks. built with bluebuild.

## variants
- `iris` - full desktop (intel/amd)
- `iris-nvidia` - full desktop (nvidia)
- `iris-smol` - minimal (intel/amd)
- `iris-smol-nvidia` - minimal (nvidia)

## build
```bash
bluebuild build recipes/iris.yml
bluebuild generate-iso --iso-name iris recipe recipes/iris.yml
```

## rebase
```bash
bootc switch ghcr.io/voxaloo/iris:latest
systemctl reboot
bootc switch --enforce-container-sigpolicy ghcr.io/voxaloo/iris:latest
systemctl reboot
```

## post-install
```bash
ujust apply-chicago95-panel
ujust enable-chicago95-flatpak-theme
```
