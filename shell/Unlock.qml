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
    property string lockPid: Quickshell.env("VESPER_LOCK_PID") || ""
    property string readyFile: Quickshell.env("VESPER_LOCK_READY") || ""
    property string phase: mode === "lock" && !readyFile ? "waiting"
                           : mode === "lock" || mode === "preview" ? "closing" : "closed"
    property var pendingScreens: []

    function beginClose() {
        pendingScreens = Quickshell.screens.map(screen => screen.name);
        phase = "closing";
    }
    Component.onCompleted: if (phase === "closing") beginClose()

    function screenClosed(name) {
        if (phase !== "closing") return;
        pendingScreens = pendingScreens.filter(screen => screen !== name && Quickshell.screens.some(s => s.name === screen));
        if (pendingScreens.length) return;
        phase = "closed";
        if (readyFile) acknowledge.running = true;
        if (mode === "preview" && !lockPid) previewPause.start();
    }

    IpcHandler {
        target: "reveal"
        function finishForCapture(): void {
            if (transition.phase === "opening" || (transition.mode === "preview" && !transition.lockPid))
                Qt.quit();
        }
        function relock(pid: string, ready: string, profile: string): bool {
            if (transition.phase !== "opening" || profile !== transition.theme || !ready)
                return false;
            teardown.stop();
            transition.readyFile = ready;
            transition.lockPid = pid;
            transition.beginClose();
            return true;
        }
    }

    Process {
        id: acknowledge
        command: ["/usr/bin/touch", "--", transition.readyFile]
    }

    function release() {
        phase = "opening";
        teardown.restart();
    }

    Timer {
        id: previewPause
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
        running: !!transition.lockPid && transition.phase !== "opening"
        command: [Quickshell.env("VESPER_ROOT") + "/bin/auth-reveal", "track", transition.lockPid]
        stdout: SplitParser {
            onRead: line => {
                if (line === "locked")
                    transition.phase = "secured";
                else if (line === "unlocked")
                    transition.release();
            }
        }
        onExited: (code, status) => {
            if ((code !== 0 || status !== 0) && transition.phase !== "opening")
                Qt.quit();
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: output
            required property var modelData
            visible: transition.phase !== "waiting"
            screen: modelData
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "vesper-auth-reveal"
            readonly property bool closingLock: !!transition.lockPid && !!transition.readyFile
                                                && ["closing", "closed"].includes(transition.phase)
            WlrLayershell.keyboardFocus: closingLock ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { width: output.closingLock ? output.width : 0; height: output.closingLock ? output.height : 0 }

            GothicReveal {
                id: gate
                anchors.fill: parent
                artwork: Qt.resolvedUrl("lockscreens/" + transition.theme + ".jpg")
                doorway: transition.doorway
                frameFade: transition.frameFade
                duration: transition.revealDuration - transition.frameFade
                reducedMotion: transition.reduced
                function syncPhase(initial) {
                    switch (transition.phase) {
                    case "closing":
                        if (initial) seek(total);
                        playTo(0);
                        break;
                    case "opening": playTo(total); break;
                    default: seek(0);
                    }
                }
                Component.onCompleted: syncPhase(true)
                onClosed: transition.screenClosed(output.modelData.name)
                Connections {
                    target: transition
                    function onPhaseChanged() { gate.syncPhase(false); }
                }
            }
        }
    }
}
