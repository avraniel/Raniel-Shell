pragma ComponentBehavior: Bound
import QtQuick
import "../core"
import QtQuick.Shapes
import QtQuick.Controls
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire

Item {
    id: root
    required property int railWidth
    property bool instant: Style.reduced
    Morph { id: morph; opened: root.expanded; instant: root.instant; revealMs: Style.sidebarMs; classicMs: 300 }
    property bool expanded: false
    readonly property int panelWidth: Math.min(322, parent.width - railWidth - 16)
    readonly property int radius: Math.min(Style.corner, Math.floor(width / 2))
    readonly property var sink: Pipewire.defaultAudioSink
    property var audio: sink?.audio ?? null
    property var adapter: Bluetooth.defaultAdapter
    property var network: Networking
    readonly property bool wifiAvailable: network.backend !== NetworkBackendType.None
    readonly property bool inside: trigger.hovered || surface.hovered || volume.pressed
    x: railWidth
    y: parent.height - height - 32
    width: Math.round(panelWidth * morph.progress)
    height: 194
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    onInsideChanged: {
        if (inside) {
            dismiss.stop()
            expanded = true
        } else dismiss.restart()
    }
    Timer { id: dismiss; interval: 230; onTriggered: root.expanded = false }
    Item {
        x: -root.railWidth
        y: root.height - 98
        width: root.railWidth
        height: 118
        HoverHandler { id: trigger }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 5
            radius: Style.radius
            color: "#25ff8992"
            visible: root.expanded
        }
    }
    HoverHandler { id: surface }

    EdgeSurface { anchors.fill: parent; radius: root.radius }
    Item {
        anchors.fill: parent
        clip: true
        visible: root.width > 0
        opacity: morph.opacity
        enabled: root.expanded
        Column {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 16
            width: root.panelWidth - 32
            spacing: Style.gap
            Text { text: "Quick controls"; color: Style.text; font { pixelSize: Style.heading; bold: true } }
            Row {
                width: parent.width
                spacing: 12
                Tile {
                    width: 82
                    height: 54
                    label: root.audio?.muted ? "Unmute" : "Mute"
                    status: root.audio ? Math.round(root.audio.volume * 100) + "%" : "Unavailable"
                    enabled: !!root.audio
                    active: !!root.audio?.muted
                    onChosen: root.audio.muted = !root.audio.muted
                }
                Slider {
                    id: volume
                    width: parent.width - 94
                    height: 54
                    enabled: !!root.audio
                    value: Math.min(1, root.audio?.volume ?? 0)
                    onMoved: if (root.audio) root.audio.volume = value
                    background: Rectangle {
                        x: volume.leftPadding; y: (volume.height - height) / 2
                        width: volume.availableWidth; height: 6; radius: 3; color: Style.raised
                        Rectangle { width: volume.visualPosition * parent.width; height: 6; radius: 3; color: Style.accent }
                    }
                    handle: Rectangle {
                        x: volume.leftPadding + volume.visualPosition * (volume.availableWidth - width)
                        y: (volume.height - height) / 2
                        scale: volume.pressed ? 1.24 : 1
                        Behavior on scale { NumberAnimation { duration: Style.duration(Style.microMs) } }
                        width: 16; height: 16; radius: 8; color: volume.enabled ? "#ffdde2" : "#72636a"
                    }
                }
            }
            Row {
                width: parent.width
                spacing: Style.gap
                Tile {
                    label: "Wi-Fi"
                    enabled: root.wifiAvailable
                    active: root.network.wifiEnabled
                    onChosen: root.network.wifiEnabled = !root.network.wifiEnabled
                }
                Tile {
                    label: "Bluetooth"
                    enabled: !!root.adapter
                    active: !!root.adapter?.enabled
                    onChosen: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                }
            }
        }
    }
    component Tile: Rectangle {
        id: tile
        required property string label
        required property bool active
        property string status: !enabled ? "Unavailable" : active ? "On" : "Off"
        signal chosen()
        width: (parent.width - 10) / 2
        height: 66
        radius: 15
        Behavior on color { ColorAnimation { duration: Style.duration(Style.microMs) } }
        color: active ? Style.selected : Style.card
        border.color: click.containsMouse ? Style.accent : "transparent"
        opacity: enabled ? 1 : 0.6
        Column {
            anchors.centerIn: parent
            spacing: 3
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: tile.label; color: Style.text; font.bold: true }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: tile.status; color: Style.muted; font.pixelSize: 11 }
        }
        MouseArea {
            id: click
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.chosen()
        }
    }
}
