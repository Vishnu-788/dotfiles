import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import "../../theme"

Scope {
    id: root

    property string icon: ""
    property real value: 0      // 0.0 - 1.0
    property bool shown: false
    property bool ready: false
    readonly property PwNode sink: Pipewire.defaultAudioSink

    function show(newIcon, newValue) {
        icon = newIcon;
        value = newValue;
        shown = true;
        hideTimer.restart();
    }

    function showVolume() {
        if (!ready || !sink?.audio)
            return;
        const muted = sink.audio.muted;
        show(muted ? "\uf026" : "\uf028", muted ? 0 : sink.audio.volume);
    }

    // Required, or the sink's volume isn't tracked
    PwObjectTracker {
        objects: [root.sink]
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() {
            root.showVolume();
        }
        function onMutedChanged() {
            root.showVolume();
        }
    }

    // Stops the OSD from flashing on startup
    Timer {
        interval: 1000
        running: true
        onTriggered: root.ready = true
    }
    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    IpcHandler {
        target: "osd"
        function brightness(): void {
            reader.running = true;
        }
    }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: root.show("\uf185", parseInt(text.split(",")[3]) / 100)
        }
    }

    PanelWindow {
        visible: root.shown
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        anchors.bottom: true
        margins.bottom: 80
        implicitWidth: 320
        implicitHeight: 64
        color: "transparent"
        mask: Region {}      // clicks pass through

        Rectangle {
            anchors.fill: parent
            radius: 20
            color: Colors.colBg
            border.color: Colors.colBgDim

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 20
                    rightMargin: 20
                }
                spacing: 14

                Text {
                    Layout.preferredWidth: 24
                    text: root.icon
                    color: Colors.colFg
                    font {
                        family: FontFamily.jetBrains
                        pixelSize: 20
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 8
                    radius: 4
                    color: Colors.colBgDim

                    Rectangle {
                        width: parent.width * Math.min(root.value, 1)
                        height: parent.height
                        radius: 4
                        color: Colors.accentFill
                        Behavior on width {
                            NumberAnimation {
                                duration: 100
                            }
                        }
                    }
                }
                Text {
                    Layout.preferredWidth: 40
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.value * 100) + "%"
                    color: Colors.colFg
                    font {
                        family: FontFamily.jetBrains
                        pixelSize: FontFamily.pixelSize
                    }
                }
            }
        }
    }
}
