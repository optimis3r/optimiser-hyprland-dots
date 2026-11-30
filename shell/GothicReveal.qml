pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: reveal

    required property url artwork
    required property var doorway
    required property int duration
    required property int frameFade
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
        if (release.running)
            return;
        cover();
        release.start();
    }

    SequentialAnimation {
        id: release
        NumberAnimation {
            target: reveal
            property: reveal.reducedMotion ? "opacity" : "opening"
            to: reveal.reducedMotion ? 0 : 1
            duration: reveal.duration
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: reveal
            property: "opacity"
            to: 0
            duration: reveal.frameFade
            easing.type: Easing.InOutSine
        }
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
            opening: reveal.opening
            scale: 1 + 0.055 * (1 - reveal.opacity)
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
