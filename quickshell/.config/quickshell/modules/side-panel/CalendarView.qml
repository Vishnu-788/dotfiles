import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../theme"

ColumnLayout {
    id: root
    property date shown: new Date()
    spacing: 8

    function shift(by) {
        shown = new Date(shown.getFullYear(), shown.getMonth() + by, 1);
    }

    component Label: Text {
        color: Colors.colFg
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: FontFamily.jetBrains
        font.pixelSize: FontFamily.pixelSize
    }

    RowLayout {
        Label {
            text: "‹"
            font.pixelSize: 22
            Layout.preferredWidth: 32
            TapHandler { onTapped: root.shift(-1) }
        }
        Label {
            text: Qt.formatDate(root.shown, "MMMM yyyy")
            Layout.fillWidth: true
        }
        Label {
            text: "›"
            font.pixelSize: 22
            Layout.preferredWidth: 32
            TapHandler { onTapped: root.shift(1) }
        }
    }

    DayOfWeekRow {
        locale: grid.locale
        Layout.fillWidth: true
        delegate: Label {
            required property var model
            text: model.shortName
            opacity: 0.6
        }
    }

    MonthGrid {
        id: grid
        month: root.shown.getMonth()
        year: root.shown.getFullYear()
        Layout.fillWidth: true
        Layout.preferredHeight: 190

        delegate: Rectangle {
            required property var model
            radius: 8
            color: model.today ? Colors.colBgDim : "transparent"
            Label {
                anchors.centerIn: parent
                text: parent.model.day
                opacity: parent.model.month === grid.month ? 1 : 0.3
            }
        }
    }
}
