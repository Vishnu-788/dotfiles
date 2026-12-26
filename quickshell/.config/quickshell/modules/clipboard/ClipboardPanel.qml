import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../theme"

Scope {
    id: root
    property bool open: false
    property var items: []
    // always shown first; not part of cliphist, so wiping never removes them
    readonly property var pinned: [
        { title: "LinkedIn", preview: "https://www.linkedin.com/in/vishnu-prasad-j-s-30a025442" },
        { title: "GitHub", preview: "https://github.com/Vishnu-788" },
        { title: "Portfolio", preview: "https://vishnu-prasad.netlify.app/" }
    ]
    readonly property var entries: pinned.concat(items.filter(i => !pinned.some(p => p.preview === i.preview)))

    IpcHandler {
        target: "clipboardHistory"
        function toggle(): void {
            root.open = !root.open;
        }
    }

    onOpenChanged: if (open) lister.running = true

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(l => l !== "").map(l => {
                const tab = l.indexOf("\t");
                const preview = l.slice(tab + 1);
                return {
                    id: l.slice(0, tab),
                    preview: preview,
                    image: /^\[\[ binary data .*(png|jpe?g|bmp|gif|webp)/.test(preview)
                };
            })
        }
    }

    // copy, wait for focus to return, then send the paste shortcut
    readonly property string pasteScript: `
        if [ -n "$2" ]; then
            printf '%s' "$2" | wl-copy
        else
            printf '%s\t' "$1" | cliphist decode | wl-copy
        fi
        sleep 0.2
        if hyprctl activewindow -j | grep -qiE '"class": *"[^"]*(kitty|alacritty|foot|ghostty|wezterm)'; then
            wtype -M ctrl -M shift -k v -m shift -m ctrl
        else
            wtype -M ctrl -k v -m ctrl
        fi`

    function copy(entry) {
        open = false;
        Quickshell.execDetached(["sh", "-c", pasteScript, "sh", entry.id || "", entry.title ? entry.preview : ""]);
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            id: win
            implicitWidth: 520
            implicitHeight: 500
            color: "transparent"
            focusable: true

            HyprlandFocusGrab {
                id: grab
                windows: [win]
                onCleared: root.open = false
            }
            Component.onCompleted: {
                grab.active = true;
                search.forceActiveFocus();
            }

            component Label: Text {
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Colors.colFg
                font.family: FontFamily.jetBrains
                font.pixelSize: FontFamily.pixelSize
            }

            Rectangle {
                anchors.fill: parent
                radius: 22
                color: Colors.colBg
                border.color: Colors.colBgDim

                Column {
                    id: header
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 16
                    }
                    spacing: 12

                    RowLayout {
                        width: parent.width
                        Label {
                            text: "Clipboard"
                            font.pixelSize: FontFamily.pixelSize + 5
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Label {
                            text: list.count + " items"
                            opacity: 0.5
                        }
                    }

                }

                ListView {
                    id: list
                    anchors {
                        top: header.bottom
                        topMargin: 12
                        bottom: search.top
                        left: parent.left
                        right: parent.right
                        leftMargin: 1
                        rightMargin: 1
                        bottomMargin: 8
                    }
                    clip: true
                    highlightMoveDuration: 0
                    highlightResizeDuration: 0
                    model: root.entries.filter(i => ((i.title || "") + " " + i.preview).toLowerCase().includes(search.text.toLowerCase()))

                    Label {
                        anchors.centerIn: parent
                        visible: list.count === 0
                        text: "Nothing here"
                        opacity: 0.4
                    }

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool selected: ListView.isCurrentItem
                        readonly property bool link: /^https?:\/\//.test(modelData.preview)
                        readonly property string thumb: Quickshell.env("XDG_RUNTIME_DIR") + "/clip-thumbs/" + modelData.id
                        width: ListView.view.width
                        height: 60
                        color: selected ? Colors.colBgDim : hover.hovered ? Qt.alpha(Colors.colBgDim, 0.5) : "transparent"

                        HoverHandler { id: hover }
                        TapHandler { onTapped: root.copy(row.modelData) }

                        Process {
                            running: row.modelData.image === true
                            command: ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\"; printf '%s\\t' \"$1\" | cliphist decode > \"$2\"",
                                "sh", row.modelData.id, row.thumb]
                            onExited: picture.source = "file://" + row.thumb
                        }

                        Image {
                            id: picture
                            visible: row.modelData.image === true
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            width: 36
                            height: 36
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.height: 72
                            cache: false
                        }
                        Rectangle {
                            visible: !picture.visible
                            x: 15
                            anchors.verticalCenter: parent.verticalCenter
                            width: 36
                            height: 36
                            radius: 10
                            color: row.selected ? Colors.accentFill : Colors.colBgDim
                            Label {
                                anchors.centerIn: parent
                                text: row.link ? "\uf0c1" : "\uf0f6"
                                color: row.selected ? Colors.colBg : Colors.colFg
                            }
                        }

                        Column {
                            x: 64
                            width: parent.width - x - 20
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6

                            Label {
                                width: parent.width
                                text: row.modelData.title || (row.modelData.image ? "Image" : row.modelData.preview)
                                font.pixelSize: FontFamily.pixelSize + 1
                                opacity: row.selected ? 1 : 0.65
                            }
                            Row {
                                spacing: 8
                                Rectangle {
                                    width: tag.implicitWidth + 10
                                    height: tag.implicitHeight + 2
                                    radius: 5
                                    color: Qt.alpha(Colors.colFg, 0.8)
                                    Label {
                                        id: tag
                                        anchors.centerIn: parent
                                        text: row.modelData.title ? "pinned" : row.modelData.image ? "image" : row.link ? "link" : "text"
                                        color: Colors.colBg
                                        font.pixelSize: FontFamily.pixelSize - 2
                                    }
                                }
                                Label {
                                    visible: !!(row.modelData.image || row.modelData.title)
                                    width: Math.min(implicitWidth, 300)
                                    text: row.modelData.preview.replace(/^\[\[ binary data | \]\]$/g, "")
                                    opacity: 0.4
                                }
                            }
                        }
                    }
                }

                TextField {
                    id: search
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: hints.top
                        leftMargin: 16
                        rightMargin: 16
                        bottomMargin: 10
                    }
                    implicitHeight: 40
                    leftPadding: 40
                    placeholderText: "Search"
                    placeholderTextColor: Qt.alpha(Colors.colFg, 0.3)
                    color: Colors.colFg
                    font.family: FontFamily.jetBrains
                    font.pixelSize: FontFamily.pixelSize + 1
                    background: Rectangle {
                        radius: 20
                        color: Colors.colBgDim
                        Label {
                            x: 15
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\uf002" // Nerd Font search
                            opacity: 0.6
                        }
                    }

                    function step(by) {
                        if (list.count > 0)
                            list.currentIndex = (list.currentIndex + by + list.count) % list.count;
                    }

                    onTextChanged: list.currentIndex = 0
                    Keys.onEscapePressed: root.open = false
                    Keys.onTabPressed: step(1)
                    Keys.onBacktabPressed: step(-1) // Shift+Tab
                    Keys.onDownPressed: step(1)
                    Keys.onUpPressed: step(-1)
                    onAccepted: if (list.currentItem) root.copy(list.currentItem.modelData)
                }

                Label {
                    id: hints
                    anchors {
                        bottom: parent.bottom
                        bottomMargin: 12
                        horizontalCenter: parent.horizontalCenter
                    }
                    text: "Tab / Shift+Tab to move   Enter to paste   Esc to close"
                    font.pixelSize: FontFamily.pixelSize - 2
                    opacity: 0.45
                }
            }
        }
    }
}
