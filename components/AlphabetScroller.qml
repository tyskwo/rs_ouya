import QtQuick 2.12

// A vertical # / A-Z strip that slides in from the left edge of the screen.
// It only draws; the game view decides which letter is current and what happens on a jump.
Item {
    id: root

    property var ui
    property var letters: []              // e.g. ["#", "A", ... "Z"]
    property var available: ({})          // letter -> index of its first game; letters missing here have no games
    property string current: ""           // the highlighted letter

    // 0 = tucked away off-screen, 1 = fully in. Set by the game view, which animates it.
    property real reveal: 0
    property real stripW: ui.sw * 0.062

    readonly property real stripH: ui.sh * 0.75
    readonly property real corner: ui.sw * 0.008
    readonly property real pad: stripH * 0.02

    visible: reveal > 0

    Rectangle {
        id: strip
        // Drawn a little wider than it looks, so its left corners stay off-screen and only the right ones are rounded.
        width: root.stripW + root.corner
        height: root.stripH
        x: -(root.stripW + root.corner) + root.stripW * root.reveal
        y: (root.height - height) / 2
        radius: root.corner
        color: root.ui.colors.helpBackgroundColor
        border.width: 1
        border.color: root.ui.colors.gamelistListTextlistSelectedBackgroundColor

        Item {
            id: cells
            x: root.corner
            y: root.pad
            width: root.stripW
            height: root.stripH - 2 * root.pad

            Repeater {
                model: root.letters

                delegate: Item {
                    readonly property bool has: root.available.hasOwnProperty(modelData)
                    readonly property bool selected: modelData === root.current

                    width: cells.width
                    height: cells.height / root.letters.length
                    y: index * height

                    Rectangle {
                        visible: parent.selected
                        anchors.centerIn: parent
                        width: parent.width * 0.74
                        height: parent.height * 0.94
                        radius: width * 0.2
                        color: root.ui.colors.gamelistListTextlistSelectedBackgroundColor
                    }
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        font.family: root.ui.fontRegular
                        font.weight: parent.selected ? Font.DemiBold : Font.Light
                        font.pixelSize: parent.height * 0.7
                        color: parent.selected ? root.ui.colors.gamelistListTextlistSelectedColor
                                               : root.ui.colors.gamelistListMetadataColor
                        opacity: (parent.has || parent.selected) ? 1.0 : 0.3     // letters with no games are dimmed
                    }
                }
            }
        }
    }
}
