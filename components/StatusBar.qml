import QtQuick 2.12

// Clock (top left) and battery indicator (top right).
Item {
    id: bar

    property var ui
    property bool showClock: true

    property date now: new Date()

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: bar.now = new Date()
    }

    // ---- clock
    Rectangle {
        visible: bar.showClock
        x: bar.ui.sw * 0.97655334 - width
        y: bar.ui.sh * 0.04791667
        width: clockText.width + bar.ui.sw * 0.01641
        height: clockText.height + bar.ui.sh * 0.03333
        color: bar.ui.colors.statusBackgroundColor
        radius: bar.ui.sw * 0.0085

        Text {
            id: clockText
            anchors.centerIn: parent
            text: Qt.formatTime(bar.now, "hh:mm")
            color: bar.ui.colors.statusColor
            font.family: bar.ui.fontLight
            font.pixelSize: bar.ui.sh * bar.ui.m.clock
        }
    }
}
