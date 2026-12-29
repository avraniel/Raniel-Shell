import QtQuick
import QtTest
import Quickshell
import "modules/frame"

ShellRoot {
    Window {
        visible: true
        width: 430; height: 420
        TestCase { id: pointer; when: false }
        CodexReview {
            id: panel
            property int replies: 0
            inbox: ({count:1,cards:[{token:"demo",negative:"cancel",thread:"test",environment:"Local",reason:"Check current directory",cwd:"/tmp",command:"pwd\n".repeat(80)}]})
            onDecide: (token, decision) => {
                if (token !== "demo" || decision !== "accept") throw Error("Wrong decision")
                replies++
            }
        }
        Timer {
            interval: 150; running: true; repeat: true
            property int step: 0
            onTriggered: {
                step++
                if (step === 1) panel.show()
                if (step === 2) {
                    const allow = pointer.findChild(panel, "approveOnce")
                    const negative = pointer.findChild(panel, "negativeDecision")
                    if (negative.label !== "Stop turn" || allow.mapToItem(panel, 0, allow.height).y > panel.height)
                        throw Error("Live CLI actions hidden")
                    pointer.mouseClick(allow, 10, 10)
                    if (panel.replies !== 1 || panel.opened) throw Error("Review click failed")
                    panel.show()
                    panel.inbox = {count:0,cards:[]}
                }
                if (step === 3) {
                    if (panel.opened || panel.replies !== 1) throw Error("Stale approval")
                    console.log("Review passed")
                    Qt.quit()
                }
            }
        }
    }
}
