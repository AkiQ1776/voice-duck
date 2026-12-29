# Voice Duck

Turns down everything else on your computer while someone talks in Discord, then brings it back. It works like the Attenuation setting in Discord for Windows, for Linux with PipeWire, and has a KDE Plasma 6 panel widget.

It reacts to Discord, Vesktop, Equibop, Legcord, WebCord, RustCord, TeamSpeak and Mumble. You can add other apps in the settings file.

## Install

```sh
git clone https://github.com/AkiQ1776/voice-duck.git
cd voice-duck
./install.sh
```

Then right-click a panel, choose **Add Widgets**, and add **Voice Duck**.

Needs Python 3, PipeWire with `pipewire-pulse` and WirePlumber, and the `pactl`, `parec` and `pw-cli` commands.

## Widget

- On/off switch
- How loud other apps stay while someone talks (default 70%)
- How long to wait before the volume comes back
- **Back to 70%** button

Changes apply instantly.

Not on KDE? The service works without the widget. Change settings from a terminal:

```sh
~/.local/bin/voice-duck --set level=60     # other apps drop to 60%
~/.local/bin/voice-duck --set hold=1.5     # seconds before they come back
~/.local/bin/voice-duck --set enabled=no   # or yes
```

More options are in `~/.config/voice-duck.conf`: fade times, how loud counts as talking, which apps trigger it, and which apps are never lowered. After editing the file by hand, run `systemctl --user reload voice-duck`.

## How it works

A small background service measures the loudness of the chat app's own playback. Audio is never saved. While it hears speech, it scales the PipeWire `softVolumes` of every other stream, so mixer sliders stay where they are and apps never remember the lowered level.

## Known limits

- It reacts to any sound from the chat app, including notifications and streams you watch.
- People watching your stream may hear the dip too.
- Voice chat in a browser tab is not detected, because the browser plays its other sounds under the same name.
- Only RustCord has been tested in a real call. Discord, Vesktop and Equibop were tested with simulated audio, and the other apps are matched by name only. Please open an issue if yours is not picked up.

## Uninstall

```sh
systemctl --user disable --now voice-duck
rm ~/.local/bin/voice-duck ~/.config/systemd/user/voice-duck.service ~/.config/voice-duck.conf
rm -r ~/.local/share/plasma/plasmoids/io.github.akiq1776.voiceduck
```

## License

GPL-3.0
