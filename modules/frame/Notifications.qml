pragma ComponentBehavior: Bound
import QtQuick
import "../core"

Item {
    id: root
    required property Events events
    property bool expanded: false
    property bool previewEnabled: true
    property int previewMs: Style.previewMs
    property var previewItem: null
    readonly property var displayed: previewItem ? [previewItem] : events.notices
    onWidthChanged: if (!expanded && width === trigger) previewItem = null
    Connections {
        target: root.events
        function onPreviewRequested() {
            if (!root.previewEnabled || hover.hovered) return
            closeDelay.stop()
            root.previewItem = root.events.notices[0]
            root.expanded = true
            history.positionViewAtBeginning()
            preview.restart()
        }
        function onNoticesChanged() {
            if (!root.events.notices.length && root.previewItem) {
                root.previewItem = null
                preview.stop()
                if (!hover.hovered) root.expanded = false
            }
        }
    }
    Timer {
        id: preview
        interval: root.previewMs
        onTriggered: if (!hover.hovered) root.expanded = false
    }
    readonly property int trigger: Style.border
    readonly property int radius: Math.min(Style.corner, Math.floor((width - trigger) / 2))
    readonly property int targetWidth: Math.min(356, parent.width - 80)
    anchors.right: parent.right
    y: 58
    width: trigger + Math.round((targetWidth - trigger) * morph.progress)
    height: Math.min(parent.height - 116, Math.max(164, 84 + 76 * Math.min(displayed.length, 5)))
    Behavior on height { NumberAnimation { duration: Style.duration(Style.fadeMs); easing.type: Style.switchCurve } }
    Morph { id: morph; opened: root.expanded; revealMs: Style.notificationMs }
    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered) {
                preview.stop()
                root.previewItem = null
                closeDelay.stop()
                root.expanded = true
            } else closeDelay.restart()
        }
    }
    Timer { id: closeDelay; interval: 230; onTriggered: root.expanded = false }
    EdgeSurface {
        x: 0
        width: root.width - root.trigger
        height: root.height
        radius: root.radius
        mirror: true
    }
    Item {
        anchors.fill: parent
        anchors.margins: Style.padding
        clip: true
        visible: root.width > 40
        opacity: morph.opacity
        enabled: root.expanded
        Item {
            width: root.targetWidth - 2 * Style.padding
            height: parent.height
            Text {
                text: "Notifications"
                color: Style.text
                font { pixelSize: Style.heading; bold: true; family: Style.fontFamily }
            }
            Text {
                anchors.right: parent.right
                text: "Clear"
                visible: !root.previewItem && root.events.notices.length > 0
                color: Style.accent
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: root.events.notices = [] }
            }
            Text {
                visible: !root.events.notices.length
                anchors.centerIn: parent
                text: root.events.available ? "No recent notifications" : "Plasma watcher unavailable"
                color: Style.muted
            }
            ListView {
                id: history
                y: 40
                width: parent.width
                height: Math.max(0, parent.height - y)
                clip: true
                model: root.displayed
                add: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.duration(Style.fadeMs) }
                }
                delegate: Item {
                    required property var modelData
                    id: row
                    width: ListView.view.width
                    height: 76
                    Rectangle {
                        width: parent.width; height: 68; radius: Style.radius
                        color: Style.card
                        Column {
                            x: Style.padding; width: parent.width - 2 * x
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 5
                            Text {
                                width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText
                                text: row.modelData.app; color: Style.accent; font.pixelSize: Style.small
                            }
                            Text {
                                width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText
                                text: row.modelData.title; color: Style.text; font.pixelSize: Style.body
                            }
                        }
                    }
                }
            }
        }
    }
}
