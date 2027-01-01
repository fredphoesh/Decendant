import QtQuick
import Decenza

// The grind suggestion for one bean and profile on one equipment package, kept
// current (add-genius-grind-widget). A change to any input, to the shot history or to
// the package's calibration asks again, so a caller only binds them.
QtObject {
    id: root

    // False while the host is hidden or has nothing to ask about.
    property bool active: true
    property double packageId: 0
    property string roaster: ""
    property string coffee: ""
    property string roastDate: ""
    property string profileTitle: ""

    // A new bean, profile or package clears this at once; a history or calibration
    // refresh keeps it until the new one arrives, with pending set.
    property var computed: ({})
    property bool pending: false
    // A number the user or Claude set for this bean and profile (Decendant) stands in for
    // the calculated one, so every surface shows the same number.
    readonly property string planKey: LabPrefs.grindKey(root.roaster, root.coffee, root.profileTitle)
    readonly property var planned: root.profileTitle.length > 0
        ? LabPrefs.plannedGrind(root.planKey, root.packageId) : null
    readonly property var _chosen: root.planned ? root.planned[root.planned.by] : undefined
    readonly property var suggestion: root._chosen
        ? Object.assign({}, root.computed, { setting: root._chosen.setting, source: root.planned.by,
                                             startShotId: 0, startRpm: 0 })
        : root.computed
    property string _requestId: ""
    // A shot's advice that stands only for a while (holdUntil) is asked for again when it ends.
    readonly property Timer _holdEnds: Timer {
        readonly property double until: Number(root.computed.holdUntil || 0) * 1000
        running: root.active && until > 0
        interval: Math.max(1000, until - Date.now() + 1000)
        onTriggered: root.request()
    }

    // The host reads the package's grinder live, so editing it in place asks again.
    readonly property var _grinder: EquipmentService.packages.find(function(pkg) {
        return Number(pkg.id) === root.packageId
    }) ?? ({})
    // JSON, not a join: a name may contain any delimiter.
    readonly property string _identityKey: JSON.stringify([EquipmentService.ready, root.packageId, root.roaster,
                                                           root.coffee, root.roastDate, root.profileTitle,
                                                           root._grinder.grinderBrand ?? "",
                                                           root._grinder.grinderModel ?? "",
                                                           root._grinder.rpmCapable ?? false])
    // historyRevision moves on a saved, rated, edited or deleted shot; catalogRevision
    // when a profile's editor type or shape (its chart row) changes. Compared by
    // value, so the replicas' other notifications pass.
    readonly property string _requestKey: root.active + "|" + root._identityKey + "|"
                                          + HistoryService.historyRevision + "|"
                                          + LabPrefs.referenceShots + "|"
                                          + ProfileService.catalogRevision

    // A caller sets several inputs in a row; callLater with the same method runs it
    // once (qqmldelayedcallqueue.cpp:89-101). The new request is posted, so a reply
    // for the old inputs already queued would land first: drop its id here.
    // pending until request() runs, so the empty gap reads "working", not a reason.
    on_IdentityKeyChanged: {
        root.computed = ({})
        root._requestId = ""
        root.pending = true
    }
    on_RequestKeyChanged: Qt.callLater(root.request)
    Component.onCompleted: root.request()

    function request(): void {
        root._requestId = ""
        if (!root.active || !EquipmentService.ready || root.packageId <= 0
                || root.profileTitle.length === 0) {
            root.pending = false
            root.computed = ({})
            return
        }
        root.pending = true
        root._requestId = EquipmentService.requestGrindSuggestion(
            root.packageId, root.roaster, root.coffee, root.roastDate, root.profileTitle)
    }

    readonly property Connections _replies: Connections {
        target: EquipmentService
        function onGrindSuggestionReady(suggestion) {
            if (suggestion.requestId !== root._requestId) return
            root._requestId = ""
            root.pending = false
            root.computed = suggestion
        }
        function onGrindCalibrationChanged(packageId) {
            if (packageId === root.packageId) Qt.callLater(root.request)
        }
    }
}
