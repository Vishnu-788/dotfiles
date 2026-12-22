import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

PanelWindow {
    id: panel
    visible: false
    implicitWidth: 440
    implicitHeight: headerHeight + itemHeight * actions.length + bottomPadding
    color: "transparent"

    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    IpcHandler {
        target: "power-panel"

        function toggle(): void {
            panel.toggle();
        }
    }

    PowerService {
        id: service
    }

    property int currentIndex: 0
    property int itemHeight: 60
    readonly property int headerHeight: 72
    readonly property int bottomPadding: 16
    readonly property string fontFamily: "JetBrainsMono Nerd Font"

    property var actions: [
        {
            label: "Power Off",
            hint: "Shut down the system",
            icon: "\u{F0425}",
            run: () => service.poweroff()
        },
        {
            label: "Reboot",
            hint: "Restart the system",
            icon: "\u{F0709}",
            run: () => service.reboot()
        },
        {
            label: "Sleep",
            hint: "Suspend to RAM",
            icon: "\u{F04B2}",
            run: () => service.sleep()
        },
        {
            label: "Hibernate",
            hint: "Suspend to disk",
            icon: "\u{F040A}",
            run: () => service.hibernate()
        },
    ]

    function toggle(): void {
        panel.visible = !panel.visible;
    }
    function open(): void {
        panel.visible = true;
    }
    function close(): void {
        panel.visible = false;
    }

    onVisibleChanged: {
        if (visible) {
            currentIndex = 0;
            listArea.forceActiveFocus();
        }
    }

    function activateCurrent() {
        actions[currentIndex].run();
        panel.close();
    }

    Rectangle {
        id: listArea
        anchors.fill: parent
        color: "#11141C"
        radius: 20
        border.width: 1
        border.color: "#05060A"
        focus: true

        Keys.onEscapePressed: panel.close()
        Keys.onReturnPressed: panel.activateCurrent()
        Keys.onEnterPressed: panel.activateCurrent()
        Keys.onDownPressed: panel.currentIndex = (panel.currentIndex + 1) % panel.actions.length
        Keys.onUpPressed: panel.currentIndex = (panel.currentIndex - 1 + panel.actions.length) % panel.actions.length
        Keys.onTabPressed: panel.currentIndex = (panel.currentIndex + 1) % panel.actions.length
        Keys.onBacktabPressed: panel.currentIndex = (panel.currentIndex - 1 + panel.actions.length) % panel.actions.length

        // Header uses the same margins and icon width as the rows
        RowLayout {
            x: 25
            width: parent.width - 50
            height: panel.headerHeight
            spacing: 16

            Text {
                text: "\u{F0425}"
                font.family: "Symbols Nerd Font"
                font.pixelSize: 18
                color: "#ECEFF4"
                horizontalAlignment: Text.AlignHCenter
                Layout.preferredWidth: 26
            }

            Text {
                text: "Power menu"
                font.family: panel.fontFamily
                font.pixelSize: 16
                color: "#6B7089"
                Layout.fillWidth: true
            }

            Text {
                text: "esc"
                font.family: panel.fontFamily
                font.pixelSize: 11
                color: "#4C5168"
            }
        }

        // A plain Column stacks rows edge to edge
        Column {
            y: panel.headerHeight
            x: 1
            width: parent.width - 2

            Repeater {
                model: panel.actions

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: index === panel.currentIndex

                    width: parent.width
                    height: panel.itemHeight
                    color: selected ? "#1E2230" : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 24
                        anchors.rightMargin: 24
                        spacing: 16

                        Text {
                            text: row.modelData.icon
                            font.family: "Symbols Nerd Font"
                            font.pixelSize: 22
                            color: row.selected ? "#88C0D0" : "#6B7089"
                            horizontalAlignment: Text.AlignHCenter
                            Layout.preferredWidth: 26
                        }

                        ColumnLayout {
                            spacing: 3
                            Layout.fillWidth: true

                            Text {
                                text: row.modelData.label
                                font.family: panel.fontFamily
                                font.pixelSize: 15
                                color: row.selected ? "#ECEFF4" : "#A7ACC0"
                                Layout.fillWidth: true
                            }

                            Text {
                                text: row.modelData.hint
                                font.family: panel.fontFamily
                                font.pixelSize: 12
                                color: "#5C6178"
                                Layout.fillWidth: true
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: panel.currentIndex = row.index
                        onClicked: panel.activateCurrent()
                    }
                }
            }
        }
    }
}
