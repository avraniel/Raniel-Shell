pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import QtCore
import "modules/dashboard"

import "modules/frame"
import "modules/launcher"

ShellRoot {
    id: shell
    readonly property int railWidth: 52
    property alias preferences: prefs
    Settings {
        id: prefs
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/raniel-shell/preferences.ini"
        property bool showTray: true
        property bool compactTray: false
        property bool reducedMotion: false
        property int motionStyle: 1
    }
    Workspaces { id: spaces }
    Catalog { id: catalogModel }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true }
            implicitWidth: shell.railWidth
            exclusiveZone: shell.railWidth
            color: "transparent"
            WlrLayershell.namespace: "raniel-sidebar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "raniel-shell"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: launcher.expanded ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            // KWin may shorten the exclusive sidebar for an existing top panel.
            // Draw the rail here so it always spans the full output.
            Rectangle {
                id: rail
                width: shell.railWidth
                height: parent.height
                color: "#111116"
                Sidebar {
                    anchors.fill: parent
                    workspaces: spaces
                    showTray: shell.preferences.showTray
                    compactTray: shell.preferences.compactTray
                    onSettingsRequested: settingsPanel.expanded = !settingsPanel.expanded
                }
            }

            // Decorative shoulders and the desktop border pass clicks through.
            mask: Region {
                item: rail
                Region {
                    intersection: Intersection.Combine
                    x: Math.round(settingsPanel.x)
                    y: Math.round(settingsPanel.y)
                    width: settingsPanel.expanded ? Math.round(settingsPanel.width) : 0
                    height: settingsPanel.expanded ? Math.round(settingsPanel.height) : 0
                }
                Region {
                    intersection: Intersection.Combine
                    x: shell.railWidth + Math.round(launcher.x)
                    y: Math.round(launcher.y)
                    width: Math.round(launcher.width)
                    height: Math.round(launcher.height)
                    topLeftRadius: launcher.corner
                    topRightRadius: launcher.corner
                }
                Region {
                    intersection: Intersection.Combine
                    x: shell.railWidth
                    y: controls.y
                    width: Math.round(controls.width)
                    height: controls.height
                    topRightRadius: controls.radius
                    bottomRightRadius: controls.radius
                }
                Region {
                    intersection: Intersection.Combine
                    x: shell.railWidth + Math.round(dashboard.x)
                    width: dashboard.width
                    height: dashboard.height
                    bottomLeftRadius: dashboard.corner
                    bottomRightRadius: dashboard.corner
                }
            }
            Item {
                anchors.fill: parent
                anchors.leftMargin: shell.railWidth
                Launcher {
                    id: launcher
                    catalog: catalogModel
                    instant: shell.preferences.reducedMotion
                }
                Dashboard {
                    id: dashboard
                    workspaces: spaces
                    reducedMotion: shell.preferences.reducedMotion
                    durationMs: shell.preferences.motionStyle === 2 ? 420 : (shell.preferences.motionStyle === 0 ? 300 : 380)
                    curve: shell.preferences.motionStyle === 2 ? Easing.OutBack : Easing.OutQuart
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
            SettingsPanel {
                id: settingsPanel
                x: parent.width - width - 22
                y: 48
                preferences: shell.preferences
                z: 50
            }
            QuickControls {
                id: controls
                railWidth: shell.railWidth
                instant: shell.preferences.reducedMotion
            }
        }
    }
}
