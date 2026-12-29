#!/usr/bin/env bash
# Installs Voice Duck for the current user. Existing settings are kept.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

for tool in python3 pactl parec pw-cli systemctl; do
    command -v "$tool" >/dev/null || { echo "Missing: $tool" >&2; exit 1; }
done

applet="$HOME/.local/share/plasma/plasmoids/io.github.akiq1776.voiceduck"
install -Dm755 voice-duck "$HOME/.local/bin/voice-duck"
install -Dm644 voice-duck.service "$HOME/.config/systemd/user/voice-duck.service"
[ -e "$HOME/.config/voice-duck.conf" ] || install -Dm644 voice-duck.conf "$HOME/.config/voice-duck.conf"
install -Dm644 plasmoid/metadata.json "$applet/metadata.json"
install -Dm644 plasmoid/contents/ui/main.qml "$applet/contents/ui/main.qml"

systemctl --user daemon-reload
systemctl --user enable voice-duck.service
systemctl --user restart voice-duck.service
echo "Installed. Add the \"Voice Duck\" widget to a panel."
echo "After an update, reload the panel: systemctl --user restart plasma-plasmashell"
