import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../theme"

Scope {
    id: root
    property bool open: false

    function toggle() {
        open = !open;
    }

    IpcHandler {
        target: "sidePanel"
        function toggle(): void {
            root.toggle();
        }
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            id: win
            anchors {
                top: true
                bottom: true
                right: true
            }
            margins {
                top: 10
                bottom: 10
                right: 10
            }
            implicitWidth: 380
            exclusiveZone: 0 // overlay windows, but stay clear of the bar
            color: "transparent"
            focusable: true

            HyprlandFocusGrab {
                id: grab
                windows: [win]
                onCleared: root.open = false
            }
            Component.onCompleted: grab.active = true

            Rectangle {
                anchors.fill: parent
                radius: 20
                color: Colors.colBg
                border.color: Colors.colBgDim
                focus: true
                Keys.onEscapePressed: root.open = false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    HistoryList {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                    CalendarView {
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
