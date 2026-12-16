import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

import qs.modules.ii.sidebarRight.quickToggles.classicStyle.QuickToggleButton
import qs.modules.ii.sidebarRight.notifications
import qs.modules.ii.sidebarRight.calendar
import qs.modules.seam.screenshot

Item {
    id: root
    property int sidebarWidth: 560
    property int sidebarPadding: 10
    property int selectedTab: 0

    property var tabs: [
        { "name": "Home", "icon": "home" },
        { "name": "Notifications", "icon": "notifications" },
        { "name": "Calendar", "icon": "calendar_month" },
    ]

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

        // Left sidebar with quick actions
        Rectangle {
            id: quickActionsSidebar
            Layout.fillHeight: true
            Layout.preferredWidth: 140
            Layout.topMargin: Appearance.radius(30)
            Layout.bottomMargin: Appearance.radius(30)
            color: Appearance.colors.colLayer1
            radius: Appearance.radius(20)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                // QuickSliders
                Loader {
                    Layout.fillWidth: true
                    visible: active
                    active: {
                        const configQuickSliders = Config.options.sidebar.quickSliders
                        if (!configQuickSliders.enable) return false
                        if (!configQuickSliders.showMic && !configQuickSliders.showVolume && !configQuickSliders.showBrightness) return false;
                        return true;
                    }
                    source: Qt.resolvedUrl("../../ii/sidebarRight/QuickSliders.qml")
                }

                // Quick toggles
                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: Config.options.sidebar.quickToggles.style === "classic"
                    source: Qt.resolvedUrl("../../ii/sidebarRight/quickToggles/classicStyle/ClassicQuickPanel.qml")
                }

                // System buttons
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    QuickToggleButton {
                        Layout.fillWidth: true
                        buttonIcon: "desktop"
                        onClicked: Screenshot.Controller.showMode("region")
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        buttonIcon: "restart_alt"
                        onClicked: {
                            Quickshell.execDetached(["hyprctl", "reload"])
                            Quickshell.reload(true);
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        buttonIcon: "settings"
                        onClicked: {
                            GlobalStates.controlCenterOpen = false;
                            GlobalStates.settingsOpen = true;
                        }
                    }

                    QuickToggleButton {
                        Layout.fillWidth: true
                        buttonIcon: "power_settings_new"
                        onClicked: {
                            GlobalStates.sessionOpen = true;
                        }
                    }
                }
            }
        }

        // Main content area with tabs
        Rectangle {
            id: contentArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Appearance.radius(30)
            Layout.bottomMargin: Appearance.radius(30)
            color: Appearance.colors.colLayer1
            radius: Appearance.radius(20)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                // Tab bar
                Row {
                    Layout.fillWidth: true
                    spacing: 4

                    Repeater {
                        model: root.tabs
                        Rectangle {
                            required property int index
                            required property var modelData
                            width: (parent.width - (root.tabs.length - 1) * 4) / root.tabs.length
                            height: 40
                            radius: Appearance.radius(12)
                            color: root.selectedTab === index ? Appearance.colors.colLayer0 : "transparent"

                            Behavior on color { ColorAnimation { duration: 150 } }

                            Row {
                                anchors.centerIn: parent
                                spacing: 8

                                MaterialSymbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.icon
                                    iconSize: 18
                                    color: Appearance.colors.colOnLayer1
                                }

                                StyledText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.name
                                    font.pixelSize: Appearance.font.pixelSize.normal
                                    color: Appearance.colors.colOnLayer1
                                }
                            }

                            TapHandler {
                                onTapped: root.selectedTab = index
                            }
                        }
                    }
                }

                // Tab content
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Loader {
                        anchors.fill: parent
                        sourceComponent: {
                            if (root.selectedTab === 0) return homeTab
                            if (root.selectedTab === 1) return notificationsTab
                            if (root.selectedTab === 2) return calendarTab
                            return null
                        }
                    }
                }
            }
        }
    }

    component homeTab: Item {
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
                        text: SystemInfo.distro
                        font.pixelSize: Appearance.font.pixelSize.normal
                        color: Appearance.colors.colOnLayer1Dim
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
                    source: SystemInfo.wallpaper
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
                        color: Appearance.colors.colOnLayer0Dim
                    }

                    StyledText {
                        text: "CPU: " + SystemInfo.cpuModel
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer0Dim
                    }

                    StyledText {
                        text: "Memory: " + SystemInfo.memoryUsage
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer0Dim
                    }
                }
            }
        }
    }

    component notificationsTab: Item {
        anchors.fill: parent

        Loader {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../ii/sidebarRight/notifications/NotificationList.qml")
        }
    }

    component calendarTab: Item {
        anchors.fill: parent

        Loader {
            anchors.fill: parent
            source: Qt.resolvedUrl("../../ii/sidebarRight/calendar/CalendarWidget.qml")
        }
    }
}
