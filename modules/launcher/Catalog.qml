import QtQuick
import "../core"
import QtCore
import Quickshell
import Quickshell.Io

Item {
    id: catalog
    property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name)
        .sort((a, b) => a.name.localeCompare(b.name))
    property var wallpapers: []
    property string message: ""
    property string pendingWallpaper: ""
    Timer { id: clearMessage; interval: 1800; onTriggered: catalog.message = "" }
    readonly property alias favorites: store.favorites
    readonly property alias recent: store.recent
    property url settingsFile: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/raniel-shell/launcher.ini"
    Settings {
        id: store
        location: catalog.settingsFile
        property list<string> favorites: []
        property list<string> recent: []
    }

    function favorite(id: string) {
        store.favorites = favorites.includes(id) ? favorites.filter(x => x !== id) : [...favorites, id]
    }
    function launch(app) {
        app.execute()
        store.recent = [app.id, ...recent.filter(id => id !== app.id)].slice(0, 10)
    }
    function scan() {
        if (!scanFiles.running) scanFiles.running = true
    }
    function setWallpaper(entry) {
        if (!entry) return
        clearMessage.stop()
        message = "Applying…"
        if (apply.running) {
            // Keep only the newest choice while Plasma is applying an image.
            pendingWallpaper = entry.path
            return
        }
        startWallpaper(entry.path)
    }
    function startWallpaper(path) {
        apply.command = ["plasma-apply-wallpaperimage", path]
        apply.running = true
    }
    Process {
        id: scanFiles
        command: ["python3", decodeURIComponent(Qt.resolvedUrl("wallpapers.py").toString().replace(/^file:\/\//, ""))]
        stdout: StdioCollector {
            onStreamFinished: catalog.wallpapers = text.trim() ? JSON.parse(text) : []
        }
    }
    Process {
        id: apply
        onExited: code => {
            const next = catalog.pendingWallpaper
            catalog.pendingWallpaper = ""
            if (next && next !== apply.command[1]) {
                catalog.startWallpaper(next)
                return
            }
            if (code === 0) {
                Style.wallpaperPath = apply.command[1]
                Style.refreshAccent()
            }
            catalog.message = code === 0 ? "Applied" : "Could not apply wallpaper"
            clearMessage.restart()
        }
    }
}
