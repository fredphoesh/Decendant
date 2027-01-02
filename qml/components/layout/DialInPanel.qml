pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Decenza

// The home screen's dialling-in boxes (Decendant): the last shots of the graph's bag and
// profile, ending with the one on the graph, or, right after a shot, the one question that
// keeps them true.
ColumnLayout {
    id: root

    required property real u
    required property color valueColor
    // EquipmentService.requestGrindTrail's answer for the shot on the graph.
    required property var trail
    // Whether that shot is the newest, and has a bean.
    property bool latest: true
    property bool hasBean: true
    // GrindSuggestionRequest.suggestion, for the ladder the question's number steps on.
    required property var suggestion
    // The grind that was advised before the shot, when it was not the one recorded; "" = no question.
    property string askSetting: ""
    property string recordedSetting: ""

    readonly property bool asking: root.askSetting !== ""
    readonly property bool hasContent: root.asking || root.boxes.length > 0
    property bool choosing: false
    property string candidate: ""
    onAskSettingChanged: root.choosing = false

    readonly property bool dialledIn: root.trail.dialledIn === true
    // Only shots really pulled, never advice: NEXT GRIND is the one place for that.
    readonly property var boxes: (root.trail.trail || []).map((shot, i, all) => root.boxFor(shot, i === all.length - 1))

    function boxFor(shot: var, onGraph: bool): var {
        const box = { setting: String(shot.setting || "") || "–", framed: onGraph, note: "–", tint: Theme.textSecondaryColor }
        if (shot.call === "good") {
            box.tint = Theme.successColor
            box.note = shot.onReference === true ? TranslationManager.translate("lab.dial.match", "match")
                                                 : TranslationManager.translate("lab.dial.onTarget", "on target")
        } else if (shot.call === "tooFine") {
            box.tint = Theme.temperatureColor
            box.note = shot.hold ? TranslationManager.translate("lab.dial.bitSlow", "a bit slow")
                                 : TranslationManager.translate("lab.dial.tooSlow", "too slow")
        } else if (shot.call === "tooCoarse") {
            box.tint = Theme.flowColor
            box.note = shot.hold ? TranslationManager.translate("lab.dial.bitFast", "a bit fast")
                                 : TranslationManager.translate("lab.dial.tooFast", "too fast")
        }
        return box
    }

    readonly property string caption: {
        if (root.choosing) return TranslationManager.translate("lab.dial.whatWasIt", "What did you grind at?")
        if (root.asking) return TranslationManager.translate("lab.dial.didYou", "Did you grind at %1?").arg(root.askSetting)
        if (root.latest && Number(root.trail.ageingDays || 0) > 0)
            return TranslationManager.translate("lab.dial.ageing", "Beans ageing: %1% faster in %2 days")
                .arg(root.trail.ageingPercent).arg(root.trail.ageingDays)
        if (root.dialledIn)
            return Number(root.trail.dialledInAfter || 0) > 0
                ? TranslationManager.translate("lab.dial.dialledInAfter", "Dialled in after %1 shots").arg(root.trail.dialledInAfter)
                : TranslationManager.translate("lab.dial.dialledIn", "Dialled in")
        if (!root.latest) return TranslationManager.translate("lab.dial.upToHere", "This shot and the ones before it")
        return root.hasBean ? TranslationManager.translate("lab.dial.lastShots", "Your last shots of this bean")
                            : TranslationManager.translate("lab.dial.lastProfileShots", "Your last shots of this profile")
    }

    // The user's answer: the grind the shot was really made at.
    signal answered(string setting)

    function step(n: int): void {
        const ladder = root.suggestion.ladder || []
        const at = ladder.indexOf(root.candidate)
        if (at >= 0 && at + n >= 0 && at + n < ladder.length) { root.candidate = String(ladder[at + n]); return }
        // Off the ladder: plain numbers can still be stepped.
        const size = Number(root.suggestion.step || 0) > 0 ? Number(root.suggestion.step) : 0.5
        if (/^\d+(\.\d+)?$/.test(root.candidate))
            root.candidate = String(Math.round(Math.max(0, Number(root.candidate) + n * size) * 100) / 100)
    }

    spacing: 5 * root.u

    component Choice: Rectangle {
        id: choice
        required property string label
        property bool filled: false
        property string accessibleName: label
        signal picked()
        Layout.fillWidth: true
        Layout.preferredHeight: 44 * root.u
        radius: 7 * root.u
        color: filled ? root.valueColor : Theme.backgroundColor
        border.color: filled ? root.valueColor : Theme.borderColor
        border.width: Math.max(1, root.u)
        Text {
            anchors.centerIn: parent
            width: parent.width - 8 * root.u
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 9 * root.u
            text: choice.label
            color: choice.filled ? Theme.backgroundColor : Theme.textColor
            font.family: Theme.bodyFont.family
            font.pixelSize: 15 * root.u
            font.bold: true
            Accessible.ignored: true
        }
        AccessibleTapHandler {
            anchors.fill: parent
            accessibleName: choice.accessibleName
            onAccessibleClicked: choice.picked()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.borderColor
    }
    Text {
        Layout.fillWidth: true
        text: root.caption
        color: root.asking ? Theme.textColor : Theme.textSecondaryColor
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 9 * root.u
        font.family: Theme.bodyFont.family
        font.pixelSize: (root.asking ? 14 : 12) * root.u
        font.bold: root.asking
    }

    RowLayout {
        Layout.fillWidth: true
        visible: !root.asking
        spacing: 6 * root.u
        uniformCellSizes: true
        Repeater {
            model: root.asking ? [] : root.boxes
            delegate: Rectangle {
                id: box
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredHeight: 44 * root.u
                radius: 7 * root.u
                color: Theme.backgroundColor
                border.color: box.modelData.framed ? box.modelData.tint : "transparent"
                border.width: Math.max(1, root.u)
                Accessible.role: Accessible.StaticText
                Accessible.name: box.modelData.setting + ", " + box.modelData.note
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 4 * root.u
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 9 * root.u
                        text: box.modelData.setting
                        color: box.modelData.framed ? box.modelData.tint : Theme.textColor
                        font.family: Theme.bodyFont.family
                        font.pixelSize: 18 * root.u
                        font.bold: true
                        Accessible.ignored: true
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 8 * root.u
                        text: box.modelData.note
                        color: box.modelData.tint
                        font.family: Theme.bodyFont.family
                        font.pixelSize: 12 * root.u
                        Accessible.ignored: true
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: root.asking && !root.choosing
        spacing: 6 * root.u
        uniformCellSizes: true
        Choice {
            label: TranslationManager.translate("lab.dial.yes", "Yes, %1").arg(root.askSetting)
            filled: true
            onPicked: root.answered(root.askSetting)
        }
        Choice {
            label: TranslationManager.translate("lab.dial.no", "No")
            onPicked: {
                root.candidate = root.recordedSetting !== "" ? root.recordedSetting : root.askSetting
                root.choosing = true
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: root.asking && root.choosing
        spacing: 6 * root.u
        Choice {
            label: "\u2212"
            Layout.preferredWidth: 48 * root.u
            accessibleName: TranslationManager.translate("lab.dial.lower", "Lower the grind number")
            onPicked: root.step(-1)
        }
        Choice {
            label: root.candidate
            accessibleName: TranslationManager.translate("lab.dial.save", "Save %1 as the grind of this shot").arg(root.candidate)
            filled: true
            Layout.preferredWidth: 74 * root.u
            onPicked: root.answered(root.candidate)
        }
        Choice {
            label: "+"
            Layout.preferredWidth: 48 * root.u
            accessibleName: TranslationManager.translate("lab.dial.higher", "Raise the grind number")
            onPicked: root.step(1)
        }
    }
}
