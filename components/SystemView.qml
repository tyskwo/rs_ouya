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
    onTargetChanged: pos = target
    Behavior on pos { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    function wrap(i) {
        return count > 0 ? ((i % count) + count) % count : 0;
    }

    Rectangle {
        anchors.fill: parent
        color: view.ui.colors.systemBackgroundColor
    }

    // ---- artwork strips
    Repeater {
        model: view.count > 0 ? 11 : 0

        delegate: Item {
            id: strip

            // Each delegate keeps a stable slot and only changes collection while it is
            // far off-screen, so artwork never reloads (and flashes) in view.
            readonly property int basePos: Math.floor(view.pos)
            readonly property int slot: ((index - basePos + 5) % 11 + 11) % 11 - 5
            readonly property int collIdx: view.wrap(basePos + slot)
            readonly property real rel: basePos + slot - view.pos
            readonly property real dist: Math.abs(rel)
            readonly property real dim: view.ui.dimLevel * Math.min(1, dist)
            readonly property var coll: view.ui.collections.get(collIdx)
            readonly property string key: coll ? view.ui.systemKey(coll) : ""
            property bool useDefault: false

            onKeyChanged: useDefault = false

            height: view.height
            width: view.height * view.stripAspect
            x: view.width / 2 + rel * view.pitch - width / 2
            z: 100 - Math.round(dist * 10)
            y: 0
            opacity: Qt.color(view.ui.colors.systemArtColor).a

            layer.enabled: view.ui.dimLevel > 0
            layer.smooth: true
            layer.effect: BrightnessContrast { brightness: -strip.dim }

            Image {
                id: art
                anchors.fill: parent
                source: Qt.resolvedUrl("../assets/" + view.ui.artworkSet + "/" + (strip.useDefault || strip.key === "" ? "_default" : strip.key) + ".png")
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: false          // keep the pixel art crisp
                visible: view.ui.colors.systemArtSaturation > 0
                onStatusChanged: if (status === Image.Error) strip.useDefault = true
            }

            // Famicom-style monochrome tint (saturation 0 + a tint color)
            Colorize {
                anchors.fill: art
                source: art
                visible: view.ui.colors.systemArtSaturation <= 0
                hue: Qt.color(view.ui.colors.systemArtColor).hslHue
                saturation: Qt.color(view.ui.colors.systemArtColor).hslSaturation
                lightness: 0.0
            }
        }
    }

    // ---- selected system logo
    SystemLogo {
        ui: view.ui
        z: 1000                      // strips use z up to 100; keep the logo above them
        readonly property var coll: view.count > 0 ? view.ui.collections.get(view.current) : null
        width: view.width * 0.5
        height: view.height * 0.35
        x: view.width / 2 - width / 2
        y: view.height * view.ui.artworkInfo.logoY - height / 2
        key: coll ? view.ui.systemKey(coll) : ""
        label: coll ? coll.name : ""
        tint: view.ui.colors.systemLogoColor
    }

    // ---- empty state
    Text {
        anchors.centerIn: parent
        visible: view.count === 0
        text: "No collections found"
        color: view.ui.colors.systemLogoColor
        font.family: view.ui.fontRegular
        font.weight: Font.DemiBold
        font.pixelSize: view.height * 0.05
    }
}
