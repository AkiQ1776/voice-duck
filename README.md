# Voice Duck

Lowers games, videos and music while someone talks in RustCord or Equibop, then brings them back. For Linux with PipeWire, with a KDE Plasma 6 panel widget.

## Install

```sh
./install.sh
```

Then right-click a panel, choose **Add Widgets**, and add **Voice Duck**.

Needs Python 3, PipeWire with `pipewire-pulse` and WirePlumber, and the `pactl`, `parec` and `pw-cli` commands.

## Widget

- On/off switch
- How loud other apps stay while someone talks (default 70%)
- How long to wait before the volume comes back
- **Back to 70%** button

Changes apply instantly. More options are in `~/.config/voice-duck.conf`: fade times, how loud counts as talking, which apps trigger it, and which apps are never lowered. After editing the file by hand, run `systemctl --user reload voice-duck`.

## How it works

A small background service measures the loudness of the chat app's own playback. Audio is never saved. While it hears speech, it scales the PipeWire `softVolumes` of every other stream, so mixer sliders stay where they are and apps never remember the lowered level.

## Known limits

- It reacts to any sound from the chat app, including notifications and streams you watch.
- People watching your stream may hear the dip too.
- Equibop has been tested with a simulated audio stream only, not in a real call.

## Uninstall

```sh
systemctl --user disable --now voice-duck
rm ~/.local/bin/voice-duck ~/.config/systemd/user/voice-duck.service ~/.config/voice-duck.conf
rm -r ~/.local/share/plasma/plasmoids/io.github.akiq1776.voiceduck
```

## License

GPL-3.0
