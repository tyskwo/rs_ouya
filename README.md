# Art Book Next - System View (Pegasus)

Only the system carousel from Art Book Next, ported to Pegasus QML. The game view is
left for you to implement.

Install: copy this folder to Pegasus' `themes` directory, select the theme, press F5 to reload.
Needs Pegasus (Qt 5.15) with `QtGraphicalEffects` and `QtMultimedia`.

## Where to plug in your game view

In `theme.qml`, look for the "GAME VIEW HOOK" block:
- `openGameView()` runs on Accept; it sets `gameViewOpen = true` and emits `systemChosen(coll, index)`.
- `closeGameView()` runs on Cancel.
- The `gameViewPlaceholder` rectangle is a stand-in. Replace it with your own item, shown
  while `gameViewOpen` is true. `root.collection` is the selected collection.
- `root.colors` holds the Art Book Next color scheme (including the `gamelistList*` colors),
  and `root.m` the font-size fractions, so your game view can match the theme.

## Controls

Left/Right (or L1/R1): change system. Accept: select. Details: random system.
Filters: theme options (color scheme, unfocused dimming, help bar, font size, sounds, demo data).

## Demo data

The theme includes 42 fake platforms (NES through Apple II) so you can preview the carousel
with no emulators, ROMs or metadata files. It switches on automatically when Pegasus has no
collections, or turn it on in the options (Filters key, "Demo Data"). To edit the list, change
the `demoModel` block in `theme.qml`; `shortName` should match a file in `assets/logos/`.

## Demo games

When demo platforms are in use (see above), the game view shows 40 fictional games from
`scripts/demo.js`, whichever platform is selected. Their artwork is generated placeholder art in
`assets/demo/` (8 looks, reused). The objects have the same fields as Pegasus games
(`title`, `rating`, `releaseYear`, `assets.boxFront`, ...), so game view code reads them the same way.
To edit the list, change the `rows` array in `scripts/demo.js`.

## System/game view transition

Opening a platform zooms the system view in while the game view grows into place; going back plays it
in reverse. A single progress value `t` in `theme.qml` drives both views, so pressing Back halfway
reverses smoothly. The feel is set by three properties under "SYSTEM <-> GAME VIEW TRANSITION":
`zoomDuration` (ms), `systemZoom` and `gameZoomFrom`.

## Notes

- Layout is the original's 16:9 system view. Other aspect ratios are not ported.
- Logos and artwork are matched by the collection's `shortName`; extend the alias table in
  `scripts/theme.js` for names that differ from ES-DE's (otherwise you get the collection name
  as text and the default strip).
- Only the Screenshots artwork set is included to keep the package small.

## Credits and license

CC BY-NC-SA, like the original (attribute, non-commercial, share alike).
Original theme: Anthony Caccese. System logos mostly by Dan Patrick (modified by the original author).
ChangaOne font: Eduardo Tunni. Mulish font: Mulish Project Authors. Some artwork: theUnBurn.
Multi-artwork system view idea: GenoCL.
