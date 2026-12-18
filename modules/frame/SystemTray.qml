pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.SystemTray as TrayService

Item {
    id: root
    property bool trayEnabled: true
    property bool compact: false
    implicitWidth: 42
    implicitHeight: trayEnabled ? Math.min(184, trayList.contentHeight) : 0
    clip: true
    visible: trayEnabled && trayList.count > 0

    ListView {
        id: trayList
        anchors.fill: parent
        orientation: ListView.Vertical
        spacing: 5
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        model: root.trayEnabled ? TrayService.SystemTray.items : null

        delegate: Item {
            id: entry
            required property var modelData
            width: trayList.width
            height: root.compact ? 27 : 32

            Rectangle {
                anchors.centerIn: parent
                width: root.compact ? 27 : 32
                height: root.compact ? 27 : 32
                radius: 11
                color: pointer.containsMouse ? "#4b303a" : "#282129"
                Behavior on color { ColorAnimation { duration: 130 } }
                Image {
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    sourceSize: Qt.size(32, 32)
                    fillMode: Image.PreserveAspectFit
                    source: entry.modelData.icon
                    asynchronous: true
                }
            }
            MouseArea {
                id: pointer
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        entry.modelData.secondaryActivate()
                    } else if (mouse.button === Qt.RightButton || entry.modelData.onlyMenu) {
                        if (entry.modelData.hasMenu && entry.Window.window) {
                            const at = entry.mapToItem(null, entry.width / 2, entry.height / 2)
                            entry.modelData.display(entry.Window.window, Math.round(at.x), Math.round(at.y))
                        }
                    } else entry.modelData.activate()
                }
                ToolTip.visible: containsMouse
                ToolTip.delay: 650
                ToolTip.text: entry.modelData.tooltipTitle || entry.modelData.title || entry.modelData.id
            }
        }
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }
}
