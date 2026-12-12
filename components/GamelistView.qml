import QtQuick 2.12
import QtMultimedia 5.9
import "../scripts/theme.js" as T

// The "gamelist" screen. Geometry follows the 16:9 layout of the ES-DE theme:
// x values are fractions of the screen width, y values of the screen height.
Item {
    id: view

    property var ui
    property var collection: null
    property bool active: false

    // Games come from the demo list when demo platforms are in use, otherwise from Pegasus.
    // Pegasus models have get(i); the demo list is a plain array.
    // In title order this is the Pegasus model (or demo array) as is. For other sort orders it is
    // a sorted JS array built from it (rebuilt when the sort, data source or system changes).
    property var games: null
    function rebuildGames() {
        var base = ui.useDemo ? ui.demoGames : (collection ? collection.games : null);
        if (!base) { games = null; return; }
        if (ui.sortId === "title") { games = base; return; }
        var n = base.count !== undefined ? base.count : base.length;
        var arr = [];
        for (var i = 0; i < n; i++) arr.push(base.get ? base.get(i) : base[i]);
        games = T.sortGames(arr, ui.sortId);
    }
    Connections {
        target: ui
        onUseDemoChanged: { view.restoring = true; view.rebuildGames(); Qt.callLater(view.restore); }
        // switching sort order: rebuild the list, then go back to the position saved for that order
        onSortIdChanged: { view.restoring = true; view.rebuildGames(); Qt.callLater(view.restore); }
    }
    function gameAt(i) { return games ? (games.get ? games.get(i) : games[i]) : null; }

    readonly property int count: list.count
    readonly property var game: (games && list.count > 0 && list.currentIndex >= 0)
                                ? gameAt(list.currentIndex) : null

    readonly property string variantId: ui.variantId
    readonly property bool basic: variantId === "basic"
    readonly property bool hasMeta: T.hasMetadata(variantId)
    readonly property bool coverOnly: variantId === "cover"
    readonly property bool shotMarquee: variantId === "screenshot-marquee"
    readonly property bool shotCover: variantId === "metadata-screenshot-cover"
    readonly property bool metaShotMarquee: variantId === "metadata-screenshot-marquee"
    readonly property bool boxartMeta: variantId === "metadata-cover"

    readonly property real sw: width
    readonly property real sh: height
    readonly property real panelW: basic ? 0 : sw * 0.37514654
    readonly property real rowH: sh * ui.m.list * ui.m.listSpacing

    // ---------------------------------------------------------------- state
    property bool restoring: false

    function restore() {
        restoring = true;
        var i = collection ? ui.savedIndex(collection) : 0;
        list.currentIndex = Math.max(0, Math.min(i, list.count - 1));
        list.positionViewAtIndex(list.currentIndex, ListView.Center);
        restoring = false;
    }
    onCollectionChanged: { alphabetOpen = false; restoring = true; rebuildGames(); Qt.callLater(restore); }
    Component.onCompleted: { rebuildGames(); restore(); }

    function move(delta) {
        if (list.count === 0) return;
        list.currentIndex = (list.currentIndex + delta + list.count) % list.count;
    }
    function jump(delta) {
        if (list.count === 0) return;
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + delta));
    }
    function jumpLetter(dir) {
        if (list.count === 0) return;
        if (ui.sortId !== "title") { jump(dir * 25); return; }    // letters mean nothing in other sort orders
        var i = list.currentIndex;
        var start = T.firstLetter(gameAt(i).title);
        for (var n = 0; n < list.count; n++) {
            i = (i + dir + list.count) % list.count;
            if (T.firstLetter(gameAt(i).title) !== start) {
                // when going backwards land on the first entry of that letter
                if (dir < 0) {
                    var letter = T.firstLetter(gameAt(i).title);
                    while (i > 0 && T.firstLetter(gameAt(i - 1).title) === letter) i--;
                }
                list.currentIndex = i;
                return;
            }
        }
    }

    // ------------------------------------------------------ alphabet scroller
    // A vertical # / A-Z strip that slides in from the left edge. Stepping through it jumps the
    // list straight to the first game of each letter. Confirming keeps the new position; cancelling
    // puts the list back where it was when the strip opened. Key handling lives in theme.qml.
    readonly property var alphabet: ["#", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
                                     "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
    property bool alphabetOpen: false
    property var letterStarts: ({})          // letter -> index of the first game starting with it
    property string alphabetLetter: ""
    property int alphabetOrigin: 0

    onActiveChanged: if (!active) alphabetOpen = false

    // 0 = strip hidden, 1 = fully in. The list slides over by the strip's width so no titles are covered.
    property real alphabetReveal: alphabetOpen ? 1 : 0
    Behavior on alphabetReveal { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    readonly property real alphabetStripW: sw * 0.062
    readonly property real alphabetShift: alphabetStripW * alphabetReveal

    // Jump to a random game (never the one already selected).
    function randomGame() {
        if (list.count < 2) return false;
        var i;
        do { i = Math.floor(Math.random() * list.count); } while (i === list.currentIndex);
        list.currentIndex = i;
        return true;
    }

    function openAlphabet() {
        if (list.count === 0 || ui.sortId !== "title") return false;    // the strip only makes sense in A-Z order
        var starts = {};
        for (var i = 0; i < list.count; i++) {
            var l = T.firstLetter(gameAt(i).title);
            if (!starts.hasOwnProperty(l)) starts[l] = i;
        }
        letterStarts = starts;
        alphabetOrigin = list.currentIndex;
        alphabetLetter = T.firstLetter(gameAt(list.currentIndex).title);
        alphabetOpen = true;
        return true;
    }
    function closeAlphabet(keepPosition) {
        if (!keepPosition) list.currentIndex = alphabetOrigin;
        alphabetOpen = false;
    }
    // Step to the next letter (dir = 1) or previous one (dir = -1) that has games, wrapping around.
    function alphabetMove(dir) {
        var i = alphabet.indexOf(alphabetLetter);
        for (var n = 0; n < alphabet.length; n++) {
            i = (i + dir + alphabet.length) % alphabet.length;
            if (letterStarts.hasOwnProperty(alphabet[i])) {
                alphabetLetter = alphabet[i];
                list.currentIndex = letterStarts[alphabetLetter];
                return;
            }
        }
    }

    // ----------------------------------------------------------- background
    Rectangle {
        anchors.fill: parent
        color: (basic || coverOnly) ? ui.colors.gamelistListTextlistBackgroundColor
                                    : ui.colors.gamelistListBackgroundColor
    }
    Rectangle {
        visible: !basic
        x: 0; y: 0
        width: panelW
        height: parent.height
        color: ui.colors.gamelistListTextlistBackgroundColor
    }

    // ---------------------------------------------------------- game artwork
    // art box: where the main image is drawn; fit or crop depending on layout
    readonly property rect artRect:
        boxartMeta      ? Qt.rect(sw * 0.68757327 - sw * 0.27754983, sh * 0.63541667 - sh * 0.5625, sw * 0.55509965, sh * 0.5625)
      : (metaShotMarquee || shotCover) ? Qt.rect(sw * 0.37514654, 0, sw * 0.62485346, sh * 0.63541667)
      : coverOnly       ? Qt.rect(sw * 0.37514654, 0, sw * 0.62485346, sh)
      : shotMarquee     ? Qt.rect(sw * 0.37514654, 0, sw * 0.62485346, sh)
      :                   Qt.rect(0, 0, 0, 0)

    readonly property bool wantsCover: boxartMeta || coverOnly
    readonly property string artSource: !game ? ""
        : wantsCover ? (game.assets.boxFront || game.assets.boxFull || "")
        : (game.assets.screenshot || game.assets.titlescreen || game.assets.background || "")

    Item {
        id: artBox
        visible: !basic
        x: artRect.x; y: artRect.y; width: artRect.width; height: artRect.height
        clip: true

        // boxart-only layout keeps the cover inside a smaller centered box
        Image {
            id: artImage
            readonly property bool fit: wantsCover
            x: coverOnly ? (artBox.width - width) / 2 : 0
            y: coverOnly ? (artBox.height - height) / 2 : 0
            width: coverOnly ? sw * 0.54279015 : artBox.width
            height: coverOnly ? sh * 0.86458333 : artBox.height
            source: artSource
            fillMode: fit ? Image.PreserveAspectFit : Image.PreserveAspectCrop
            verticalAlignment: boxartMeta ? Image.AlignBottom : Image.AlignVCenter
            asynchronous: true
            smooth: !(metaShotMarquee || shotCover || shotMarquee) // nearest-neighbour feel for screenshots
            visible: true
        }
    }

    // secondary artwork drawn on top (marquee or boxart)
    readonly property string overlaySource: !game ? ""
        : (metaShotMarquee || shotMarquee) ? (game.assets.marquee || game.assets.logo || "")
        : shotCover ? (game.assets.boxFront || game.assets.boxFull || "")
        : ""
    readonly property rect overlayRect:
        metaShotMarquee ? Qt.rect(sw * 0.89449004 - sw * 0.08792497, sh * 0.66666667 - sh * 0.125, sw * 0.17584994, sh * 0.125)
      : shotCover       ? Qt.rect(sw * 0.89449004 - sw * 0.08792497, sh * 0.66666667 - sh * 0.33333333, sw * 0.17584994, sh * 0.33333333)
      : shotMarquee     ? Qt.rect(sw * 0.68757327 - sw * 0.18171161, sh * 0.5 - sh * 0.3125, sw * 0.36342321, sh * 0.625)
      :                   Qt.rect(0, 0, 0, 0)

    Image {
        visible: overlaySource !== ""
        x: overlayRect.x; y: overlayRect.y
        width: overlayRect.width; height: overlayRect.height
        source: overlaySource
        fillMode: Image.PreserveAspectFit
        verticalAlignment: shotMarquee ? Image.AlignVCenter : Image.AlignBottom
        asynchronous: true
        mipmap: true
    }

    // ----------------------------------------------------------------- logo
    SystemLogo {
        ui: view.ui
        width: basic ? sw * 0.26963658 : sw * 0.26963658
        height: sh * 0.10416667
        x: (basic ? sw * 0.5 + view.alphabetShift / 2 : sw * 0.18757327 + view.alphabetShift) - width / 2
        y: sh * 0.13020833 - height / 2
        key: collection ? ui.systemKey(collection) : ""
        label: collection ? collection.name : ""
        tint: ui.colors.gamelistListLogoColor
    }

    // ----------------------------------------------------------------- list
    ListView {
        id: list
        x: sw * 0.04103165 + view.alphabetShift
        y: sh * 0.26041667
        width: basic ? sw * 0.91793669 - view.alphabetShift : sw * 0.26963658
        height: ui.helpOn ? sh * 0.57083333 : sh * 0.69791667
        clip: true
        model: view.games
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: height / 2 - rowH / 2
        preferredHighlightEnd: height / 2 + rowH / 2
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds
        interactive: false

        onCurrentIndexChanged: if (!view.restoring && view.collection) ui.saveIndex(view.collection, currentIndex)

        delegate: Item {
            width: list.width
            height: rowH
            readonly property bool selected: ListView.isCurrentItem
            readonly property bool favorite: ui.isFavorite(modelData)
            readonly property real badgeSize: height * 0.62

            Rectangle {
                anchors.fill: parent
                visible: selected
                color: ui.colors.gamelistListTextlistSelectedBackgroundColor
                radius: sw * 0.005
            }
            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: sw * 0.0094
                anchors.rightMargin: sw * 0.0094 + (favorite ? badgeSize + sw * 0.005 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.title
                elide: Text.ElideRight
                horizontalAlignment: basic ? Text.AlignHCenter : Text.AlignLeft
                color: selected ? ui.colors.gamelistListTextlistSelectedColor
                                : ui.colors.gamelistListTextlistUnselectedColor
                font.family: ui.fontRegular
                font.weight: selected ? Font.Bold : Font.Light
                font.pixelSize: sh * ui.m.list
            }
            // favorite marker at the right end of the row
            Image {
                visible: favorite
                anchors.right: parent.right
                anchors.rightMargin: sw * 0.0094
                anchors.verticalCenter: parent.verticalCenter
                width: badgeSize; height: badgeSize
                source: Qt.resolvedUrl("../assets/images/badge-favorite.svg")
                sourceSize.height: Math.round(height * 2)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                mipmap: true
            }
        }
    }

    Text {
        visible: collection && list.count === 0
        x: list.x; y: list.y
        width: list.width
        text: "No games"
        color: ui.colors.gamelistListTextlistUnselectedColor
        font.family: ui.fontRegular
        font.weight: Font.Bold
        font.pixelSize: sh * ui.m.list
        horizontalAlignment: basic ? Text.AlignHCenter : Text.AlignLeft
    }

    // ------------------------------------------------------------- metadata
    Item {
        id: metadata
        anchors.fill: parent
        visible: hasMeta && game !== null

        // favorite badge
        Image {
            visible: ui.isFavorite(game)
            x: sw * 0.41031653
            y: sh * 0.63541667 - height / 2
            width: sh * 0.075
            height: sh * 0.075
            source: Qt.resolvedUrl("../assets/images/badge-favorite.svg")
            sourceSize.height: Math.round(height * 2)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            mipmap: true
        }

        // description (auto-scrolls when it overflows)
        Item {
            id: descBox
            x: sw * 0.41617819
            y: sh * 0.69791667
            width: sw * 0.35169988
            height: sh * 0.25
            clip: true

            Text {
                id: descText
                width: parent.width
                y: 0
                text: game ? (game.description || game.summary || "") : ""
                wrapMode: Text.WordWrap
                lineHeight: ui.m.descSpacing
                color: ui.colors.gamelistListDescriptionColor
                font.family: ui.fontLight
                font.weight: Font.Light
                font.pixelSize: sh * ui.m.desc
            }

            NumberAnimation {
                id: descScroll
                target: descText
                property: "y"
                easing.type: Easing.Linear
            }
            Timer {
                id: descTimer
                interval: 6000
                onTriggered: {
                    var overflow = descText.contentHeight - descBox.height;
                    if (overflow > 0) {
                        descScroll.to = -overflow;
                        descScroll.duration = overflow * 45;
                        descScroll.start();
                    }
                }
            }
        }

        // icon + text rows, evenly spaced around the middle of the description box
        Repeater {
            model: [
                { icon: "icon-release-date", text: T.formatDate(game) },
                { icon: "icon-players",      text: T.formatPlayers(game) },
                { icon: "icon-playtime",     text: T.formatPlayTime(game ? game.playTime : 0) },
                { icon: "icon-last-played",  text: T.formatLastPlayed(game) },
                { icon: "icon-play-count",   text: T.formatPlayCount(game ? game.playCount : 0) }
            ]
            delegate: Item {
                readonly property real rowY: 0.82291667 + (index - 2) * 0.0535
                TintedImage {
                    x: sw * 0.82063306
                    y: sh * rowY - height / 2
                    width: sh * 0.042; height: sh * 0.042
                    source: Qt.resolvedUrl("../assets/images/" + modelData.icon + ".svg")
                    tint: ui.colors.gamelistListMetadataIconColor
                }
                Text {
                    x: sw * 0.86049238
                    y: sh * rowY - height / 2
                    width: sw * 0.12
                    text: modelData.text
                    elide: Text.ElideRight
                    color: ui.colors.gamelistListMetadataColor
                    font.family: ui.fontRegular
                    font.weight: Font.Bold
                    font.pixelSize: sh * ui.m.meta
                }
            }
        }
    }

    AlphabetScroller {
        ui: view.ui
        anchors.fill: parent
        z: 50
        reveal: view.alphabetReveal
        stripW: view.alphabetStripW
        letters: view.alphabet
        available: view.letterStarts
        current: view.alphabetLetter
    }

    // ------------------------------------------------- game change handling
    onGameChanged: {
        descScroll.stop();
        descText.y = 0;
        descTimer.restart();
    }
}
