import QtQuick 2.12

// The pill-shaped button legend shown at the bottom of the screen.
// entries: [{ icon: "south" | "east" | "west" | "north", label: "Select" }]
Rectangle {
    id: bar

    property var ui

    readonly property var defaultEntries: [
        { icon: "south", label: "Select" },
        { icon: "west", label: "Random" },
        { icon: "north", label: "Options" }
    ]
    readonly property var gameViewEntries: [
        { icon: "south", label: "Select" },
        { icon: "west", label: "Favorite" },
        { icon: "north", label: "Random" },
        { icon: "east", label: "Home" }
    ]
    readonly property var alphabetViewEntries: [
        { icon: "south", label: "Jump" },
        { icon: "east", label: "Cancel" }
    ]

    property var entries: defaultEntries
    // Set by the theme: true while the alphabet fast-scroll strip is open in the game view.
    property bool alphabetOpen: false

    readonly property real textPx: ui.sh * ui.m.help * 0.7

    color: ui.colors.helpBackgroundColor
    radius: ui.sw * 0.0085
    width: /*row.width +*/ ui.sw * 0.0235 + ui.sw * 0.3
    height: row.height + ui.sh * 0.03
    visible: entries.length > 0

    states: [
        // Listed first: the first state whose "when" is true wins.
        State {
            name: "alphabet"
            when: bar.ui.gameViewOpen && bar.alphabetOpen
            PropertyChanges {
                target: bar
                x: (ui.sw * 0.37514654 / 2) - width / 2
            }
        },
        State {
            name: "gameView"
            when: bar.ui.gameViewOpen
            PropertyChanges {
                target: bar
                x: (ui.sw * 0.37514654 / 2) - width / 2
            }
        }
    ]

    // Default when not in "gameView" state
    x: (ui.sw - width) / 2

    transitions: [
    // Opening / closing the alphabet list only swaps the labels, so it gets a quick version.
    Transition {
        from: "gameView"
        to: "alphabet"
        reversible: false
        SequentialAnimation {
            ParallelAnimation {
                NumberAnimation { target: bar; property: "y"; to: ui.sh + height + 100; duration: 150; easing.type: Easing.InQuad }
                NumberAnimation { target: bar; property: "opacity"; to: 0.0; duration: 60; easing.type: Easing.InQuad }
            }
            ScriptAction { script: bar.entries = bar.alphabetOpen ? bar.alphabetViewEntries : bar.gameViewEntries }
            PauseAnimation { duration: 20 }
            PropertyAction { target: bar; property: "x" }
            ParallelAnimation {
                NumberAnimation { target: bar; property: "y"; to: ui.sh * 0.96 - height; duration: 60; easing.type: Easing.OutQuad }
                NumberAnimation { target: bar; property: "opacity"; to: 1.0; duration: 150; easing.type: Easing.InQuad }
            }
        }
    },
    Transition {
        from: "alphabet"
        to: "gameView"
        reversible: false
        SequentialAnimation {
            ParallelAnimation {
                NumberAnimation { target: bar; property: "y"; to: ui.sh + height + 100; duration: 150; easing.type: Easing.InQuad }
                NumberAnimation { target: bar; property: "opacity"; to: 0.0; duration: 60; easing.type: Easing.InQuad }
            }
            ScriptAction { script: bar.entries = bar.alphabetOpen ? bar.alphabetViewEntries : bar.gameViewEntries }
            PauseAnimation { duration: 20 }
            PropertyAction { target: bar; property: "x" }
            ParallelAnimation {
                NumberAnimation { target: bar; property: "y"; to: ui.sh * 0.96 - height; duration: 60; easing.type: Easing.OutQuad }
                NumberAnimation { target: bar; property: "opacity"; to: 1.0; duration: 150; easing.type: Easing.InQuad }
            }
        }
    },
    // Everything else (home <-> game view, etc.) keeps the original slow transition.
    Transition {
        from: "*"
        to: "*"
        SequentialAnimation {
            // 1. Drop down and fade out simultaneously
            ParallelAnimation {
                NumberAnimation {
                    target: bar
                    property: "y"
                    to: ui.sh + height + 100
                    duration: 200
                    easing.type: Easing.InQuad
                }
                NumberAnimation {
                    target: bar
                    property: "opacity"
                    to: 0.0
                    duration: 250
                    easing.type: Easing.InQuad
                }
            }

            // 2. Swap entries explicitly in both directions while off-screen
            ScriptAction {
                script: {
                    bar.entries = bar.ui.gameViewOpen
                        ? (bar.alphabetOpen ? bar.alphabetViewEntries : bar.gameViewEntries)
                        : bar.defaultEntries
                }
            }

            // 3. Give Repeater & TintedImage 1 frame to rebuild & recalculate bar.width
            PauseAnimation {
                duration: 20
            }

            // 4. Snap X using the newly calculated width
            PropertyAction {
                target: bar
                property: "x"
            }

            // 3. Slide back up and fade in simultaneously
            ParallelAnimation {
                NumberAnimation {
                    target: bar
                    property: "y"
                    to: ui.sh * 0.96 - height
                    duration: 500
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    target: bar
                    property: "opacity"
                    to: 1.0
                    duration: 1000
                    easing.type: Easing.InOutBack
                }
            }
        }
    }
    ]

    Row {
        id: row
        anchors.centerIn: parent
        // Shrink to fit if the entries are wider than the bar (e.g. four entries, or a large font).
        scale: Math.min(1, (bar.width - bar.ui.sw * 0.02) / implicitWidth)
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
                    font.weight: Font.Light
                    font.pixelSize: bar.textPx
                }
            }
        }
    }
}
