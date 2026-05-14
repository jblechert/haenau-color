# Haenau Color

A Plasma 6 wallpaper plugin based on the original
**[Haenau wallpaper](https://invent.kde.org/plasma/kdeplasma-addons/-/tree/master/wallpapers/haenau)
by [**Marco Martin**](https://invent.kde.org/mrt)** (mart@kde.org).

This fork adds a real-time hue-rotation effect — pick any colour from the
settings panel to recolour the layered SVG landscape on the fly.

## Features

- Real-time hue rotation via GLSL shader (Qt6/QSB)
- Colour picker in the wallpaper settings panel
- Layered SVG landscape inherited from the original Haenau

## Installation

### From KDE Store
Download from [store.kde.org](https://store.kde.org/p/haenau-color) and install
via *System Settings → Wallpaper → Get New Wallpapers*.

### Manual
```bash
kpackagetool6 --install haenau-color-1.0.tar.gz --type Plasma/Wallpaper
```

## Credits

- **Original Haenau wallpaper** —
  [Marco Martin](https://invent.kde.org/mrt) (mart@kde.org)
- **Colour feature** — Janis Blechert (janis@blechert.at)

## License

[LGPL-2.1-only](LICENSE)
