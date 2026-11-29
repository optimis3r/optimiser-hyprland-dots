import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Palettes.js" as Palettes

ShellRoot {
    id: freeze

    readonly property var monitorRects: JSON.parse(Quickshell.env("VESPER_SNIP_MONITORS"))
    readonly property string frameFile: Quickshell.env("VESPER_SNIP_FRAME")
    readonly property string selectionFile: Quickshell.env("VESPER_SNIP_SELECTION")
    property int loaded: 0

    onLoadedChanged: {
        if (loaded === Object.keys(monitorRects).length) {
            watchdog.stop();
            startSelection.start();
        }
    }

    Timer {
        id: watchdog
        interval: 5000
        running: true
        onTriggered: Qt.exit(2)
    }

    Timer {
        id: startSelection
        // Give the frozen surfaces a frame before Slurp maps above them.
        interval: 50
        onTriggered: selector.running = true
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: panel
            required property var modelData
            readonly property var rect: freeze.monitorRects[modelData.name]

            screen: modelData
            visible: !!rect && image.status === Image.Ready
            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "vesper-screenshot"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            Image {
                id: image
                anchors.fill: parent
                source: panel.rect ? freeze.frameFile : ""
                sourceClipRect: panel.rect ? Qt.rect(...panel.rect) : Qt.rect(0, 0, 0, 0)
                cache: false
                smooth: false
                onStatusChanged: {
                    if (status === Image.Ready)
                        freeze.loaded += 1;
                    else if (status === Image.Error)
                        Qt.exit(2);
                }
            }
        }
    }

    Process {
        id: selector
        command: ["/usr/bin/bash", "-c", 'exec /usr/bin/slurp -b 00000040 -c "$2" -s 00000000 < /dev/null > "$1"', "vesper-snip", freeze.selectionFile, Palettes.forTheme(Quickshell.env("VESPER_THEME")).accent.slice(1) + "ff"]
        onExited: (code, status) => Qt.exit(status === 0 && code <= 1 ? 0 : 2)
    }
}
