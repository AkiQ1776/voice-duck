import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property bool ready: false
    property bool duckOn: true
    property int level: 70
    property real hold: 1

    readonly property string tool: "\"$HOME/.local/bin/voice-duck\""

    Plasmoid.icon: duckOn ? "audio-volume-medium" : "audio-volume-muted"
    toolTipMainText: "Voice Duck"
    toolTipSubText: duckOn ? "While someone talks, everything else plays at " + level + "%" : "Off"

    // Commands run one at a time, so fast slider moves are saved in order.
    property var pending: ({})
    property bool busy: false

    function save(key, value) {
        pending[key] = value;
        next();
    }
    function next() {
        const key = Object.keys(pending)[0];
        if (busy || key === undefined)
            return;
        const value = pending[key];
        delete pending[key];
        busy = true;
        shell.connectSource(tool + " --set " + key + "=" + value);
    }
    function load() {
        if (!busy) {
            busy = true;
            shell.connectSource(tool + " --get");
        }
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            root.busy = false;
            if (Object.keys(root.pending).length > 0) {
                root.next();
                return;
            }
            try {
                const c = JSON.parse(data.stdout);
                root.duckOn = c.enabled;
                root.level = c.level;
                root.hold = c.hold;
                root.ready = true;
            } catch (e) {
                root.ready = false;
            }
        }
    }

    Component.onCompleted: load()
    onExpandedChanged: if (root.expanded) load()

    // Icon at full panel height with the current level beside it: a wide, easy target.
    compactRepresentation: MouseArea {
        id: compact
        hoverEnabled: true
        property bool wasExpanded: false
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        RowLayout {
            id: row
            anchors.centerIn: parent
            height: parent.height
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: Plasmoid.icon
                active: compact.containsMouse
                Layout.preferredWidth: compact.height
                Layout.preferredHeight: compact.height
            }
            PC.Label {
                text: root.duckOn ? root.level + "%" : "Off"
                font.bold: true
                font.pixelSize: Math.max(12, Math.round(compact.height * 0.6))
            }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 24
        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: implicitHeight
        spacing: Kirigami.Units.largeSpacing

        PC.Switch {
            objectName: "enabledSwitch"
            text: "Turn everything else down when someone talks"
            checked: root.duckOn
            enabled: root.ready
            onToggled: {
                root.duckOn = checked;
                root.save("enabled", checked ? "yes" : "no");
            }
        }

        RowLayout {
            PC.Label { text: "While someone talks, everything else plays at"; Layout.fillWidth: true }
            PC.Label { text: root.level + "%" }
        }
        PC.Slider {
            objectName: "levelSlider"
            Layout.fillWidth: true
            enabled: root.ready && root.duckOn
            from: 20; to: 95; stepSize: 5
            value: root.level
            onMoved: {
                root.level = value;
                root.save("level", Math.round(value));
            }
        }
        RowLayout {
            PC.Label { text: "Communications louder"; opacity: 0.7; Layout.fillWidth: true }
            PC.Label { text: "Apps louder"; opacity: 0.7 }
        }

        RowLayout {
            PC.Label { text: "After they stop, volume returns in"; Layout.fillWidth: true }
            PC.Label { text: root.hold.toFixed(1) + " s" }
        }
        PC.Slider {
            Layout.fillWidth: true
            enabled: root.ready && root.duckOn
            from: 0.5; to: 4; stepSize: 0.5
            value: root.hold
            onMoved: {
                root.hold = value;
                root.save("hold", value.toFixed(1));
            }
        }

        PC.Button {
            objectName: "resetButton"
            text: "Back to 70%"
            icon.name: "edit-undo"
            enabled: root.ready && root.duckOn && root.level !== 70
            onClicked: {
                root.level = 70;
                root.save("level", 70);
            }
        }

        PC.Label {
            visible: !root.ready
            text: "Settings could not be read."
        }
    }
}
