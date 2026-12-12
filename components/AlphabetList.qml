import QtQuick 2.15

FocusScope {
    id: root

    // Required inputs from your main view
    property var gamesModel: null          // e.g., currentCollection.games
    property int currentGameIndex: 0       // e.g., gameList.currentIndex
    property Item returnFocusTarget: null  // Your game ListView / GridView

    // Emitted whenever the user picks/scrolls to a new letter
    signal jumpToGameIndex(int index)

    readonly property var alphabet: [
        "#", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
        "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"
    ]

    // Maps each letter -> first index in gamesModel (-1 if none exist)
    property var letterIndexMap: ({})

    width: 56
    anchors.top: parent.top
    anchors.bottom: parent.bottom

    // Slide in from the left edge when focused
    x: activeFocus ? 0 : -width
    opacity: activeFocus ? 1.0 : 0.0

    Behavior on x {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
        NumberAnimation { duration: 150 }
    }

    // Rebuild letter -> gameIndex lookup whenever the collection changes
    function rebuildMap() {
        var map = {}
        for (var a = 0; a < alphabet.length; a++) {
            map[alphabet[a]] = -1
        }
        if (!gamesModel) {
            letterIndexMap = map
            return
        }

        for (var i = 0; i < gamesModel.count; i++) {
            var game = gamesModel.get(i)
            var title = (game.sortBy || game.title || "").trim().toUpperCase()
            if (title.length === 0) continue

            var firstChar = title.charAt(0)
            var key = (firstChar >= "A" && firstChar <= "Z") ? firstChar : "#"
            if (map[key] === -1) {
                map[key] = i
            }
        }
        letterIndexMap = map
    }

    // Sync highlighted letter to whichever game is currently selected
    function syncLetterToCurrentGame() {
        if (!gamesModel || gamesModel.count === 0 || currentGameIndex < 0) return
        var game = gamesModel.get(currentGameIndex)
        if (!game) return

        var title = (game.sortBy || game.title || "").trim().toUpperCase()
        var firstChar = title.charAt(0)
        var key = (firstChar >= "A" && firstChar <= "Z") ? firstChar : "#"
        var idx = alphabet.indexOf(key)
        if (idx !== -1 && letterList.currentIndex !== idx) {
            letterList.currentIndex = idx
        }
    }

    onGamesModelChanged: rebuildMap()
    onCurrentGameIndexChanged: if (!activeFocus) syncLetterToCurrentGame()
    onActiveFocusChanged: if (activeFocus) syncLetterToCurrentGame()

    // Background pill
    Rectangle {
        anchors.fill: parent
        anchors.margins: 8
        radius: 12
        color: "#E6141820"
        border.color: "#33FFFFFF"
        border.width: 1

        ListView {
            id: letterList
            anchors.fill: parent
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            clip: true
            focus: true
            model: root.alphabet
            highlightMoveDuration: 80
            preferredHighlightBegin: height * 0.4
            preferredHighlightEnd: height * 0.6
            highlightRangeMode: ListView.ApplyRange

            delegate: Item {
                width: letterList.width
                height: Math.max(24, letterList.height / 27)

                readonly property bool hasGames: root.letterIndexMap[modelData] !== undefined
                                                 && root.letterIndexMap[modelData] !== -1
                readonly property bool isSelected: ListView.isCurrentItem

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 10
                    height: parent.height - 2
                    radius: 6
                    color: isSelected ? "#FFFFFF" : "transparent"
                }

                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.pixelSize: 14
                    font.weight: isSelected ? Font.DemiBold : Font.Light
                    color: isSelected ? "#141820" : (hasGames ? "#FFFFFF" : "#44FFFFFF")
                }
            }

            onCurrentIndexChanged: {
                if (!root.activeFocus) return
                var letter = root.alphabet[currentIndex]
                var targetGameIdx = root.letterIndexMap[letter]
                if (targetGameIdx !== undefined && targetGameIdx !== -1) {
                    root.jumpToGameIndex(targetGameIdx)
                }
            }

            // Up/Down skips unavailable letters automatically
            Keys.onUpPressed: {
                for (var i = currentIndex - 1; i >= 0; i--) {
                    if (root.letterIndexMap[root.alphabet[i]] !== -1) {
                        currentIndex = i
                        return
                    }
                }
            }

            Keys.onDownPressed: {
                for (var i = currentIndex + 1; i < root.alphabet.length; i++) {
                    if (root.letterIndexMap[root.alphabet[i]] !== -1) {
                        currentIndex = i
                        return
                    }
                }
            }

            // Right D-pad or Back/Accept returns focus to the game list
            Keys.onRightPressed: closeBar()
            Keys.onPressed: {
                if (api.keys.isCancel(event) || api.keys.isAccept(event)) {
                    event.accepted = true
                    closeBar()
                }
            }

            function closeBar() {
                if (root.returnFocusTarget) {
                    root.returnFocusTarget.forceActiveFocus()
                }
            }
        }
    }
}
