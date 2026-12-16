import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

import qs.modules.ii.sidebarRight
import qs.modules.ii.sidebarRight.quickToggles
import qs.modules.ii.sidebarRight.quickToggles.classicStyle
import qs.modules.ii.sidebarRight.notifications
import qs.modules.ii.sidebarRight.calendar
import qs.modules.ii.sidebarRight.bluetoothDevices
import qs.modules.ii.sidebarRight.nightLight
import qs.modules.ii.sidebarRight.volumeMixer
import qs.modules.ii.sidebarRight.wifiNetworks
import qs.modules.seam.screenshot as Screenshot

Item {
    id: root
    property int sidebarWidth: 560
    property int sidebarPadding: 12
    readonly property int selectedTab: GlobalStates.controlCenterTab
    property bool sidebarExpanded: false
    property string currentWallpaper: ""
    property bool showAudioOutputDialog: false
    property bool showAudioInputDialog: false
    property bool showBluetoothDialog: false
    property bool showNightLightDialog: false
    property bool showWifiDialog: false
    property bool editMode: false

    property var tabs: [
        { "name": "Home", "icon": "home" },
        { "name": "Quick Actions", "icon": "tune" },
        { "name": "Notifications", "icon": "notifications" },
        { "name": "Calendar", "icon": "calendar_month" },
    ]

    Connections {
        target: GlobalStates
        function onControlCenterOpenChanged() {
            if (!GlobalStates.controlCenterOpen) {
                root.showWifiDialog = false;
                root.showBluetoothDialog = false;
                root.showAudioOutputDialog = false;
                root.showAudioInputDialog = false;
                root.showNightLightDialog = false;
                root.editMode = false;
            }
        }
    }

    FileView {
        id: currentWallpaperFile
        path: Quickshell.env("HOME") + "/.local/state/quickshell/user/generated/wallpaper/path.txt"
        preload: true
        watchChanges: true
        printErrors: false
        onLoaded: root.currentWallpaper = text().trim()
        onFileChanged: reload()
    }

    Rectangle {
        id: background
        anchors.fill: parent
        color: Appearance.colors.colLayer0
        radius: Appearance.radius(30)
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: sidebarPadding
        spacing: sidebarPadding

        // Left navigation rail and system actions
        Rectangle {
            id: quickActionsSidebar
            Layout.fillHeight: true
            Layout.preferredWidth: root.sidebarExpanded ? 176 : 64
            color: Appearance.colors.colLayer1
            radius: Appearance.radius(20)
            clip: true

            Behavior on Layout.preferredWidth {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 6

                // Collapse / uncollapse toggle
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: Appearance.radius(12)
                    color: collapseHover.hovered ? Appearance.colors.colLayer2Hover : "transparent"

                    Behavior on color { ColorAnimation { duration: 150 } }

                    MaterialSymbol {
                        id: collapseIcon
                        x: root.sidebarExpanded ? 12 : Math.round((parent.width - width) / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.sidebarExpanded ? "menu_open" : "menu"
                        iconSize: 20
                        color: Appearance.colors.colOnLayer1

                        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }

                    StyledText {
                        anchors {
                            left: collapseIcon.right
                            leftMargin: 10
                            right: parent.right
                            rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        visible: root.sidebarExpanded
                        opacity: root.sidebarExpanded ? 1 : 0
                        text: Translation.tr("Collapse")
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colSubtext

                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    HoverHandler { id: collapseHover }
                    TapHandler {
                        onTapped: root.sidebarExpanded = !root.sidebarExpanded
                    }
                    StyledToolTip {
                        extraVisibleCondition: !root.sidebarExpanded && collapseHover.hovered
                        text: Translation.tr("Expand sidebar")
                    }
                }

                Repeater {
                    model: root.tabs
                    Rectangle {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: Appearance.radius(12)
                        color: root.selectedTab === index
                            ? Appearance.colors.colLayer0
                            : navHover.hovered ? Appearance.colors.colLayer2Hover : "transparent"

                        Behavior on color { ColorAnimation { duration: 150 } }

                        MaterialSymbol {
                            id: tabIcon
                            x: root.sidebarExpanded ? 12 : Math.round((parent.width - width) / 2)
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.icon
                            iconSize: 19
                            fill: root.selectedTab === index ? 1 : 0
                            color: root.selectedTab === index
                                ? Appearance.colors.colPrimary
                                : Appearance.colors.colOnLayer1

                            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        }

                        StyledText {
                            anchors {
                                left: tabIcon.right
                                leftMargin: 10
                                right: parent.right
                                rightMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            visible: root.sidebarExpanded
                            opacity: root.sidebarExpanded ? 1 : 0
                            text: modelData.name
                            elide: Text.ElideRight
                            font.pixelSize: Appearance.font.pixelSize.small
                            font.weight: root.selectedTab === index ? Font.DemiBold : Font.Normal
                            color: root.selectedTab === index
                                ? Appearance.colors.colOnLayer0
                                : Appearance.colors.colOnLayer1

                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        HoverHandler { id: navHover }
                        TapHandler {
                            onTapped: GlobalStates.controlCenterTab = index
                        }
                        StyledToolTip {
                            extraVisibleCondition: !root.sidebarExpanded && navHover.hovered
                            text: modelData.name
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                // System buttons
                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    columns: root.sidebarExpanded ? 2 : 1
                    columnSpacing: 6
                    rowSpacing: 6

                    QuickToggleButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        baseHeight: 38
                        implicitHeight: 38
                        bounce: false
                        buttonIcon: "screenshot_region"
                        onClicked: {
                            GlobalStates.controlCenterOpen = false;
                            Screenshot.Controller.showMode("region");
                        }
                        StyledToolTip {
                            text: Translation.tr("Screenshot")
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        baseHeight: 38
                        implicitHeight: 38
                        bounce: false
                        buttonIcon: "wallpaper"
                        onClicked: {
                            GlobalStates.controlCenterOpen = false;
                            GlobalStates.wallpaperSelectorOpen = true;
                        }
                        StyledToolTip {
                            text: Translation.tr("Wallpaper")
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        baseHeight: 38
                        implicitHeight: 38
                        bounce: false
                        buttonIcon: "restart_alt"
                        onClicked: {
                            Quickshell.execDetached(["hyprctl", "reload"]);
                            Quickshell.reload(true);
                        }
                        StyledToolTip {
                            text: Translation.tr("Reload Hyprland & Quickshell")
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        baseHeight: 38
                        implicitHeight: 38
                        bounce: false
                        buttonIcon: "settings"
                        onClicked: {
                            GlobalStates.controlCenterOpen = false;
                            GlobalStates.settingsOpen = true;
                        }
                        StyledToolTip {
                            text: Translation.tr("Settings")
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: false
                        Layout.columnSpan: root.sidebarExpanded ? 2 : 1
                        baseHeight: 38
                        implicitHeight: 38
                        bounce: false
                        buttonIcon: "power_settings_new"
                        onClicked: {
                            GlobalStates.controlCenterOpen = false;
                            GlobalStates.sessionOpen = true;
                        }
                        StyledToolTip {
                            text: Translation.tr("Session")
                        }
                    }
                }
            }
        }

        // Main content area
        Rectangle {
            id: contentArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Appearance.colors.colLayer1
            radius: Appearance.radius(20)

            Loader {
                anchors.fill: parent
                anchors.margins: 12
                sourceComponent: {
                    if (root.selectedTab === 0) return homeTab
                    if (root.selectedTab === 1) return quickActionsTab
                    if (root.selectedTab === 2) return notificationsTab
                    if (root.selectedTab === 3) return calendarTab
                    return null
                }
            }

            ToggleDialog {
                shownPropertyString: "showAudioOutputDialog"
                dialog: VolumeDialog {
                    isSink: true
                }
            }

            ToggleDialog {
                shownPropertyString: "showAudioInputDialog"
                dialog: VolumeDialog {
                    isSink: false
                }
            }

            ToggleDialog {
                shownPropertyString: "showBluetoothDialog"
                dialog: BluetoothDialog {}
                onShownChanged: {
                    if (!Bluetooth.defaultAdapter) return;
                    if (!shown) {
                        Bluetooth.defaultAdapter.discovering = false;
                    } else {
                        Bluetooth.defaultAdapter.enabled = true;
                        Bluetooth.defaultAdapter.discovering = true;
                    }
                }
            }

            ToggleDialog {
                shownPropertyString: "showNightLightDialog"
                dialog: NightLightDialog {}
            }

            ToggleDialog {
                shownPropertyString: "showWifiDialog"
                dialog: WifiDialog {}
                onShownChanged: {
                    if (!shown) return;
                    Network.enableWifi();
                    Network.rescanWifi();
                }
            }
        }
    }

    component ToggleDialog: Loader {
        id: toggleDialogLoader
        required property string shownPropertyString
        property alias dialog: toggleDialogLoader.sourceComponent
        readonly property bool shown: root[shownPropertyString]
        anchors.fill: parent

        onShownChanged: if (shown) toggleDialogLoader.active = true;
        active: shown
        onActiveChanged: {
            if (active) {
                item.show = true;
                item.forceActiveFocus();
            }
        }
        Connections {
            target: toggleDialogLoader.item
            function onDismiss() {
                toggleDialogLoader.item.show = false
                root[toggleDialogLoader.shownPropertyString] = false;
            }
            function onVisibleChanged() {
                if (!toggleDialogLoader.item.visible && !root[toggleDialogLoader.shownPropertyString]) toggleDialogLoader.active = false;
            }
        }
    }

    Component {
        id: classicQuickPanelComp
        ClassicQuickPanel {
            color: Appearance.colors.colLayer0
        }
    }

    Component {
        id: androidQuickPanelComp
        AndroidQuickPanel {
            editMode: root.editMode
            color: Appearance.colors.colLayer0
        }
    }

    Component {
        id: homeTab
        Item {
            anchors.fill: parent

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 15

                // Distro icon and hostname
                Row {
                    Layout.fillWidth: true
                    spacing: 15

                    CustomIcon {
                        id: distroIcon
                        width: 48
                        height: 48
                        source: SystemInfo.distroIcon
                        colorize: true
                        color: Appearance.colors.colOnLayer1
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        StyledText {
                            text: SystemInfo.hostname
                            font.pixelSize: Appearance.font.pixelSize.large
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnLayer1
                        }

                        StyledText {
                            text: SystemInfo.distroName
                            font.pixelSize: Appearance.font.pixelSize.normal
                            color: Appearance.colors.colSubtext
                        }
                    }
                }

                // Wallpaper preview
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120
                    radius: Appearance.radius(16)
                    color: Appearance.colors.colLayer0

                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: {
                            const wall = root.currentWallpaper || Config.options.background.wallpaperPath
                            if (!wall || /\.(mp4|webm|mkv|avi|mov)$/i.test(wall)) return ""
                            return wall.startsWith("/") ? "file://" + wall : wall
                        }
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        clip: true
                    }
                }

                // System info
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Appearance.radius(16)
                    color: Appearance.colors.colLayer0

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 12

                        StyledText {
                            text: "System Information"
                            font.pixelSize: Appearance.font.pixelSize.normal
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnLayer0
                        }

                        StyledText {
                            text: "Uptime: " + DateTime.uptime
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colSubtext
                        }

                        StyledText {
                            text: "CPU: " + Math.round(ResourceUsage.cpuUsage * 100) + "%"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colSubtext
                        }

                        StyledText {
                            text: "Memory: " + ResourceUsage.kbToGbString(ResourceUsage.memoryUsed) + " / " + ResourceUsage.maxAvailableMemoryString + " (" + Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%)"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colSubtext
                        }
                    }
                }
            }
        }
    }

    Component {
        id: quickActionsTab
        Item {
            anchors.fill: parent

            Flickable {
                anchors.fill: parent
                contentWidth: width
                contentHeight: quickActionsColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: quickActionsColumn
                    width: parent.width
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true

                        StyledText {
                            Layout.fillWidth: true
                            text: Translation.tr("Quick Actions")
                            font.pixelSize: Appearance.font.pixelSize.large
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnLayer1
                        }

                        QuickToggleButton {
                            toggled: root.editMode
                            bounce: false
                            visible: Config.options.sidebar.quickToggles.style === "android"
                            buttonIcon: "edit"
                            onClicked: root.editMode = !root.editMode
                            StyledToolTip {
                                text: Translation.tr("Edit quick toggles")
                            }
                        }
                    }

                    QuickSliders {
                        Layout.fillWidth: true
                        color: Appearance.colors.colLayer0
                        visible: Config.options.sidebar.quickSliders.showMic
                            || Config.options.sidebar.quickSliders.showVolume
                            || Config.options.sidebar.quickSliders.showBrightness
                    }

                    Loader {
                        id: quickPanelLoader
                        Layout.fillWidth: true
                        sourceComponent: Config.options.sidebar.quickToggles.style === "classic"
                            ? classicQuickPanelComp
                            : androidQuickPanelComp

                        Connections {
                            target: quickPanelLoader.item
                            function onOpenAudioOutputDialog() { root.showAudioOutputDialog = true }
                            function onOpenAudioInputDialog() { root.showAudioInputDialog = true }
                            function onOpenBluetoothDialog() { root.showBluetoothDialog = true }
                            function onOpenNightLightDialog() { root.showNightLightDialog = true }
                            function onOpenWifiDialog() { root.showWifiDialog = true }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: notificationsTab
        Item {
            anchors.fill: parent

            Loader {
                anchors.fill: parent
                source: Qt.resolvedUrl("../../ii/sidebarRight/notifications/NotificationList.qml")
            }
        }
    }

    Component {
        id: calendarTab
        Item {
            anchors.fill: parent

            Loader {
                anchors.fill: parent
                source: Qt.resolvedUrl("../../ii/sidebarRight/calendar/CalendarWidget.qml")
            }
        }
    }
}
