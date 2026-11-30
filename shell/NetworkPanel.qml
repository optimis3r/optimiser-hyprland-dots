import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: panel

    required property var colors
    required property string headingFont
    required property NetworkService service
    signal closeRequested

    readonly property var state: service.state
    property var joining: null
    property bool submittingPassword: false
    spacing: 12

    onStateChanged: updateLists()
    Component.onCompleted: updateLists()

    function updateLists() {
        updateNetworks(wifiNetworks, state?.accessPoints ?? []);
        updateNetworks(wiredNetworks, state?.ethernet ?? []);
    }

    function openNetwork(network) {
        service.error = "";
        if (network.connected) {
            service.run({action: "disconnect", device: network.device}, "Disconnecting…");
        } else if (!network.saved && ["wpa-psk", "sae"].includes(network.security)) {
            joining = network;
            password.clear();
            password.forceActiveFocus();
        } else if (!network.saved && ["enterprise", "legacy"].includes(network.security)) {
            service.error = "Set up this network in Advanced Settings first.";
        } else {
            service.run({action: "connect", device: network.device, path: network.path}, "Connecting…");
        }
    }

    function submitPassword() {
        if (!joining || !password.text.length || service.busy)
            return;
        service.run({
            action: "connect",
            device: joining.device,
            path: joining.path,
            password: password.text
        }, "Connecting…");
        submittingPassword = true;
        password.clear();
    }

    Connections {
        target: panel.service
        function onActivityChanged() {
            if (panel.service.activity || !panel.submittingPassword)
                return;
            panel.submittingPassword = false;
            if (panel.service.error)
                password.forceActiveFocus();
            else
                panel.joining = null;
        }
    }

    function updateNetworks(model, entries) {
        const keys = new Set(entries.map(entry => entry.key));
        for (let i = model.count - 1; i >= 0; --i) {
            if (!keys.has(model.get(i).key))
                model.remove(i);
        }
        for (let i = 0; i < entries.length; ++i) {
            const entry = entries[i];
            let found = i;
            while (found < model.count && model.get(found).key !== entry.key)
                ++found;
            if (found === model.count)
                model.insert(i, {key: entry.key, record: entry});
            else {
                if (i !== found)
                    model.move(found, i, 1);
                model.setProperty(i, "record", entry);
            }
        }
    }

    ListModel { id: wifiNetworks }
    ListModel { id: wiredNetworks }

    component Control: Button {
        id: control
        hoverEnabled: true
        leftPadding: 12
        rightPadding: 12
        font.pixelSize: 13
        palette.buttonText: panel.colors.ink
        background: Rectangle {
            radius: Math.min(8, panel.colors.lockRadius)
            color: control.hovered || control.down
                ? Qt.tint(panel.colors.panel, Qt.alpha(panel.colors.accent, 0.14))
                : Qt.alpha(panel.colors.panel, 0.72)
            border.color: control.activeFocus ? panel.colors.accent : Qt.alpha(panel.colors.edge, 0.85)
            opacity: control.enabled ? 1 : 0.55
        }
    }

    component Caption: Text {
        color: panel.colors.muted
        font.pixelSize: 12
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    component NetworkRow: Control {
        id: networkRow
        property int signalStrength: -1
        property string glyph
        property string title
        property string subtitle
        property string actionLabel

        Accessible.name: title + ", " + subtitle + (actionLabel ? ", " + actionLabel : "")
        height: 49
        contentItem: RowLayout {
            spacing: 12
            Text {
                text: networkRow.glyph
                opacity: networkRow.signalStrength < 0 ? 1 : 0.65 + 0.35 * networkRow.signalStrength / 100
                Behavior on opacity { NumberAnimation { duration: 110 } }
                color: panel.colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 20
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    Layout.fillWidth: true
                    text: networkRow.title
                    textFormat: Text.PlainText
                    color: panel.colors.ink
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
                Caption {
                    Layout.fillWidth: true
                    text: networkRow.subtitle
                }
            }
            Caption {
                text: networkRow.actionLabel
                color: panel.colors.accent
                visible: text.length > 0
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Text {
            Layout.fillWidth: true
            text: "Network"
            font.family: panel.headingFont
            font.pixelSize: 27
            color: panel.colors.ink
        }
        Control {
            text: "×"
            Accessible.name: "Close network settings"
            font.pixelSize: 18
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            onClicked: panel.closeRequested()
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6
        visible: wiredNetworks.count > 0
        Repeater {
            model: wiredNetworks
            NetworkRow {
                required property var record
                Layout.fillWidth: true
                glyph: "󰈀"
                title: "Ethernet"
                subtitle: record.connected ? "Connected · " + record.name : record.carrier ? "Cable connected" : "Cable unplugged"
                actionLabel: record.connected ? "Disconnect" : record.carrier ? "Connect" : ""
                enabled: !panel.service.busy && (record.connected || record.carrier)
                onClicked: panel.service.run({
                    action: record.connected ? "disconnect" : "ethernet",
                    device: record.device
                }, record.connected ? "Disconnecting…" : "Connecting…")
            }
        }
    }

    RowLayout {
        visible: panel.state?.available ?? false
        Layout.fillWidth: true
        Text {
            Layout.fillWidth: true
            text: "Wi-Fi"
            font.pixelSize: 16
            font.bold: true
            color: panel.colors.ink
        }
        Control {
            text: panel.service.activity === "Scanning for networks…" ? "Scanning…" : "Refresh"
            visible: !!(panel.state?.enabled && panel.state?.wireless && panel.state?.hardwareEnabled)
            enabled: !panel.service.busy
            Layout.preferredHeight: 36
            onClicked: panel.service.run({action: "scan"}, "Scanning for networks…")
        }
        Control {
            text: panel.state?.enabled ? "On" : "Off"
            Accessible.name: panel.state?.enabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on"
            Layout.preferredHeight: 36
            enabled: !!(!panel.service.busy && panel.state?.wireless && panel.state?.hardwareEnabled)
            onClicked: panel.service.run({action: "radio", enabled: !panel.state.enabled}, "Updating Wi-Fi…")
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: accessPoints
            anchors.fill: parent
            model: wifiNetworks
            spacing: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: NetworkRow {
                required property int index
                required property var record
                width: accessPoints.width - (accessPoints.contentHeight > accessPoints.height ? 12 : 0)
                signalStrength: record.strength ?? -1
                glyph: record.icon
                title: record.name
                subtitle: {
                    if (record.connected)
                        return "Connected · " + record.strength + "%";
                    const security = record.security === "open" ? "Open"
                        : record.security === "enterprise" ? "Enterprise" : "Secured";
                    return (record.saved ? "Saved · " : "") + security + " · " + record.strength + "%";
                }
                actionLabel: record.connected ? "Disconnect" : "Connect"
                enabled: !panel.service.busy
                onActiveFocusChanged: if (activeFocus)
                    accessPoints.positionViewAtIndex(index, ListView.Contain)
                onClicked: panel.openNetwork(record)
            }
        }

        Caption {
            anchors.centerIn: parent
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            visible: !wifiNetworks.count
            text: {
                if (!panel.state)
                    return "Loading networks…";
                if (!panel.state.available)
                    return panel.state.message ?? "NetworkManager is unavailable.";
                if (!panel.state.wireless)
                    return "No Wi-Fi adapter detected.";
                if (!panel.state.hardwareEnabled)
                    return "Wi-Fi is blocked by the hardware switch.";
                if (!panel.state.enabled)
                    return "Wi-Fi is off.";
                return panel.service.activity || "No Wi-Fi networks found. Select Refresh to scan again.";
            }
        }
    }

    ColumnLayout {
        visible: panel.joining !== null
        Layout.fillWidth: true
        spacing: 6
        Caption {
            Layout.fillWidth: true
            text: panel.joining?.name ?? ""
        }
        RowLayout {
            Layout.fillWidth: true
            TextField {
                id: password
                Layout.fillWidth: true
                Layout.preferredHeight: 38
                color: panel.colors.ink
                placeholderTextColor: panel.colors.muted
                placeholderText: "Wi-Fi password"
                Accessible.name: "Wi-Fi password"
                enabled: !panel.service.busy
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                background: Rectangle {
                    radius: Math.min(8, panel.colors.lockRadius)
                    color: panel.colors.panel
                    border.color: password.activeFocus ? panel.colors.accent : panel.colors.edge
                }
                onAccepted: panel.submitPassword()
            }
            Control {
                text: "Cancel"
                enabled: !panel.service.busy
                onClicked: {
                    password.clear();
                    panel.joining = null;
                }
            }
            Control {
                text: "Connect"
                enabled: password.text.length > 0 && !panel.service.busy
                onClicked: panel.submitPassword()
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Caption {
            Layout.fillWidth: true
            text: panel.service.error || panel.service.activity
            color: panel.service.error ? panel.colors.accent : panel.colors.muted
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
        }
        Control {
            text: "Advanced Settings"
            visible: panel.state?.available ?? false
            onClicked: {
                Quickshell.execDetached([Quickshell.env("VESPER_ROOT") + "/bin/vesper", "network-settings"]);
                panel.closeRequested();
            }
        }
    }
}
