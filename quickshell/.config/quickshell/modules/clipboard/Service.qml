pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell
import QtCore

Singleton {
    id: root
    property bool panelVisible: false
    property var textEntries
    property var imageEntries

    Process {
        id: cliphistProc
        command: ["cliphist", "list"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                let entries = this.text.split("\n").filter(l => l.length > 0);
                root.splitEntries(entries);
            }
        }
    }

    function splitEntries(entries) {
        const isImage = entry => /^\[\[\s*binary data/.test(entry.trim());

        const textEntries = [];
        const imageEntries = [];

        entries.forEach(e => {
            if (isImage(e)) {
                imageEntries.push(e);
            } else {
                let tabIdx = e.indexOf("\t");
                let txt = {
                    id: e.split(0, tabIdx),
                    text: e.split(tabIdx + 1)
                };

                textEntries.push(txt);
            }
        });

        root.textEntries = textEntries;
        root.imageEntries = imageEntries;
    }

    function isPanelVisible() {
        return panelVisible;
    }

    function toggle() {
        panelVisible = !panelVisible;
    }

    function hide() {
        panelVisible = false;
    }

    function getTextEntries() {
        return root.textEntries;
    }

    function getImageEntries() {
        return root.imageEntries;
    }

    Component.onCompleted: {
        cliphistProc.running = true;
    }
}
