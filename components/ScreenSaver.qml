import QtQuick 2.12

// Idle screensaver: cross-fades slowly between screenshots of random games, with a small
// caption that moves to a new spot each time (so nothing stays burned in). Any key wakes it.
// If no screenshots can be found it shows a drifting clock instead.
Item {
    id: ss

    property var ui
    property bool active: false
    property int  intervalMs: 9000

    anchors.fill: parent
    opacity: active ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 600 } }

    Rectangle { anchors.fill: parent; color: "#000000" }

    ScreenSaverSlide { id: slideA; zoomMs: ss.intervalMs + 3000 }
    ScreenSaverSlide { id: slideB; zoomMs: ss.intervalMs + 3000 }

    property var pending: null
    property string caption: ""
    property real capX: 0.08
    property real capY: 0.85

    function pickGame() {
        var model = ui.useDemo ? ui.demoGames : api.allGames;
        if (!model) return null;
        var n = model.count !== undefined ? model.count : model.length;
        if (!n) return null;
        for (var tries = 0; tries < 30; tries++) {
            var g = (model.get ? model.get(Math.floor(Math.random() * n)) : model[Math.floor(Math.random() * n)]);
            if (g && g.assets && g.assets.screenshot) return g;
        }
        return null;
    }

    function moveCaption() {
        capX = 0.04 + Math.random() * 0.45;
        capY = 0.08 + Math.random() * 0.8;
    }

    // Load the next picture into whichever slide is not showing; it is revealed once it has loaded.
    function advance() {
        var g = pickGame();
        moveCaption();
        if (!g) {
            slideA.shown = false; slideB.shown = false; pending = null;
            caption = Qt.formatTime(new Date(), "hh:mm");
            return;
        }
        var target = slideA.shown ? slideB : slideA;
        pending = target;
        caption = g.title;
        target.source = g.assets.screenshot;
        if (target.status === Image.Ready) reveal(target);
    }
    function reveal(slide) {
        if (pending !== slide) return;
        pending = null;
        slideA.shown = (slide === slideA);
        slideB.shown = (slide === slideB);
        slide.startZoom();
    }
    Connections { target: slideA; onStatusChanged: if (slideA.status === Image.Ready) ss.reveal(slideA) }
    Connections { target: slideB; onStatusChanged: if (slideB.status === Image.Ready) ss.reveal(slideB) }

    Timer {
        interval: ss.intervalMs
        repeat: true
        running: ss.active
        triggeredOnStart: true
        onTriggered: ss.advance()
    }
    onActiveChanged: if (!active) { slideA.shown = false; slideB.shown = false; pending = null; }

    Text {
        x: ss.width * ss.capX
        y: ss.height * ss.capY
        text: ss.caption
        color: "#ffffff"
        opacity: 0.75
        style: Text.Outline
        styleColor: "#aa000000"
        font.family: ui.fontRegular
        font.pixelSize: ui.sh * 0.04
    }
}
