import QtQuick
import Quickshell

Scope {
    id: root
    property int hour: 22
    property int minute: 0

    PersistentProperties {
        id: state
        reloadableId: "sleepReminder"
        property string lastDay: ""
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        onDateChanged: root.check()
    }

    function check() {
        const now = clock.date;
        const late = (now.getHours() * 60 + now.getMinutes()) - (root.hour * 60 + root.minute);
        const today = now.toDateString();
        if (late < 0 || late > 15 || state.lastDay === today)
            return;
        state.lastDay = today;
        Quickshell.execDetached(["notify-send", "-a", "Sleep", "-u", "critical",
            "Time to sleep", "It's past " + Qt.formatTime(now, "hh:mm") + ". Wrap up and rest."]);
    }
}
