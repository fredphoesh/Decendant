pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Decenza

// "Compare": a closed line until tapped, then this shot beside the user's reference shot
// for the profile, or the shot before it when there is none
// (ShotHistoryStorage::shotOutcomeStatic picks which).
Rectangle {
    id: root

    // ShotComparison::compare() of the other shot (the base) and this one.
    property var comparison: ({})
    property string otherWhen: ""
    property bool againstReference: false
    property bool open: false

    readonly property var shots: comparison.shots || []
    readonly property var other: shots.length > 1 ? shots[0] : null
    readonly property var pair: (comparison.comparisons || [])[0] || null
    readonly property var metricRows: (comparison.metrics || []).filter(r => !r.more)
    readonly property var profileRows: pair && pair.profile ? (pair.profile.rows || []) : []
    readonly property var changedInputs: {
        const out = []
        for (const r of (comparison.inputs || [])) {
            const b = r.cells[r.cells.length - 1]
            if (!b || b.state === "same") continue
            const d = ComparisonText.inputDelta(r, b.delta)
            out.push(ComparisonText.inputLabel(r.key) + "  " + ComparisonText.inputText(r, r.cells[0])
                     + " → " + ComparisonText.inputText(r, b) + (d ? "  (" + d + ")" : ""))
        }
        return out
    }
    readonly property string otherText: !other ? ""
        : (againstReference
           ? TranslationManager.translate("shotCompare.withReference", "with your %1 reference shot · %2")
           : TranslationManager.translate("shotCompare.withLast", "with your last %1 shot · %2"))
              .arg(other.profileName || "").arg(otherWhen)

    signal compareRequested()

    visible: other !== null
    implicitHeight: column.implicitHeight + Theme.spacingMedium * 2
    color: Theme.cardBackgroundColor
    radius: Theme.cardRadius

    component Cell: Text {
        Layout.fillWidth: true
        Layout.preferredWidth: 1   // equal columns
        font: Theme.bodyFont
        color: Theme.textColor
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacingMedium
        spacing: Theme.spacingSmall

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMedium

            Item {
                id: header
                Layout.fillWidth: true
                Layout.preferredHeight: headerRow.implicitHeight
                RowLayout {
                    id: headerRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: Theme.spacingSmall
                    ColoredIcon {
                        source: "qrc:/icons/ArrowLeft.svg"
                        iconWidth: Theme.scaled(16)
                        iconHeight: Theme.scaled(16)
                        iconColor: Theme.primaryColor
                        rotation: root.open ? 270 : 180
                        Accessible.ignored: true
                    }
                    Text {
                        text: TranslationManager.translate("shotpage.compare", "Compare")
                        font: Theme.subtitleFont
                        color: Theme.textColor
                        Accessible.ignored: true
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.otherText
                        font: Theme.labelFont
                        color: Theme.textSecondaryColor
                        elide: Text.ElideRight
                        Accessible.ignored: true
                    }
                }
                AccessibleMouseArea {
                    anchors.fill: parent
                    anchors.margins: -Theme.spacingSmall
                    accessibleName: TranslationManager.translate("shotpage.compare", "Compare") + " " + root.otherText + ". "
                        + (root.open ? TranslationManager.translate("shotCompare.close", "Open. Tap to close")
                                     : TranslationManager.translate("shotCompare.open", "Closed. Tap to open"))
                    accessibleItem: header
                    onAccessibleClicked: root.open = !root.open
                }
            }
            AccessibleButton {
                visible: root.open
                subtle: true
                text: TranslationManager.translate("shotCompare.bothGraphs", "See both graphs")
                accessibleName: TranslationManager.translate("shotCompare.bothGraphsAccessible", "Open both shots in Compare Shots")
                onClicked: root.compareRequested()
            }
        }

        Repeater {
            model: root.open ? root.changedInputs : []
            delegate: Text {
                required property string modelData
                Layout.fillWidth: true
                text: "•  " + modelData
                font: Theme.labelFont
                color: Theme.textSecondaryColor
                wrapMode: Text.WordWrap
            }
        }

        ProfileDialInDiffBlock {
            visible: root.open && root.profileRows.length > 0
            Layout.fillWidth: true
            headingOverride: ComparisonText.txt("phrase.changed").arg(ComparisonText.inputLabel("profileSettings"))
            diff: ({ hasBase: true, unchanged: false, baseTitle: "", rows: root.profileRows })
        }

        RowLayout {
            visible: root.open
            Layout.fillWidth: true
            Layout.topMargin: Theme.scaled(4)
            Cell {
                text: root.changedInputs.length === 0 && root.profileRows.length === 0
                      ? TranslationManager.translate("shotCompare.sameSetup", "Same setup") : ""
                font: Theme.labelFont
                color: Theme.textSecondaryColor
            }
            Cell {
                text: TranslationManager.translate("shotCompare.thisShot", "This shot")
                font: Theme.labelFont
                color: Theme.textSecondaryColor
            }
            Cell {
                text: root.againstReference ? TranslationManager.translate("shotCompare.reference", "Reference")
                                            : TranslationManager.translate("shotCompare.lastShot", "Last shot")
                font: Theme.labelFont
                color: Theme.textSecondaryColor
            }
            Cell {
                text: TranslationManager.translate("shotCompare.difference", "Difference")
                font: Theme.labelFont
                color: Theme.textSecondaryColor
            }
        }

        Repeater {
            model: root.open ? root.metricRows : []
            delegate: ColumnLayout {
                id: metric
                required property var modelData
                readonly property var otherCell: metric.modelData.cells[0] || ({})
                readonly property var myCell: metric.modelData.cells[metric.modelData.cells.length - 1] || ({})
                readonly property real delta: metric.myCell.delta ?? 0
                readonly property string unit: ComparisonText.unitLabel(metric.modelData.unit)
                function withUnit(text: string): string {
                    return text === "—" || text === "" || metric.unit === "" ? text : text + " " + metric.unit
                }
                Layout.fillWidth: true
                spacing: Theme.scaled(4)
                Accessible.role: Accessible.StaticText
                Accessible.name: [nameCell.text, mineCell.text, otherCellText.text, deltaCell.text].join(", ")
                Accessible.focusable: true

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Theme.borderColor
                    opacity: 0.6
                }
                RowLayout {
                    Layout.fillWidth: true
                    Cell {
                        id: nameCell
                        text: ComparisonText.metricLabel(metric.modelData.key)
                        font: Theme.labelFont
                        color: Theme.textSecondaryColor
                    }
                    Cell {
                        id: mineCell
                        text: metric.withUnit(ComparisonText.metricCellText(metric.modelData, metric.myCell))
                    }
                    Cell {
                        id: otherCellText
                        text: metric.withUnit(ComparisonText.metricCellText(metric.modelData, metric.otherCell))
                    }
                    Cell {
                        // Direction only: neither colour means better.
                        id: deltaCell
                        text: metric.withUnit(ComparisonText.metricDelta(metric.modelData, metric.myCell.delta))
                        color: metric.delta > 0 ? Theme.warningColor : metric.delta < 0 ? Theme.primaryColor
                                                                                        : Theme.textSecondaryColor
                    }
                }
            }
        }
    }
}
