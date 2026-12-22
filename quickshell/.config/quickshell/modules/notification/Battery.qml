import QtQuick
import Quickshell
import Quickshell.Services.UPower

Scope {
    id: root
    readonly property UPowerDevice dev: UPower.displayDevice
    // Quickshell reports 0.0 - 1.0
    readonly property int percent: Math.round(dev.percentage * 100)
    property int warned: 101

    function check() {
        if (!dev.ready || !dev.isPresent)
            return;
        if (dev.state !== UPowerDeviceState.Discharging) {
            warned = 101;
            return;
        }
        const level = percent <= 10 ? 10 : percent <= 20 ? 20 : 101;
        if (level >= warned)
            return;   // warn once per threshold
        warned = level;
        Quickshell.execDetached(["notify-send", "-a", "Battery", "-u", level === 10 ? "critical" : "normal", "Battery low", percent + "% remaining"]);
    }

    Connections {
        target: root.dev
        function onPercentageChanged() {
            root.check();
        }
        function onStateChanged() {
            root.check();
        }
        function onReadyChanged() {
            root.check();
        }
    }
    Component.onCompleted: check()
}
