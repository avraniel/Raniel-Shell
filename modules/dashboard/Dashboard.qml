pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Quickshell.Io
import Quickshell.Services.Mpris

Item {
    id: root
    property bool expanded: false
    property int tab: 3
    
    property bool reducedMotion: false
    property int durationMs: 380
    property int curve: Easing.OutQuart
    property real progress: expanded ? 1 : 0
    readonly property real t: Math.max(0, Math.min(1.05, progress))
    readonly property int corner: Math.min(22, Math.floor((height - 8) / 2))
    readonly property real edge: (parent.width - width) / 2
    property date now: new Date()
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying)
        ?? players.find(p => p.trackTitle) ?? players.find(p => p.canTogglePlaying)
        ?? players[0] ?? null
    property var metrics: ({})
    property bool weatherEnabled: true
    required property var workspaces

    readonly property int pageHeight: [388, 332, 286, 472][tab]
    property real bodyHeight: pageHeight
    Behavior on bodyHeight {
        enabled: !root.reducedMotion
        NumberAnimation { duration: 280; easing.type: Easing.InOutCubic }
    }
    width: Math.round(Math.min(parent.width - 80, Math.max(640, Math.min(900, parent.width * 0.46))))
    height: 8 + Math.round((bodyHeight - 8) * t)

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

    Behavior on progress {
        enabled: !root.reducedMotion
        NumberAnimation {
            duration: root.durationMs
            easing.type: root.curve
            easing.overshoot: 0.85
        }
    }

    // One contour spans the output. The top closure sits outside the surface.
    Shape {
        x: -root.edge
        width: root.parent.width
        height: root.parent.height
        ShapePath {
            fillColor: "#111116"
            strokeWidth: -1
            startX: 0
            startY: 22
            PathQuad { controlX: 0; controlY: 8; x: 19; y: 8 }
            PathLine { x: root.edge - 20 * root.t; y: 8 }
            PathQuad { controlX: root.edge; controlY: 8; x: root.edge; y: 8 + 13 * root.t }
            PathLine { x: root.edge; y: root.height - root.corner }
            PathArc { x: root.edge + root.corner; y: root.height; radiusX: root.corner; radiusY: root.corner; direction: PathArc.Counterclockwise }
            PathLine { x: root.edge + root.width - root.corner; y: root.height }
            PathArc { x: root.edge + root.width; y: root.height - root.corner; radiusX: root.corner; radiusY: root.corner; direction: PathArc.Counterclockwise }
            PathLine { x: root.edge + root.width; y: 8 + 13 * root.t }
            PathQuad { controlX: root.edge + root.width; controlY: 8; x: root.edge + root.width + 20 * root.t; y: 8 }
            PathLine { x: root.parent.width - 19; y: 8 }
            PathQuad { controlX: root.parent.width - 8; controlY: 8; x: root.parent.width - 8; y: 22 }
            PathLine { x: root.parent.width - 8; y: root.parent.height - 22 }
            PathQuad { controlX: root.parent.width - 8; controlY: root.parent.height - 8; x: root.parent.width - 19; y: root.parent.height - 8 }
            PathLine { x: 19; y: root.parent.height - 8 }
            PathQuad { controlX: 0; controlY: root.parent.height - 8; x: 0; y: root.parent.height - 22 }
            // Open both outlines at the rail. Fill closes them without stroking the seam.
            PathMove { x: 0; y: root.parent.height + 2 }
            PathLine { x: root.parent.width + 1; y: root.parent.height + 2 }
            PathLine { x: root.parent.width + 1; y: -2 }
            PathLine { x: 0; y: -2 }
        }
    }

    Timer {
        running: true
        repeat: true
        interval: 1000
        onTriggered: root.now = new Date()
    }
    Process {
        running: root.expanded && (root.tab === 1 || root.tab === 3)
        command: ["python3", decodeURIComponent(Qt.resolvedUrl("metrics.py").toString().replace(/^file:\/\//, ""))]
        stdout: SplitParser { onRead: line => root.metrics = JSON.parse(line) }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.expanded = !root.expanded
    }
    Item {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.bottomMargin: 14
        clip: true
        visible: root.height > 24
        Item {
            width: parent.width
            height: root.bodyHeight - 14
            anchors.bottom: parent.bottom
            Row {
                width: parent.width
                height: 74
                Repeater {
                    model: ["Dashboard", "Media", "Performance", "Workspaces"]
                    Rectangle {
                        id: button
                        required property int index
                        required property string modelData
                        readonly property int page: (index + 3) % 4
                        width: parent.width / 4
                        height: 68
                        radius: 14
                        color: hit.containsMouse ? "#29232b" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            horizontalAlignment: Text.AlignHCenter
                            text: ["◫", "♫", "◴", "▦"][button.index] + "\n" + button.modelData
                            color: root.tab === button.page ? "#ff969e" : "#dfd9dd"
                            font.pixelSize: 14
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
                width: parent.width / 4
                x: ((root.tab + 1) % 4) * width
                height: 3
                radius: 2
                color: "#ff8992"
                Behavior on x {
                    enabled: !root.reducedMotion
                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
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
                    width: page.width * 4
                    height: page.height
                    x: -((root.tab + 1) % 4) * page.width
                    Behavior on x {
                        enabled: !root.reducedMotion && root.expanded
                        NumberAnimation { duration: 300; easing.type: Easing.InOutCubic }
                    }
                    Item {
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
                            radius: 18; color: "#241f28"
                            Column {
                                anchors.centerIn: parent
                                spacing: 5
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatTime(root.now, "hh:mm")
                                    font { pixelSize: 28; bold: true }
                                    color: "#fff2f5"
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(root.now, "ddd, d MMM")
                                    color: "#ff8992"
                                }
                            }
                        }
                        Rectangle {
                            id: calendar
                            width: Math.floor(parent.width * 0.68) - 6
                            y: 102
                            height: Math.max(0, parent.height - y)
                            color: "#221e27"; radius: 18
                            Column {
                                anchors.centerIn: parent
                                width: parent.width - 18
                                spacing: 12
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(root.now, "MMMM yyyy")
                                    font.bold: true
                                    color: "#f7e6ea"
                                }
                                Grid {
                                    visible: root.tab === 3
                                    width: parent.width
                                    columns: 7
                                    Repeater {
                                        model: 49
                                        Text {
                                            required property int index
                                            readonly property int day: index - 6 - new Date(root.now.getFullYear(), root.now.getMonth(), 1).getDay()
                                            width: parent.width / 7
                                            height: 30
                                            horizontalAlignment: Text.AlignHCenter
                                            text: index < 7 ? "SMTWTFS"[index] : day > 0 && day <= new Date(root.now.getFullYear(), root.now.getMonth() + 1, 0).getDate() ? day : ""
                                            color: day === root.now.getDate() || index < 7 ? "#ff8992" : "#f2edf1"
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
                        x: page.width * 2
                        width: page.width
                        height: page.height
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "CPU"; value: root.metrics.cpu
                            accent: "#fc657e"; instant: root.reducedMotion
                        }
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "CPU temp"; value: root.metrics.temp
                            unit: "°C"; accent: "#ffba92"; instant: root.reducedMotion
                        }
                        Gauge {
                            width: page.width / 3; height: page.height
                            title: "RAM"; value: root.metrics.ram
                            detail: root.metrics.gib != null ? root.metrics.gib + " GiB" : ""
                            accent: "#ec9abc"; instant: root.reducedMotion
                        }
                    }
                    Item {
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
                            spacing: 10
                            model: root.workspaces.count
                            currentIndex: root.workspaces.current - 1
                            delegate: Rectangle {
                                id: tile
                                required property int index
                                readonly property bool selected: index + 1 === root.workspaces.current
                                width: desktops.tileWidth
                                height: 108
                                radius: 16
                                color: selected ? "#4b2734" : switcher.containsMouse ? "#392b36" : "#241f28"
                                border.color: selected ? "#ff8992" : "#3e323d"
                                Text {
                                    anchors.centerIn: parent
                                    text: tile.index + 1
                                    font { pixelSize: 28; bold: true }
                                    color: tile.selected ? "#ffadb6" : "#f4e3e7"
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
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: root.workspaces.count ? desktops.y + desktops.height + 12 : parent.height / 2 - height / 2
                            color: "#eac1ca"; font.pixelSize: 14
                            text: root.workspaces.label
                        }
                    }
                }
            }
        }
    }
}
