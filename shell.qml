pragma ComponentBehavior: Bound
import QtQuick
import "modules/core"
import Quickshell
import Quickshell.Wayland
import "modules/dashboard"

import "modules/frame"
import "modules/launcher"

ShellRoot {
    id: shell
    readonly property int railWidth: 52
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
                color: Style.surface
                Sidebar { anchors.fill: parent; workspaces: spaces }
            }

            // Decorative shoulders and the desktop border pass clicks through.
            mask: Region {
                item: rail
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
                    instant: dashboard.reducedMotion
                }
                Dashboard {
                    id: dashboard
                    workspaces: spaces
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
            QuickControls {
                id: controls
                railWidth: shell.railWidth
                instant: dashboard.reducedMotion
            }
        }
    }
}
