import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Doorways.js" as Doorways

ShellRoot {
    id: transition

    readonly property string mode: Quickshell.env("VESPER_REVEAL_MODE")
    readonly property bool reduced: Quickshell.env("VESPER_REDUCED_MOTION") === "1"
    readonly property string theme: Quickshell.env("VESPER_THEME") || "vesper"
    readonly property var doorway: Doorways.forTheme(theme)
    readonly property int revealDuration: reduced ? 200 : 690
    readonly property int frameFade: doorway && !reduced ? 150 : 0
    property bool covered: mode !== "lock"
    property bool releasing: false

    function release() {
        releasing = true;
        teardown.start();
    }

    Timer {
        running: transition.mode === "preview"
        interval: 330
        onTriggered: transition.release()
    }

    Process {
        running: transition.mode === "boot"
        command: [Quickshell.env("VESPER_ROOT") + "/bin/auth-reveal", "wait-for-wallpaper"]
        onExited: transition.release()
    }

    Timer {
        id: teardown
        interval: transition.revealDuration + 110
        onTriggered: Qt.quit()
    }

    Process {
        running: transition.mode === "lock"
        command: [Quickshell.env("VESPER_ROOT") + "/bin/auth-reveal", "track", Quickshell.env("VESPER_LOCK_PID")]
        stdout: SplitParser {
            onRead: line => {
                if (line === "locked")
                    transition.covered = true;
                else if (line === "unlocked")
                    transition.release();
            }
        }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0)
                Qt.quit();
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            visible: transition.covered
            screen: modelData
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "vesper-auth-reveal"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            GothicReveal {
                id: gate
                anchors.fill: parent
                artwork: Qt.resolvedUrl("lockscreens/" + transition.theme + ".jpg")
                doorway: transition.doorway
                frameFade: transition.frameFade
                duration: transition.revealDuration - transition.frameFade
                reducedMotion: transition.reduced
                Component.onCompleted: if (transition.covered) cover()
                Connections {
                    target: transition
                    function onCoveredChanged() {
                        if (transition.covered)
                            gate.cover();
                    }
                    function onReleasingChanged() {
                        if (transition.releasing)
                            gate.open();
                    }
                }
            }
        }
    }
}
