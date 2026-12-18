import QtQuick
import Quickshell
import Quickshell.Wayland
import "modules/preview"

ShellRoot {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 320
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "raniel-shell"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            // Decorative shoulders and the desktop border pass clicks through.
            mask: Region {
                item: dashboard
                bottomLeftRadius: dashboard.corner
                bottomRightRadius: dashboard.corner
            }
            Dashboard {
                id: dashboard
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
