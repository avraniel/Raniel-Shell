import QtQuick
import "../core"
import "."

Rectangle {
    id: weather
    required property bool active
    readonly property string city: Services.city
    readonly property string reading: Services.reading
    radius: 18
    color: "#39232c"
    Demand { owner: Services; service: "weatherUsers"; active: weather.active }
    Column {
        anchors.centerIn: parent
        width: parent.width - 14
        spacing: 4
        Text {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            color: "#ffb3bb"; font.pixelSize: 13; elide: Text.ElideRight
            text: weather.city
        }
        Text {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            color: "#fff2f3"; font.pixelSize: 19; font.bold: true
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 10
            text: weather.reading
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Open-Meteo"; color: "#cda9b2"; font.pixelSize: 10
            MouseArea { anchors.fill: parent; onClicked: Qt.openUrlExternally("https://open-meteo.com/") }
        }
    }
}
