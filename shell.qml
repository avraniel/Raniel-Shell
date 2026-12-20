pragma ComponentBehavior: Bound
import QtQuick
import "modules/core"
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "modules/dashboard"

import "modules/frame"
import "modules/launcher"

ShellRoot {
    id: shell
    readonly property int railWidth: Style.railWidth
    Variants {
        model: Style.followLock ? [Style.stillLock ? "static" : "auto"] : []
        Process {
            required property string modelData
            running: true
            command: ["python3", "-B", decodeURIComponent(Qt.resolvedUrl("modules/core/lock_wallpaper.py").toString().replace(/^file:\/\//, "")),
                      "--watch", modelData, Quickshell.screens[0]?.name ?? ""]
            stdout: SplitParser { onRead: line => Style.lockStatus = line }
        }
    }
    Workspaces { id: desktops }
    Events { id: feed; spaces: desktops }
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
            id: overlay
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
                Sidebar { anchors.fill: parent; workspaces: desktops }
            }

            // Decorative shoulders and the desktop border pass clicks through.
            mask: OverlayMask {
                sidebar: rail
                rightPanel: notices
                leftPanel: controls
                topPanel: dashboard
                bottomPanel: launcher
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
                    workspaces: desktops
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
            Notifications {
                id: notices
                events: feed
                previewEnabled: overlay.modelData === Quickshell.screens[0]
            }
            QuickControls {
                id: controls
                events: feed
                railWidth: shell.railWidth
                instant: dashboard.reducedMotion
            }
        }
    }
}
