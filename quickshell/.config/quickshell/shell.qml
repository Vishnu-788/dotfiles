import Quickshell
import QtQuick
import "modules/wifi"
import "modules/power-panel"
import "modules/app-launcher"
import "modules/screenshot"
import "modules/clipboard"
import "modules/notification"

ShellRoot {
    WifiPanel {}
    PowerPanel {}
    AppLauncher {}
    ScreenShot {}
    Clipboard {}
    Notifications {}
    Battery {}
}
