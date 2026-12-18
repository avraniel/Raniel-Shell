pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // Environment overrides let the same checkout run different profiles.
    property string motion: Quickshell.env("RANIEL_MOTION") || "Fluid"
    property string theme: Quickshell.env("RANIEL_THEME") || "Cyberpunk Red"
    property bool reduced: Quickshell.env("RANIEL_REDUCED_MOTION") === "1"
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
        return reduced ? 0 : minimal ? Math.min(115, ms) : ms
    }

    property color surface: black ? "#090909" : glass ? "#e01b1b29" : "#101015"
    property color card: black ? "#1b1b1b" : glass ? "#b8333349" : "#231f29"
    property color raised: black ? "#323232" : glass ? "#bd504565" : "#422631"
    property color selected: black ? "#474747" : glass ? "#ba63466a" : "#692639"
    property color accent: black ? "#efefef" : glass ? "#ffc2db" : "#ff7287"
    property color ink: black ? "#111111" : "#281820"
    property color text: "#fff8fb"
    property color muted: black ? "#c6c6c6" : glass ? "#dfd9f5" : "#e2bfc9"
    property color warm: black ? "#bbbbbb" : "#ffba92"
    property color cool: black ? "#999999" : "#ec9abc"
    property color shadow: glass ? "#55000000" : "#32000000"
    property string fontFamily: Qt.application.font.family
    property int small: 12
    property int body: 14
    property int heading: 16
    property int gap: 10
    property int padding: 16
    property int radius: 18
    property int corner: 22
    property int border: 8
}
