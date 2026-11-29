import QtQuick

Item {
    id: reveal

    required property var palette
    required property int duration
    property bool reducedMotion: false
    property real opening: 0

    opacity: 0
    visible: opacity > 0
    clip: true

    function cover() {
        opening = 0;
        opacity = 1;
    }

    function open() {
        if (!drawback.running) {
            cover();
            drawback.start();
        }
    }

    NumberAnimation {
        id: drawback
        target: reveal
        property: reveal.reducedMotion ? "opacity" : "opening"
        to: reveal.reducedMotion ? 0 : 1
        duration: reveal.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.23, 1, 0.32, 1, 1, 1]
        onFinished: reveal.opacity = 0
    }

    Rectangle {
        anchors.fill: parent
        color: reveal.palette.surface
        opacity: 0.62 * (1 - reveal.opening)
    }

    Repeater {
        model: 2
        Item {
            id: door
            required property int index
            width: Math.ceil(reveal.width / 2)
            height: reveal.height
            x: index * width
            clip: true
            transform: Translate {
                x: (door.index === 0 ? -1 : 1) * reveal.opening * door.width
            }

            Rectangle {
                x: -door.x
                width: reveal.width
                height: reveal.height
                color: reveal.palette.surface

                Image {
                    anchors.fill: parent
                    source: "gothic-unlock-closed.jpg"
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    mipmap: true
                }
            }
        }
    }
}
