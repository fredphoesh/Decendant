pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Decenza

// One shot's measured numbers in short columns, from the last shot of a
// ShotComparison::compare() payload, so each reads as it does in a comparison.
ColumnLayout {
    id: root

    property var comparison: ({})
    // ComparisonText.waterForShot() of the shot; shown only when water was dispensed.
    property var water: ({})
    property int columnCount: 3
    property real columnGap: Theme.scaled(25)
    property bool showMore: false

    readonly property var shots: comparison.shots || []
    readonly property int me: shots.length - 1
    readonly property var shot: me >= 0 ? shots[me] : ({})
    // Yield has its own field above the grid, so its row waits with the extra ones.
    readonly property var metricRows: (comparison.metrics || []).filter(
        r => r.key !== "waterWeightG" && r.key !== "waterVolumeMl")
    readonly property int hiddenCount: metricRows.filter(r => root.isExtra(r)).length
    readonly property var numbers: {
        const out = []
        for (const row of metricRows) {
            if (isExtra(row) && !showMore) continue
            const text = ComparisonText.metricCellText(row, row.cells[me] || ({}))
            const unit = ComparisonText.unitLabel(row.unit)
            out.push({ label: ComparisonText.metricLabel(row.key),
                       value: text === "—" || unit === "" ? text : text + (unit === "%" ? "" : " ") + unit })
        }
        if (me >= 0)
            out.push({ label: ComparisonText.txt("row.stopped"), value: ComparisonText.stopText(shot.stoppedBy) })
        if (water.weightG !== undefined || water.volumeMl !== undefined)
            out.push({ label: ComparisonText.txt("water.title"), value: ComparisonText.waterAmountText(water) })
        return out
    }
    function isExtra(row: var): bool { return Boolean(row.more) || row.key === "yieldG" }

    spacing: 0
    visible: me >= 0

    GridLayout {
        Layout.fillWidth: true
        columns: root.columnCount
        columnSpacing: root.columnGap
        rowSpacing: 0

        Repeater {
            model: root.numbers
            delegate: ColumnLayout {
                id: number
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1   // equal columns
                spacing: 0
                Accessible.role: Accessible.StaticText
                Accessible.name: number.modelData.label + ", " + number.modelData.value
                Accessible.focusable: true

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Theme.borderColor
                    opacity: 0.6
                }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.scaled(6)
                    Layout.bottomMargin: Theme.scaled(6)
                    spacing: Theme.spacingSmall
                    Text {
                        text: number.modelData.label
                        font: Theme.labelFont
                        color: Theme.textSecondaryColor
                        Accessible.ignored: true
                    }
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        text: number.modelData.value
                        font: Theme.bodyFont
                        color: Theme.textColor
                        wrapMode: Text.WordWrap
                        Accessible.ignored: true
                    }
                }
            }
        }
    }
}
