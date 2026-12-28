pragma ComponentBehavior: Bound

import QtQuick
import Decenza

// Decendant: the shot's own end on a graph's time axis, bold with its own tick. Lay it over the
// GraphsView and give the time axis `axisLabel`, which drops any ordinary number it would touch.
Item {
    id: root

    required property rect plot
    required property real axisMax
    required property real time      // where it goes on the axis; 0 = not shown
    property real shownTime: time    // differs when a compared shot is shifted to align pours

    readonly property real endX: root.plot.x + (root.axisMax > 0 ? root.plot.width * root.time / root.axisMax : 0)
    property real _labelY: 0

    readonly property Component axisLabel: Component {
        Text {
            id: tickLabel
            readonly property real centre: root.plot.x + root.plot.width * Number(tickLabel.text) / Math.max(1, root.axisMax)
            readonly property real gap: tickLabel.implicitWidth / 2 + Theme.scaled(6)
            font: Theme.captionFont
            color: Theme.textSecondaryColor
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            opacity: endLabel.visible && tickLabel.centre + tickLabel.gap > endLabel.x
                     && tickLabel.centre - tickLabel.gap < endLabel.x + endLabel.width ? 0 : 1
            // The axis places its labels itself; the end time follows their line.
            onYChanged: root._labelY = tickLabel.y
        }
    }

    Rectangle {
        visible: endLabel.visible
        x: root.endX - width / 2
        y: root.plot.y + root.plot.height
        width: Math.max(1, Theme.scaled(1))
        height: Math.max(0, root._labelY - y - Theme.scaled(1))
        color: Theme.textColor
    }
    Text {
        id: endLabel
        visible: root.time > 0 && root.axisMax > 0 && root.plot.width > 0 && root._labelY > 0
        x: Math.min(root.endX - width / 2, root.width - width)
        y: root._labelY
        text: root.shownTime.toFixed(1)
        font.family: Theme.captionFont.family
        font.pixelSize: Theme.captionFont.pixelSize
        font.bold: true
        color: Theme.textColor
        Accessible.role: Accessible.StaticText
        Accessible.name: TranslationManager.translate("graph.endTime.accessible", "Shot ended at %1 seconds").arg(text)
    }
}
