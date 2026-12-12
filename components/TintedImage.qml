import QtQuick 2.12
import QtGraphicalEffects 1.12

// An image (usually an SVG icon/logo) recolored with a single tint color.
// The tint's alpha is applied as opacity, as ColorOverlay would otherwise
// blend the original (black) pixels with the tint instead of fading it.
Item {
    id: root

    property url source
    property color tint: "white"
    property int fillMode: Image.PreserveAspectFit
    property int verticalAlignment: Image.AlignVCenter
    property int horizontalAlignment: Image.AlignHCenter

    readonly property int status: img.status

    Image {
        id: img
        anchors.fill: parent
        source: root.source
        fillMode: root.fillMode
        verticalAlignment: root.verticalAlignment
        horizontalAlignment: root.horizontalAlignment
        sourceSize.height: Math.max(1, Math.round(root.height * 2))
        asynchronous: true
        mipmap: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: img
        source: img
        color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 1)
        opacity: root.tint.a
        cached: true
    }
}
