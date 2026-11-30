pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects

Item {
    id: scene
    required property url artwork
    required property var doorway
    required property real latchLight
    required property real opening

    Item {
        id: plate
        width: 1672
        height: 941
        anchors.centerIn: parent
        scale: Math.max(scene.width / width, scene.height / height)

        Image {
            id: texture
            anchors.fill: parent
            source: scene.artwork
            visible: false
            smooth: !scene.doorway.pixel
            mipmap: !scene.doorway.pixel
        }

        component Cutout: MultiEffect {
            id: cutout
            required property string part
            property real shade: 0
            width: plate.width
            height: plate.height
            source: texture
            brightness: -shade
            maskEnabled: true
            maskSource: Image {
                source: Qt.resolvedUrl("lockscreens/masks/" + scene.doorway.name + "-" + cutout.part + ".png")
            }
        }

        Repeater {
            model: 2
            Item {
                id: leaf
                required property int index
                readonly property bool leftLeaf: index === 0
                readonly property real hinge: leftLeaf ? scene.doorway.leftHinge : scene.doorway.rightHinge
                readonly property real toCenter: plate.width / 2 - hinge
                readonly property real focalLength: 720
                readonly property real angle: (scene.doorway.pixel ? Math.round(scene.opening * 80) / 80 : scene.opening) * (Math.PI / 2 + Math.atan(Math.abs(toCenter) / focalLength))
                readonly property real depth: (leftLeaf ? 1 : -1) * Math.sin(angle) / focalLength
                x: hinge
                y: scene.doorway.eyeY
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(
                        Math.cos(leaf.angle) + leaf.toCenter * leaf.depth, 0, 0, 0,
                        0, 1, 0, 0,
                        0, 0, 1, 0,
                        leaf.depth, 0, 0, 1)
                }
                Cutout {
                    x: -leaf.x
                    y: -leaf.y
                    part: leaf.leftLeaf ? "left" : "right"
                    shade: 0.28 * (1 - Math.max(0, Math.cos(leaf.angle)))
                }
            }
        }

        Loader {
            active: !!scene.doorway.latch
            x: 785; y: 407; width: 102; height: 108
            sourceComponent: Image { source: "../themes/sanguine/assets/latch.png" }
            opacity: scene.latchLight * Math.max(0, 1 - scene.opening * 180)
        }

        Cutout {
            part: "surround"
        }

        // Offset a narrow strip of the gate's own reflected wood by whole pixels.
        Loader {
            active: !!scene.doorway.pixel
            x: 656 + Math.round(2 * Math.sin(scene.opening * 2 * Math.PI)); y: 746; width: 360; height: 31
            sourceComponent: Image {
                source: scene.artwork
                sourceClipRect: Qt.rect(656, 746, 360, 31)
                smooth: false
            }
            opacity: scene.doorway.pixel ? 0.65 * Math.sin(scene.opening * Math.PI) : 0
        }
    }
}
