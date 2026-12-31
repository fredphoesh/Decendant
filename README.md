# Decendant

An app for the Decent DE1 espresso machine, based on [Decenza](https://github.com/Kulitorum/Decenza).
It has a redesigned home screen, everything you need for the next shot in one place, and simpler ways
to compare shots and choose your next grind.

![The Decendant home screen](docs/images/decendant-home.png)

## Download

| | |
|---|---|
| **Android tablet** | [Download the latest version](https://github.com/fredphoesh/Decenza-Lab/releases/latest) and choose the `.apk` file |
| **Windows** | [Download the latest version](https://github.com/fredphoesh/Decenza-Lab/releases/latest) and choose the `.exe` file |
| **Android phone widget** | [How to install it](docs/WIDGET.md) |

The files are still named "Decenza", but they are Decendant.

**Android:** open the downloaded file. If Android asks, allow your browser to install apps.

**Windows:** if Windows shows a blue warning, click **More info**, then **Run anyway**.

Decendant installs beside Decenza and does not replace it. Close Decenza before you open Decendant,
because the DE1 should be connected to one app at a time.

## What is different from Decenza

- **Home screen:** your next shot, its settings and the last shot's graph on one screen.
- **Next Grind:** a suggested grind for the next shot, from your earlier shots with the same bean and profile.
- **Reference shot:** choose your best shot for a profile, and new shots are judged against it.
- **Locked graph:** keep one shot in grey behind the live graph and try to match it.
- **Shot review and compare:** a simpler layout, with the numbers in one box that stays put.
- **Steam after milk drinks:** a shot from a milk recipe opens the steam presets when it is done.
- **Phone page:** turn the machine on or off, see its temperature and water, and control the tablet's
  screen from your phone.
- **Phone widget:** turn the machine on or off from your Android phone's Home screen.
- **No crash reports** are sent to anyone.

Everything else comes from Decenza, including its profiles, recipes, stop-at-weight, AI advice and
Visualizer uploads. The [Decenza manual](https://github.com/Kulitorum/Decenza/wiki/Manual) explains
those, though some screens look different here.

## Screenshots

| Live shot, with a locked shot in grey | Next Grind |
|:---:|:---:|
| ![Live shot](docs/images/decendant-live.png) | ![Next Grind](docs/images/decendant-next-grind.png) |

| Compare two shots | Phone page |
|:---:|:---:|
| ![Compare](docs/images/decendant-compare.png) | <img src="docs/images/decendant-phone.png" alt="Phone page" width="220"> |

*Taken with a simulated machine.*

## Supported Scales

| Scale | Status |
|-------|--------|
| Acaia Lunar/Pearl/Pyxis | Supported |
| Decent Scale (Bluetooth, USB, WiFi) | Supported |
| Felicita Arc | Supported |
| Skale | Supported |
| Bookoo | Supported |
| Eureka Precisa | Supported |
| DiFluid Microbalance | Supported |
| Hiroia Jimmy | Supported |
| Varia Aku | Supported |
| SmartChef | Supported |
| Timemore | Supported |
| Atomheart Eclair | Supported |
| Solo Barista | Supported |

Without a scale, Decendant can estimate cup weight from the machine's flow.

## Problems and ideas

Please [open an issue here](https://github.com/fredphoesh/Decenza-Lab/issues). Do not report Decendant
problems to the Decenza team, because the cause may be something changed here.

If a scale will not connect, check that it is on, that Bluetooth is on, and that Decendant has Android's
Location permission, which Android requires for finding Bluetooth devices.

## Credit

Decendant exists because of **[Decenza](https://github.com/Kulitorum/Decenza)**, and most of the work in it
is theirs. **Michael Holm** created Decenza and **Jeff Heller** has led its development since. If you find
this app useful, please support them:

- [Donate to Michael Holm via PayPal](https://www.paypal.com/donate/?business=QS7GZPKLQ8HNU&no_recurring=0&item_name=For+work+on+Decenza)
- [Buy Jeff Heller a coffee](https://buymeacoffee.com/jeff.heller)

Decendant is a separate project. It is not made, checked or supported by the Decenza team.

## For developers

[Building from source](docs/BUILDING.md) · [How Decendant differs from Decenza in the code](docs/DECENDANT_UPDATES.md)

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**. The full text is in [LICENSE](LICENSE).

This means:
- You can use this software freely, including commercially
- You can modify the source code
- If you distribute it, modified or not, you must make the source available under GPL-3.0
- You must keep the copyright and licence notices

### Third-Party Licenses

- **Qt Framework**: LGPL-3.0 / Commercial ([qt.io/licensing](https://www.qt.io/licensing))
- **FFmpeg** (via Qt Multimedia): LGPL-2.1+
- **Twemoji** (emoji graphics): CC-BY 4.0 ([github.com/twitter/twemoji](https://github.com/twitter/twemoji))
- **Tabler Icons** (cup / mug / glass icons): MIT ([github.com/tabler/tabler-icons](https://github.com/tabler/tabler-icons)) — licence text in `resources/icons/MIT-TablerIcons.txt`
- **Noto Sans Math** (symbol fallback font): SIL OFL 1.1 — licence text in `resources/fonts/OFL-NotoSansMath.txt`
- **Fuse.js** (settings search matching): Apache-2.0 ([fusejs.io](https://fusejs.io)) — licence text in `qml/third_party/fuse/LICENSE`

### DE1 Protocol

This application implements the DE1 Bluetooth LE protocol based on publicly available documentation from Decent Espresso.

## Acknowledgments

- [Decent Espresso](https://decentespresso.com/) for creating the DE1 machine
- The Qt Project for the excellent cross-platform framework
- The open-source coffee community for protocol documentation
- [Pexels](https://pexels.com/) for screensaver videos
- [Twemoji](https://github.com/twitter/twemoji) by Twitter/X for emoji graphics (CC-BY 4.0)
- [Tabler Icons](https://github.com/tabler/tabler-icons) by Paweł Kuna for the drinkware icons (MIT)

## Disclaimer

Decendant is an independent, community-developed application and is not affiliated with, endorsed by, or supported by Decent Espresso. "Decent" and "DE1" are trademarks of Decent Espresso.
