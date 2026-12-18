pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Services.UPower

Item {
    id: rail
    required property Workspaces workspaces
    property bool showTray: true
    property bool compactTray: false
    signal settingsRequested()
    property date now: new Date()
    Timer { running: true; repeat: true; interval: 1000; onTriggered: rail.now = new Date() }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        text: "R"
        color: "#ff8992"
        font { pixelSize: 20; bold: true }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 50
        width: 38
        height: Math.max(0, Math.min(rail.height / 2 - 120, list.contentHeight + 12))
        radius: 19
        color: "#282129"
        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            model: rail.workspaces.count
            currentIndex: rail.workspaces.current - 1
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
                    color: cell.ListView.isCurrentItem ? "#ff8992" : hit.containsMouse ? "#58323d" : "transparent"
                    Behavior on color { ColorAnimation { duration: 140 } }
                    Text {
                        anchors.centerIn: parent
                        text: cell.index + 1
                        color: cell.ListView.isCurrentItem ? "#211319" : "#f4dce1"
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
    Text {
        anchors.centerIn: parent
        rotation: 90
        text: rail.workspaces.current ? "Desktop " + rail.workspaces.current : "KWin unavailable"
        color: "#ddb6bf"
        font { pixelSize: 13; letterSpacing: 1.4 }
    }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        spacing: 12
        SystemTray {
            anchors.horizontalCenter: parent.horizontalCenter
            trayEnabled: rail.showTray
            compact: rail.compactTray
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(rail.now, "hh\nmm")
            color: "#fff3f4"
            font { pixelSize: 16; bold: true }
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
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 36; height: 36; radius: 13
            color: gear.containsMouse ? "#59323f" : "#282129"
            Text { anchors.centerIn: parent; text: "⚙"; color: "#ff8992"; font.pixelSize: 24 }
            MouseArea {
                id: gear
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: rail.settingsRequested()
            }
        }
    }

    component StatusIcon: Item {
        required property bool available
        required property string iconName
        required property string fallback
        anchors.horizontalCenter: parent.horizontalCenter
        width: 36
        height: 20
        Image {
            id: icon
            anchors.centerIn: parent
            sourceSize: Qt.size(20, 20)
            source: parent.available ? Quickshell.iconPath(parent.iconName) : ""
        }
        Text {
            anchors.centerIn: parent
            visible: icon.status !== Image.Ready
            text: parent.available ? parent.fallback : "—"
            color: "#ff8992"
            font.pixelSize: 12
        }
    }
}
