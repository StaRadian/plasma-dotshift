# DotShift

A compact virtual desktop switcher for KDE Plasma 6. Move a window to another desktop while staying on the current one.

![DotShift demo showing a window dragged from desktop 2 to desktop 3 while desktop 2 stays active](docs/dotshift.gif)

- Click a dot or scroll over the widget to switch desktops.
- Drag a running app’s taskbar icon onto a dot to send one window. For grouped apps, DotShift picks the active or most recently used window.
- With the KWin script enabled, drag a window by its title bar. Release on the highlighted dot to send it, or move off the dots to cancel.

## Install

Developed on Plasma 6.8 with Wayland. Use a bottom panel with KDE’s Task Manager or Icons-only Task Manager and at least two virtual desktops.

```sh
git clone https://github.com/StaRadian/plasma-dotshift.git
cd plasma-dotshift
kpackagetool6 -t Plasma/Applet -i "$PWD/plasmoid"
kpackagetool6 -t KWin/Script -i "$PWD/kwin"
```

Add **DotShift** to the panel in Edit Mode. In **System Settings → Window Management → KWin Scripts**, enable **DotShift Window Drop** and click **Apply**.

## License

[MIT](LICENSE) © 2026 StaRadian
