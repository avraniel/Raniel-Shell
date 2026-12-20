pragma ComponentBehavior: Bound
import QtQuick
import "../core"
import Quickshell
import Quickshell.Networking
import Quickshell.Services.UPower

Item {
    id: rail
    required property Workspaces workspaces
    property date now: new Date()
    Timer { running: true; repeat: true; interval: 15000; onTriggered: rail.now = new Date() }

    Text {
        font.family: Style.fontFamily
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        text: "R"
        color: Style.accent
        font { pixelSize: 20; bold: true }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        id: workspacePanel
        y: 50
        width: 38
        height: Math.max(0, Math.min(rail.height / 2 - 120, list.contentHeight + 12))
        radius: 19
        color: Style.card
        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            model: rail.workspaces.count
            currentIndex: rail.workspaces.current - 1
            highlightMoveDuration: Style.duration(Style.microMs)
            highlightMoveVelocity: -1
            highlight: Item {
                width: 26; height: 34
                Rectangle { anchors.centerIn: parent; width: 26; height: 26; radius: 13; color: Style.accent }
            }
            delegate: Item {
                id: cell
                required property int index
                width: 26
                height: 34
                Rectangle {
                    anchors.centerIn: parent
                    width: 26
                    height: 26
                    radius: 13
                    color: !cell.ListView.isCurrentItem && hit.containsMouse ? Style.raised : "transparent"
                    Behavior on color { ColorAnimation { duration: Style.duration(Style.microMs) } }
                    Text {
                        font.family: Style.fontFamily
                        anchors.centerIn: parent
                        text: cell.index + 1
                        color: cell.ListView.isCurrentItem ? Style.ink : Style.text
                        font.bold: true
                    }
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: rail.workspaces.activate(cell.index + 1)
                }
            }
        }
    }
    CodexCard {
        x: rail.width + 8
        y: Math.max(8, Math.min(codex.y, rail.height - height - 8))
        usage: codex.usage
        expanded: codex.expanded
    }
    CodexStatus {
        id: codex
        anchors.horizontalCenter: parent.horizontalCenter
        y: workspacePanel.y + workspacePanel.height + 10
        visible: y + height + 6 <= rail.height / 2 - (desktopTitle.visible ? desktopTitle.implicitWidth / 2 : 0)
        onShowTip: label => preview.visible = true
        onHideTip: preview.visible = false
    }
    Rectangle {
        id: preview
        visible: false
        x: rail.width + 8
        y: codex.y + 7
        width: summary.implicitWidth + 22
        height: 30
        radius: 10
        color: Style.surface
        border.color: Style.edgeLine
        Text {
            id: summary
            anchors.centerIn: parent
            text: codex.tip
            color: Style.text
            font { family: Style.fontFamily; pixelSize: Style.small; bold: true }
        }
    }
    Text {
        id: desktopTitle
        font.family: Style.fontFamily
        anchors.centerIn: parent
        rotation: 90
        visible: Style.showLabel
        text: rail.workspaces.current ? "Desktop " + rail.workspaces.current : "KWin unavailable"
        color: Style.muted
        font { pixelSize: 13; letterSpacing: 1.4 }
    }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        spacing: 16
        Text {
            font.family: Style.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(rail.now, "hh\nmm")
            color: Style.text
            font { pixelSize: Style.heading; bold: true }
        }
        StatusIcon {
            available: Networking.backend !== NetworkBackendType.None
            iconName: Networking.wifiEnabled ? "network-wireless" : "network-wireless-offline"
            fallback: Networking.wifiEnabled ? "WiFi" : "Off"
        }
        StatusIcon {
            available: UPower.displayDevice?.ready ?? false
            iconName: UPower.onBattery ? "battery" : "ac-adapter"
            fallback: UPower.onBattery ? "BAT" : "AC"
        }
    }

    component StatusIcon: Item {
        required property bool available
        required property string iconName
        required property string fallback
        anchors.horizontalCenter: parent.horizontalCenter
        width: 36
        height: 20
        Rectangle {
            anchors.centerIn: parent
            width: 26; height: 23; radius: 8
            color: Style.shadow
        }
        Image {
            id: icon
            anchors.centerIn: parent
            sourceSize: Qt.size(20, 20)
            Behavior on opacity { NumberAnimation { duration: Style.duration(Style.microMs) } }
            opacity: status === Image.Ready ? 1 : 0
            source: parent.available ? Quickshell.iconPath(parent.iconName) : ""
        }
        Text {
            font.family: Style.fontFamily
            anchors.centerIn: parent
            visible: icon.status !== Image.Ready
            text: parent.available ? parent.fallback : "—"
            color: Style.accent
            font.pixelSize: Style.small
        }
    }
}
