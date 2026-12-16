pragma ComponentBehavior: Bound

import QtQuick
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.services

BasePill {
  id: root

  HoverHandler {
    id: controlCenterTrigger
    onHoveredChanged: {
      GlobalStates.controlCenterTriggerHovered = hovered
      if (hovered)
        GlobalStates.controlCenterOpen = true
    }
  }

  Repeater {
    model: DockPins.widgetsFor("center")
    delegate: Loader {
      required property var modelData
      visible: Config.options.bar.widgets[modelData.id]
      anchors.verticalCenter: parent.verticalCenter
      source: Qt.resolvedUrl(`widgets/${root.widgetFile(modelData.id)}`)
    }
  }

  function widgetFile(id) {
    const files = { launcher: "LauncherButton.qml", workspaces: "WorkspacesWidget.qml", currentWindow: "CurrentWindowWidget.qml", visualizer: "MusicVisualizer.qml", clock: "ClockWidget.qml", battery: "BatteryWidget.qml", connectivity: "ConnectivityTray.qml", systemTray: "SystemTrayWidget.qml", wallpaper: "WallpaperButton.qml", settings: "SettingsButton.qml", lock: "LockButton.qml", power: "PowerButton.qml" }
    return files[id] ?? ""
  }
}
