import QtQuick
import QtTest
import Quickshell
import "modules/core"
import "modules/launcher"

ShellRoot {
    Catalog {
        id: model
        settingsFile: "file://" + Quickshell.env("XDG_RUNTIME_DIR") + "/launcher-test.ini"
        property int launches: 0
        apps: [
            {id:"test.editor", name:"Editor", execute: () => model.launches++},
            {id:"test.notes", name:"Notes", execute: () => model.launches++}
        ]
    }
    Window {
        visible: true
        width: 1100
        height: 600
        Launcher { id: menu; catalog: model }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 120
            repeat: true
            running: true
            property int tick: 0
            onTriggered: {
                tick++
                const extra = Quickshell.env("XDG_RUNTIME_DIR") + "/extra images"
                if (Quickshell.env("RANIEL_RESTORE_TEST") === "1") {
                    if (Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                        if (tick === 1) model.scan()
                        if (tick < 6) return
                        if (!model.wallpapers.some(w => w.path === extra + "/custom.png"))
                            throw Error("Wallpaper folder did not reload")
                    }
                    if (model.favorites[0] !== "test.editor" || model.recent[0] !== "test.editor")
                        throw Error("Stored IDs did not reload")
                    console.log("Restored launcher")
                    Qt.quit()
                    return
                }
                if (tick === 1) pointer.mouseMove(menu.parent, 550, 598)
                if (tick === 6) {
                    if (!menu.expanded) throw Error("Bottom hover failed")
                    pointer.mouseClick(menu, 60, 446)
                    pointer.keyClick(Qt.Key_Down)
                    if (menu.current.id !== "test.notes") throw Error("Selection failed")
                    pointer.keyClick(Qt.Key_Left)
                    if (menu.current.id !== "test.editor") throw Error("Left arrow selection failed")
                    pointer.keyClick(Qt.Key_Right)
                    if (menu.current.id !== "test.notes") throw Error("Right arrow selection failed")
                    pointer.keyClick(Qt.Key_E)
                    pointer.keyClick(Qt.Key_D)
                    if (menu.matches.length !== 1) throw Error("Filter failed")
                    pointer.mouseClick(menu, 547, 88)
                }
                if (tick === 8) {
                    menu.mode = 1
                    if (menu.current?.id !== "test.editor") throw Error("Pin failed")
                    pointer.keyClick(Qt.Key_Return)
                }
                if (tick === 12) {
                    if (menu.expanded || model.launches !== 1 || model.recent[0] !== "test.editor")
                        throw Error("Launch or recent history failed")
                    menu.expanded = true
                }
                if (tick === 16) {
                    pointer.mouseMove(menu, 500, 33)
                    pointer.mouseClick(menu, 500, 33)
                }
                if (tick === 17 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1")
                    model.addWallpaperFolder("file://" + encodeURI(extra))
                if (tick === 22 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1")
                {
                    if (!model.wallpapers.some(w => w.path === extra + "/custom.png"))
                        throw Error("Added wallpaper missing")
                    menu.query = "sample"
                }
                if (tick === 23 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                    pointer.mouseWheel(menu, 300, 120, 0, -30)
                    if (pointer.findChild(menu, "wallpaperGallery").targetIndex !== 0.25)
                        throw Error("Small wheel movement ignored")
                    pointer.mouseWheel(menu, 300, 120, 0, -90)
                    if (menu.selection !== 1) throw Error("Mouse wheel failed")
                    pointer.keyClick(Qt.Key_Right)
                    pointer.keyClick(Qt.Key_Down)
                    if (menu.selection !== 3) throw Error("Forward arrows failed")
                }
                if (tick === 24 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                    const gallery = pointer.findChild(menu, "wallpaperGallery")
                    if (gallery.position < 2.5 || gallery.contentX < 800) throw Error("Slow gallery response")
                }
                if (tick === 26 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                    if (pointer.findChild(menu, "wallpaperGallery").contentX < 400) throw Error("Gallery did not scroll")
                    pointer.keyClick(Qt.Key_Left)
                    pointer.keyClick(Qt.Key_Up)
                    pointer.mouseWheel(menu, 300, 120, 0, 120)
                    if (menu.selection !== 0) throw Error("Reverse navigation failed")
                }
                if (tick === 26) {
                    if (!menu.current || !menu.wallpaper) throw Error("Wallpaper indexing failed")
                    if (!menu.expanded) throw Error("Stationary pointer dismissed wallpaper gallery")
                    pointer.mouseMove(menu, 300, 120)
                }
                if (tick === 28 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                    const gallery = pointer.findChild(menu, "wallpaperGallery")
                    if (Math.abs(gallery.contentX + gallery.inset) > 5) throw Error("Reverse scroll did not settle")
                }
                if (tick === 29 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1") {
                    if (!Style.wallpaperPath.endsWith("/sample.png"))
                        throw Error("Scrolling did not apply the highlighted wallpaper")
                }
                if (tick === 30 && Quickshell.env("RANIEL_MOCK_WALLPAPER") === "1")
                    pointer.mouseClick(menu, 520, 120)
                if (tick === 31) pointer.mouseMove(menu.parent, 500, 20)
                if (tick === 39) {
                    if (menu.expanded) throw Error("Leaving gallery failed to dismiss")
                    menu.expanded = true
                    pointer.keyClick(Qt.Key_Escape)
                }
                if (tick === 43) {
                    if (menu.expanded) throw Error("Escape failed")
                    console.log("Launcher passed")
                    Qt.quit()
                }
            }
        }
    }
}
