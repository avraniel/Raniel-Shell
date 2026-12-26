import QtQuick
import QtTest
import Quickshell
import "modules/productivity"

ShellRoot {
    HubStore { id: model }
    Window {
        visible: true; width: 900; height: 660
        Item { id: previous; focus: true }
        Hub { id: first; anchors.rightMargin: 460; store: model }
        Hub { id: second; store: model }
        Item {
            width: 480; height: 500; visible: false
            Hub { id: narrow; store: model }
        }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 130; running: true; repeat: true
            property int tick: 0
            function check(value, label) { if (!value) throw Error(label) }
            onTriggered: {
                if (!model.ready) return
                tick++
                if (Quickshell.env("HUB_RESTART") === "1") {
                    check(model.records.notes[0]?.title === "alpha", "Missing note")
                    check(model.records.tasks[0]?.sent === "2020-01-01 10:00", "Missing reminder marker")
                    model.checkReminders(new Date())
                    console.log("Restart passed")
                    Qt.quit()
                    return
                }
                if (tick === 1) {
                    check(!model.pending && !model.records.notes.length, "Empty state")
                    check(second.anchors.rightMargin === 72, "Notification-edge inset")
                    check(narrow.anchors.rightMargin === 38, "Narrow output inset")
                    check(narrow.fullWidth <= 480 - 38 - narrow.leftClearance, "Narrow output width clamp")
                    check(second.x + second.width === second.parent.width - 72, "Collapsed hub geometry")
                    check(second.revealAmount === 0 && second.width > 0 && second.height > 0, "Invisible idle trigger must remain interactive")
                    check(!pointer.findChild(second, "hubSurface").visible && !pointer.findChild(second, "hubPeek").visible, "Idle hub must not paint a marker")
                    check(first.fullWidth <= first.parent.width - first.anchors.rightMargin - first.leftClearance, "Custom inset width clamp")
                    pointer.mouseMove(first, first.width - 4, 2)
                }
                if (tick === 7) {
                    check(first.opened && first.width >= 360, "Hover failed")
                    check(first.revealAmount >= 0.99 && pointer.findChild(first, "hubSurface").visible, "Hover reveals the panel surface")
                    pointer.mouseClick(pointer.findChild(first,"hubCreate"))
                    check(first.editing, "Create failed")
                    pointer.keyClick(Qt.Key_A); pointer.keyClick(Qt.Key_L); pointer.keyClick(Qt.Key_P)
                    pointer.keyClick(Qt.Key_H); pointer.keyClick(Qt.Key_A)
                }
                if (tick === 11) {
                    check(second.store.records.notes[0]?.title === "alpha", "Cross-screen autosave")
                    const edit = model.editor
                    check(edit.validDate("2028-02-29",false) && !edit.validDate("2027-02-29",false), "Date validation")
                    check(edit.validDate("2028-01-01 15:30",true), "Time validation")
                    check(!edit.markdown("<img src='http://invalid'>").includes("<img"), "External image")
                    edit.change({pinned:true})
                    pointer.keyClick(Qt.Key_Escape)
                }
                if (tick === 12) {
                    check(!first.opened && previous.activeFocus, "Escape focus")
                    check(model.records.notes[0].pinned, "Pin was lost")
                    model.convert(model.records.notes[0])
                    const t = model.records.tasks[0]
                    check(model.pending === 1 && t.title === "alpha", "Conversion")
                    model.put(true,Object.assign({},t,{completed:model.today}))
                    check(model.done === 1 && model.pending === 0, "Complete")
                    model.put(true,Object.assign({},t,{reminder:"2020-01-01 10:00"}))
                    check(model.pending === 1, "Restore")
                    model.prefs.reminders = false
                    model.checkReminders(new Date())
                    check(!model.records.tasks[0].sent, "Disabled reminder")
                    model.prefs.reminders = true
                    model.checkReminders(new Date()); model.checkReminders(new Date())
                    const note = model.blank(false)
                    model.put(false,note); model.put(false,note,true)
                    const task = model.blank(true)
                    model.put(true,task); model.put(true,task,true)
                    check(model.pending === 1 && model.records.notes.length === 1, "Delete")
                    model.prefs.hoverOpen = false
                    pointer.mouseMove(second,second.width-3,2)
                }
                if (tick === 16) {
                    check(!second.opened, "Click mode opened on hover")
                    check(second.revealAmount >= 0.99 && pointer.findChild(second, "hubPeek").visible, "Click mode hover reveals the label")
                    pointer.mouseClick(second,second.width-3,3)
                }
                if (tick === 20) {
                    check(second.opened && !model.failed, "Click activation or storage")
                    check(second.x + second.width === second.parent.width - 72, "Expanded hub geometry")
                    check(second.x >= second.leftClearance, "Rail clearance")
                    second.pinned = true
                    pointer.mouseMove(second.parent, 3, 500)
                    model.transfer("export", Quickshell.env("XDG_DATA_HOME") + "/test.json")
                }
                if (tick === 25) {
                    check(second.opened && !model.transferOp && !model.failed, "Pin or export")
                    model.put(false, model.blank(false))
                    model.transfer("import", Quickshell.env("XDG_DATA_HOME") + "/test.json")
                }
                if (tick === 28) {
                    check(!model.importing && model.records.notes.length === 1 && !model.failed, "Import")
                    console.log("Productivity passed")
                    Qt.quit()
                }
            }
        }
    }
}
