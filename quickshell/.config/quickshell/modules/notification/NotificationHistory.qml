pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property var entries: adapter.entries

    function add(n) {
        adapter.entries = [{
            app: n.appName || "system",
            summary: n.summary,
            body: n.body,
            time: Date.now()
        }].concat(adapter.entries).slice(0, 100);
    }

    function clear() {
        adapter.entries = [];
    }

    FileView {
        id: file
        path: Quickshell.statePath("notifications.json")
        blockLoading: true
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property var entries: []
        }
    }

    // load saved history before the first add()
    Component.onCompleted: file.text()
}
