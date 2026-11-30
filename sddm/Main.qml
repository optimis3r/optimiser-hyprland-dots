import "Palettes.js" as Palettes
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: greeter

    property string theme: config.stringValue("DefaultTheme") || "vesper"
    readonly property var profile: Palettes.forTheme(theme)
    readonly property bool rightAligned: profile.lockSide === "right"
    property bool reducedMotion: false
    property bool signingIn: false
    property bool authenticated: false
    Timer { id: failureWash; interval: 230 }

    function signIn() {
        if (signingIn || !account.text.trim().length)
            return ;

        signingIn = true;
        failure.text = "";
        sddm.login(account.text.trim(), password.text, sessions.currentIndex);
    }

    color: profile.surface
    Component.onCompleted: {
        try {
            let request = new XMLHttpRequest();
            request.open("GET", "file://" + config.stringValue("ThemeState"), false);
            request.send();
            const selected = request.responseText.trim();
            if (Object.prototype.hasOwnProperty.call(Palettes.profiles, selected))
                greeter.theme = selected;
            request.open("GET", "file://" + config.stringValue("MotionState"), false);
            request.send();
            greeter.reducedMotion = request.responseText.trim() === "reduced";

        } catch (error) {
        }
        if (account.text.length)
            password.forceActiveFocus();
        else
            account.forceActiveFocus();
    }

    FontLoader {
        id: heading

        source: greeter.profile.fontFile.length ? "fonts/" + greeter.profile.fontFile : ""
    }

    Image {
        id: lockPlate
        anchors.fill: parent
        source: "lockscreens/" + greeter.theme + ".jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        smooth: greeter.theme !== "overgrowth"
        Behavior on opacity { NumberAnimation { duration: greeter.reducedMotion ? 110 : 360; easing.type: Easing.OutSine } }
    }

    Image {
        anchors.fill: lockPlate
        source: "exposure/" + greeter.theme + ".png"
        fillMode: Image.PreserveAspectCrop
        opacity: lockPlate.status === Image.Ready ? 0 : 1
        Behavior on opacity {
            NumberAnimation { duration: greeter.reducedMotion ? 110 : 480; easing.type: Easing.InOutSine }
        }
    }

    ColumnLayout {
        visible: !greeter.authenticated
        anchors.left: greeter.rightAligned ? undefined : parent.left
        anchors.right: greeter.rightAligned ? parent.right : undefined
        anchors.top: parent.top
        anchors.margins: Math.max(24, Math.min(parent.width, parent.height) * 0.05)
        spacing: 2

        Text {
            Layout.alignment: greeter.rightAligned ? Qt.AlignRight : Qt.AlignLeft
            text: Qt.formatTime(clock.now, "HH:mm")
            color: greeter.profile.ink
            font.family: heading.name || greeter.profile.font
            font.pixelSize: 50
            style: Text.Outline
            styleColor: greeter.profile.surface
        }

        Text {
            Layout.alignment: greeter.rightAligned ? Qt.AlignRight : Qt.AlignLeft
            text: Qt.formatDate(clock.now, greeter.profile.lockDate)
            font.family: heading.name || greeter.profile.font
            color: greeter.profile.ink
            font.pixelSize: 15
            style: Text.Outline
            styleColor: greeter.profile.surface
        }

    }

    Timer {
        id: clock

        property date now: new Date()

        running: true
        repeat: true
        interval: 1000
        onTriggered: now = new Date()
    }

    Rectangle {
        visible: !greeter.authenticated
        width: Math.min(parent.width - 42, parent.width >= 1080 ? parent.width * 0.25 : 350, 390)
        readonly property real inset: Math.max(24, parent.width * 0.032)
        x: parent.width < 1080 ? (parent.width - width) / 2 : greeter.rightAligned ? parent.width - width - inset : inset
        y: parent.width >= 1080 ? (parent.height - height) / 2 : Math.max(48, parent.height - height - 80)
        height: fields.implicitHeight + 46
        radius: greeter.profile.lockRadius
        color: Qt.alpha(greeter.profile.surface, 0.88)
        border.color: greeter.profile.edge

        ColumnLayout {
            id: fields

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 23
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: greeter.profile.name
                color: greeter.profile.accent
                font.family: heading.name || greeter.profile.font
                font.pixelSize: 35
                elide: Text.ElideRight
            }

            Field {
                id: account

                Layout.fillWidth: true
                placeholderText: qsTr("Username")
                text: userModel.lastUser || ""
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                onAccepted: password.forceActiveFocus()
            }

            Field {
                id: password

                Layout.fillWidth: true
                placeholderText: qsTr("Password")
                echoMode: TextInput.Password
                enabled: !greeter.signingIn
                onAccepted: greeter.signIn()
            }

            Text {
                id: failure

                Layout.fillWidth: true
                visible: text.length > 0
                color: greeter.profile.lockError
                wrapMode: Text.WordWrap
                font.pixelSize: 13
            }

            ComboBox {
                id: sessions

                Layout.fillWidth: true
                Accessible.name: qsTr("Desktop session")
                textRole: "name"
                model: sessionModel
                currentIndex: Math.max(0, sessionModel.lastIndex)
                enabled: !greeter.signingIn
                palette.text: greeter.profile.ink
                palette.buttonText: greeter.profile.ink
                palette.window: greeter.profile.panel
                palette.base: greeter.profile.panel
                palette.highlight: greeter.profile.accent
                palette.highlightedText: greeter.profile.surface

                background: Rectangle {
                    implicitHeight: 40
                    radius: greeter.profile.lockRadius
                    color: greeter.profile.panel
                    border.color: sessions.activeFocus ? greeter.profile.accent : greeter.profile.edge
                }

            }

            Action {
                Layout.fillWidth: true
                text: greeter.signingIn ? qsTr("Signing in…") : qsTr("Sign in")
                primary: true
                enabled: !greeter.signingIn && account.text.trim().length > 0
                onClicked: greeter.signIn()
            }

        }

    }

    RowLayout {
        visible: !greeter.authenticated
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 26
        spacing: 8

        Action {
            text: qsTr("Restart")
            visible: sddm.canReboot
            onClicked: sddm.reboot()
        }

        Action {
            text: qsTr("Shut down")
            visible: sddm.canPowerOff
            onClicked: sddm.powerOff()
        }

    }

    Connections {
        function onLoginFailed() {
            greeter.signingIn = false;
            password.clear();
            password.forceActiveFocus();
            failureWash.restart();
            failure.text = qsTr("Sign-in failed. Check your username and password.");
        }

        function onLoginSucceeded() {
            password.clear();
            greeter.authenticated = true;
        }

        target: sddm
    }

    component Field: TextField {
        id: field

        color: greeter.profile.ink
        placeholderTextColor: greeter.profile.muted
        selectionColor: greeter.profile.accent
        selectedTextColor: greeter.profile.surface
        leftPadding: 12
        font.pixelSize: 15

        background: Rectangle {
            implicitHeight: 44
            radius: greeter.profile.lockRadius
            color: field === password && failureWash.running ? Qt.tint(greeter.profile.panel, Qt.alpha(greeter.profile.lockError, 0.22)) : greeter.profile.panel
            Behavior on color { ColorAnimation { duration: 90 } }
            border.color: field.activeFocus ? greeter.profile.accent : greeter.profile.edge
        }

    }

    component Action: Button {
        id: action

        property bool primary: false

        palette.buttonText: primary ? greeter.profile.surface : greeter.profile.ink
        opacity: enabled ? 1 : 0.55
        palette.highlight: greeter.profile.accent
        font.pixelSize: 14
        leftPadding: 16
        rightPadding: 16

        background: Rectangle {
            implicitHeight: 42
            radius: greeter.profile.lockRadius
            color: action.primary ? (action.hovered ? Qt.lighter(greeter.profile.accent, 1.12) : greeter.profile.accent) : (action.hovered ? Qt.lighter(greeter.profile.panel, 1.25) : greeter.profile.panel)
            border.color: action.activeFocus ? greeter.profile.ink : greeter.profile.edge
        }

    }

}
