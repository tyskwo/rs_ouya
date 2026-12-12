import QtQuick 2.12
import QtGraphicalEffects 1.12

// The "system" screen: a carousel of slanted artwork strips, one per
// collection, with the selected system's logo in the middle.
Item {
    id: view

    property var ui
    property int current: 0              // index of the selected collection (wrapped)
    readonly property int count: ui.collections.count

    // The carousel position is unwrapped so it animates the short way round.
    property int target: current
    property int lastCurrent: current
    property real pos: current

    readonly property real stripAspect: 454 / 1080
    readonly property real pitch: width / 5.5

    onCurrentChanged: {
        if (count > 0) {
            var d = current - lastCurrent;
            if (d > count / 2) d -= count;
            else if (d < -count / 2) d += count;
            target += d;
        }
        lastCurrent = current;
    }

    property bool settled: true
    Timer { id: settleTimer; interval: view.slideMs + 60; onTriggered: view.settled = true }
    onTargetChanged: {
        pos = target;
        settled = false;
        settleTimer.restart();
    }
    readonly property int slideMs: ui.perfMode ? 160 : 260      // shorter slide = fewer frames to draw
    Behavior on pos { NumberAnimation { duration: view.slideMs; easing.type: Easing.OutCubic } }

    function wrap(i) {
        return count > 0 ? ((i % count) + count) % count : 0;
    }

    Rectangle {
        anchors.fill: parent
        color: view.ui.colors.systemBackgroundColor
    }

    // ---- artwork strips
    Repeater {
        model: view.count > 0 ? 15 : 0

        delegate: Item {
            id: strip

            // Each delegate keeps a stable slot and only changes collection while it is
            // far off-screen, so artwork never reloads (and flashes) in view.
            readonly property int basePos: Math.floor(view.pos)
            readonly property int slot: ((index - basePos + 7) % 15 + 15) % 15 - 7
            readonly property int collIdx: view.wrap(basePos + slot)
            readonly property real rel: basePos + slot - view.pos
            readonly property real dist: Math.abs(rel)
            readonly property real dim: view.ui.effectiveDim * Math.min(1, dist)
            readonly property var coll: view.ui.collections.get(collIdx)
            readonly property string key: coll ? view.ui.systemKey(coll) : ""
            property bool useDefault: false

            onKeyChanged: useDefault = false

            readonly property bool tinted: view.ui.colors.systemArtSaturation <= 0
            readonly property bool shaded: view.ui.effectiveDim > 0 && dim > 0

            height: view.height
            width: view.height * view.stripAspect
            x: view.width / 2 + rel * view.pitch - width / 2
            z: 100 - Math.round(dist * 10)
            y: 0

            // Artwork fades in when it finishes decoding instead of popping in.
            property real fade: art.status === Image.Ready ? 1 : 0
            Behavior on fade { enabled: !view.ui.perfMode; NumberAnimation { duration: 150 } }
            opacity: Qt.color(view.ui.colors.systemArtColor).a * fade
            // Strips that are off the edge of the screen are not drawn at all
            // (their artwork still loads, so it is ready when they scroll in).
            visible: x < view.width && x + width > 0

            Image {
                id: art
                anchors.fill: parent
                source: Qt.resolvedUrl("../assets/" + view.ui.artworkSet + "/" + (strip.useDefault || strip.key === "" ? "_default" : strip.key) + ".png")
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: false          // keep the pixel art crisp
                // Decode at the size it is drawn at, not the full 454x1080.
                sourceSize.height: Math.max(1, Math.round(strip.height))
                // Hidden whenever a shader below is drawing it instead.
                visible: !strip.tinted && !strip.shaded
                onStatusChanged: if (status === Image.Error) strip.useDefault = true
            }

            // Dimming for unfocused strips. The effect reads the Image's texture
            // directly, so there is no per-strip offscreen buffer (layer.enabled)
            // and the focused strip skips the shader altogether.
            BrightnessContrast {
                anchors.fill: art
                source: art
                visible: !strip.tinted && strip.shaded
                brightness: -strip.dim
            }

            // Famicom-style monochrome tint (saturation 0 + a tint color).
            // Only created when the color scheme asks for it.
            Loader {
                anchors.fill: art
                active: strip.tinted
                sourceComponent: Colorize {
                    anchors.fill: parent
                    source: art
                    hue: Qt.color(view.ui.colors.systemArtColor).hslHue
                    saturation: Qt.color(view.ui.colors.systemArtColor).hslSaturation
                    lightness: 0.0
                    layer.enabled: strip.shaded
                    layer.effect: BrightnessContrast { brightness: -strip.dim }
                }
            }
        }
    }

    // ---- selected system logo
        SystemLogo {
        id: logoItem
        ui: view.ui
        z: 1000                      // strips use z up to 100; keep the logo above them
        readonly property var coll: view.count > 0 ? view.ui.collections.get(view.current) : null
        width: view.width * 0.5
        height: view.height * 0.35
        x: view.width / 2 - width / 2
        y: view.height * view.ui.artworkInfo.logoY - height / 2
        tint: view.ui.colors.systemLogoColor

        // The logo only changes contents while it is fully invisible, and only fades
        // back in once the carousel is still and the new artwork has loaded. That way
        // you never see it half-loaded, blank or mid-swap.
        readonly property string wantKey: coll ? view.ui.systemKey(coll) : ""
        readonly property string wantLabel: coll ? coll.name : ""
        property string shownKey: wantKey
        property string shownLabel: wantLabel
        key: shownKey
        label: shownLabel

        function sync() {
            if (opacity === 0) { shownKey = wantKey; shownLabel = wantLabel; }
        }
        onWantKeyChanged: sync()
        onWantLabelChanged: sync()
        onOpacityChanged: sync()

        opacity: (view.settled && shownKey === wantKey && shownLabel === wantLabel && ready) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    // ---- empty state
    Text {
        anchors.centerIn: parent
        visible: view.count === 0
        text: "No collections found"
        color: view.ui.colors.systemLogoColor
        font.family: view.ui.fontRegular
        font.weight: Font.Bold
        font.pixelSize: view.height * 0.05
    }
}
