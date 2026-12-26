import QtQuick
import QtTest
import Quickshell
import "modules/frame"
ShellRoot {
    Workspaces { id: spaces }
    Window {
        visible: true
        width: 400; height: 480
        TestCase { id: pointer; when: false }
        RunningApps {
            id: apps; width: 38; height: 450
            onPreview: (entry, centerY) => pager.showApp(entry, centerY)
            onLeave: pager.leaveRail()
        }
        PagerPreview { id: pager; workspaces: spaces; railWidth: 42; instant: true }
        CodexStatus { id: badge; x: 350 }
        Timer {
            property int tick: 0
            interval: 800; repeat: true; running: true
            function countStreams(item, ready) {
                let n = item.windowId && (!ready || item.ready) ? 1 : 0
                for (const child of item.children) n += countStreams(child, ready)
                return n
            }
            onTriggered: {
                tick++
                if (tick === 1) {
                    const tile = apps.itemAtIndex(0)
                    console.log("app count", apps.count, "tile height", tile.height, "id matches", spaces.windows.some(w => w.id === tile.uuid))
                    pointer.mouseMove(tile, 17, 18)
                }
                console.log("tick",tick,"streams",countStreams(pager,false),"ready",countStreams(pager,true),"codex",!!badge.usage.primary)
                if (tick === 3) {
                    pointer.mouseMove(apps.parent,380,460)
                    pager.show(spaces.current,60)
                }
                if (tick === 5) pager.closeNow()
                if (tick === 6) Qt.quit()
            }
        }
    }
}
