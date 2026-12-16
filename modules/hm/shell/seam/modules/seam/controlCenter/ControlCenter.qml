import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.seam.controlCenter
import qs.modules.seam.frame

// Control center hanging from the center pill of the bar. Same surface
// structure as the launcher: a full-height overlay window with a centered
// card that has a flat top and rounded bottom. Opens on hover and stays
// open while the pointer is over the pill or the panel.
Scope {
    id: root
    property bool panelHovered: false
    property real revealProgress: GlobalStates.controlCenterOpen ? 1 : 0

    Behavior on revealProgress {
        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
    }

    function pointerLeft() {
        closeTimer.restart()
    }

    Timer {
        id: closeTimer
        interval: 350
        onTriggered: {
            if (!GlobalStates.controlCenterTriggerHovered && !root.panelHovered)
                GlobalStates.controlCenterOpen = false
        }
    }

    Connections {
        target: GlobalStates
        function onControlCenterTriggerHoveredChanged() {
            if (!GlobalStates.controlCenterTriggerHovered)
                root.pointerLeft()
        }
        function onControlCenterOpenChanged() {
            if (!GlobalStates.controlCenterOpen)
                closeTimer.stop()
        }
    }

    PanelWindow {
        id: window
        visible: true
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; left: true; right: true }
        implicitHeight: screen?.height ?? 1080
        WlrLayershell.namespace: "seam:controlCenter"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region { item: GlobalStates.controlCenterOpen ? surface : null }

        MouseArea {
            anchors.fill: parent
            onClicked: GlobalStates.controlCenterOpen = false
        }

        Item {
            id: surface
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: FrameConfig.thickness }
            width: card.width + Appearance.radius(28)
            height: card.height
        }

        Rectangle {
            id: card
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: FrameConfig.thickness }
            property real targetWidth: content.sidebarExpanded ? 746 : 640
            readonly property real targetHeight: Math.min(720, parent.height - 80)

            Behavior on targetWidth { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            width: 120 + (targetWidth - 120) * root.revealProgress
            height: 36 + (targetHeight - 36) * root.revealProgress
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: Appearance.radius(30)
            bottomRightRadius: Appearance.radius(30)
            color: Appearance.colors.colLayer0
            opacity: GlobalStates.controlCenterOpen ? 1 : 0
            clip: true

            Behavior on opacity {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }

            Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

            ControlCenterContent {
                id: content
                anchors.fill: parent

                HoverHandler {
                    id: panelHover
                    onHoveredChanged: {
                        root.panelHovered = hovered
                        if (!hovered)
                            root.pointerLeft()
                    }
                }
            }
        }

        RoundCorner {
            z: 2
            anchors { top: card.top; right: card.left; rightMargin: -1 }
            implicitSize: Appearance.radius(14)
            color: card.color
            opacity: GlobalStates.controlCenterOpen ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            corner: RoundCorner.CornerEnum.TopRight
        }

        RoundCorner {
            z: 2
            anchors { top: card.top; left: card.right; leftMargin: -1 }
            implicitSize: Appearance.radius(14)
            color: card.color
            opacity: GlobalStates.controlCenterOpen ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            corner: RoundCorner.CornerEnum.TopLeft
        }
    }

    IpcHandler {
        target: "controlCenter"
        function toggle(): void { GlobalStates.controlCenterOpen = !GlobalStates.controlCenterOpen }
        function open(): void { GlobalStates.controlCenterOpen = true }
        function close(): void { GlobalStates.controlCenterOpen = false }
    }

    Shortcut {
        sequence: "Escape"
        context: Qt.ApplicationShortcut
        enabled: GlobalStates.controlCenterOpen
        onActivated: GlobalStates.controlCenterOpen = false
    }
}
