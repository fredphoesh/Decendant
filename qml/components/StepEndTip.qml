import QtQuick
import Decenza

// Decendant: what ended a step, over its name on the graph. Hover with a mouse; on a touch
// screen a tap or a press and hold shows it for a few seconds. Size and place it over the name.
Item {
    id: root

    required property string tip
    required property rect bounds   // the plot, which the bubble stays inside
    property bool held: false

    HoverHandler { id: hover; acceptedDevices: PointerDevice.Mouse }
    AccessibleTapHandler {
        anchors.fill: parent
        accessibleName: root.tip
        supportLongPress: true
        onAccessibleClicked: root.held = !root.held
        onAccessibleLongPressed: root.held = true
    }
    Timer { running: root.held; interval: 5000; onTriggered: root.held = false }

    Rectangle {
        visible: root.held || hover.hovered
        width: Math.min(bubbleText.implicitWidth, Theme.scaled(260)) + Theme.scaled(20)
        height: bubbleText.height + Theme.scaled(14)
        x: Math.max(root.bounds.x - root.x,
                    Math.min(root.width + Theme.scaled(4), root.bounds.x + root.bounds.width - root.x - width))
        y: 0
        radius: Theme.scaled(8)
        color: Theme.surfaceColor
        border.color: Theme.borderColor
        border.width: Math.max(1, Theme.scaled(1))
        Text {
            id: bubbleText
            x: Theme.scaled(10); y: Theme.scaled(7)
            width: Math.min(implicitWidth, Theme.scaled(260))
            text: root.tip
            wrapMode: Text.Wrap
            font: Theme.labelFont
            color: Theme.textColor
            Accessible.ignored: true
        }
    }
}
