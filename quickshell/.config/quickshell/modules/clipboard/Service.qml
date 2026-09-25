pragma Singleton
import QtQuick
import QtCore

Singleton {
    id: root
    property bool panelVisible: false
    property var entries

    function isPanelVisible() {
        return panelVisible;
    }

    function toggle() {
        panelVisible = !panelVisible;
    }

    function getTextList() {
    }

    function getImageList() {
    }
}
