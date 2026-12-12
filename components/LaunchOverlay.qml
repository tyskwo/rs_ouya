import QtQuick 2.12

// Shown the moment a game is launched, so the player knows the button press worked
// while the emulator starts up. It covers the screen with a dim layer, the game's box
// art and title, and a "Launching" label with pulsing dots.
Item {
    id: overlay

    property var ui
    property var game: null
    property bool shown: false

    anchors.fill: parent
    opacity: shown ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 160 } }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.94
    }

    Column {
        id: col
        anchors.centerIn: parent
        width: ui.sw * 0.6
        spacing: ui.sh * 0.03

        Item {
            width: parent.width
            height: art.status === Image.Ready ? ui.sh * 0.42 : 0
            Image {
                id: art
                anchors.horizontalCenter: parent.horizontalCenter
                height: parent.height
                width: parent.width
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                source: overlay.game && overlay.game.assets ? overlay.game.assets.boxFront : ""
                sourceSize.height: Math.round(ui.sh * 0.42)
                // eases in slightly so the screen feels like it moved toward you
                scale: overlay.shown ? 1 : 0.92
                Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: overlay.game ? overlay.game.title : ""
            color: ui.colors.systemLogoColor
            font.family: ui.fontBold
            font.pixelSize: ui.sh * 0.045
        }

        Item {
            width: parent.width
            height: label.height
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: ui.sw * 0.006
                Text {
                    id: label
                    text: "Launching"
                    color: ui.colors.systemLogoColor
                    opacity: 0.7
                    font.family: ui.fontRegular
                    font.pixelSize: ui.sh * 0.03
                }
                Repeater {
                    model: 3
                    delegate: Text {
                        text: "."
                        color: ui.colors.systemLogoColor
                        font.family: ui.fontRegular
                        font.pixelSize: ui.sh * 0.03
                        opacity: 0.2
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            running: overlay.visible
                            PauseAnimation { duration: index * 160 }
                            NumberAnimation { to: 0.9; duration: 240 }
                            NumberAnimation { to: 0.2; duration: 240 }
                            PauseAnimation { duration: (2 - index) * 160 }
                        }
                    }
                }
            }
        }
    }
}
