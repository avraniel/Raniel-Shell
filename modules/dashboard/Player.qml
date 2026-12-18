pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io

Rectangle {
    id: card
    required property var player
    required property bool active
    required property bool instant
    property bool compact: false
    property var levels: []
    property bool visualizing: active && !compact && !instant && !!player?.isPlaying
    onVisualizingChanged: if (!visualizing) levels = []
    color: compact ? "#2e222b" : "transparent"
    radius: 18

    Process {
        running: card.visualizing
        command: ["cava", "-p", decodeURIComponent(Qt.resolvedUrl("cava.conf").toString().replace(/^file:\/\//, ""))]
        stdout: SplitParser {
            onRead: line => {
                const bars = line.trim().split(";")
                if (bars.length >= 48) card.levels = bars.slice(0, 48).map(Number)
            }
        }
        onExited: card.levels = []
    }
    Item {
        id: disc
        width: card.compact ? Math.min(card.width - 34, card.height * 0.39) : Math.min(card.width * 0.28, card.height * 0.59)
        height: width
        x: card.compact ? (card.width - width) / 2 : card.width * 0.25 - width / 2
        y: card.compact ? 23 : (card.height - height) / 2
        Repeater {
            model: card.compact ? 0 : 48
            Item {
                required property int index
                anchors.fill: parent
                rotation: index * 7.5
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.top
                    anchors.bottomMargin: 5
                    width: 3; radius: 2
                    height: 5 + disc.width * 0.26 * (card.levels[parent.index] || 0) / 100
                    color: parent.index % 4 === 0 ? "#ffc2ab" : "#fc667b"
                }
            }
        }
        Rectangle {
            anchors.fill: parent; radius: width / 2; color: "#622d3d"
            Text { anchors.centerIn: parent; text: "♫"; color: "#ffc4c9"; font.pixelSize: disc.width * 0.42 }
        }
        Canvas {
            id: cover
            anchors.fill: parent
            property string url: card.player?.trackArtUrl?.toString() || ""
            property string loaded: ""
            onUrlChanged: {
                if (loaded) unloadImage(loaded)
                loaded = url
                if (url) loadImage(url)
                requestPaint()
            }
            onImageLoaded: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                if (!url || !isImageLoaded(url)) return
                ctx.beginPath()
                ctx.arc(width / 2, height / 2, width / 2, 0, Math.PI * 2)
                ctx.clip()
                ctx.drawImage(url, 0, 0, width, height)
            }
        }
    }
    Column {
        width: card.compact ? card.width - 20 : card.width * 0.49
        x: card.compact ? 10 : card.width * 0.49
        y: card.compact ? disc.y + disc.height + 16 : (card.height - height) / 2
        spacing: 10
        Text {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight; textFormat: Text.PlainText
            text: card.player?.trackTitle || (card.player?.isPlaying ? "Now playing" : "No track selected")
            font { bold: true; pixelSize: card.compact ? 16 : 22 }
            color: "#fff1f4"
        }
        Text {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight; textFormat: Text.PlainText
            text: card.player?.trackArtist || (card.player?.identity && !card.player?.trackTitle && !card.player?.isPlaying ? "Play media in " + card.player.identity : card.player?.identity || "Open a music player")
            color: "#d8adb7"; font.pixelSize: 13
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Repeater {
                model: 3
                Rectangle {
                    id: control
                    required property int index
                    width: Math.min(42, (parent.parent.width - 12) / 3)
                    height: width; radius: width / 2
                    enabled: !![card.player?.canGoPrevious, card.player?.canTogglePlaying, card.player?.canGoNext][index]
                    opacity: enabled ? 1 : 0.38
                    color: index === 1 ? "#ff8992" : hit.containsMouse ? "#52323e" : "#3e2d38"
                    Text {
                        anchors.centerIn: parent
                        text: ["|◀", card.player?.isPlaying ? "Ⅱ" : "▶", "▶|"][control.index]
                        color: control.index === 1 ? "#281820" : "#ffe1e5"
                    }
                    MouseArea {
                        id: hit
                        anchors.fill: parent; hoverEnabled: true
                        onClicked: {
                            if (control.index === 0) card.player?.previous()
                            else if (control.index === 1) card.player?.togglePlaying()
                            else card.player?.next()
                        }
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: card.visualizing && !card.levels.length
            color: "#bfa2ae"; font.pixelSize: 11; text: "Waiting for audio"
        }
    }
}
