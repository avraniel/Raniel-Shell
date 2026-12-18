import QtQuick
import Quickshell
import Quickshell.Wayland
import "modules/island"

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

            mask: Region { item: island; radius: Math.round(island.radius) }
            Island { id: island; anchors.horizontalCenter: parent.horizontalCenter; y: 8 }
        }
    }
}
