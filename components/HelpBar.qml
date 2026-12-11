import QtQuick 2.12

// The pill-shaped button legend shown at the bottom of the screen.
// entries: [{ icon: "south" | "east" | "west" | "north", label: "Select" }]
Rectangle {
    id: bar

    property var ui
    property var entries: []

    readonly property real textPx: ui.sh * ui.m.help * 0.7

    color: ui.colors.helpBackgroundColor
    radius: ui.sw * 0.0085
    width: row.width + ui.sw * 0.0235
    height: row.height + ui.sh * 0.03
    visible: entries.length > 0

    Row {
        id: row
        anchors.centerIn: parent
        spacing: bar.ui.sw * 0.014

        Repeater {
            model: bar.entries

            delegate: Row {
                spacing: bar.ui.sw * 0.0059

                TintedImage {
                    width: bar.textPx * 1.3
                    height: bar.textPx * 1.3
                    anchors.verticalCenter: parent.verticalCenter
                    source: Qt.resolvedUrl("../assets/images/help-button-" + modelData.icon + ".svg")
                    tint: bar.ui.colors.helpIconColor
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    color: bar.ui.colors.helpTextColor
                    font.family: bar.ui.fontRegular
                    font.pixelSize: bar.textPx
                }
            }
        }
    }
}
