import QtQuick 2.12
import QtMultimedia 5.9
import "scripts/theme.js" as T
import "scripts/demo.js" as Demo
import "components"

// Art Book Next - system view only, for Pegasus.
// A QML port of "Art Book Next (ES-DE Edition)" by Anthony Caccese.
// https://github.com/anthonycaccese/art-book-next-es-de
// Licensed under Creative Commons CC BY-NC-SA (attribution, non-commercial, share-alike).

FocusScope {
    id: root
    focus: true

    readonly property real sw: width
    readonly property real sh: height

    // ---- fonts
    FontLoader { id: fontLightLoader;   source: "assets/fonts/CascadiaMono-Light.ttf" }
    FontLoader { id: fontBoldLoader; source: "assets/fonts/CascadiaMono-SemiBold.ttf" }
    FontLoader { id: fontRegularLoader; source: "assets/fonts/CascadiaMono-Regular.ttf" }
    FontLoader { id: fontLogoLoader;    source: "assets/fonts/Asap_Expanded-Black.ttf" }
    readonly property string fontLight: fontLightLoader.name
    readonly property string fontBold: fontBoldLoader.name
    readonly property string fontRegular: fontRegularLoader.name
    readonly property string fontLogo: fontLogoLoader.name

    // ---- settings (saved in Pegasus' memory)
    function load(key, fallback) { return api.memory.has(key) ? api.memory.get(key) : fallback; }

    property string colorSchemeId: load("abn.color", "dark")
    property bool   helpOn:        load("abn.help", true)
    property string fontSizeId:    load("abn.font", "M")
    property bool   soundOn:       load("abn.sound", true)
    property real   dimLevel:      load("abn.dim", 0.5)     // 0 = off; how dark unfocused systems get
    property string variantId:     load("abn.variant", "metadata-cover")   // game list layout

    onColorSchemeIdChanged: api.memory.set("abn.color", colorSchemeId)
    onHelpOnChanged:        api.memory.set("abn.help", helpOn)
    onFontSizeIdChanged:    api.memory.set("abn.font", fontSizeId)
    onSoundOnChanged:       api.memory.set("abn.sound", soundOn)
    onDimLevelChanged:      api.memory.set("abn.dim", dimLevel)
    onVariantIdChanged:     api.memory.set("abn.variant", variantId)

    // Folder name under assets/ holding the system artwork strips.
    // Other sets from the full port (artwork, artwork-outline) work if you copy them in
    // and change this value (use "artwork-outline" for the outline set).
    readonly property string artworkSet: "artwork-screenshots"
    readonly property var artworkInfo: T.artworkSet(artworkSet)

    readonly property var colors: T.scheme(colorSchemeId)
    readonly property var m: T.metrics(fontSizeId)

    // ---- demo data
    // Fake platforms so the carousel can be previewed without any emulators or game files.
    // Used when "Demo Data" is on in the options, or automatically when Pegasus has no collections.
    ListModel {
        id: demoModel
        ListElement { name: "Nintendo Entertainment System"; shortName: "nes" }
        ListElement { name: "Super Nintendo"; shortName: "snes" }
        ListElement { name: "Nintendo 64"; shortName: "n64" }
        ListElement { name: "Game Boy"; shortName: "gb" }
        ListElement { name: "Game Boy Color"; shortName: "gbc" }
        ListElement { name: "Game Boy Advance"; shortName: "gba" }
        ListElement { name: "Nintendo DS"; shortName: "nds" }
        ListElement { name: "GameCube"; shortName: "gc" }
        ListElement { name: "Wii"; shortName: "wii" }
        ListElement { name: "Sega Genesis"; shortName: "genesis" }
        ListElement { name: "Sega Master System"; shortName: "mastersystem" }
        ListElement { name: "Sega Game Gear"; shortName: "gamegear" }
        ListElement { name: "Sega CD"; shortName: "segacd" }
        ListElement { name: "Sega Saturn"; shortName: "saturn" }
        ListElement { name: "Sega Dreamcast"; shortName: "dreamcast" }
        ListElement { name: "PlayStation"; shortName: "psx" }
        ListElement { name: "PlayStation 2"; shortName: "ps2" }
        ListElement { name: "PlayStation Portable"; shortName: "psp" }
        ListElement { name: "Atari 2600"; shortName: "atari2600" }
        ListElement { name: "Atari 7800"; shortName: "atari7800" }
        ListElement { name: "Atari Lynx"; shortName: "atarilynx" }
        ListElement { name: "Atari Jaguar"; shortName: "atarijaguar" }
        ListElement { name: "PC Engine"; shortName: "pcengine" }
        ListElement { name: "Neo Geo"; shortName: "neogeo" }
        ListElement { name: "Arcade"; shortName: "arcade" }
        ListElement { name: "Commodore Amiga"; shortName: "amiga" }
        ListElement { name: "Commodore 64"; shortName: "c64" }
        ListElement { name: "MSX"; shortName: "msx" }
        ListElement { name: "ZX Spectrum"; shortName: "zxspectrum" }
        ListElement { name: "3DO"; shortName: "3do" }
        ListElement { name: "WonderSwan"; shortName: "wonderswan" }
        ListElement { name: "Neo Geo Pocket"; shortName: "ngp" }
        ListElement { name: "Virtual Boy"; shortName: "virtualboy" }
        ListElement { name: "ColecoVision"; shortName: "colecovision" }
        ListElement { name: "Intellivision"; shortName: "intellivision" }
        ListElement { name: "MS-DOS"; shortName: "dos" }
        ListElement { name: "ScummVM"; shortName: "scummvm" }
        ListElement { name: "Sega SG-1000"; shortName: "sg-1000" }
        ListElement { name: "Sega 32X"; shortName: "sega32x" }
        ListElement { name: "Atari ST"; shortName: "atarist" }
        ListElement { name: "Amstrad CPC"; shortName: "amstradcpc" }
        ListElement { name: "Apple II"; shortName: "apple2" }
    }
    property bool demoOn: load("abn.demo", false)
    onDemoOnChanged: { api.memory.set("abn.demo", demoOn); collectionIndex = 0; }
    readonly property bool useDemo: demoOn || api.collections.count === 0
    readonly property var collections: useDemo ? demoModel : api.collections

    // Fake games for the game view, shared by every demo platform (see scripts/demo.js).
    // Used whenever the demo platforms above are in use.
    readonly property var demoGames: Demo.build(String(Qt.resolvedUrl("assets/demo/")))

    // ---- collection state
    property bool optionsOpen: false
    property int optionsRow: 0

    property int collectionIndex: {
        var i = load("abn.collection", 0);
        return Math.max(0, Math.min(i, collections.count - 1));
    }
    readonly property var collection: collections.count > 0 ? collections.get(collectionIndex) : null
    onCollectionIndexChanged: api.memory.set("abn.collection", collectionIndex)

    function systemKey(coll) { return coll ? T.systemKey(coll.shortName, coll.name) : ""; }
    function savedIndex(coll) { return load("abn.gi." + coll.shortName, 0); }
    function saveIndex(coll, i) { api.memory.set("abn.gi." + coll.shortName, i); }

    property double lastMoveMs: 0
    function moveCollection(delta, repeating) {
        var n = collections.count;
        if (n === 0) return;
        var now = Date.now();
        if (repeating && now - lastMoveMs < 150) return;
        lastMoveMs = now;
        collectionIndex = (collectionIndex + delta + n) % n;
        play(sndBrowse);
    }
    function randomCollection() {
        var n = collections.count;
        if (n > 1) collectionIndex = (collectionIndex + 1 + Math.floor(Math.random() * (n - 1))) % n;
        play(sndQuick);
    }

    // ---- sound
    SoundEffect { id: sndBrowse; source: "assets/sounds/systembrowse.wav" }
    SoundEffect { id: sndQuick;  source: "assets/sounds/quicksysselect.wav" }
    SoundEffect { id: sndSelect; source: "assets/sounds/select.wav" }
    SoundEffect { id: sndBack;   source: "assets/sounds/back.wav" }
    SoundEffect { id: sndScroll; source: "assets/sounds/scroll.wav" }
    function play(effect) { if (soundOn) effect.play(); }

    // ==================================================================
    //  GAME VIEW HOOK
    //  The user picked a system (Accept on the system view).
    //  Replace the placeholder below with your own game view, and set
    //  gameViewOpen back to false (and call closeGameView) on Cancel.
    // ==================================================================
    property bool gameViewOpen: false
    signal systemChosen(var coll, int index)

    function openGameView() {
        if (!collection) return;
        play(sndSelect);
        gameViewOpen = true;
        systemChosen(collection, collectionIndex);
    }
    function closeGameView() {
        gameViewOpen = false;
        play(sndBack);
    }

    // ==================================================================
    //  SYSTEM <-> GAME VIEW TRANSITION
    //  One progress value, t, drives both views: 0 = system view, 1 = game view.
    //  Opening the game view zooms the system view in while the game view grows
    //  into place; closing it plays the same thing backwards. Because it is a
    //  single value, pressing Back halfway through reverses smoothly.
    //  Tweak the three numbers below to change the feel.
    // ==================================================================
    readonly property int  zoomDuration: 450     // ms
    readonly property real systemZoom:   1.8     // how large the system view gets before it is covered
    readonly property real gameZoomFrom: 0.8     // size the game view starts from (and shrinks back to)

    property real t: gameViewOpen ? 1 : 0
    Behavior on t { NumberAnimation { duration: root.zoomDuration; easing.type: Easing.InOutCubic } }
    readonly property bool transitioning: t > 0 && t < 1

    Item {
        id: stage
        anchors.fill: parent
        clip: true                  // the zoomed system view would otherwise spill past the screen

        SystemView {
            id: systemView
            ui: root
            anchors.fill: parent
            current: root.collectionIndex
            transformOrigin: Item.Center
            scale: 1 + (root.systemZoom - 1) * root.t
            // Stays fully opaque underneath; the game view fades in over it, so the screen never dips dark.
            visible: root.t < 0.8
        }

        GamelistView {
            id: gameView
            ui: root
            anchors.fill: parent
            collection: root.collection
            active: root.gameViewOpen && !root.optionsOpen
            transformOrigin: Item.Center
            scale: root.gameZoomFrom + (1 - root.gameZoomFrom) * root.t
            opacity: Math.max(0, Math.min(1, (root.t - 0.25) / 0.5))
            visible: root.t > 0
            // Flatten into one image while fading, so overlapping parts do not show through each other.
            layer.enabled: root.transitioning
        }
    }

    StatusBar {
        ui: root
        anchors.fill: parent
        showClock: true
    }

    HelpBar {
        ui: root
        visible: root.helpOn && !root.optionsOpen
        entries: 
            root.gameViewOpen ?
                (gameView.alphabetOpen ?
                    [ { icon: "south", label: "Jump" }, { icon: "east", label: "Cancel" } ] :
                    [ { icon: "south", label: "Select" }, { icon: "west", label: "Random" }, { icon: "east", label: "Back" } ]) :
                [ { icon: "south", label: "Select" }, { icon: "west", label: "Random" }, { icon: "north", label: "Options" } ];
        x: (root.sw - width) / 2
        y: root.sh * 0.9375 - height
    }

    // ---- options
    OptionsPanel {
        ui: root
        visible: root.optionsOpen
        rows: root.optionRows
        selected: root.optionsRow
    }

    readonly property var dimLevels: [0, 0.7, 0.77, 0.85]
    readonly property var dimLabels: ["Off", "Low", "Medium", "High"]
    function dimIndex() {
        var best = 0;
        for (var i = 0; i < dimLevels.length; i++)
            if (Math.abs(dimLevels[i] - dimLevel) < Math.abs(dimLevels[best] - dimLevel)) best = i;
        return best;
    }

    readonly property var optionRows: [
        { label: "Color Scheme",       value: T.schemeLabels[colorSchemeId] },
        { label: "Unfocused Dimming",  value: dimLabels[dimIndex()] },
        { label: "Controls Footer",    value: helpOn ? "On" : "Off" },
        { label: "Font Size",          value: fontSizeId },
        { label: "Navigation Sounds",  value: soundOn ? "On" : "Off" },
        { label: "Demo Data",          value: demoOn ? "On" : (api.collections.count === 0 ? "On (no collections found)" : "Off") },
        { label: "Game List Layout",   value: T.variant(variantId).label }
    ]

    function cycleIds(ids, current, delta) {
        var i = ids.indexOf(current);
        if (i < 0) i = 0;
        return ids[(i + delta + ids.length) % ids.length];
    }
    function changeOption(row, delta) {
        switch (row) {
        case 0: colorSchemeId = cycleIds(T.schemeOrder, colorSchemeId, delta); break;
        case 1: dimLevel = dimLevels[(dimIndex() + delta + dimLevels.length) % dimLevels.length]; break;
        case 2: helpOn = !helpOn; break;
        case 3: fontSizeId = cycleIds(T.fontSizes, fontSizeId, delta); break;
        case 4: soundOn = !soundOn; break;
        case 5: demoOn = !demoOn; break;
        case 6: variantId = cycleIds(T.variants.map(function (v) { return v.id; }), variantId, delta); break;
        }
        play(sndScroll);
    }

    // ---- keys
    Keys.onPressed: {
        if (optionsOpen) { optionsKeys(event); return; }
        if (gameViewOpen) { gameViewKeys(event); return; }
        if (!event.isAutoRepeat && api.keys.isFilters(event)) {
            event.accepted = true;
            optionsOpen = true;
            optionsRow = 0;
            play(sndSelect);
        } 
        else if (event.key === Qt.Key_Left) { event.accepted = true; moveCollection(-1, event.isAutoRepeat); }
        else if (event.key === Qt.Key_Right) { event.accepted = true; moveCollection(1, event.isAutoRepeat); }
        else if (!event.isAutoRepeat && api.keys.isPrevPage(event)) { event.accepted = true; moveCollection(-1); }
        else if (!event.isAutoRepeat && api.keys.isNextPage(event)) { event.accepted = true; moveCollection(1); }
        else if (!event.isAutoRepeat && api.keys.isAccept(event)) { event.accepted = true; openGameView(); }
        else if (!event.isAutoRepeat && api.keys.isDetails(event)) { event.accepted = true; randomCollection(); }
    }

    function gameViewKeys(event) {
        if (gameView.alphabetOpen) { alphabetKeys(event); return; }
        if (event.key === Qt.Key_Left)      { event.accepted = true; if (gameView.openAlphabet()) play(sndSelect); }
        else if (event.key === Qt.Key_Up)   { event.accepted = true; gameView.move(-1); play(sndScroll); }
        else if (event.key === Qt.Key_Down) { event.accepted = true; gameView.move(1);  play(sndScroll); }
        else if (api.keys.isPageUp(event))   { event.accepted = true; gameView.jump(-10); play(sndScroll); }
        else if (api.keys.isPageDown(event)) { event.accepted = true; gameView.jump(10);  play(sndScroll); }
        else if (api.keys.isPrevPage(event)) { event.accepted = true; gameView.jumpLetter(-1); play(sndScroll); }
        else if (api.keys.isNextPage(event)) { event.accepted = true; gameView.jumpLetter(1);  play(sndScroll); }
        else if (!event.isAutoRepeat && api.keys.isCancel(event)) { event.accepted = true; closeGameView(); }
    }

    // While the alphabet strip is open it takes over the keys.
    function alphabetKeys(event) {
        if (event.key === Qt.Key_Up)        { event.accepted = true; gameView.alphabetMove(-1); play(sndScroll); }
        else if (event.key === Qt.Key_Down) { event.accepted = true; gameView.alphabetMove(1);  play(sndScroll); }
        else if (event.key === Qt.Key_Right || (!event.isAutoRepeat && api.keys.isAccept(event))) {
            event.accepted = true; gameView.closeAlphabet(true); play(sndSelect);     // keep the new position
        }
        else if (!event.isAutoRepeat && api.keys.isCancel(event)) {
            event.accepted = true; gameView.closeAlphabet(false); play(sndBack);      // back to where you were
        }
    }

    function optionsKeys(event) {
        var n = optionRows.length;
        if (event.key === Qt.Key_Up) { event.accepted = true; optionsRow = (optionsRow - 1 + n) % n; play(sndScroll); }
        else if (event.key === Qt.Key_Down) { event.accepted = true; optionsRow = (optionsRow + 1) % n; play(sndScroll); }
        else if (event.key === Qt.Key_Left) { event.accepted = true; changeOption(optionsRow, -1); }
        else if (event.key === Qt.Key_Right) { event.accepted = true; changeOption(optionsRow, 1); }
        else if (!event.isAutoRepeat && api.keys.isAccept(event)) { event.accepted = true; changeOption(optionsRow, 1); }
        else if (!event.isAutoRepeat && (api.keys.isCancel(event) || api.keys.isFilters(event))) {
            event.accepted = true;
            optionsOpen = false;
            play(sndBack);
        }
    }
}
