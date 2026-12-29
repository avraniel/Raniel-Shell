pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "../core"

Rectangle {
    id: panel
    required property var inbox
    property bool opened: false
    property string token: ""
    readonly property var card: inbox.cards.find(c => c.token === token) ?? null
    signal decide(string token, string decision)
    function show() {
        token = inbox.cards[0]?.token ?? ""
        opened = true
    }
    onCardChanged: {
        if (!card && token) opened = false
        scroll.contentY = 0
    }
    onInboxChanged: {
        if (!inbox.count) opened = false
        else if (opened && !token && inbox.cards.length) token = inbox.cards[0].token
    }
    visible: opened
    width: Math.min(420, parent.width - x - 12)
    height: Math.min(parent.height - 32, body.implicitHeight + 82 + footerHeight)
    readonly property int footerHeight: card ? 48 : 0
    radius: 18
    color: Style.surface
    border.color: Style.accent
    z: 50
    component Copy: Text {
        color: Style.text
        font { family: Style.fontFamily; pixelSize: 13 }
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        width: parent.width
    }
    component Action: Rectangle {
        id: button
        required property string label
        property bool primary: false
        signal clicked()
        height: 34
        radius: 10
        color: primary ? Style.accent : hit.containsMouse ? Style.raised : Style.card
        Copy {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            text: button.label
            color: button.primary ? Style.ink : Style.text
            font.bold: true
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }
    Copy {
        x: 16; y: 21
        width: parent.width - 92
        text: "Codex  ·  " + panel.inbox.count + " pending"
        font.bold: true
        font.pixelSize: 16
    }
    Action {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12; width: 58
        label: "Close"
        onClicked: panel.opened = false
    }
    Flickable {
        id: scroll
        x: 16; y: 58
        width: parent.width - 32
        height: parent.height - 74 - panel.footerHeight
        contentWidth: width
        contentHeight: body.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}
        Column {
            id: body
            width: scroll.width - 8
            spacing: 12
            Copy {
                visible: !panel.card
                text: "Review this request in Codex. Command details are unavailable here."
                color: Style.muted
            }
            Copy {
                visible: !!panel.card
                text: (panel.card?.environment ?? "") + "  ·  " + (panel.card?.thread ?? "")
                color: Style.muted
                font.pixelSize: 11
            }
            Copy {
                visible: !!text
                text: panel.card?.reason ?? ""
            }
            Copy {
                visible: !!panel.card
                text: "Folder\n" + (panel.card?.cwd ?? "")
                color: Style.muted
            }
            Rectangle {
                visible: !!panel.card
                width: parent.width
                height: command.implicitHeight + 24
                radius: 10
                color: Style.card
                Copy {
                    id: command
                    x: 12; y: 12
                    width: parent.width - 24
                    font.family: "monospace"
                    text: panel.card?.command ?? ""
                }
            }
        }
    }
    Row {
        visible: !!panel.card
        x: 16
        y: panel.height - 50
        width: panel.width - 32
        spacing: 8
        Action {
            objectName: "negativeDecision"
            width: (parent.width - 8) / 2
            label: panel.card?.negative === "cancel" ? "Stop turn" : "Decline"
            onClicked: panel.submit(panel.card.negative)
        }
        Action {
            width: (parent.width - 8) / 2
            label: "Approve once"
            objectName: "approveOnce"
            primary: true
            onClicked: panel.submit("accept")
        }
    }
    function submit(decision: string) {
        if (!opened || !card) return
        opened = false
        decide(token, decision)
        console.info("Codex review submitted from sidebar")
    }
}
