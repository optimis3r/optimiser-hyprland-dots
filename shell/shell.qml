import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "Palettes.js" as Palettes

ShellRoot {
    id: shell

    readonly property var palette: Palettes.forTheme(Quickshell.env("VESPER_THEME"))
    readonly property string theme: Quickshell.env("VESPER_THEME") || "vesper"
    readonly property bool reduced: Quickshell.env("VESPER_REDUCED_MOTION") === "1"
    readonly property bool pixel: theme === "overgrowth"
    readonly property url material: localImage(Quickshell.env("VESPER_THEME_DIR") + "/assets/material.png")
    property string page: ""
    property string displayedPage: ""
    property real panelProgress: 0
    property bool capturing: false
    signal finishEffects()
    property rect captureRect: Qt.rect(0, 0, 0, 0)
    Timer {
        id: captureLease
        interval: 10000
        onTriggered: shell.capturing = false
    }
    Timer {
        id: confirmation
        interval: 135
    }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: flash
            required property var modelData
            screen: modelData
            readonly property rect box: shell.captureRect
            visible: confirmation.running && !shell.capturing && box.x < modelData.x + modelData.width
                     && box.y < modelData.y + modelData.height && box.x + box.width > modelData.x
                     && box.y + box.height > modelData.y
            color: "transparent"
            anchors { top: true; left: true; bottom: true; right: true }
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "vesper-material"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            Rectangle {
                x: flash.box.x - flash.modelData.x
                y: flash.box.y - flash.modelData.y
                width: flash.box.width
                height: flash.box.height
                color: "transparent"
                border.width: 2
                border.color: shell.palette.accent
                opacity: 0.65
            }
        }
    }
    Behavior on panelProgress {
        enabled: !shell.capturing
        NumberAnimation { duration: shell.reduced ? 90 : 155; easing.type: Easing.OutCubic }
    }

    Variants {
        model: Quickshell.screens
        WorkspaceEdge {
            id: edge
            theme: shell.theme
            material: shell.material
            reduced: shell.reduced || shell.capturing
            Connections {
                target: shell
                function onFinishEffects() { edge.finish(); }
            }
        }
    }
    property var windows: []
    property var workspaces: []
    property var monitors: []
    property var frames: ({})
    property string message: ""
    property var screen: null
    readonly property url underlay: localImage(Quickshell.env("VESPER_THEME_DIR") + "/assets/underlay.jpg")
    readonly property url wallpaper: localImage(Quickshell.env("VESPER_WALLPAPER"))
    readonly property int overviewWidth: Math.min(1440, (screen?.width ?? 1472) - 32)
    readonly property int workspaceGap: 12
    readonly property real workspaceWidth: (overviewWidth - 40 - 4 * workspaceGap) / 5
    readonly property real workspaceHeight: workspaceWidth * 9 / 16
    readonly property int overviewHeight: 40 + 2 * workspaceHeight + workspaceGap + (message.length ? 28 : 0)

    function localImage(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }
    onPanelProgressChanged: if (!page && panelProgress === 0) frames = ({})
    onPageChanged: {
        if (page) {
            displayedPage = page;
            if (page !== "overview")
                frames = ({});
        }
        panelProgress = page ? 1 : 0;
    }
    property string focusedWorkspace: ""

    NetworkService {
        id: networkService
        observing: shell.page === "network"
    }

    function open(pageName) {
        if (page === pageName) {
            page = "";
            return;
        }
        const monitor = Hyprland.focusedMonitor?.name;
        screen = Quickshell.screens.find(screen => screen.name === monitor) ?? Quickshell.screens[0];
        focusedWorkspace = Hyprland.focusedWorkspace?.name ?? "";
        message = "";
        page = pageName;
        if (pageName === "overview")
            refresh.restart();
    }

    function windowAction(action, address, target) {
        if (operate.running || !/^0x[0-9a-f]+$/i.test(address))
            return;
        const args = [action, address, target ?? ""].map(value => JSON.stringify(value)).join(", ");
        operate.command = ["/usr/bin/hyprctl", "repl", "return vesper_move_tab(" + args + ")"];
        operate.running = true;
    }

    function switchWorkspace(number) {
        page = "";
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + number + " })");
    }

    function monitorBox(number) {
        const workspace = workspaces.find(workspace => workspace.id === number);
        const monitor = monitors.find(monitor => monitor.name === (workspace?.monitor ?? screen?.name));
        if (!monitor)
            return {
                x: 0,
                y: 0,
                width: screen?.width ?? 1920,
                height: screen?.height ?? 1080
            };
        const rotated = monitor.transform % 2;
        return {
            x: monitor.x,
            y: monitor.y,
            width: (rotated ? monitor.height : monitor.width) / monitor.scale,
            height: (rotated ? monitor.width : monitor.height) / monitor.scale
        };
    }

    function windowGroups(workspace) {
        const entries = windows.filter(window => window.workspace?.address === workspace);
        const byAddress = new Map(entries.map(window => [window.address, window]));
        const seen = new Set();
        const groups = [];
        for (const window of entries) {
            if (seen.has(window.address))
                continue;
            const order = window.grouped?.length > 1 ? window.grouped : [window.address];
            const tabs = order.map(address => byAddress.get(address)).filter(Boolean);
            if (!tabs.length)
                continue;
            tabs.forEach(tab => seen.add(tab.address));
            const front = tabs.find(tab => tab.visible && !tab.hidden) ?? tabs.find(tab => !tab.hidden) ?? tabs[0];
            groups.push({
                tabs,
                front
            });
        }
        return groups;
    }

    IpcHandler {
        target: "desktop"
        function captured(x: int, y: int, width: int, height: int): void {
            shell.captureRect = Qt.rect(x, y, width, height);
            confirmation.restart();
        }
        function capture(active: bool): void {
            captureLease.running = active;
            confirmation.stop();
            shell.capturing = active;
            if (active)
                shell.finishEffects();
        }
        function toggle(): void {
            shell.open("overview");
        }
        function calendar(): void {
            shell.open("calendar");
        }
        function network(): void {
            shell.open("network");
        }
        function power(): void {
            shell.open("power");
        }
        function close(): void {
            shell.page = "";
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (shell.page === "overview" && /^(activewindow|openwindow|closewindow|movewindow|changegroup|togglegroup|moveintogroup|moveoutofgroup|workspace|windowtitle|focusedmon)/.test(event.name)) {
                refresh.restart();
            }
        }
    }

    Timer {
        id: refresh
        interval: 45
        onTriggered: {
            if (shell.page !== "overview")
                return;
            if (clients.running || spaces.running || outputs.running) {
                restart();
                return;
            }
            clients.running = true;
            spaces.running = true;
            outputs.running = true;
        }
    }

    Process {
        id: clients
        command: ["/usr/bin/hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    shell.windows = JSON.parse(text).filter(window => window.mapped && (!window.hidden || window.grouped?.length));
                } catch (error) {
                    shell.message = "Open windows could not be read.";
                }
            }
        }
    }

    Process {
        id: spaces
        command: ["/usr/bin/hyprctl", "workspaces", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    shell.workspaces = JSON.parse(text);
                } catch (error) {
                    shell.message = "Workspaces could not be read.";
                }
            }
        }
    }

    Process {
        id: outputs
        command: ["/usr/bin/hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    shell.monitors = JSON.parse(text);
                } catch (error) {
                    shell.message = "Displays could not be read.";
                }
            }
        }
    }

    Timer {
        interval: 850
        repeat: true
        running: shell.page === "overview"
        triggeredOnStart: true
        onTriggered: if (!capture.running)
            capture.running = true
    }

    Process {
        id: capture
        command: [Quickshell.env("VESPER_ROOT") + "/bin/workspace-capture"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (shell.page !== "overview")
                    return;
                const captured = {};
                for (const line of text.trim().split("\n")) {
                    const match = /^(10|[1-9]) ([A-Za-z0-9+/=]+)$/.exec(line);
                    if (match)
                        captured[match[1]] = "data:image/png;base64," + match[2];
                }
                if (Object.keys(captured).length > 0)
                    shell.frames = captured;
            }
        }
    }

    Process {
        id: operate
        stdout: StdioCollector {
            onStreamFinished: {
                const result = text.trim();
                if (result.length)
                    shell.message = result;
                refresh.restart();
            }
        }
    }

    Variants {
        model: ["overview", "calendar", "network", "power"]
        LazyLoader {
            id: pageLoader
            required property string modelData
            active: shell.displayedPage === modelData && (!!shell.page || shell.panelProgress > 0)
            PanelWindow {
                id: popup
                screen: shell.screen
                color: "transparent"
                readonly property var pageSize: ({
                    overview: [shell.overviewWidth, shell.overviewHeight],
                    power: [530, 294],
                    network: [470, 540],
                    calendar: [420, 440]
                })[pageLoader.modelData] ?? [420, 440]
                implicitWidth: Math.min(pageSize[0], (screen?.width ?? 1100) - 32)
                implicitHeight: Math.min(pageSize[1], (screen?.height ?? 680) - 32)
                readonly property bool barPanel: ["network", "calendar"].includes(pageLoader.modelData)
                anchors.top: barPanel
                anchors.right: barPanel && !(pageLoader.modelData === "calendar" && shell.theme === "sanguine")
                margins.top: barPanel ? 52 : 0
                margins.right: barPanel ? 12 : 0
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: pageLoader.modelData === "overview" ? "vesper-overview" : "vesper-popup"
                WlrLayershell.keyboardFocus: shell.page ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                HyprlandFocusGrab {
                    id: grab
                    windows: [popup]
                    active: popup.visible
                    onCleared: if (shell.page === pageLoader.modelData)
                        shell.page = ""
                }

                ClippingRectangle {
                    anchors.fill: parent
                    id: surface
                    readonly property bool hatch: pageLoader.modelData === "power" && (shell.pixel || shell.theme === "infernum")
                    enabled: !!shell.page
                    opacity: shell.capturing ? (shell.page ? 1 : 0) : shell.panelProgress
                    transform: Translate {
                        y: shell.reduced || shell.capturing || surface.hatch ? 0 : Math.round((popup.barPanel ? -8 : 10) * (1 - shell.panelProgress))
                    }
                    color: Qt.alpha(shell.palette.surface, 0.96)
                    border.color: Qt.alpha(shell.palette.accent, 0.34)
                    border.width: 1
                    contentUnderBorder: true
                    radius: shell.palette.lockRadius
                    focus: true
                    Keys.onEscapePressed: shell.page = ""

                    Image {
                        id: art
                        anchors.fill: parent
                        source: shell.underlay
                        fillMode: Image.PreserveAspectCrop
                        opacity: 0.25
                    }
                    Image {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                        height: Math.min(40, parent.height / 8)
                        source: shell.material
                        fillMode: Image.PreserveAspectCrop
                        smooth: !shell.pixel
                        opacity: 0.5
                    }
                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: shell.page = ""
                    }
                    Loader {
                        anchors.fill: parent
                        anchors.margins: 20
                        sourceComponent: ({overview, power, network, calendar})[pageLoader.modelData] ?? null
                    }
                    Rectangle {
                        visible: surface.hatch && !shell.reduced && !shell.capturing && shell.panelProgress < 1
                        width: parent.width
                        height: Math.round(parent.height * (1 - shell.panelProgress) / (shell.pixel ? 4 : 1)) * (shell.pixel ? 4 : 1)
                        color: shell.palette.surface
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width; height: 2
                            color: shell.palette.edge
                        }
                    }
                }
            }
        }
    }

    component TextButton: Button {
        id: button
        palette.buttonText: shell.palette.ink
        palette.button: shell.palette.panel
        palette.highlight: shell.palette.accent
        font.pixelSize: 13
        background: Rectangle {
            radius: Math.min(7, shell.palette.lockRadius)
            color: (button.down || button.hovered) ? Qt.tint(shell.palette.panel, Qt.alpha(shell.palette.accent, 0.14)) : shell.palette.panel
            Behavior on color { ColorAnimation { duration: 100 } }
            border.color: button.activeFocus ? shell.palette.accent : shell.palette.edge
        }
    }

    component WindowHandle: Item {
        id: handle
        required property var client
        required property Item dragLayer
        readonly property bool hovered: hit.containsMouse
        readonly property bool dropping: dropZone.containsDrag
        readonly property bool dragging: hit.drag.active
        readonly property string title: client.title || client.class

        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: title
        Keys.onReturnPressed: focusWindow()
        Keys.onSpacePressed: focusWindow()
        Keys.onEscapePressed: shell.page = ""

        function focusWindow() {
            shell.windowAction("focus", client.address);
            shell.page = "";
        }

        function followCursor() {
            if (!hit.drag.active)
                return;
            const pointer = proxy.mapToItem(dragLayer, 0, 0);
            dragLayer.pointer = pointer;
            dragLayer.client = client;
        }

        DropArea {
            id: dropZone
            anchors.fill: parent
            keys: ["vesper-window"]
            onEntered: drag => {
                if (drag.source.windowAddress === handle.client.address || handle.client.grouped?.includes(drag.source.windowAddress))
                    drag.accepted = false;
            }
            onDropped: drop => {
                shell.windowAction("group", drop.source.windowAddress, handle.client.address);
                drop.acceptProposedAction();
            }
        }

        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            drag.target: proxy
            drag.threshold: 6
            drag.onActiveChanged: {
                if (drag.active) {
                    handle.followCursor();
                } else if (handle.dragLayer.client?.address === handle.client.address) {
                    handle.dragLayer.client = null;
                }
            }
            onPressed: mouse => {
                proxy.x = mouse.x;
                proxy.y = mouse.y;
            }
            onReleased: if (drag.active)
                proxy.Drag.drop()
            onClicked: if (!drag.active)
                handle.focusWindow()
        }

        Item {
            id: proxy
            width: 1
            height: 1
            readonly property string windowAddress: handle.client.address
            onXChanged: handle.followCursor()
            onYChanged: handle.followCursor()
            Drag.active: hit.drag.active
            Drag.keys: ["vesper-window"]
            Drag.supportedActions: Qt.MoveAction
        }
    }

    Component {
        id: overview

        Item {
            Grid {
                columns: 5
                rowSpacing: shell.workspaceGap
                columnSpacing: shell.workspaceGap

                Repeater {
                    id: tiles
                    model: 10
                    delegate: ClippingRectangle {
                        id: tile
                        required property int index
                        readonly property int number: index + 1
                        readonly property bool current: String(number) === shell.focusedWorkspace
                        readonly property var monitor: shell.monitorBox(number)
                        width: shell.workspaceWidth
                        height: shell.workspaceHeight
                        radius: Math.min(10, shell.palette.lockRadius)
                        color: shell.palette.surface
                        border.width: current ? 2 : 1
                        border.color: current || dropZone.containsDrag || select.containsMouse || activeFocus ? shell.palette.accent : Qt.alpha(shell.palette.accent, 0.35)
                        Behavior on border.color { ColorAnimation { duration: shell.pixel ? 0 : 100 } }
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: "Workspace " + number
                        Accessible.description: current ? "Current workspace" : ""
                        Keys.onLeftPressed: if (tile.index % 5) tiles.itemAt(tile.index - 1).forceActiveFocus()
                        Keys.onRightPressed: if (tile.index % 5 < 4) tiles.itemAt(tile.index + 1).forceActiveFocus()
                        Keys.onUpPressed: if (tile.index >= 5) tiles.itemAt(tile.index - 5).forceActiveFocus()
                        Keys.onDownPressed: if (tile.index < 5) tiles.itemAt(tile.index + 5).forceActiveFocus()
                        Component.onCompleted: if (current) forceActiveFocus()
                        Keys.onReturnPressed: shell.switchWorkspace(number)
                        Keys.onSpacePressed: shell.switchWorkspace(number)

                        Image {
                            anchors.fill: parent
                            source: shell.wallpaper
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: nativeImage.status !== Image.Ready
                        }

                        Image {
                            id: nativeImage
                            anchors.fill: parent
                            source: shell.frames[tile.number] ?? ""
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false
                            retainWhileLoading: true
                        }

                        Rectangle {
                            anchors { left: parent.left; bottom: parent.bottom; margins: 4 }
                            width: workspaceLabel.implicitWidth + 10
                            height: workspaceLabel.implicitHeight + 2
                            color: Qt.alpha(shell.palette.surface, 0.9)
                            z: 1
                            Text {
                                id: workspaceLabel
                                anchors.centerIn: parent
                                text: tile.number
                                color: tile.current ? shell.palette.accent : shell.palette.ink
                                font.family: shell.palette.font
                                font.pixelSize: 12
                            }
                        }

                        DropArea {
                            id: dropZone
                            anchors.fill: parent
                            keys: ["vesper-window"]
                            onDropped: drop => {
                                shell.windowAction("workspace", drop.source.windowAddress, String(tile.number));
                                drop.acceptProposedAction();
                            }
                        }
                        MouseArea {
                            id: select
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: shell.switchWorkspace(tile.number)
                        }

                        Item {
                            id: scene
                            anchors.centerIn: parent
                            width: nativeImage.paintedWidth || parent.width
                            height: nativeImage.paintedHeight || parent.height
                            readonly property real sx: width / tile.monitor.width
                            readonly property real sy: height / tile.monitor.height
                            clip: true

                            Repeater {
                                model: shell.windowGroups(String(tile.number))
                                delegate: Item {
                                    id: projected
                                    required property var modelData
                                    readonly property var front: modelData.front
                                    x: (front.at[0] - tile.monitor.x) * scene.sx
                                    y: (front.at[1] - tile.monitor.y) * scene.sy
                                    width: front.size[0] * scene.sx
                                    height: front.size[1] * scene.sy
                                    z: (front.floating ? 100 : 0) + Math.max(0, 30 - front.focusHistoryID)

                                    WindowHandle {
                                        id: windowTarget
                                        anchors.fill: parent
                                        client: projected.front
                                        dragLayer: carry
                                        activeFocusOnTab: false
                                        Rectangle {
                                            anchors.fill: parent
                                            visible: windowTarget.dropping
                                            color: "transparent"
                                            border.color: shell.palette.accent
                                            radius: 4
                                        }
                                    }

                                    Row {
                                        y: -height
                                        width: parent.width
                                        height: Math.max(4, 19 * scene.sy)
                                        visible: projected.modelData.tabs.length > 1
                                        Repeater {
                                            model: projected.modelData.tabs
                                            delegate: WindowHandle {
                                                required property var modelData
                                                client: modelData
                                                dragLayer: carry
                                                activeFocusOnTab: false
                                                width: projected.width / projected.modelData.tabs.length
                                                height: parent.height
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Text {
                anchors.bottom: parent.bottom
                text: shell.message
                visible: text.length > 0
                color: shell.palette.accent
                font.pixelSize: 13
            }

            Item {
                id: carry
                anchors.fill: parent
                z: 10
                property var client: null
                property point pointer

                Rectangle {
                    visible: !!carry.client
                    x: Math.min(carry.width - width, Math.max(0, carry.pointer.x + 12))
                    y: Math.min(carry.height - height, Math.max(0, carry.pointer.y + 12))
                    width: 204
                    height: 35
                    radius: Math.min(7, shell.palette.lockRadius)
                    color: shell.palette.panel
                    border.color: shell.palette.accent

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.rightMargin: 9
                        spacing: 7

                        Image {
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            sourceSize: Qt.size(16, 16)
                            source: carry.client ? Quickshell.iconPath(carry.client.class || "application-x-executable", "application-x-executable") : ""
                        }
                        Text {
                            Layout.fillWidth: true
                            text: carry.client?.title || carry.client?.class || ""
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: shell.palette.ink
                        }
                    }
                }
            }
        }
    }

    Component {
        id: network
        NetworkPanel {
            colors: shell.palette
            headingFont: shell.palette.font
            service: networkService
            onCloseRequested: shell.page = ""
        }
    }

    Component {
        id: power

        GridLayout {
            id: options
            columns: 3
            rowSpacing: 10
            columnSpacing: 10
            readonly property var actions: [
                {
                    label: "Lock",
                    icon: "󰌾",
                    key: "l",
                    id: "lock"
                },
                {
                    label: "Sign out",
                    icon: "󰍃",
                    key: "e",
                    id: "logout"
                },
                {
                    label: "Suspend",
                    icon: "󰤄",
                    key: "s",
                    id: "suspend"
                },
                {
                    label: "Hibernate",
                    icon: "󰒲",
                    key: "h",
                    id: "hibernate"
                },
                {
                    label: "Restart",
                    icon: "󰜉",
                    key: "r",
                    id: "reboot"
                },
                {
                    label: "Shut down",
                    icon: "󰐥",
                    key: "p",
                    id: "shutdown"
                }
            ]

            function run(action) {
                shell.page = "";
                Quickshell.execDetached([Quickshell.env("VESPER_ROOT") + "/bin/vesper", "power-action", action]);
            }

            Repeater {
                model: options.actions
                delegate: TextButton {
                    id: control
                    required property var modelData
                    text: modelData.label
                    Accessible.name: modelData.label
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 1
                    onClicked: options.run(modelData.id)
                    background: Rectangle {
                        radius: Math.min(10, shell.palette.lockRadius)
                        color: Qt.alpha(control.hovered || control.activeFocus ? shell.palette.panel : shell.palette.surface, control.hovered || control.activeFocus ? 0.55 : 0.25)
                        border.color: Qt.alpha(shell.palette.accent, control.activeFocus ? 0.8 : 0.28)
                    }
                    contentItem: Column {
                        spacing: 9
                        topPadding: Math.max(0, (control.height - 60) / 2)
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: control.modelData.icon
                            color: shell.palette.accent
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 25
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: control.text
                            color: shell.palette.ink
                            font.pixelSize: 13
                        }
                    }
                    Shortcut {
                        sequence: control.modelData.key
                        onActivated: options.run(control.modelData.id)
                    }
                }
            }
        }
    }

    Component {
        id: calendar

        ColumnLayout {
            id: dateView
            readonly property date today: new Date()
            property date month: new Date(today.getFullYear(), today.getMonth(), 1)
            property int direction: 1
            property real progress: 1
            function navigate(step) {
                direction = step;
                month = new Date(month.getFullYear(), month.getMonth() + step, 1);
                turn.restart();
            }
            NumberAnimation {
                id: turn
                target: dateView; property: "progress"; from: 0; to: 1
                duration: shell.reduced ? 90 : 145
                easing.type: Easing.OutCubic
            }
            spacing: 13
            Keys.onEscapePressed: shell.page = ""

            Text {
                text: Qt.formatDate(dateView.today, "dddd, d MMMM yyyy")
                font.family: shell.palette.font
                font.pixelSize: 24
                color: shell.palette.ink
            }
            RowLayout {
                Layout.fillWidth: true
                TextButton {
                    text: "‹"
                    Accessible.name: "Previous month"
                    onClicked: dateView.navigate(-1)
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    color: shell.palette.ink
                    text: Qt.formatDate(dateView.month, "MMMM yyyy")
                    font.pixelSize: 16
                }
                TextButton {
                    text: "›"
                    Accessible.name: "Next month"
                    onClicked: dateView.navigate(1)
                }
            }
            DayOfWeekRow {
                Layout.fillWidth: true
                locale: Qt.locale()
                delegate: Text {
                    required property var model
                    text: model.shortName
                    horizontalAlignment: Text.AlignHCenter
                    color: shell.palette.muted
                    font.pixelSize: 12
                }
            }
            MonthGrid {
                id: monthGrid
                opacity: shell.capturing ? 1 : 0.55 + 0.45 * dateView.progress
                transform: Translate {
                    x: shell.reduced || shell.capturing || shell.theme === "icarus" ? 0
                        : dateView.direction * (shell.pixel ? 2 * Math.round(2 * (1 - dateView.progress))
                                                            : 8 * (1 - dateView.progress))
                }
                Layout.fillWidth: true
                Layout.fillHeight: true
                month: dateView.month.getMonth()
                year: dateView.month.getFullYear()
                locale: Qt.locale()
                delegate: Rectangle {
                    required property var model
                    radius: Math.min(7, shell.palette.lockRadius)
                    color: model.today ? shell.palette.accent : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: parent.model.day
                        color: parent.model.today ? shell.palette.surface : parent.model.month === monthGrid.month ? shell.palette.ink : shell.palette.muted
                        opacity: parent.model.month === monthGrid.month ? 1 : 0.56
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
