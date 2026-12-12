// Art Book Next for Pegasus - shared data and helpers
// Port of "Art Book Next (ES-DE Edition)" by Anthony Caccese. License: CC BY-NC-SA.
.pragma library

var schemeOrder = ["dark", "light"];
var schemeLabels = {"dark": "Dark", "light": "Light"};
var schemes = {
  "dark": {
    "systemBackgroundColor": "#000000",
    "systemArtSaturation": 1.0,
    "systemArtColor": "#ddffffff",
    "systemLogoColor": "#ffffff",
    "gamelistListBackgroundColor": "#222222",
    "gamelistListLogoColor": "#aaffffff",
    "gamelistListTextlistBackgroundColor": "#111111",
    "gamelistListTextlistSelectedColor": "#ffffff",
    "gamelistListTextlistSelectedBackgroundColor": "#444444",
    "gamelistListTextlistUnselectedColor": "#55ffffff",
    "gamelistListMetadataColor": "#88ffffff",
    "gamelistListMetadataIconColor": "#33ffffff",
    "gamelistListDescriptionColor": "#eeffffff",
    "helpBackgroundColor": "#ee111111",
    "helpIconColor": "#ffffff",
    "helpTextColor": "#999999",
    "statusColor": "#ffffff",
    "statusBackgroundColor": "#ee111111"
  },
  "light": {
    "systemBackgroundColor": "#000000",
    "systemArtSaturation": 1.0,
    "systemArtColor": "#ffffff",
    "systemLogoColor": "#ffffff",
    "gamelistListBackgroundColor": "#dddddd",
    "gamelistListLogoColor": "#cc000000",
    "gamelistListTextlistBackgroundColor": "#eeeeee",
    "gamelistListTextlistSelectedColor": "#ffffff",
    "gamelistListTextlistSelectedBackgroundColor": "#111111",
    "gamelistListTextlistUnselectedColor": "#444444",
    "gamelistListMetadataColor": "#000000",
    "gamelistListMetadataIconColor": "#55000000",
    "gamelistListDescriptionColor": "#000000",
    "helpBackgroundColor": "#eeeeee",
    "helpIconColor": "#111111",
    "helpTextColor": "#444444",
    "statusColor": "#111111",
    "statusBackgroundColor": "#eeeeee"
  }
};

function scheme(name) { return schemes[name] || schemes["dark"]; }

// Game list layouts (names follow the ES-DE theme variants)
var variants = [
    { id: "metadata-cover",              label: "Metadata & Boxart" },
    { id: "metadata-screenshot-marquee", label: "Metadata & Screenshot + Marquee" },
    { id: "metadata-screenshot-cover",   label: "Metadata & Screenshot + Boxart" },
    { id: "cover",                       label: "Boxart" },
    { id: "screenshot-marquee",          label: "Screenshot & Marquee" },
    { id: "basic",                       label: "List" }
];
function variant(id) {
    for (var i = 0; i < variants.length; i++) if (variants[i].id === id) return variants[i];
    return variants[0];
}
function hasMetadata(id) { return id.indexOf("metadata-") === 0; }

var artworkSets = [
    { id: "artwork-screenshots", label: "Screenshots", logoY: 0.5 },
    { id: "artwork",             label: "Original",    logoY: 0.5 },
    { id: "artwork-outline",     label: "Outline",     logoY: 0.33 }
];
function artworkSet(id) {
    for (var i = 0; i < artworkSets.length; i++) if (artworkSets[i].id === id) return artworkSets[i];
    return artworkSets[0];
}

// Font sizes as a fraction of screen height (values from the ES-DE 16:9 layout)
var fontSizes = ["S", "M", "L", "XL"];
var fontMetrics = {
    "S":   { list: 0.03,       desc: 0.03,       meta: 0.027,      help: 0.03,      clock: 0.02,       status: 0.033,      descSpacing: 1.4,        listSpacing: 1.9 },
    "M":   { list: 0.03333333, desc: 0.03333333, meta: 0.02916667, help: 0.04166667, clock: 0.025,      status: 0.0375,     descSpacing: 1.5,        listSpacing: 1.94444444 },
    "L":   { list: 0.0375,     desc: 0.0375,     meta: 0.02916667, help: 0.04583333, clock: 0.02916667, status: 0.04166667, descSpacing: 1.66666667, listSpacing: 1.94444444 },
    "XL":  { list: 0.04166667, desc: 0.04166667, meta: 0.03333333, help: 0.05,       clock: 0.03333333, status: 0.04583333, descSpacing: 1.5,        listSpacing: 1.98051948 },
};
function metrics(name) { return fontMetrics[name] || fontMetrics["medium"]; }

