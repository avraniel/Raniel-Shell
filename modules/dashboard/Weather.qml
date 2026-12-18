import QtQuick
import Quickshell.Io

Rectangle {
    id: weather
    required property bool active
    property string city: "London"
    property string coordinates: "latitude=51.507&longitude=-0.128"
    property string reading: "Loading…"
    property double retryAt: 0
    radius: 18
    color: "#39232c"
    function update() {
        if (active && !request.running && Date.now() >= retryAt) {
            retryAt = Date.now() + 300000
            request.running = true
        }
    }
    onActiveChanged: update()
    Timer { running: weather.active; repeat: true; interval: 60000; onTriggered: weather.update() }
    Process {
        id: request
        command: ["curl", "-fsS", "--max-time", "8", "https://api.open-meteo.com/v1/forecast?" + weather.coordinates + "&current=temperature_2m,weather_code"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text).current
                    const code = data.weather_code
                    if (!Number.isFinite(data.temperature_2m)) throw Error("No temperature")
                    const sky = code === 0 ? "Clear" : code <= 2 ? "Partly cloudy" : code === 3 ? "Cloudy"
                        : code <= 48 ? "Fog" : code <= 57 ? "Drizzle" : code <= 67 ? "Rain"
                        : code <= 77 ? "Snow" : code <= 82 ? "Showers" : code <= 86 ? "Snow" : "Storm"
                    weather.reading = Math.round(data.temperature_2m) + "°C   " + sky
                    weather.retryAt = Date.now() + 900000
                } catch (error) { weather.reading = "Weather unavailable" }
            }
        }
    }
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
