import QtQuick
import QtTest
import Quickshell.Networking
import Quickshell
import "modules/dashboard"
import "modules/island"
import "modules/frame"
import "modules/core"

ShellRoot {
    Workspaces { id: spaces }
    Window {
        visible: true
        width: 640
        height: 540
        PowerMenu { expanded: true }
    }
    Window {
        visible: true
        width: 480
        height: 420
        QuickControls {
            id: quick
            instant: true
            railWidth: 52
            audio: QtObject { property bool muted: false; property real volume: 0.3 }
            adapter: QtObject { property bool enabled: false }
            network: QtObject {
                property int backend: NetworkBackendType.NetworkManager
                property bool wifiEnabled: false
            }
        }
    }
    Window {
        visible: true
        width: 640
        height: 420
        TestCase { id: pointer; when: false }
        Weather { id: sampleWeather; width: 250; height: 92; active: true }
        Weather { id: otherWeather; visible: false; active: true }
        Player {
            id: otherPlayer
            visible: false
            active: true
            player: samplePlayer.player
            instant: false
        }
        Player {
            id: samplePlayer
            y: 100; width: 640; height: 300
            active: true
            instant: false
            player: ({ isPlaying: true, trackTitle: "Sample", trackArtist: "Test" })
        }
    }
    Window {
        visible: true
        width: 52
        height: 540
        Sidebar { anchors.fill: parent; workspaces: spaces }
    }
    Window {
        visible: true
        width: 1280
        height: 540
        Dashboard { id: first; workspaces: spaces; weatherEnabled: false; anchors.horizontalCenter: parent.horizontalCenter }
        property Region input: Region {
            item: first
            bottomLeftRadius: first.corner
            bottomRightRadius: first.corner
        }
        Timer {
            property int tick: 0
            property real previousHeight: 0
            property bool intermediate: false
            interval: 50
            running: true
            repeat: true
            function clickControl(name: string) {
                const view = pointer.findChild(quick, "quickViewport")
                const control = pointer.findChild(quick, name)
                if (!control || !control.visible) throw Error("Missing " + name)
                const pos = control.mapToItem(view.contentItem, 0, 0)
                view.contentY = Math.max(0, Math.min(pos.y - 5, view.contentHeight - view.height))
                pointer.mouseClick(control, control.width / 2, control.height / 2)
            }
            onTriggered: {
                tick++
                if (tick === 1) pointer.mouseMove(quick.parent, 25, 370)
                if (tick === 12) {
                    if (quick.width !== quick.panelWidth || quick.y < 0) throw Error("Panel bounds")
                    if (pointer.findChild(quick, "wifiTile").visible) throw Error("Wi-Fi default")
                    Style.change("widgetWifi", true)
                    pointer.mouseMove(quick, 50, 80)
                    pointer.mouseClick(quick, 50, 80)
                    pointer.mouseClick(quick, 260, 88)
                }
                if (tick === 13) {
                    clickControl("wifiTile")
                    clickControl("bluetoothTile")
                    clickControl("dndButton")
                    if (!quick.dndActive) throw Error("DND toggle failed")
                    quick.applyStatus(JSON.stringify({sinks: ["a","b","c","d"].map(name => ({name, label:name})), defaultSink:"b"}))
                }
                if (tick === 14) {
                    if (quick.featuredSinks.length !== 3 || !pointer.findChild(quick, "output-1").selected)
                        throw Error("Featured outputs failed")
                    clickControl("allOutputs")
                    if (!quick.choosingOutput) throw Error("Output picker failed")
                    pointer.mouseClick(quick, 100, 30)
                    if (quick.choosingOutput) throw Error("Output picker did not close")
                    clickControl("allOutputs")
                    quick.applyStatus('{"sinks":[{"name":"a","label":"USB"}],"defaultSink":"a"}')
                    if (quick.choosingOutput || quick.featuredSinks.length !== 1) throw Error("USB removal")
                }
                if (tick === 15) {
                    const view = pointer.findChild(quick, "quickViewport")
                    previousHeight = view.contentHeight
                    Style.change("widgetAudioOutputs", false)
                }
                if (tick === 16) {
                    if (pointer.findChild(quick, "quickViewport").contentHeight >= previousHeight)
                        throw Error("Hidden outputs occupied space")
                    quick.applyStatus('{"sinks":[]}')
                }
                if (tick === 17) {
                    if (!quick.expanded || !quick.audio.muted || !quick.adapter.enabled
                            || !quick.network.wifiEnabled || quick.audio.volume <= 0.3)
                        throw Error("Quick controls interaction failed")
                    pointer.mouseMove(quick.parent, 430, 10)
                }
                if (tick === 33 && quick.width !== 0) throw Error("Quick controls failed to close")
                if (first.progress > 0 && first.progress < 1) intermediate = true
                if (tick <= 21) first.expanded = !first.expanded
                if (tick === 1) backup.expanded = true
                if (tick === 18) {
                    if (spaces.current !== 2 || spaces.count !== 4) throw Error("Workspace query failed")
                    if (sampleWeather.reading !== "12°C   Partly cloudy" || samplePlayer.levels.length !== 48
                            || samplePlayer.levels[0] !== 50) throw Error("Weather or visualizer failed")
                    if (Services.audioUsers !== 2 || Services.weatherUsers !== 2)
                        throw Error("Shared subscriptions missing")
                    samplePlayer.active = false
                    if (Services.audioUsers !== 1 || otherPlayer.levels.length !== 48)
                        throw Error("Closing one output stopped the spectrum")
                    otherPlayer.active = false
                    if (Services.audioUsers !== 0) throw Error("Leaked spectrum consumer")
                    spaces.activate(3)
                }
                if (tick === 36 && spaces.current !== 3) throw Error("Workspace activation failed")
                if (tick === 22) { first.tab = 1; first.expanded = true }
                if (tick === 36) {
                    if (!intermediate || first.height !== 332 || first.width !== 640
                            || second.height !== 8 || backup.height !== 236
                            ) throw Error("Expansion failed")
                    second.reducedMotion = true
                    second.expanded = true
                    pointer.mouseMove(second, 200, 200)
                    first.tab = 2
                }
                if (tick === 40) {
                    if (second.width !== 400 || second.tab !== 0) throw Error("Independent state failed")
                    first.tab = 0
                    first.expanded = false
                    backup.expanded = false
                }
                if (tick === 54) {
                    if (first.height !== 8 || backup.height !== 38 || second.height !== 472)
                        throw Error("Collapse failed")
                    console.log("Smoke passed")
                    Qt.quit()
                }
            }
        }
    }
    Window {
        visible: true
        width: 480
        height: 540
        Dashboard { id: second; workspaces: spaces; weatherEnabled: false; anchors.horizontalCenter: parent.horizontalCenter }
    }
    Window {
        visible: true
        width: 900
        height: 540
        Island { id: backup; anchors.horizontalCenter: parent.horizontalCenter }
    }
}
