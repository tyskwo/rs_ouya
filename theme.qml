import QtQuick 2.8
import QtMultimedia 5.9
import SortFilterProxyModel 0.2

import "Home"
import "Collections"
import "Menu"
import "Games"

FocusScope {
    id: root

    focus: true

    FontLoader { id: asapMedium; source: "./assets/fonts/Asap-Medium.ttf" }
    FontLoader { id: asapBold; source: "./assets/fonts/Asap-Bold.ttf" }
    FontLoader { id: cascadiaRegular; source: "./assets/fonts/CascadiaMono-Regular.ttf" }
    FontLoader { id: cascadiaLight; source: "./assets/fonts/CascadiaMono-Light.ttf" }
    FontLoader { id: cascadiaMedium; source: "./assets/fonts/CascadiaMono-Medium.ttf" }

    // [0] = HOME
    // [1] = COLLECTIONS
    // [2] = GAMES
    property int currentMenuIndex: api.memory.get("currentMenuIndex") || 0

    property var allCollections: {
        const collections = api.collections.toVarArray()

        return collections
    }

    property int currentCollectionIndex: api.memory.get("currentCollectionIndex") || 0
    property var currentCollection: allCollections[currentCollectionIndex]

    property variant dataMenu: [
        { name: "home" },
        { name: "collections" },
        { name: "games" }
    ]

    property variant dataManufacturers: {
        "sega":     { color: "#17569b" },
        "sony":     { color: "#1D1D1D" },
        "nintendo": { color: "#E11919" },
        "various":  { color: "#18A46E" }
    }

    function clearShortname(shortname) {
        return dataLaunchbox[shortname] ? dataLaunchbox[shortname] : shortname
    }

    property variant dataLaunchbox: {
        "nintendo entertainment system" :           "nes",
        "nintendo famicom disk system" :            "fds",
        "nintendo game boy" :                       "gb",
        "super nintendo entertainment system" :     "snes",
        "nintendo 64" :                             "n64",
        "nintendo game boy color" :                 "gbc",
        "nintendo game boy advance" :               "gba",
        "sega master system" :                      "mastersystem",
        "sega genesis" :                            "genesis",
        "sega mega drive" :                         "megadrive",
        "sega game gear" :                          "gamegear",
        "sega cd" :                                 "segacd",
        "sega 32x" :                                "sega32x",
        "sega saturn" :                             "saturn",
        "sega dreamcast" :                          "dreamcast",
        "sinclair zx spectrum" :                    "zxspectrum",
        "sony playstation" :                        "psx",
    }

    // Additional data to display manufacturers and release dates
    property variant dataConsoles: {
        "nes":              { manufacturer: "nintendo",             release: "1983",    color: "#272727", altColor: "#656565" },
        "fds":              { manufacturer: "nintendo",             release: "1986",    color: "#000000", altColor: "#252525" },
        "gb":               { manufacturer: "nintendo",             release: "1989",    color: "#031268", altColor: "#010D50" },
        "snes":             { manufacturer: "nintendo",             release: "1990",    color: "#84E8A7", altColor: "#65A57B" },
        "n64":              { manufacturer: "nintendo",             release: "1996",    color: "#45832D", altColor: "#356F20" },
        "gbc":              { manufacturer: "nintendo",             release: "1998",    color: "#997F03", altColor: "#725E00" },
        "gba":              { manufacturer: "nintendo",             release: "2001",    color: "#1E02B4", altColor: "#19077C" },
        "mastersystem":     { manufacturer: "sega",                 release: "1985",    color: "#A71010", altColor: "#790303" },
        "genesis":          { manufacturer: "sega",                 release: "1988",    color: "#230000", altColor: "#180000" },
        "megadrive":        { manufacturer: "sega",                 release: "1988",    color: "#230000", altColor: "#180000" },
        "gamegear":         { manufacturer: "sega",                 release: "1990",    color: "#0D1114", altColor: "#1F1F1F" },
        "segacd":           { manufacturer: "sega",                 release: "1991",    color: "#010314", altColor: "#02062B" },
        "sega32x":          { manufacturer: "sega",                 release: "1994",    color: "#000000", altColor: "#252525" },
        "saturn":           { manufacturer: "sega",                 release: "1994",    color: "#3B3A9C", altColor: "#292885" },
        "dreamcast":        { manufacturer: "sega",                 release: "1998",    color: "#FB7A33", altColor: "#C0571C" },
        "psx":              { manufacturer: "sony",                 release: "1994",    color: "#D9BE36", altColor: "#252525" },
        "arcade":           { manufacturer: null,                   release: null,      color: "#D00E2D", altColor: "#9B071E" },
        "all":              { manufacturer: null,                   release: null,      color: "#FFD019", altColor: "#FF9919" },
        "mame":             { manufacturer: null,                   release: null,      color: "#000000", altColor: "#252525" }
    }

    SortFilterProxyModel {
        id: allFavorites
        sourceModel: api.allGames
        filters: ValueFilter { roleName: "favorite"; value: true; }
    }

    // state: api.memory.get("currentPageState") || "home_lastPlayed"
    state: dataMenu[currentMenuIndex].name

    transitions: [
        Transition {
            from: "home"
            to: "collections"
            PropertyAnimation {
                target: home;
                property: "x";
                from: 0;
                to: -root.width;
                duration: 150
            }
            PropertyAnimation {
                target: collections;
                property: "x";
                from: root.width;
                to: 0;
                duration: 150
            }
        },
        Transition {
            from: "collections"
            to: "home"
            PropertyAnimation {
                target: home;
                property: "x";
                from: -root.width;
                to: 0;
                duration: 150
            }
            PropertyAnimation {
                target: collections;
                property: "x";
                from: 0;
                to: root.width;
                duration: 150
            }
        },
        Transition {
            from: "collections"
            to: "games"
            PropertyAnimation {
                target: collections;
                property: "x";
                from: 0;
                to: -root.width;
                duration: 150
            }
            PropertyAnimation {
                target: games;
                property: "x";
                from: root.width;
                to: 0;
                duration: 150
            }
        },
        Transition {
            from: "games"
            to: "collections"
            PropertyAnimation {
                target: collections;
                property: "x";
                from: -root.width;
                to: 0;
                duration: 150
            }
            PropertyAnimation {
                target: games;
                property: "x";
                from: 0;
                to: root.width;
                duration: 150
            }
        }
    ]


    Rectangle {
        id: rect_main
        width: parent.width
        height: parent.height
        color: "white"

    }

    Home {
        id: home
        width: root.width
        height: root.height * 0.9
        anchors.bottom: root.bottom
        focus: ( root.state === "home" )
        opacity: focus
        visible: opacity
    }

    Collections {
        id: collections
        width: root.width
        height: root.height
        focus: ( root.state === "collections" )
        opacity: focus
        visible: opacity
    }

    Games {
        id: games
        width: root.width
        height: root.height * 0.9
        anchors.bottom: root.bottom
        focus: ( root.state === "games" )
        opacity: focus
        visible: opacity
    }

    Menu {
        id: menu
        width: root.width
        height: root.height * 0.1
        anchors {
            top: root.top
        }
        focus: true
    }

    Keys.onPressed: {
        if (api.keys.isPrevPage(event)) {
            event.accepted = true;
            if (currentMenuIndex > 0)
                currentMenuIndex--
        }

        if (api.keys.isNextPage(event)) {
            event.accepted = true;
            if (currentMenuIndex < (dataMenu.length - 1))
                currentMenuIndex++
        }
    }

    // SoundEffect {
    //     id: sfxFlip
    //     source: "assets/sounds/flip_card.wav"
    //     volume: 0.5
    // }

}