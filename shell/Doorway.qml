pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Item {
    id: scene
    required property url artwork
    required property var doorway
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
            mipmap: true
        }

        component Cutout: Shape {
            id: cutout
            required property string outline
            property real shade: 0
            width: plate.width
            height: plate.height

            ShapePath {
                strokeWidth: -1
                fillItem: texture
                PathSvg { path: cutout.outline }
            }
            ShapePath {
                strokeWidth: -1
                fillColor: Qt.rgba(0, 0, 0, cutout.shade)
                PathSvg { path: cutout.shade > 0 ? cutout.outline : "" }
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
                readonly property real angle: scene.opening * (Math.PI / 2 + Math.atan(Math.abs(toCenter) / focalLength))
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
                    outline: leaf.leftLeaf ? scene.doorway.left : scene.doorway.right
                    shade: 0.28 * (1 - Math.max(0, Math.cos(leaf.angle)))
                }
            }
        }

        Cutout {
            outline: "M0 0 H1672 V941 H0 Z " + scene.doorway.left + " " + scene.doorway.right
        }
    }
}
