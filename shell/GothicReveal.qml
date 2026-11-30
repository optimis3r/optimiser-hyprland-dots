pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: reveal

    required property url artwork
    required property var doorway
    required property int duration
    required property int frameFade
    property bool reducedMotion: false
    // A single playhead makes a relock retrace the exact frame already on screen.
    property real elapsed: 0
    readonly property int total: duration + frameFade
    readonly property int hold: reducedMotion ? 0 : doorway ? 28 : 62
    readonly property real travel: Math.max(0, Math.min(1, (elapsed - hold) / (duration - hold)))
    readonly property real opening: reducedMotion ? 0 : travel < 0.5
        ? 4 * travel * travel * travel : 1 - Math.pow(-2 * travel + 2, 3) / 2
    readonly property real latchLight: doorway?.latch && hold ? 0.8 * Math.min(1, elapsed / hold) : 0

    opacity: reducedMotion ? Math.pow(1 - travel, 3)
        : frameFade ? (1 + Math.cos(Math.PI * Math.max(0, elapsed - duration) / frameFade)) / 2
        : elapsed < total ? 1 : 0
    visible: opacity > 0
    clip: true
    signal closed()

    function seek(value) {
        playback.stop();
        elapsed = value;
    }

    function playTo(value) {
        playback.stop();
        playback.to = value;
        playback.duration = Math.round(Math.abs(value - elapsed));
        playback.start();
    }

    NumberAnimation {
        id: playback
        target: reveal
        property: "elapsed"
        easing.type: Easing.Linear
        onFinished: if (to === 0) reveal.closed()
    }

    Loader {
        anchors.fill: parent
        sourceComponent: reveal.reducedMotion ? still : reveal.doorway ? hinged : split
    }

    Component {
        id: still
        Image {
            source: reveal.artwork
            fillMode: Image.PreserveAspectCrop
        }
    }

    Component {
        id: hinged
        Doorway {
            artwork: reveal.artwork
            doorway: reveal.doorway
            latchLight: reveal.latchLight
            opening: reveal.opening
        }
    }

    Component {
        id: split
        Item {
            Repeater {
                model: 2
                Item {
                    id: half
                    required property int index
                    width: reveal.width / 2
                    height: reveal.height
                    x: index * width + (index === 0 ? -1 : 1) * reveal.opening * width
                    clip: true
                    Image {
                        x: -half.index * half.width
                        width: reveal.width
                        height: reveal.height
                        source: reveal.artwork
                        fillMode: Image.PreserveAspectCrop
                        mipmap: true
                    }
                }
            }
        }
    }
}
