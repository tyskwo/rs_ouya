import QtQuick 2.12

// One full-screen picture of the screensaver. Two of these cross-fade; each drifts
// slowly toward the viewer (a gentle zoom) while it is showing.
Item {
    id: slide

    property url source
    property bool shown: false
    property int zoomMs: 12000
    readonly property int status: img.status

    anchors.fill: parent
    opacity: shown ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 1400 } }

    Image {
        id: img
        anchors.fill: parent
        source: slide.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        sourceSize.height: slide.height
        transformOrigin: Item.Center
    }

    NumberAnimation {
        id: zoom
        target: img
        property: "scale"
        from: 1.0
        to: 1.08
        duration: slide.zoomMs
        easing.type: Easing.Linear
    }
    function startZoom() { zoom.restart(); }
}