// Pegasus short names that differ from the ES-DE system names used for logos/artwork
var aliases = {
    "sg1000": "sg-1000",
    "genesis": "genesis", "megadrive": "megadrive", "md": "megadrive",
    "ps1": "psx", "ps": "psx", "playstation": "psx", "sonyplaystation": "psx",
    "playstation2": "ps2", "playstation3": "ps3", "playstationportable": "psp", "psvita": "psvita",
    "gameboy": "gb", "gameboycolor": "gbc", "gameboyadvance": "gba",
    "nintendods": "nds", "nintendo64": "n64", "nintendogamecube": "gc", "gamecube": "gc",
    "nintendoentertainmentsystem": "nes", "famicom": "famicom",
    "supernintendo": "snes", "superfamicom": "sfc", "snesna": "snes",
    "segamastersystem": "mastersystem", "sms": "mastersystem",
    "segacd": "segacd", "megacd": "megacd", "segasaturn": "saturn", "segadreamcast": "dreamcast",
    "segagamegear": "gamegear", "sega32x": "sega32x",
    "atari2600": "atari2600", "atari7800": "atari7800", "atarilynx": "atarilynx",
    "pcengine": "pcengine", "tg16": "tg16", "turbografx16": "tg16",
    "neogeo": "neogeo", "mame": "arcade", "fba": "fba", "fbneo": "fbneo", "arcade": "arcade"
};
function systemKey(shortName, name) {
    var k = String(shortName || name || "").toLowerCase().replace(/[^a-z0-9]/g, "");
    if (aliases.hasOwnProperty(k)) return aliases[k];
    // shortName may already be the ES-DE name (e.g. "snes", "atarijaguar")
    return k;
}

function pad(n) { return n < 10 ? "0" + n : "" + n; }
function formatDate(game) {
    if (!game || !game.releaseYear) return "Unknown";
    var s = "" + game.releaseYear;
    if (game.releaseMonth) s += "-" + pad(game.releaseMonth);
    if (game.releaseMonth && game.releaseDay) s += "-" + pad(game.releaseDay);
    return s;
}
function formatPlayTime(seconds) {
    if (!seconds || seconds <= 0) return "None";
    var m = Math.floor(seconds / 60);
    if (m < 60) return m + " min";
    var h = Math.floor(m / 60);
    return h + "h " + pad(m % 60) + "m";
}
function formatLastPlayed(game) {
    var t = timeOf(game ? game.lastPlayed : null);
    if (!t) return "Never";
    var days = Math.floor((Date.now() - t) / 86400000);
    if (days <= 0) return "Today";
    if (days === 1) return "Yesterday";
    if (days < 14) return days + " days ago";
    if (days < 60) return Math.floor(days / 7) + " weeks ago";
    var d = new Date(t);
    return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
}
function formatPlayCount(n) { return !n ? "Never" : n === 1 ? "Once" : n + " times"; }
function formatPlayers(game) { return game && game.players > 0 ? "" + game.players : "Not Set"; }

function firstLetter(title) {
    var c = String(title || "").charAt(0).toUpperCase();
    return (c >= "A" && c <= "Z") ? c : "#";
}


// ---- game sorting
// Pegasus (and the demo list) already give games in title order, so "title" needs no work.
var sortOrder = ["title", "release", "lastPlayed", "playCount"];
var sortLabels = {
    "title": "Title (A-Z)",
    "release": "Release Year (Newest)",
    "lastPlayed": "Last Played",
    "playCount": "Most Played"
};
function timeOf(d) {
    if (!d) return 0;
    var t = d.getTime ? d.getTime() : Date.parse(d);
    return isNaN(t) ? 0 : t;
}
function sortKey(game, id) {
    if (id === "release") return (game.releaseYear || 0) * 10000 + (game.releaseMonth || 0) * 100 + (game.releaseDay || 0);
    if (id === "lastPlayed") return timeOf(game.lastPlayed);
    if (id === "playCount") return game.playCount || 0;
    return 0;
}
// Returns a new array: biggest key first (newest / most recent / most played), and games with no
// value (key 0) last. Ties keep their original (title) order.
function sortGames(list, id) {
    if (id === "title" || sortOrder.indexOf(id) < 0) return list;
    var deco = [];
    for (var i = 0; i < list.length; i++) deco.push({ g: list[i], i: i, k: sortKey(list[i], id) });
    deco.sort(function (a, b) { return (b.k - a.k) || (a.i - b.i); });
    return deco.map(function (d) { return d.g; });
}
