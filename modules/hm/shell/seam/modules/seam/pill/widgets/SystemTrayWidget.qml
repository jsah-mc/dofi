import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.seam.pill.widgets.systray as End4Tray

Rectangle {
  id: root

  readonly property bool hasItems: TrayService.pinnedItems.length + TrayService.unpinnedItems.length > 0
  readonly property bool expanded: !Config.options.tray.collapsed

  implicitWidth: hasItems
    ? (trayContainer.width > 0 ? trayContainer.width + trayRow.spacing : 0) + toggleButton.width + 6
    : 0
  implicitHeight: 22
  radius: Appearance.radius(height / 2)
  color: Appearance.colors.colLayer0
  visible: hasItems
  clip: true

  onExpandedChanged: {
    if (!expanded) {
      tray.trayOverflowOpen = false;
      tray.closeOverflowMenu();
      if (tray.activeMenu && typeof tray.activeMenu.close === "function")
        tray.activeMenu.close();
    }
  }

  Row {
    id: trayRow
    anchors.centerIn: parent
    spacing: 4

    Item {
      id: trayContainer
      anchors.verticalCenter: parent.verticalCenter
      width: root.expanded ? tray.implicitWidth : 0
      height: tray.implicitHeight
      opacity: root.expanded ? 1 : 0
      visible: width > 0
      clip: true

      Behavior on width {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
      }
      Behavior on opacity {
        NumberAnimation { duration: 150 }
      }

      End4Tray.SysTray {
        id: tray
        anchors.verticalCenter: parent.verticalCenter
        vertical: false
        invertSide: false
        showSeparator: false
        showOverflowMenu: true
      }
    }

    Rectangle {
      id: toggleButton
      anchors.verticalCenter: parent.verticalCenter
      width: 18
      height: 18
      radius: height / 2
      color: toggleHover.hovered ? Appearance.m3colors.m3primaryContainer : "transparent"

      Behavior on color { ColorAnimation { duration: 140 } }

      MaterialSymbol {
        anchors.centerIn: parent
        text: "chevron_left"
        iconSize: 15
        color: Appearance.m3colors.m3onSurface
        rotation: root.expanded ? 180 : 0

        Behavior on rotation {
          NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
      }

      HoverHandler { id: toggleHover }
      TapHandler {
        onTapped: Config.options.tray.collapsed = !Config.options.tray.collapsed
      }
      StyledToolTip {
        extraVisibleCondition: toggleHover.hovered
        text: root.expanded ? Translation.tr("Collapse system tray") : Translation.tr("Expand system tray")
      }
    }
  }
}
