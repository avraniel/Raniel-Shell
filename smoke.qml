import QtQuick
import QtTest
import Quickshell.Networking
import Quickshell
import "modules/dashboard"
import "modules/island"
import "modules/frame"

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
            property bool intermediate: false
            interval: 50
            running: true
            repeat: true
            onTriggered: {
                tick++
                if (tick === 1) pointer.mouseMove(quick.parent, 25, 370)
                if (tick === 12) {
                    if (quick.width !== 322) throw Error("Quick controls failed to expand")
                    pointer.mouseMove(quick, 50, 60)
                    pointer.mouseClick(quick, 50, 60)
                    pointer.mouseClick(quick, 80, 140)
                    pointer.mouseClick(quick, 220, 140)
                    pointer.mouseClick(quick, 260, 74)
                    pointer.mouseClick(quick, 60, 200)
                    if (!quick.dndActive) throw Error("DND toggle failed")
                    quick.applyStatus(JSON.stringify({sinks: [{name:"a", label:"Speakers"}, {name:"b", label:"Headphones"}], defaultSink:"a"}))
                    pointer.mouseClick(quick, 260, 200)
                    if (!quick.choosingOutput) throw Error("Output picker failed")
                    pointer.mouseClick(quick, 100, 30)
                    if (quick.choosingOutput) throw Error("Output picker did not close")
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
