pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Decenza
import "DateUtils.js" as DateUtils

// Chooses an equipment package's fine or coarse calibration shot from the shots that
// qualify (GrindCalibrationStatus::choices). With the other side set, only shots that make
// a pair with it are listed; "Start again" lists them all and clears the other side.
DecenzaDialog {
    id: root

    property string side: "fine"
    property var calib: ({})
    property bool newPair: false

    readonly property var choices: calib.choices || []
    readonly property var otherSide: (side === "fine" ? calib.coarse : calib.fine) || ({})
    // The other side's shot as a choice; null when unset or when it no longer counts.
    readonly property var other: choices.find(c => c.shotId === root.otherSide.shotId) || null
    readonly property bool pairing: other !== null && !newPair
    readonly property var offered: choices.filter(c => {
        if (!root.pairing) return true
        const span = root.side === "fine" ? root.other.ugs - c.ugs : c.ugs - root.other.ugs
        return c.batch === root.other.batch && c.rpm === root.other.rpm && span >= (root.calib.minSpanUgs || 0)
    })

    signal shotChosen(double shotId, string side, bool newPair)

    function openFor(forSide: string, calibration: var): void {
        side = forSide
        calib = calibration
        newPair = false
        open()
    }

    parent: Overlay.overlay
    modal: true
    anchors.centerIn: parent
    width: Math.min(Theme.scaled(560), parent ? parent.width - Theme.scaled(40) : Theme.scaled(560))
    height: parent ? Math.min(implicitHeight, parent.height - Theme.scaled(40)) : implicitHeight
    padding: Theme.spacingLarge

    background: Rectangle {
        color: Theme.surfaceColor
        radius: Theme.cardRadius
        border.color: Theme.borderColor
        border.width: 1
    }

    contentItem: ColumnLayout {
        spacing: Theme.spacingMedium

        Text {
            Layout.fillWidth: true
            text: root.side === "fine" ? TranslationManager.translate("grindAnchorPicker.titleFine", "Choose the fine shot")
                                       : TranslationManager.translate("grindAnchorPicker.titleCoarse", "Choose the coarse shot")
            font: Theme.titleFont
            color: Theme.textColor
            wrapMode: Text.WordWrap
            Accessible.role: Accessible.Heading
            Accessible.name: text
        }
        Text {
            Layout.fillWidth: true
            text: !root.pairing
                ? (root.newPair ? TranslationManager.translate("grindAnchorPicker.newPair", "Starting again: this clears the other shot too.")
                                : TranslationManager.translate("grindAnchorPicker.any", "Good shots made with this equipment."))
                : root.side === "fine"
                ? TranslationManager.translate("grindAnchorPicker.finer", "Same beans as your coarse shot (%1), on a finer profile.").arg(root.other.bean)
                : TranslationManager.translate("grindAnchorPicker.coarser", "Same beans as your fine shot (%1), on a coarser profile.").arg(root.other.bean)
            font: Theme.bodyFont
            color: Theme.textSecondaryColor
            wrapMode: Text.WordWrap
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }
        Text {
            Layout.fillWidth: true
            visible: root.offered.length === 0
            text: root.pairing
                ? TranslationManager.translate("grindAnchorPicker.noPair", "No good shot fits yet. Make one with the same beans on a different profile, or start again.")
                : TranslationManager.translate("grindAnchorPicker.none", "No shot qualifies yet. It needs to be a good espresso with this equipment, on a profile in the UGS chart.")
            font: Theme.bodyFont
            color: Theme.textColor
            wrapMode: Text.WordWrap
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }

        ListView {
            id: shotList
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: Math.min(contentHeight, Theme.scaled(300))
            visible: root.offered.length > 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            spacing: Theme.scaled(6)
            model: root.offered
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool current: {
                    const mine = root.side === "fine" ? root.calib.fine : root.calib.coarse
                    return Boolean(mine) && mine.shotId === row.modelData.shotId
                }
                width: shotList.width
                height: rowText.implicitHeight + Theme.scaled(16)
                radius: Theme.scaled(8)
                color: Theme.cardBackgroundColor
                border.width: row.current ? 2 : 1
                border.color: row.current ? Theme.primaryColor : Theme.borderColor
                ColumnLayout {
                    id: rowText
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Theme.scaled(12)
                    spacing: Theme.scaled(2)
                    Text {
                        Layout.fillWidth: true
                        text: row.modelData.profileName + " · "
                            + TranslationManager.translate("grindAnchorPicker.grind", "grind %1").arg(row.modelData.setting)
                        font: Theme.bodyFont
                        color: Theme.textColor
                        elide: Text.ElideRight
                        Accessible.ignored: true
                    }
                    Text {
                        Layout.fillWidth: true
                        text: row.modelData.bean + " · "
                            + DateUtils.shotTimeLabel(row.modelData.timestamp, Qt.locale(), Settings.app.use12HourTime)
                        font: Theme.labelFont
                        color: Theme.textSecondaryColor
                        elide: Text.ElideRight
                        Accessible.ignored: true
                    }
                }
                AccessibleMouseArea {
                    anchors.fill: parent
                    accessibleName: [row.modelData.profileName, row.modelData.setting, row.modelData.bean].join(", ")
                    accessibleItem: row
                    onAccessibleClicked: {
                        root.shotChosen(row.modelData.shotId, root.side, root.newPair)
                        root.close()
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMedium
            AccessibleButton {
                visible: root.pairing
                text: TranslationManager.translate("grindAnchorPicker.startAgain", "Start again")
                accessibleName: TranslationManager.translate("grindAnchorPicker.startAgainAccessible", "Start again with a new pair of shots")
                onClicked: root.newPair = true
            }
            Item { Layout.fillWidth: true }
            AccessibleButton {
                text: TranslationManager.translate("common.button.cancel", "Cancel")
                accessibleName: text
                onClicked: root.close()
            }
        }
    }
}
