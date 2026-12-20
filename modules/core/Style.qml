pragma Singleton
import QtQuick
import QtCore
import Quickshell.Io
import Quickshell

Singleton {
    id: style
    Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/raniel-shell/appearance.ini"
        property string preset: "Fluid"
        property string palette: "Cyberpunk Red"
        property bool reduce: false
        property int speed: 100
        property int thickness: 8
        property int rounding: 22
        property int rail: 52
        property bool label: true
        property int timeoutMs: 4500
        property bool followLock: false
        property bool stillLock: false
        property bool dynamic: false
    }

    // Startup overrides last until the corresponding control is changed.
    property string motion: Quickshell.env("RANIEL_MOTION") || saved.preset
    property string theme: Quickshell.env("RANIEL_THEME") || saved.palette
    property bool reduced: Quickshell.env("RANIEL_REDUCED_MOTION") === "1" || saved.reduce
    readonly property int speed: Math.max(50, Math.min(200, saved.speed))
    readonly property int railWidth: Math.max(44, Math.min(72, saved.rail))
    readonly property bool showLabel: saved.label
    readonly property int previewMs: Math.max(1500, Math.min(15000, saved.timeoutMs))
    readonly property bool followLock: saved.followLock
    readonly property bool stillLock: saved.stillLock
    property string lockStatus: ""
    readonly property bool dynamicAccent: saved.dynamic
    property string wallpaperColor: ""
    property string wallpaperPath: ""
    property bool samplePending: false
    readonly property bool sampling: sampler.running || samplePending

    function change(key: string, value) {
        if (key === "preset") motion = value
        if (key === "palette") theme = value
        if (key === "reduce") reduced = value
        saved[key] = value
        saved.sync()
        if (key === "dynamic") refreshAccent()
    }
    function reset() {
        motion = saved.preset = "Fluid"
        theme = saved.palette = "Cyberpunk Red"
        reduced = saved.reduce = false
        saved.speed = 100
        saved.thickness = 8
        saved.rounding = 22
        saved.rail = 52
        saved.label = true
        saved.timeoutMs = 4500
        saved.followLock = false
        saved.stillLock = false
        saved.dynamic = false
        saved.sync()
    }
    function refreshAccent() {
        if (!dynamicAccent) return
        if (sampler.running) {
            samplePending = true
            return
        }
        samplePending = false
        sampler.command = ["python3", decodeURIComponent(Qt.resolvedUrl("accent.py").toString().replace(/^file:\/\//, ""))]
            .concat(wallpaperPath ? [wallpaperPath] : [])
        sampler.running = true
    }
    Component.onCompleted: Qt.callLater(refreshAccent)
    Process {
        id: sampler
        stdout: StdioCollector {
            onStreamFinished: if (!style.samplePending)
                style.wallpaperColor = /^#[0-9a-f]{6}$/.test(text.trim()) ? text.trim() : ""
        }
        onExited: if (style.samplePending) Qt.callLater(style.refreshAccent)
    }
    readonly property bool classic: motion === "Classic"
    readonly property bool elastic: motion === "Elastic"
    readonly property bool minimal: motion === "Minimal"
    readonly property bool black: theme === "Minimal Black"
    readonly property bool glass: theme === "Glass"

    property int expandMs: 380
    property int collapseMs: 260
    property int sidebarMs: 320
    property int launcherMs: 350
    property int notificationMs: 300
    property int fadeMs: 170
    property int microMs: 140
    property int openCurve: Easing.OutQuart
    property int closeCurve: Easing.InOutCubic
    property int switchCurve: Easing.InOutCubic
    property real overshoot: 0.78
    function duration(ms: int): int {
        return reduced ? 0 : Math.round((minimal ? Math.min(115, ms) : ms) * 100 / speed)
    }

    property color surface: black ? "#090909" : glass ? "#e01b1b29" : "#101015"
    property color card: black ? "#1b1b1b" : glass ? "#b8333349" : "#231f29"
    property color raised: black ? "#323232" : glass ? "#bd504565" : "#422631"
    property color selected: black ? "#474747" : glass ? "#ba63466a" : "#692639"
    property color accent: dynamicAccent && wallpaperColor ? wallpaperColor : black ? "#efefef" : glass ? "#ffc2db" : "#ff7287"
    Behavior on accent { ColorAnimation { duration: style.duration(style.fadeMs) } }
    property color ink: black ? "#111111" : "#281820"
    property color text: "#fff8fb"
    property color muted: black ? "#c6c6c6" : glass ? "#dfd9f5" : "#e2bfc9"
    property color edgeLine: glass ? "#30ffffff" : "#1affffff"
    property color accentGlow: Qt.rgba(accent.r, accent.g, accent.b, 0.24)
    property color warm: black ? "#bbbbbb" : "#ffba92"
    property color cool: black ? "#999999" : "#ec9abc"
    property color shadow: glass ? "#55000000" : "#32000000"
    property string fontFamily: "Sans Serif"
    property int small: 12
    property int body: 14
    property int heading: 16
    property int gap: 10
    property int padding: 16
    readonly property int radius: Math.max(4, corner - 4)
    readonly property int corner: Math.max(8, Math.min(32, saved.rounding))
    readonly property int border: Math.max(4, Math.min(14, saved.thickness))
}
