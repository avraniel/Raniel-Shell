pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "../core"
import "."

Item {
    id: root
    property bool expanded: false
    property int tab: 3
    readonly property int pageIndex: tab === 4 ? 4 : (tab + 1) % 4
    
    property bool reducedMotion: Style.reduced
    Morph { id: morph; opened: root.expanded; revealMs: Style.expandMs; instant: root.reducedMotion }
    readonly property real progress: morph.progress
    readonly property real t: morph.progress
    readonly property int corner: Math.min(Style.corner, Math.floor((height - Style.border) / 2))
    readonly property real edge: x
    property date now: new Date()
    readonly property var player: Services.player
    readonly property var metrics: Services.metrics
    property bool weatherEnabled: true
    required property var workspaces

    readonly property int pageHeight: [388, 332, 286, 472, Math.min(548, parent.height - 16)][tab]
    property real bodyHeight: pageHeight
    Behavior on bodyHeight {
        enabled: !root.reducedMotion
        NumberAnimation { duration: Style.duration(280); easing.type: Style.switchCurve }
    }
    readonly property int openWidth: Math.round(Math.min(parent.width - 80, Math.max(640, Math.min(900, parent.width * 0.46))))
    readonly property int triggerWidth: Style.classic ? openWidth : Math.min(openWidth, 288)
    width: Math.round(triggerWidth + (openWidth - triggerWidth) * t)
    height: Style.border + Math.round((bodyHeight - Style.border) * t)

    HoverHandler {
        onHoveredChanged: {
            if (hovered) {
                closeDelay.stop()
                root.expanded = true
            } else closeDelay.restart()
        }
    }
    Timer {
        id: closeDelay
        interval: 220
        onTriggered: root.expanded = false
    }

    // One contour spans the output. The top closure sits outside the surface.
    Shape {
        x: -root.edge
        width: root.parent.width
        height: root.parent.height
        ShapePath {
            fillColor: Style.surface
            strokeWidth: -1
            startX: 0
            startY: Style.border + Style.corner
            PathQuad { controlX: 0; controlY: Style.border; x: Style.corner; y: Style.border }
            PathLine { x: root.edge - 20 * root.t; y: Style.border }
            PathQuad { controlX: root.edge; controlY: Style.border; x: root.edge; y: Style.border + 13 * root.t }
            PathLine { x: root.edge; y: root.height - root.corner }
            PathArc { x: root.edge + root.corner; y: root.height; radiusX: root.corner; radiusY: root.corner; direction: PathArc.Counterclockwise }
            PathLine { x: root.edge + root.width - root.corner; y: root.height }
            PathArc { x: root.edge + root.width; y: root.height - root.corner; radiusX: root.corner; radiusY: root.corner; direction: PathArc.Counterclockwise }
            PathLine { x: root.edge + root.width; y: Style.border + 13 * root.t }
            PathQuad { controlX: root.edge + root.width; controlY: Style.border; x: root.edge + root.width + 20 * root.t; y: Style.border }
            PathLine { x: root.parent.width - Style.border - Style.corner; y: Style.border }
            PathQuad { controlX: root.parent.width - Style.border; controlY: Style.border; x: root.parent.width - Style.border; y: Style.border + Style.corner }
            PathLine { x: root.parent.width - Style.border; y: root.parent.height - Style.border - Style.corner }
            PathQuad { controlX: root.parent.width - Style.border; controlY: root.parent.height - Style.border; x: root.parent.width - Style.border - Style.corner; y: root.parent.height - Style.border }
            PathLine { x: Style.corner; y: root.parent.height - Style.border }
            PathQuad { controlX: 0; controlY: root.parent.height - Style.border; x: 0; y: root.parent.height - Style.border - Style.corner }
            // Open both outlines at the rail. Fill closes them without stroking the seam.
            PathMove { x: 0; y: root.parent.height + 2 }
            PathLine { x: root.parent.width + 1; y: root.parent.height + 2 }
            PathLine { x: root.parent.width + 1; y: -2 }
            PathLine { x: 0; y: -2 }
        }
    }

    Timer {
        running: root.expanded && root.tab === 3
        triggeredOnStart: true
        repeat: true
        interval: 15000
        onTriggered: root.now = new Date()
    }
    Demand {
        owner: Services
        service: "metricUsers"
        active: root.expanded && root.tab === 1
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.expanded = !root.expanded
    }
    Item {
        anchors.fill: parent
        anchors.leftMargin: Style.padding
        anchors.rightMargin: Style.padding
        anchors.bottomMargin: 14
        clip: true
        visible: root.height > 24
        enabled: root.expanded
        opacity: morph.opacity
        Item {
            width: root.openWidth - 2 * Style.padding
            anchors.horizontalCenter: parent.horizontalCenter
            height: root.bodyHeight - 14
            anchors.bottom: parent.bottom
            Row {
                width: parent.width
                height: 74
                Repeater {
                    model: ["Dashboard", "Media", "Performance", "Workspaces", "Settings"]
                    Rectangle {
                        id: button
                        required property int index
                        required property string modelData
                        readonly property int page: index === 4 ? 4 : (index + 3) % 4
                        width: parent.width / 5
                        height: 68
                        radius: 14
                        color: hit.containsMouse ? Style.card : "transparent"
                        Text {
                            font.family: Style.fontFamily
                            anchors.centerIn: parent
                            horizontalAlignment: Text.AlignHCenter
                            width: parent.width - 4
                            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 10
                            text: ["◫", "♫", "◴", "▦", "⚙"][button.index] + "\n" + button.modelData
                            color: root.tab === button.page ? Style.accent : Style.muted
                            font.pixelSize: Style.body
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.tab = button.page
                        }
                    }
                }
            }
            Rectangle {
                y: 66
                width: parent.width / 5
                x: root.pageIndex * width
                height: 3
                radius: 2
                color: Style.accent
                Behavior on x {
                    enabled: !root.reducedMotion
                    NumberAnimation { duration: Style.duration(240); easing.type: Easing.OutCubic }
                }
            }
            Item {
                id: page
                y: 82
                width: parent.width
                height: parent.height - y
                clip: true
                // Keep all pages mounted so rapid reversals start at the current position.
                Item {
                    id: strip
                    readonly property real pageOffset: -x / Math.max(1, page.width)
                    function fade(index: int): real {
                        return Style.classic ? 1 : Math.max(0, 1 - Math.abs(pageOffset - index) * 0.8)
                    }
                    width: page.width * 5
                    height: page.height
                    x: -root.pageIndex * page.width
                    Behavior on x {
                        enabled: !root.reducedMotion && root.expanded
                        NumberAnimation { duration: Style.duration(300); easing.type: Style.switchCurve }
                    }
                    Item {
                        opacity: strip.fade(0)
                        width: page.width
                        height: page.height
                        Weather {
                            id: weather
                            width: Math.round(parent.width * 0.35)
                            height: 92
                            active: root.weatherEnabled && root.expanded && root.tab === 3
                        }
                        Rectangle {
                            x: weather.width + 10
                            width: calendar.width - x
                            height: weather.height
                            radius: Style.radius; color: Style.card
                            Column {
                                anchors.centerIn: parent
                                spacing: 5
                                Text {
                                    font.family: Style.fontFamily
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatTime(root.now, "hh:mm")
                                    font { pixelSize: 28; bold: true }
                                    color: Style.text
                                }
                                Text {
                                    font.family: Style.fontFamily
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(root.now, "ddd, d MMM")
                                    color: Style.accent
                                }
                            }
                        }
                        Rectangle {
                            id: calendar
                            width: Math.floor(parent.width * 0.68) - 6
                            y: 102
                            height: Math.max(0, parent.height - y)
                            color: Style.card; radius: Style.radius
                            Column {
                                anchors.centerIn: parent
                                width: parent.width - 18
                                spacing: 12
                                Text {
                                    font.family: Style.fontFamily
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(root.now, "MMMM yyyy")
                                    font.bold: true
                                    color: Style.text
                                }
                                Grid {
                                    visible: root.tab === 3
                                    width: parent.width
                                    columns: 7
                                    Repeater {
                                        model: 49
                                        Text {
                                            font.family: Style.fontFamily
                                            required property int index
                                            readonly property int day: index - 6 - new Date(root.now.getFullYear(), root.now.getMonth(), 1).getDay()
                                            width: parent.width / 7
                                            height: 30
                                            horizontalAlignment: Text.AlignHCenter
                                            text: index < 7 ? "SMTWTFS"[index] : day > 0 && day <= new Date(root.now.getFullYear(), root.now.getMonth() + 1, 0).getDate() ? day : ""
                                            color: day === root.now.getDate() || index < 7 ? Style.accent : Style.text
                                            font.bold: day === root.now.getDate()
                                        }
                                    }
                                }
                            }
                        }
                        Player {
                            x: calendar.width + 10
                            width: parent.width - x
                            height: parent.height
                            player: root.player
                            instant: root.reducedMotion
                            active: root.tab === 3 && root.expanded
                            compact: true
                            TapHandler { onTapped: if (point.position.y < parent.height / 2) root.tab = 0 }
                        }
                    }
                    Player {
                        opacity: strip.fade(1)
                        x: page.width
                        width: page.width
                        height: page.height
                        player: root.player
                        instant: root.reducedMotion
                        active: root.tab === 0 && root.expanded
                    }
                    Row {
                        clip: true
                        visible: strip.x < -page.width && strip.x > -3 * page.width
                        opacity: strip.fade(2)
                        x: page.width * 2
                        width: page.width
                        height: page.height
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "CPU"; value: root.metrics.cpu
                            accent: Style.accent; instant: root.reducedMotion
                        }
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "CPU temp"; value: root.metrics.temp
                            unit: "°C"; accent: Style.warm; instant: root.reducedMotion
                        }
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "RAM"; value: root.metrics.ram
                            detail: root.metrics.gib != null ? root.metrics.gib + " GiB" : ""
                            accent: Style.cool; instant: root.reducedMotion
                        }
                    }
                    Item {
                        opacity: strip.fade(3)
                        x: page.width * 3
                        width: page.width; height: page.height
                        ListView {
                            id: desktops
                            anchors.centerIn: parent
                            readonly property int tileWidth: Math.min(166, Math.floor((page.width - 30) / 4))
                            width: Math.min(parent.width, Math.max(0, count * (tileWidth + spacing) - spacing))
                            height: 108
                            clip: true
                            orientation: ListView.Horizontal
                            spacing: Style.gap
                            model: root.workspaces.count
                            currentIndex: root.workspaces.current - 1
                            delegate: Rectangle {
                                id: tile
                                required property int index
                                readonly property bool selected: index + 1 === root.workspaces.current
                                width: desktops.tileWidth
                                height: 108
                                radius: 16
                                color: selected ? Style.selected : switcher.containsMouse ? Style.raised : Style.card
                                Behavior on color { ColorAnimation { duration: Style.duration(Style.microMs) } }
                                border.color: selected ? Style.accent : "#3e323d"
                                Text {
                                    font.family: Style.fontFamily
                                    anchors.centerIn: parent
                                    text: tile.index + 1
                                    font { pixelSize: 28; bold: true }
                                    color: tile.selected ? Style.accent : Style.text
                                }
                                MouseArea {
                                    id: switcher
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.workspaces.activate(tile.index + 1)
                                }
                            }
                        }
                        Text {
                            font.family: Style.fontFamily
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: root.workspaces.count ? desktops.y + desktops.height + 12 : parent.height / 2 - height / 2
                            color: Style.muted; font.pixelSize: Style.body
                            text: root.workspaces.label
                        }
                    }
                    Preferences {
                        x: page.width * 4
                        width: page.width
                        height: page.height
                        opacity: strip.fade(4)
                        visible: strip.x < -page.width * 3
                        enabled: root.tab === 4
                    }
                }
            }
        }
    }
}
