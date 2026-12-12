.pragma library

// Demo games for previewing the game view with no ROMs, emulators or metadata files.
// Every title is fictional, and the artwork in assets/demo/ is generated placeholder art.
// The objects mirror the fields of a Pegasus game, so game view code can read them the
// same way (game.title, game.assets.boxFront, game.releaseYear, ...).

// [title, genre, players, year, month, day, minutes played]
var rows = [
    ["1000 Lanterns",          "Puzzle",     1, 1994,  185],
    ["Alley Cat Racer",        "Racing",     2, 1993,   42],
    ["Brickwork Bandits",      "Platformer", 2, 1991,    0],
    ["Cosmic Cobbler",         "Adventure",  1, 1996,  640],
    ["Dusk Harbor",            "RPG",        1, 1997, 1830],
    ["Echo Valley",            "Adventure",  1, 1995,   96],
    ["Frostbyte Rally",        "Racing",     4, 1999,   18],
    ["Glitch Garden",          "Puzzle",     1, 1992,    0],
    ["Hollow Lantern",         "RPG",        1, 1998,  905],
    ["Iron Orchard",           "Strategy",   2, 1996,  260],
    ["Jade Circuit",           "Shooter",    1, 1994,  133],
    ["Kestrel Run",            "Platformer", 1, 1990,   77],
    ["Lunar Lemonade",         "Simulation", 1, 2001,   31],
    ["Moss and Magnet",        "Puzzle",     2, 1993,    0],
    ["Neon Tortoise",          "Racing",     2, 1995,  412],
    ["Orbit Orchard",          "Shooter",    2, 1989,   12],
    ["Pixel Pilgrim",          "Adventure",  1, 1997,  520],
    ["Quartz Quarry",          "Strategy",   1, 2000,    0],
    ["Rocket Rodeo",           "Sports",     4, 1996,  145],
    ["Saffron Samurai",        "Fighting",   2, 1998,  288],
    ["Tangle Tower",           "Puzzle",     1, 1992,   24],
    ["Umbra Express",          "Adventure",  1, 1999,  366],
    ["Velvet Vortex",          "Shooter",    2, 1994,   58],
    ["Willow Wrestlers",       "Fighting",   4, 1995,    9],
    ["Xenon Xylophone",        "Puzzle",     1, 2002,    0],
    ["Yonder Yard Sale",       "Simulation", 1, 2003,  211],
    ["Zephyr Zero",            "Platformer", 2, 1996,  734],
    ["Amber Abyss",            "RPG",        1, 1997,  455],
    ["Boomerang Bay",          "Sports",     2, 1993,   40],
    ["Copper Cavern",          "Platformer", 1, 1991,   66],
    ["Drift Dojo",             "Racing",     4, 1998,  190],
    ["Ember Engine",           "Strategy",   2, 1999,  310],
    ["Fable Foundry",          "RPG",        1, 1996, 1204],
    ["Gizmo Galaxy",           "Shooter",    1, 1990,   15],
    ["Harbor Heist",           "Adventure",  2, 2001,   88],
    ["Ivory Isles",            "Simulation", 1, 2004,   27],
    ["Juniper Jam",            "Sports",     4, 1994,    0],
    ["Knight Kettle",          "Platformer", 1, 1992,  172],
    ["Lagoon Legends",         "RPG",        1, 1995,  668],
    ["Mesa Marauders",         "Shooter",    4, 1997,   49]
];

var blurbs = {
    "Platformer": ["Hop, bounce and dash across hand-drawn stages packed with secrets.",
                   "A tight, colorful platformer where every jump counts."],
    "Racing":     ["Slide through neon-lit tracks and shave seconds off your best lap.",
                   "Fast cars, tight corners and a soundtrack that never lets up."],
    "Puzzle":     ["Rearrange, rotate and connect pieces to clear each board.",
                   "A calm puzzler that quietly gets harder with every level."],
    "RPG":        ["Gather a party, explore a vast world and uncover what lies beneath.",
                   "A long journey full of towns to visit, bosses to beat and choices to make."],
    "Shooter":    ["Dodge bullet patterns and blast through waves of enemies.",
                   "Score chains, power-ups and a boss at the end of every sector."],
    "Adventure":  ["Explore strange places, talk to odd characters and solve what blocks your way.",
                   "A story-driven trip with puzzles worth stopping for."],
    "Sports":     ["Pick a team and take on the league in quick, loud matches.",
                   "Easy to pick up, and hard to put down with friends on the couch."],
    "Fighting":   ["Learn your fighter's moves and take on the tournament.",
                   "Fast rounds, big combos and a roster of memorable characters."],
    "Strategy":   ["Plan your moves, manage your resources and outwit the other side.",
                   "Turn by turn, a small decision can swing the whole map."],
    "Simulation": ["Build, tend and tweak at your own pace.",
                   "A relaxed sandbox where the small details add up."]
};

var extra = " This is placeholder text for the demo, long enough to show how the description box behaves " +
            "when the text is taller than the space available. After a short pause it scrolls down on " +
            "its own so you can read all of it, and this paragraph keeps going so that it overflows. " +
            "Nothing here is real: the game, its developer and its release details are all made up.";

var developers = ["Moonlit Bytes", "Paper Rocket", "Tidal Forge", "Static Fox", "Quiet Engine"];
var publishers = ["Northgate Interactive", "Harbor Light", "Pocket Orbit", "Little Comet"];

function build(base) {
    var games = [];
    for (var i = 0; i < rows.length; i++) {
        var r = rows[i];
        var art = i % 8;
        var pool = blurbs[r[1]];
        var summary = pool[i % pool.length];
        var game = {
            title: r[0],
            sortBy: r[0],
            genre: r[1],
            developer: developers[i % developers.length],
            publisher: publishers[(i * 3) % publishers.length],
            players: r[2],
            releaseYear: r[3],
            playTime: r[4] * 60,
            playCount: r[4] > 0 ? 1 + (r[4] % 9) : 0,
            favorite: false,
            // games with no play time were never played; the rest were played 0-59 days ago
            lastPlayed: r[4] > 0 ? new Date(Date.now() - ((i * 37) % 60) * 86400000) : null,
            summary: summary,
            // every third game gets a long description, to exercise the scrolling box
            description: (i % 3 === 0) ? summary + extra : summary,
            assets: {
                boxFront:    base + "box-" + art + ".jpg",
                boxFull:     "",
                screenshot:  base + "shot-" + art + ".jpg",
                titlescreen: "",
                background:  "",
                marquee:     base + "marquee-" + art + ".png",
                logo:        "",
                video:       ""
            },
            launch: function () {}
        };
        games.push(game);
    }
    games.sort(function (a, b) { return a.title < b.title ? -1 : a.title > b.title ? 1 : 0; });
    return games;
}
