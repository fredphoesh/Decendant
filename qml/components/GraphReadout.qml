// Bound: the delegates declare their roles required and read `root`.
pragma ComponentBehavior: Bound

import QtQuick
import Decenza

// Decendant: the time at the crosshair, and a see-through box of values that stays put at the
// top left of the plot while the crosshair passes under it. Lay it over the graph.
// The graph provides plotArea, timeAxisMax, inspecting, inspectTime, readoutCurves,
// readoutRowCount, readoutRowVisible(row) and readoutText(row, dataKey); with more than one
// row, each shot gets a column headed by its line pattern.
Item {
    id: root

    required property var graph

    readonly property rect plot: graph.plotArea
    readonly property bool multiShot: graph.readoutRowCount > 1

    visible: graph.inspecting && graph.timeAxisMax > 0

    Rectangle {
        readonly property real cursorX: root.plot.x
            + root.plot.width * Math.min(1, Math.max(0, root.graph.inspectTime / root.graph.timeAxisMax))
        z: 1
        x: Math.max(0, Math.min(cursorX - width / 2, root.width - width))
        y: root.plot.y + root.plot.height - height - Theme.scaled(2)
        width: timeTag.implicitWidth + Theme.scaled(12)
        height: timeTag.implicitHeight + Theme.scaled(4)
        radius: Theme.scaled(3)
        color: "white"
        Text {
            id: timeTag
            anchors.centerIn: parent
            text: root.graph.inspectTime.toFixed(1) + " " + TranslationManager.translate("common.unit.seconds", "s")
            font.family: Theme.bodyFont.family
            font.pixelSize: Theme.scaled(13)
            font.bold: true
            color: "black"
            Accessible.ignored: true  // the graph's inspectAtPosition() announces the values
        }
    }

    Rectangle {
        id: box
        visible: root.graph.readoutCurves.length > 0
        x: root.plot.x + Theme.scaled(14)
        y: root.plot.y + Theme.scaled(10)
        width: values.implicitWidth + Theme.scaled(24)
        height: values.implicitHeight + Theme.scaled(16)
        // Every advanced curve at once can be taller than a small graph.
        scale: Math.min(1, Math.max(0.1, (root.plot.height - Theme.scaled(20)) / Math.max(1, height)))
        transformOrigin: Item.TopLeft
        radius: Theme.scaled(10)
        color: Qt.rgba(0.08, 0.12, 0.19, 0.6)
        border.color: Qt.rgba(1, 1, 1, 0.18)

        Column {
            id: values
            anchors.centerIn: parent
            spacing: Theme.scaled(2)

            Row {
                visible: root.multiShot
                spacing: Theme.scaled(14)
                Item { width: Theme.scaled(44); height: 1 }
                Repeater {
                    model: root.graph.readoutRowCount
                    delegate: Item {
                        id: heading
                        required property int index
                        visible: root.graph.readoutRowVisible(index)
                        width: Theme.scaled(52)
                        height: Theme.scaled(14)
                        ComparisonLineSwatch {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            shotIndex: heading.index
                            heavy: heading.index === 0
                            lineColor: "white"
                        }
                    }
                }
            }

            Repeater {
                model: root.graph.readoutCurves
                delegate: Row {
                    id: valueRow
                    required property var modelData
                    spacing: Theme.scaled(14)
                    Text {
                        width: Theme.scaled(44)
                        text: valueRow.modelData.shortLabel
                        font.family: Theme.bodyFont.family
                        font.pixelSize: Theme.scaled(16)
                        font.bold: true
                        color: valueRow.modelData.sColor
                        Accessible.ignored: true
                    }
                    Repeater {
                        model: root.graph.readoutRowCount
                        delegate: Text {
                            required property int index
                            visible: root.graph.readoutRowVisible(index)
                            width: Theme.scaled(52)
                            horizontalAlignment: Text.AlignRight
                            text: root.graph.readoutText(index, valueRow.modelData.dataKey) || "–"
                            font.family: Theme.bodyFont.family
                            font.pixelSize: Theme.scaled(16)
                            font.features: ({ "tnum": 1 })
                            color: "white"
                            Accessible.ignored: true
                        }
                    }
                }
            }
        }
    }
}
