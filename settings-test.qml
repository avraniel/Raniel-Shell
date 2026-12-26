import QtQuick
import QtTest
import Quickshell
import "modules/core"
import "modules/dashboard"

ShellRoot {
    Window {
        visible: true
        width: 900; height: 640
        Dashboard {
            id: panel
            anchors.horizontalCenter: parent.horizontalCenter
            weatherEnabled: false
            workspaces: ({count: 0, current: 0, label: "Test"})
        }
        TestCase { id: pointer; when: false }
        Timer {
            property int tick: 0
            interval: 120
            repeat: true
            running: true
            function click(name: string) {
                const button = pointer.findChild(panel, name)
                if (!button || !button.visible) throw Error("Missing " + name)
                const view = pointer.findChild(panel, "appearanceScroll")
                const pos = button.mapToItem(view.contentItem, 0, 0)
                view.contentY = Math.max(0, Math.min(pos.y - 20, view.contentHeight - view.height))
                pointer.mouseClick(button, button.width / 2, button.height / 2)
            }
            onTriggered: {
                tick++
                if (Quickshell.env("RANIEL_PREFS_TEST") !== "1") {
                    Qt.quit()
                    return
                }
                const restore = Quickshell.env("RANIEL_RESTORE_TEST") === "1"
                if (tick === 1) pointer.mouseMove(panel.parent, 450, 2)
                if (tick === 6) pointer.mouseClick(panel, panel.width * 0.88, 30)
                if (tick === 10) {
                    if (panel.tab !== 4) throw Error("Settings tab failed")
                    if (!restore) {
                        click("palette-3")
                        if (!Style.white) throw Error("Snow White theme failed")
                        click("palette-2")
                        click("preset-2")
                        click("speed-3")
                        click("thickness-2")
                        click("rounding-0")
                        click("rail-2")
                        click("label-0")
                        click("timeoutMs-2")
                        click("reduce-1")
                        click("dynamic-0")
                        if (Style.dynamicAccent) throw Error("Wallpaper accent disable failed")
                        click("dynamic-1")
                        const scroll = pointer.findChild(panel, "appearanceScroll")
                        scroll.contentY = Math.max(0, scroll.contentHeight - scroll.height)
                        click("intensity-2")
                        click("followLock-1")
                        click("stillLock-1")
                        if (Style.showWifi) throw Error("Wi-Fi must start hidden")
                        click("widgetWifi-1")
                        for (const key of ["Bluetooth", "Mic", "Brightness", "Media", "Battery", "AudioOutputs"])
                            click("widget" + key + "-0")
                    }
                }
                if (tick === 17) {
                    if (!Style.showWifi || Style.showBluetooth || Style.showMic || Style.showBrightness
                        || Style.showMedia || Style.showBattery || Style.showAudioOutputs)
                        throw Error("Widget persistence failed")
                    if (!Style.glass || !Style.elastic || Style.speed !== 150 || Style.border !== 12
                        || Style.corner !== 12 || Style.railWidth !== 64 || Style.showLabel || !Style.reduced
                        || !Style.followLock || !Style.stillLock || Style.previewMs !== 7000 || !Style.dynamicAccent || Style.accentIntensity !== 2 || !Style.wallpaperColor)
                        throw Error("Appearance settings or accent failed")
                    if (restore) click("resetAppearance")
                }
                if (tick === 19) {
                    if (restore && (Style.showWifi || !Style.showAudioOutputs || Style.followLock || Style.stillLock || Style.theme !== "Cyberpunk Red" || Style.motion !== "Fluid" ||
                            !Style.dynamicAccent || Style.accentIntensity !== 1 || Style.reduced || Style.border !== 8 || Style.railWidth !== 52))
                        throw Error("Reset failed")
                    console.log("Settings passed", restore)
                    Qt.quit()
                }
            }
        }
    }
}
