import Quickshell
import QtQuick
import Quickshell.Wayland
import Quickshell.Io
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
    readonly property int panelW: 540
    readonly property int panelH: 408 + Math.min(textList.length, maxVisible) * itemH

    readonly property var textList: Service.getTextList()
    readonly property var imagesList: Service.getImageList()

    MouseArea {
        anchors.fill: parent
        enabled: Service.isPanelVisible()
        onClicked: Service.hide()
    }

    Rectangle {
        id: panel
        width: root.panelW
        height: root.panelH
    }
}
