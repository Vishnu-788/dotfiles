import Quickshell
import QtQuick
import "modules/wifi"
import "modules/power-panel"
import "modules/app-launcher"
import "modules/screenshot"
import "modules/clipboard"
import "modules/notification"
import "modules/side-panel"
import "modules/osd"

ShellRoot {
    WifiPanel {}
    PowerPanel {}
    AppLauncher {}
    ScreenShot {}
    ClipboardPanel {}
    Notifications {}
    Battery {}
    SidePanel {
        id: sidePanel
    }
    SleepReminder {}
    Osd {}
}
