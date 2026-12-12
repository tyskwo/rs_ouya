import QtQuick 2.12
import QtGraphicalEffects 1.15

// Draws a system logo from assets/logos/<key>.svg, or the collection name
// in the theme's logo font when no matching logo exists.
Item {
    id: root

    property var ui
    property string key: ""
    property string label: ""
    property color tint: "white"
    property int verticalAlignment: Image.AlignVCenter
    property int horizontalAlignment: Image.AlignHCenter
    
    // false while the SVG is still being rasterized
    readonly property bool ready: key.length === 0 || logo.status !== Image.Loading

    TintedImage {
        id: logo
        anchors.fill: parent
        source: root.key.length > 0 ? Qt.resolvedUrl("../assets/logos/" + root.key + ".svg") : ""
        tint: root.tint
        verticalAlignment: root.verticalAlignment
        horizontalAlignment: root.horizontalAlignment
    }

    // The drop shadow is one of the costlier effects, so Performance Mode leaves it out.
    Loader {
        anchors.fill: logo
        active: !root.ui.perfMode
        sourceComponent: DropShadow {
            source: logo
            horizontalOffset: 8
            verticalOffset: 8
            radius: 16.0
            color: "#80000000"
            transparentBorder: true
            cached: true          // render the blur once, not on every carousel frame
        }
    }

    Text {
        anchors.fill: parent
        visible: root.key.length === 0 || logo.status === Image.Error
        text: root.label
        color: root.tint
        font.family: root.ui.fontLogo
        font.pixelSize: root.ui.sh * 0.1
        fontSizeMode: Text.Fit
        minimumPixelSize: 8
        elide: Text.ElideRight
        wrapMode: Text.NoWrap
        horizontalAlignment: root.horizontalAlignment === Image.AlignLeft ? Text.AlignLeft
                           : root.horizontalAlignment === Image.AlignRight ? Text.AlignRight
                           : Text.AlignHCenter
        verticalAlignment: root.verticalAlignment === Image.AlignTop ? Text.AlignTop
                         : root.verticalAlignment === Image.AlignBottom ? Text.AlignBottom
                         : Text.AlignVCenter
    }
}
