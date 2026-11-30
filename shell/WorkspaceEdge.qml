import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: edge
    required property var modelData
    required property string theme
    required property url material
    required property bool reduced
    readonly property var monitor: Hyprland.monitorFor(modelData)
    readonly property int workspace: monitor?.activeWorkspace?.id ?? 0
    property int previous: 0
    property int direction: 1
    property real phase: 1
    function finish() {
        travel.stop();
        phase = 1;
    }
    onWorkspaceChanged: {
        if (previous && workspace && !reduced) {
            direction = workspace >= previous ? 1 : -1;
            travel.restart();
        }
        previous = workspace;
    }
    screen: modelData
    visible: phase < 1
    anchors { bottom: true; left: true; right: true }
    implicitHeight: theme === "icarus" ? 35 : 24
    color: "transparent"
    mask: Region {}
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "vesper-material"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    Image {
        anchors.fill: parent
        source: edge.material
        fillMode: Image.PreserveAspectCrop
        horizontalAlignment: edge.direction > 0 ? Image.AlignRight : Image.AlignLeft
        smooth: edge.theme !== "overgrowth"
        opacity: 0.5 * Math.sin(Math.PI * edge.phase)
        transform: Translate {
            x: edge.theme === "icarus" ? 0 : edge.direction * Math.round(10 * (1 - edge.phase))
            y: edge.theme === "icarus" ? Math.round(6 * edge.phase) : 0
        }
    }
    NumberAnimation {
        id: travel
        target: edge
        property: "phase"
        from: 0
        to: 1
        duration: 190
        easing.type: Easing.InOutSine
    }
}
