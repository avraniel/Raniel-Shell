import QtQuick
import Quickshell.Io

Item {
    id: events
    required property Workspaces spaces
    property bool listen: true
    property bool available: false
    property bool dnd: false
    property var notices: []
    signal previewRequested()
    function accept(event) {
        switch (event.kind) {
        case "desktop":
            spaces.live = true
            spaces.count = event.count
            spaces.current = event.current
            break
        case "fallback":
            spaces.live = false
            break
        case "watch":
            available = event.available
            if (!available) notices = []
            break
        case "notice":
            if (available) {
                const replacement = notices.some(n => n.number === event.number || n.number === event.previous)
                notices = [event, ...notices.filter(n => n.number !== event.number && n.number !== event.previous)].slice(0, 20)
                if (event.preview && !replacement && !dnd) previewRequested()
            }
        }
    }
    Process {
        running: events.listen
        command: ["python3", decodeURIComponent(Qt.resolvedUrl("plasma_events.py").toString().replace(/^file:\/\//, ""))]
        stdout: SplitParser { onRead: line => events.accept(JSON.parse(line)) }
        onExited: {
            events.accept({kind: "fallback"})
            events.accept({kind: "watch", available: false})
        }
    }
}
