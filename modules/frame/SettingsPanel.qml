pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root
    required property var preferences
    property bool expanded: false
    property bool instant: preferences.reducedMotion
    width: 344
    height: 360
    visible: opacity > 0.001
    opacity: expanded ? 1 : 0
    scale: expanded ? 1 : 0.96
    transformOrigin: Item.TopRight
    Behavior on opacity { enabled: !root.instant; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
    Behavior on scale { enabled: !root.instant; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: "#17151c"
        border.width: 1
        border.color: "#67404b"
    }
    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14
        Row {
            width: parent.width
            Text {
                text: "Raniel Shell Settings"
                color: "#fff1f4"
                font { pixelSize: 19; bold: true }
            }
            Item { width: Math.max(0, parent.width - 238); height: 22 }
            Text {
                text: "✕"
                color: "#f6b8c2"
                font.pixelSize: 19
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = false }
            }
        }
        Text { text: "APPEARANCE & MOTION"; color: "#ff8992"; font { pixelSize: 11; bold: true; letterSpacing: 1 } }
        SettingToggle {
            title: "Reduced motion"
            detail: "Disable animated panel transitions"
            checked: root.preferences.reducedMotion
            onToggled: root.preferences.reducedMotion = !root.preferences.reducedMotion
        }
        SettingToggle {
            title: "Show system tray"
            detail: "Display application icons in the sidebar"
            checked: root.preferences.showTray
            onToggled: root.preferences.showTray = !root.preferences.showTray
        }
        SettingToggle {
            title: "Compact tray icons"
            detail: "Use smaller application icon spacing"
            checked: root.preferences.compactTray
            onToggled: root.preferences.compactTray = !root.preferences.compactTray
        }
        Text { text: "ANIMATION STYLE"; color: "#ff8992"; font { pixelSize: 11; bold: true; letterSpacing: 1 } }
        Row {
            width: parent.width
            spacing: 7
            Repeater {
                model: ["Classic", "Fluid", "Elastic"]
                Rectangle {
                    id: option
                    required property int index
                    required property string modelData
                    width: (option.parent.width - 14) / 3
                    height: 38
                    radius: 12
                    color: root.preferences.motionStyle === index ? "#813646" : "#2b2530"
                    border.color: root.preferences.motionStyle === index ? "#ff8992" : "#53404b"
                    Text { anchors.centerIn: parent; text: option.modelData; color: "#fff1f4"; font.pixelSize: 12 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.preferences.motionStyle = option.index }
                }
            }
        }
        Text {
            text: "Settings are saved locally. No Plasma settings are modified."
            color: "#a99aa3"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            width: parent.width
        }
    }

    component SettingToggle: Rectangle {
        id: control
        required property string title
        required property string detail
        required property bool checked
        signal toggled()
        width: parent.width
        height: 57
        radius: 13
        color: "#27222b"
        Column {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Text { text: control.title; color: "#fff0f3"; font.pixelSize: 13; font.bold: true }
            Text { text: control.detail; color: "#bfaeb8"; font.pixelSize: 10 }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            height: 22
            radius: 11
            color: control.checked ? "#e45b74" : "#594650"
            Rectangle {
                x: control.checked ? 19 : 3
                y: 3
                width: 16
                height: 16
                radius: 8
                color: "#fff6f7"
                Behavior on x { NumberAnimation { duration: 130 } }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: control.toggled() }
    }
}
