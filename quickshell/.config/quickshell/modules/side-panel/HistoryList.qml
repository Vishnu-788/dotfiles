import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../notification"

ColumnLayout {
    id: root
    spacing: 8

    component Label: Text {
        color: Colors.colFg
        textFormat: Text.PlainText
        font.family: FontFamily.jetBrains
        font.pixelSize: FontFamily.pixelSize
    }

    RowLayout {
        Label {
            text: "Notifications"
            Layout.fillWidth: true
        }
        Label {
            text: "Clear all"
            visible: list.count > 0
            TapHandler { onTapped: NotificationHistory.clear() }
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 8
        model: NotificationHistory.entries

        Label {
            anchors.centerIn: parent
            visible: list.count === 0
            text: "No notifications yet"
            opacity: 0.6
        }

        delegate: Rectangle {
            id: item
            required property var modelData
            width: ListView.view.width
            implicitHeight: content.implicitHeight + 16
            radius: 12
            color: Colors.colBgDim

            Column {
                id: content
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 8
                }
                spacing: 4

                Label {
                    width: parent.width
                    text: item.modelData.app + ", " + Qt.formatDateTime(new Date(item.modelData.time), "d MMM hh:mm")
                    opacity: 0.6
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    text: item.modelData.summary
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: item.modelData.body
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }
    }
}
