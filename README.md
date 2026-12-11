# Discotek

![License](https://img.shields.io/github/license/sagaciouszu/discotek) ![Release](https://img.shields.io/github/v/release/sagaciouszu/discotek) ![Downloads](https://img.shields.io/github/downloads/sagaciouszu/discotek/total)

![Discotek showing three recorded tracks](docs/screenshot-device.png)

Kirigami GUI for the Sony MZ-NF610 NetMD recorder. It manages tracks, titles, and disc groups, and records audio to disc.

Discotek uses the libnetmd-core library from [mz-nf610-driver](https://github.com/sagaciouszu/mz-nf610-driver). The core sources are vendored in `libnetmd-core/` so this repo builds on its own. Kernel drivers and the command-line tool live in that project.

## Building

Prerequisites: Qt 6 Quick and Widgets, KF6 Kirigami, `libusb-1.0-devel`, and `libgcrypt-devel`.

```bash
cmake -S . -B build
cmake --build build
./build/discotek
```

## What it does

- Shows device status, current track, position, and disc capacity.
- Lists tracks with titles and lengths. Rename, move, and delete tracks from the row menu.
- Shows disc groups. Create, rename, and delete groups, and move tracks between them.
- Records WAV files to the disc with a progress bar. Accepts 44.1kHz 16-bit PCM WAV and pre-encoded ATRAC3 WAV.
- Wipes the disc behind a confirmation dialog.

Downloading tracks is implemented per the reference protocol. The MZ-NF610 firmware rejects the receive command, so downloads do not work on this model.

## License

GPL-2.0-only. See `LICENSE`.
