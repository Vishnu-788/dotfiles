import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import "../../theme"

Scope {
    id: root

    property color danger: "#F38BA8"
    property int popupWidth: 420
    property int timeoutMs: 5000

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            if (!n.lastGeneration && !n.transient)
                NotificationHistory.add(n);
        }
    }

    PanelWindow {
        anchors {
            top: true
            right: true
        }
        margins {
            top: 10
            right: 10
        }
        implicitWidth: root.popupWidth
        implicitHeight: Math.max(1, column.implicitHeight)
        color: "transparent"
        visible: server.trackedNotifications.values.length > 0

        ColumnLayout {
            id: column
            width: parent.width
            spacing: 10

            Repeater {
                model: server.trackedNotifications

                Rectangle {
                    id: card
                    required property Notification modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                    readonly property string icon: {
                        const src = modelData.image || modelData.appIcon;
                        if (src === "")
                            return "";
                        if (src.startsWith("/"))
                            return "file://" + src;
                        return src.includes("://") ? src : Quickshell.iconPath(src, true);
                    }
                    property real life: 1

                    Layout.fillWidth: true
                    implicitHeight: inner.implicitHeight + 20
                    radius: 20
                    color: Colors.colBg
                    border.width: 1
                    border.color: critical ? root.danger : Colors.colBgDim

                    transform: Translate {
                        id: slide
                    }
                    NumberAnimation {
                        running: true
                        target: slide
                        property: "x"
                        from: 40
                        to: 0
                        duration: 220
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation on life {
                        from: 1
                        to: 0
                        duration: root.timeoutMs
                        running: !card.critical
                        paused: running && hover.hovered
                        onFinished: card.modelData.expire()
                    }

                    HoverHandler {
                        id: hover
                    }
                    TapHandler {
                        onTapped: card.modelData.dismiss()
                    }

                    Rectangle {
                        id: inner
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            margins: 10
                        }
                        implicitHeight: row.implicitHeight + 24
                        radius: 12
                        color: hover.hovered ? Colors.colBgDim : "transparent"

                        RowLayout {
                            id: row
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: 12
                            }
                            spacing: 14

                            Rectangle {
                                Layout.alignment: Qt.AlignTop
                                implicitWidth: 44
                                implicitHeight: 44
                                radius: 12
                                color: Colors.colBgDim

                                Image {
                                    id: img
                                    anchors.centerIn: parent
                                    width: 28
                                    height: 28
                                    source: card.icon
                                    fillMode: Image.PreserveAspectFit
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: img.status !== Image.Ready
                                    text: "\uf0f3" // Nerd Font bell
                                    color: card.critical ? root.danger : Colors.colFg
                                    font {
                                        family: FontFamily.jetBrains
                                        pixelSize: 20
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    Layout.fillWidth: true
                                    text: card.modelData.summary
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: Colors.colFg
                                    font {
                                        family: FontFamily.jetBrains
                                        pixelSize: FontFamily.pixelSize + 3
                                    }
                                }
                                Text {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: card.modelData.body
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                    color: Colors.colFgDim
                                    font {
                                        family: FontFamily.jetBrains
                                        pixelSize: FontFamily.pixelSize
                                    }
                                }

                                Flow {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Rectangle {
                                        implicitWidth: badge.implicitWidth + 12
                                        implicitHeight: badge.implicitHeight + 4
                                        radius: 5
                                        color: card.critical ? root.danger : Colors.accentFill
                                        Text {
                                            id: badge
                                            anchors.centerIn: parent
                                            text: card.modelData.appName || "system"
                                            textFormat: Text.PlainText
                                            color: Colors.colBg
                                            font {
                                                family: FontFamily.jetBrains
                                                pixelSize: FontFamily.pixelSize - 2
                                            }
                                        }
                                    }

                                    Repeater {
                                        model: card.modelData.actions
                                        Rectangle {
                                            id: button
                                            required property NotificationAction modelData
                                            implicitWidth: label.implicitWidth + 16
                                            implicitHeight: label.implicitHeight + 4
                                            radius: 5
                                            color: "transparent"
                                            border.color: Colors.colFgDim
                                            Text {
                                                id: label
                                                anchors.centerIn: parent
                                                text: button.modelData.text
                                                textFormat: Text.PlainText
                                                color: Colors.colFg
                                                font {
                                                    family: FontFamily.jetBrains
                                                    pixelSize: FontFamily.pixelSize - 2
                                                }
                                            }
                                            TapHandler {
                                                gesturePolicy: TapHandler.ReleaseWithinBounds
                                                onTapped: button.modelData.invoke()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: !card.critical
                        anchors {
                            left: parent.left
                            bottom: parent.bottom
                            leftMargin: 20
                            bottomMargin: 4
                        }
                        width: (parent.width - 40) * card.life
                        height: 2
                        radius: 1
                        color: Colors.accentFill
                    }
                }
            }
        }
    }
}
