pragma ComponentBehavior: Bound
import QtQuick
import "../core"
import "."

Rectangle {
    id: card
    required property var player
    required property bool active
    required property bool instant
    property bool compact: false
    readonly property var levels: visualizing ? Services.levels : []
    property bool visualizing: active && !compact && !instant && !!player?.isPlaying
    color: compact ? Style.card : "transparent"
    radius: Style.radius

    Demand { owner: Services; service: "audioUsers"; active: card.visualizing }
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
                    Behavior on height { enabled: card.visualizing; NumberAnimation { duration: 45 } }
                    height: 5 + disc.width * 0.26 * (card.levels[parent.index] || 0) / 100
                    color: parent.index % 4 === 0 ? Style.warm : Style.accent
                }
            }
        }
        Rectangle {
            anchors.fill: parent; radius: width / 2; color: Style.selected
            Text { anchors.centerIn: parent; text: "♫"; color: Style.muted; font.pixelSize: disc.width * 0.42 }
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
            onImageLoaded: {
                requestPaint()
                if (!card.instant) artReveal.restart()
            }
            NumberAnimation {
                id: artReveal
                target: cover; property: "opacity"; from: 0; to: 1
                duration: Style.duration(Style.fadeMs)
            }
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
        spacing: Style.gap
        Text {
            font.family: Style.fontFamily
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight; textFormat: Text.PlainText
            text: card.player?.trackTitle || (card.player?.isPlaying ? "Now playing" : "No track selected")
            font { bold: true; pixelSize: card.compact ? 16 : 22 }
            color: Style.text
        }
        Text {
            font.family: Style.fontFamily
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight; textFormat: Text.PlainText
            text: card.player?.trackArtist || (card.player?.identity && !card.player?.trackTitle && !card.player?.isPlaying ? "Play media in " + card.player.identity : card.player?.identity || "Open a music player")
            color: Style.muted; font.pixelSize: 13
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
                    scale: hit.pressed ? 0.9 : hit.containsMouse ? 1.06 : 1
                    Behavior on scale { NumberAnimation { duration: Style.duration(Style.microMs) } }
                    opacity: enabled ? 1 : 0.38
                    color: index === 1 ? Style.accent : hit.containsMouse ? Style.raised : Style.card
                    Text {
                        font.family: Style.fontFamily
                        anchors.centerIn: parent
                        text: ["|◀", card.player?.isPlaying ? "Ⅱ" : "▶", "▶|"][control.index]
                        color: control.index === 1 ? Style.ink : Style.text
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
            font.family: Style.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
            visible: card.visualizing && !card.levels.length
            color: Style.muted; font.pixelSize: 11; text: "Waiting for audio"
        }
    }
}
