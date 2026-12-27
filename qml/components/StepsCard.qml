pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Decenza
import "ProfileStepText.js" as ProfileStepText

// One line per step: a profile's plan on Profile Info, or what a shot did on Shot Review.
Rectangle {
    id: root

    property var profileSteps: []
    property var shotSteps: []  // a shot's phaseSummaries
    property bool collapsible: false  // a closed line until tapped
    property bool open: !collapsible

    function temperature(celsius: real): string {
        return Number(Theme.cToDisplay(celsius).toFixed(1)) + " " + Theme.tempUnitSuffix()
    }

    readonly property var lines: shotSteps.length > 0
        ? shotSteps.map(step => ({
            heading: ProfileStepText.heading(step.stepNumber, step.name),
            detail: ProfileStepText.measured(step, TranslationManager.translate, temperature)
        }))
        : profileSteps.map((step, index) => ({
            heading: ProfileStepText.heading(index + 1, step.name),
            detail: ProfileStepText.goal(step, TranslationManager.translate, temperature)
                + " " + ProfileStepText.ending(step, TranslationManager.translate)
        }))

    visible: lines.length > 0
    color: Theme.cardBackgroundColor
    radius: Theme.cardRadius
    implicitHeight: column.height + Theme.scaled(24)

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.scaled(12)
        spacing: Theme.scaled(8)

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: headerRow.implicitHeight

            RowLayout {
                id: headerRow
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: Theme.spacingSmall

                ColoredIcon {
                    visible: root.collapsible
                    source: "qrc:/icons/ArrowLeft.svg"
                    iconWidth: Theme.scaled(16)
                    iconHeight: Theme.scaled(16)
                    iconColor: Theme.primaryColor
                    rotation: root.open ? 270 : 180
                    Accessible.ignored: true
                }
                Text {
                    Layout.fillWidth: true
                    text: root.collapsible
                          ? TranslationManager.translate("stepsCard.shotTitle", "Steps and what ended each one")
                          : TranslationManager.translate("profileinfo.steps", "Steps")
                    font.family: Theme.titleFont.family
                    font.pixelSize: Theme.scaled(16)
                    font.bold: true
                    color: Theme.textColor
                    wrapMode: Text.Wrap
                    Accessible.ignored: root.collapsible
                }
            }
            AccessibleMouseArea {
                anchors.fill: parent
                visible: root.collapsible
                accessibleItem: headerRow
                accessibleName: TranslationManager.translate("stepsCard.shotTitle", "Steps and what ended each one")
                onAccessibleClicked: root.open = !root.open
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.open && root.shotSteps.length > 0
            text: TranslationManager.translate("stepsCard.shotNote", "Average values during each step")
            font: Theme.labelFont
            color: Theme.textSecondaryColor
            wrapMode: Text.Wrap
        }

        Rectangle {
            visible: root.open
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Theme.borderColor
        }

        Repeater {
            model: root.open ? root.lines : []

            delegate: Text {
                required property var modelData

                Layout.fillWidth: true
                // Keeps a number with its unit. An entity, because StyledText collapses U+00A0
                // itself to a plain space (Qt 6.12.1 qquickstyledtext.cpp:241).
                text: "<b>" + Theme.escapeHtml(modelData.heading) + "</b> "
                    + Theme.escapeHtml(modelData.detail).replace(/(\d) (?=[a-z°])/gi, "$1&nbsp;")
                textFormat: Text.StyledText
                font: Theme.bodyFont
                color: Theme.textColor
                wrapMode: Text.Wrap

                Accessible.role: Accessible.StaticText
                Accessible.name: modelData.heading + " " + modelData.detail
            }
        }
    }
}
