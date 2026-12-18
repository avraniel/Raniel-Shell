pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "modules/core"
import "modules/dashboard"
import "modules/frame"
import "modules/launcher"

ShellRoot {
    Workspaces { id: desktops; live: true }
    Events { id: feed; spaces: desktops; listen: false }
    Catalog { id: catalogModel; apps: [] }
    Window {
        visible: true
        width: 1440; height: 1080
        Rectangle { id: rail; width: 52; height: parent.height; color: Style.surface }
        Item {
            anchors.fill: parent; anchors.leftMargin: rail.width
            Dashboard {
                id: topPanel
                anchors.horizontalCenter: parent.horizontalCenter
                workspaces: desktops; weatherEnabled: false
            }
            Launcher { id: bottom; catalog: catalogModel }
        }
        QuickControls { id: leftPanel; railWidth: rail.width }
        Notifications { id: rightPanel; events: feed }
        property OverlayMask input: OverlayMask {
            id: regionsModel
            sidebar: rail
            topPanel: screenWindow.topItem
            bottomPanel: bottom
            rightPanel: screenWindow.rightItem
            leftPanel: screenWindow.leftItem
        }
        id: screenWindow
        readonly property Item topItem: topPanel
        readonly property Item rightItem: rightPanel
        readonly property Item leftItem: leftPanel
        property var frames: []
        property bool sampling: false
        FrameAnimation {
            running: screenWindow.sampling
            onTriggered: {
                if (frameTime > 0) screenWindow.frames.push(frameTime * 1000)
                const r = regionsModel.regions
                if (r[0].width !== rightPanel.width || r[1].height !== bottom.height ||
                    r[2].width !== leftPanel.width || r[3].height !== topPanel.height)
                    throw Error("Input geometry drift")
            }
        }
        function openAll(open: bool) {
            topPanel.expanded = open
            bottom.expanded = open
            leftPanel.expanded = open
            rightPanel.expanded = open
        }
        Timer {
            property int tick: 0
            interval: 65; repeat: true; running: true
            onTriggered: {
                tick++
                if (tick === 1) {
                    feed.accept({kind: "desktop", count: 4, current: 2})
                    feed.accept({kind: "watch", available: true})
                    feed.accept({kind: "notice", number: 1, title: "Test", app: "Preview"})
                    feed.accept({kind: "notice", number: 2, previous: 1, title: "Update", app: "Preview"})
                    if (feed.notices.length !== 1 || desktops.current !== 2) throw Error("Event dispatch failed")
                }
                if (tick <= 11) {
                    screenWindow.openAll(tick % 2 === 1)
                    if (Style.reduced && topPanel.progress !== (tick % 2))
                        throw Error("Reduced motion delayed transition")
                }
                if (tick === 20) {
                    if (topPanel.height !== 472 || bottom.height !== 484 || rightPanel.width !== 356
                        || leftPanel.width !== 322) throw Error("Expansion did not settle")
                    feed.accept({kind: "watch", available: false})
                    if (feed.notices.length) throw Error("Lost service retained notices")
                    screenWindow.sampling = true
                    screenWindow.openAll(false)
                }
                if (tick === 28) screenWindow.openAll(true)
                if (tick === 37) {
                    screenWindow.sampling = false
                    screenWindow.openAll(false)
                }
                if (tick === 46) {
                    if (topPanel.height !== Style.border || bottom.height !== Style.border ||
                        leftPanel.width !== 0 || rightPanel.width !== Style.border) throw Error("Close did not settle")
                    const f = screenWindow.frames.sort((a,b) => a-b)
                    console.log("Fusion passed", Style.motion, Style.theme, Style.reduced, "samples", f.length,
                                "median ms", f[Math.floor(f.length / 2)], "p95 ms", f[Math.floor(f.length * 0.95)])
                    Qt.quit()
                }
            }
        }
    }
}
