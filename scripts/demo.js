.pragma library

// Demo games for previewing the game view with no ROMs, emulators or metadata files.
// Every title is fictional, and the artwork in assets/demo/ is generated placeholder art.
// The objects mirror the fields of a Pegasus game, so game view code can read them the
// same way (game.title, game.assets.boxFront, game.rating, ...).

// [title, genre, players, rating 0..1, year, month, day, minutes played]
var rows = [
    ["1000 Lanterns",          "Puzzle",     1, 0.82, 1994,  3, 11,  185],
    ["Alley Cat Racer",        "Racing",     2, 0.74, 1993,  7,  2,   42],
    ["Brickwork Bandits",      "Platformer", 2, 0.68, 1991, 11, 20,    0],
    ["Cosmic Cobbler",         "Adventure",  1, 0.91, 1996,  5, 30,  640],
    ["Dusk Harbor",            "RPG",        1, 0.95, 1997,  9, 12, 1830],
    ["Echo Valley",            "Adventure",  1, 0.77, 1995,  2, 17,   96],
    ["Frostbyte Rally",        "Racing",     4, 0.63, 1999, 12,  1,   18],
    ["Glitch Garden",          "Puzzle",     1, 0.58, 1992,  4,  8,    0],
    ["Hollow Lantern",         "RPG",        1, 0.88, 1998, 10, 24,  905],
    ["Iron Orchard",           "Strategy",   2, 0.71, 1996,  8,  6,  260],
    ["Jade Circuit",           "Shooter",    1, 0.84, 1994,  6, 15,  133],
    ["Kestrel Run",            "Platformer", 1, 0.79, 1990,  3,  3,   77],
    ["Lunar Lemonade",         "Simulation", 1, 0.52, 2001,  4, 22,   31],
    ["Moss and Magnet",        "Puzzle",     2, 0.66, 1993,  1, 28,    0],
    ["Neon Tortoise",          "Racing",     2, 0.93, 1995, 11,  9,  412],
    ["Orbit Orchard",          "Shooter",    2, 0.61, 1989,  7, 14,   12],
    ["Pixel Pilgrim",          "Adventure",  1, 0.86, 1997,  3, 19,  520],
    ["Quartz Quarry",          "Strategy",   1, 0.55, 2000,  9,  5,    0],
    ["Rocket Rodeo",           "Sports",     4, 0.72, 1996,  6, 21,  145],
    ["Saffron Samurai",        "Fighting",   2, 0.89, 1998,  1, 16,  288],
    ["Tangle Tower",           "Puzzle",     1, 0.64, 1992,  8, 30,   24],
    ["Umbra Express",          "Adventure",  1, 0.81, 1999,  5,  7,  366],
    ["Velvet Vortex",          "Shooter",    2, 0.69, 1994, 10,  2,   58],
    ["Willow Wrestlers",       "Fighting",   4, 0.47, 1995,  2, 25,    9],
    ["Xenon Xylophone",        "Puzzle",     1, 0.59, 2002, 12, 12,    0],
    ["Yonder Yard Sale",       "Simulation", 1, 0.73, 2003,  4,  1,  211],
    ["Zephyr Zero",            "Platformer", 2, 0.92, 1996,  7, 26,  734],
    ["Amber Abyss",            "RPG",        1, 0.78, 1997,  1,  9,  455],
    ["Boomerang Bay",          "Sports",     2, 0.57, 1993,  9, 18,   40],
    ["Copper Cavern",          "Platformer", 1, 0.66, 1991,  5, 12,   66],
    ["Drift Dojo",             "Racing",     4, 0.85, 1998,  3, 27,  190],
    ["Ember Engine",           "Strategy",   2, 0.76, 1999,  8, 14,  310],
    ["Fable Foundry",          "RPG",        1, 0.9,  1996, 11,  6, 1204],
    ["Gizmo Galaxy",           "Shooter",    1, 0.62, 1990,  2,  2,   15],
    ["Harbor Heist",           "Adventure",  2, 0.7,  2001,  6, 10,   88],
    ["Ivory Isles",            "Simulation", 1, 0.54, 2004,  9, 23,   27],
    ["Juniper Jam",            "Sports",     4, 0.6,  1994,  4, 19,    0],
    ["Knight Kettle",          "Platformer", 1, 0.83, 1992, 12, 18,  172],
    ["Lagoon Legends",         "RPG",        1, 0.87, 1995,  7,  8,  668],
    ["Mesa Marauders",         "Shooter",    4, 0.65, 1997,  1, 31,   49]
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
            rating: r[3],
            releaseYear: r[4],
            releaseMonth: r[5],
            releaseDay: r[6],
            playTime: r[7] * 60,
            playCount: r[7] > 0 ? 1 + (r[7] % 9) : 0,
            favorite: false,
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
