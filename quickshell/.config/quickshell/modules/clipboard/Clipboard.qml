import Quickshell
import QtQuick
import Quickshell.Wayland
import Quickshell.Io
import QtQuick.Layouts
import "../../theme"

PanelWindow {
    id: root

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Service.isPanelVisible() ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    IpcHandler {
        target: "clipboard"
        function toggle() {
            Service.toggle();
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    mask: Region {
        item: Service.isPanelVisible() ? maskCover : null
    }

    Item {
        id: maskCover
        anchors.fill: parent
    }

    // Theme Colors
    readonly property string primaryFont: FontFamily.jetBrains
    readonly property color colFg: Colors.colFg
    readonly property color colFgDim: Colors.colFgDim
    readonly property color colBg: Colors.colBg
    readonly property color colBgDim: Colors.colBgDim
    readonly property color accentFill: Colors.accentFill
    readonly property int maxVisible: 5
    readonly property int itemH: 48
    readonly property int panelW: 800
    readonly property int imagePanelH: 200
    readonly property int panelH: 108 + Math.min(textList.length, maxVisible) * itemH

    readonly property var textList: Service.getTextEntries()
    readonly property var imagesList: Service.getImageEntries()

    MouseArea {
        anchors.fill: parent
        enabled: Service.isPanelVisible()
        onClicked: Service.hide()
    }

    // Main UI panel
    Rectangle {
        id: panel
        width: root.panelW
        height: root.panelH
        anchors.centerIn: parent

        Behavior on height {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutCubic
            }
        }

        clip: true

        color: root.colBg
        radius: 18

        border.width: 1

        opacity: Service.isPanelVisible() ? 1 : 0
        scale: Service.isPanelVisible() ? 1 : 0.92
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Rectangle {
            id: titleBar
            width: parent.width
            height: 45
            color: "transparent"
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 16
                    rightMargin: 16
                    topMargin: 16
                }
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: "Clipboard"
                    color: root.colFg
                    font {
                        family: root.primaryFont
                        pixelSize: 16
                        weight: Font.Medium
                    }
                }
            }
        }

        ListView {
            id: textsListView
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 8
            }
            height: Math.min(root.textList.length, root.maxVisible) * root.itemH
            model: root.textList
            clip: true
            interactive: false

            Text {
                anchors.centerIn: parent
                visible: root.textList.length === 0
                text: "No cliphist"
                color: Colors.colFg
                opacity: 0.28
                font {
                    pixelSize: 13
                    family: root.primaryFont
                }
            }

            delegate: Item {
                id: textRow
                width: textsListView.width
                height: root.itemH

                required property int index
                required property var modelData
                readonly property bool sel: modelData[0] === root.selectedId
            }
        }
    }
}
