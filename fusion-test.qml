pragma ComponentBehavior: Bound
import QtQuick
import QtTest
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
        TestCase { id: pointer; when: false }
        Notifications { id: rightPanel; events: feed; previewMs: 480 }
        Item { id: hubRegion; x: screenWindow.width - width; width: 96; height: 6; property int radius: 3 }
        property OverlayMask input: OverlayMask {
            id: regionsModel
            sidebar: rail
            hubPanel: hubRegion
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
                    r[2].width !== leftPanel.width || r[3].height !== topPanel.height ||
                    r[5].x !== hubRegion.x || r[5].width !== hubRegion.width || r[5].height !== hubRegion.height)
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
                    feed.accept({kind: "watch", available: true})
                    feed.accept({kind: "notice", number: 10, title: "Silent", app: "Test", preview: false})
                    if (rightPanel.expanded) throw Error("Silent notice triggered preview")
                    feed.accept({kind: "notice", number: 11, title: "New", app: "Test", preview: true})
                    if (!rightPanel.expanded || rightPanel.displayed.length !== 1 || rightPanel.displayed[0].number !== 11) throw Error("Automatic preview missing")
                }
                if (tick === 56) {
                    if (rightPanel.expanded) throw Error("Preview did not close")
                    feed.accept({kind: "notice", number: 11, title: "Replacement", app: "Test", preview: true})
                    if (rightPanel.expanded) throw Error("Replacement reopened preview")
                    feed.accept({kind: "notice", number: 12, title: "Next", app: "Test", preview: true})
                }
                if (tick === 62) pointer.mouseMove(rightPanel, 100, 100)
                if (tick === 67) {
                    if (!rightPanel.expanded || rightPanel.displayed.length !== 3) throw Error("Hover did not show history")
                    pointer.mouseMove(rightPanel.parent, 500, 530)
                }
                if (tick === 74) {
                    if (rightPanel.expanded) throw Error("Preview stayed open after leave")
                    const f = screenWindow.frames.sort((a,b) => a-b)
                    console.log("Fusion passed", Style.motion, Style.theme, Style.reduced, "samples", f.length,
                                "median ms", f[Math.floor(f.length / 2)], "p95 ms", f[Math.floor(f.length * 0.95)])
                    Qt.quit()
                }
            }
        }
    }
}
