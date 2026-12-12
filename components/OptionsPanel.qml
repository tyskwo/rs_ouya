import QtQuick 2.12

// A small modal list of theme settings. Up/Down select a row, Left/Right
// change its value (handled by the root item, which owns the settings).
Item {
    id: panel

    property var ui
    property var rows: []          // [{ label: "...", value: "..." }]
    property int selected: 0

    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        color: "#aa000000"
    }

    Rectangle {
        id: card
        width: ui.sw * 0.5
        height: header.height + rowsCol.height + ui.sh * 0.12
        anchors.centerIn: parent
        color: ui.colors.helpBackgroundColor
        radius: ui.sw * 0.008
        border.color: ui.colors.gamelistListTextlistSelectedBackgroundColor
        border.width: 2

        Text {
            id: header
            x: ui.sw * 0.02
            y: ui.sh * 0.035
            text: "Theme Options"
            color: ui.colors.helpIconColor
            font.family: ui.fontLogo
            font.weight: Font.Bold
            font.pixelSize: ui.sh * 0.05
        }

        Column {
            id: rowsCol
            x: ui.sw * 0.01
            y: header.y + header.height + ui.sh * 0.03
            width: card.width - ui.sw * 0.02

            Repeater {
                model: panel.rows
                delegate: Rectangle {
                    width: rowsCol.width
                    height: ui.sh * 0.075
                    radius: ui.sw * 0.005
                    color: index === panel.selected ? ui.colors.gamelistListTextlistSelectedBackgroundColor : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: ui.sw * 0.012
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: index === panel.selected ? ui.colors.gamelistListTextlistSelectedColor : ui.colors.helpTextColor
                        font.family: ui.fontRegular
                        font.weight: index === panel.selected ? Font.Bold : Font.Light
                        font.pixelSize: ui.sh * 0.036
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: ui.sw * 0.012
                        anchors.verticalCenter: parent.verticalCenter
                        text: (index === panel.selected ? "◀  " : "") + modelData.value + (index === panel.selected ? "  ▶" : "")
                        color: index === panel.selected ? ui.colors.gamelistListTextlistSelectedColor : ui.colors.helpTextColor
                        font.family: ui.fontRegular
                        font.weight: index === panel.selected ? Font.Bold : Font.Light
                        font.pixelSize: ui.sh * 0.036
                    }
                }
            }
        }
    }
}
