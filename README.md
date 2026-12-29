# Voice Duck

Turns down everything else while someone talks in Discord, like the Attenuation setting on Windows. For Linux with PipeWire, with a KDE Plasma 6 widget.

Also works with Vesktop, Equibop, Legcord, WebCord, RustCord, TeamSpeak and Mumble. You can add other apps in the config file.

## Install

You need Python 3, PipeWire with `pipewire-pulse`, WirePlumber, and the `pactl`, `parec` and `pw-cli` commands.

```sh
git clone https://github.com/AkiQ1776/voice-duck.git
cd voice-duck
./install.sh
```

On KDE, right-click a panel, choose Add Widgets and add Voice Duck. The widget has an on/off switch, how loud other apps stay (70% by default) and how long to wait before the volume comes back.

Without KDE, use the terminal:

```sh
~/.local/bin/voice-duck --set level=60     # other apps drop to 60%
~/.local/bin/voice-duck --set hold=1.5     # seconds before they come back
~/.local/bin/voice-duck --set enabled=no   # or yes
```

Fade times, the talking threshold and the app lists are in `~/.config/voice-duck.conf`. Run `systemctl --user reload voice-duck` after editing it.

## How it works

A background service listens to how loud the chat app's output is and lowers the PipeWire `softVolumes` of all other streams. Your mixer sliders don't move, and no audio is saved.

## Known issues

- Any sound from the chat app triggers it, including notifications and streams
- People watching your stream may hear the volume drop too
- Voice chat in a browser tab isn't detected
- I've only used it in real calls with RustCord. Discord, Vesktop and Equibop were tested with fake audio, the rest not at all. Open an issue if yours doesn't work.

## Uninstall

```sh
systemctl --user disable --now voice-duck
rm ~/.local/bin/voice-duck ~/.config/systemd/user/voice-duck.service ~/.config/voice-duck.conf
rm -r ~/.local/share/plasma/plasmoids/io.github.akiq1776.voiceduck
```

## License

GPL-3.0
