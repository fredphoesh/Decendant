import QtQuick

// Horizontal swipe detector with elastic bounce at the edges.
Item {
    id: swipeArea

    // False bounces instead of swiping.
    property bool canSwipeLeft: true
    property bool canSwipeRight: true

    // For the content to follow during a swipe.
    property real swipeOffset: 0

    // Configuration
    property real swipeThreshold: 80  // Minimum distance to trigger swipe
    // Decenza-Lab: when true, only a quick flick changes page; any slower sideways
    // movement is a drag (emitted as moved), however far it goes.
    property bool flickOnly: false
    // Finger speed at release that counts as a flick, in pixels per millisecond.
    property real flickSpeed: Theme.scaled(0.45)
    property var _samples: []   // recent [time ms, x] pairs
    property real maxBounceDistance: 40  // Max elastic bounce at edges

    property real startX: 0
    property real startY: 0
    property bool tracking: false
    property bool isHorizontalSwipe: false
    property bool directionDecided: false

    signal swipedLeft()   // next (newer)
    signal swipedRight()  // previous (older)
    signal tapped(real x, real y)  // for the accessibility graph readout
    signal moved(real x, real y)   // non-horizontal drag, for inspect scrub

    NumberAnimation {
        id: resetAnimation
        target: swipeArea
        property: "swipeOffset"
        to: 0
        duration: 200
        easing.type: Easing.OutCubic
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        // Only once the swipe is known to be horizontal.
        preventStealing: swipeArea.isHorizontalSwipe

        onPressed: function(mouse) {
            resetAnimation.stop()
            swipeArea.startX = mouse.x
            swipeArea.startY = mouse.y
            swipeArea.tracking = true
            swipeArea.isHorizontalSwipe = false
            swipeArea.directionDecided = false
            swipeArea.swipeOffset = 0
            swipeArea._samples = [[Date.now(), mouse.x]]
        }

        onPositionChanged: function(mouse) {
            if (!swipeArea.tracking) return

            var deltaX = mouse.x - swipeArea.startX
            var deltaY = mouse.y - swipeArea.startY

            if (!swipeArea.directionDecided && (Math.abs(deltaX) > 10 || Math.abs(deltaY) > 10)) {
                swipeArea.directionDecided = true
                swipeArea.isHorizontalSwipe = Math.abs(deltaX) > Math.abs(deltaY)
            }

            const now = Date.now()
            swipeArea._samples.push([now, mouse.x])
            while (swipeArea._samples.length > 2 && now - swipeArea._samples[0][0] > 100)
                swipeArea._samples.shift()

            if (swipeArea.flickOnly && swipeArea.directionDecided) {
                swipeArea.moved(mouse.x, mouse.y)
                return
            }

            if (swipeArea.isHorizontalSwipe) {
                if (deltaX > 0 && !swipeArea.canSwipeRight) {
                    swipeArea.swipeOffset = Math.min(deltaX * 0.3, swipeArea.maxBounceDistance)
                } else if (deltaX < 0 && !swipeArea.canSwipeLeft) {
                    swipeArea.swipeOffset = Math.max(deltaX * 0.3, -swipeArea.maxBounceDistance)
                } else {
                    swipeArea.swipeOffset = deltaX
                }
            } else if (swipeArea.directionDecided) {
                // preventStealing is false here, so a parent Flickable can still scroll.
                swipeArea.moved(mouse.x, mouse.y)
            }
        }

        onReleased: function(mouse) {
            if (!swipeArea.tracking) {
                swipeArea.isHorizontalSwipe = false
                return
            }
            swipeArea.tracking = false

            var deltaX = mouse.x - swipeArea.startX

            if (swipeArea.flickOnly) {
                // Only a fast, mostly sideways flick turns the page: speed over the
                // last ~100 ms before lift-off.
                const now = Date.now()
                const first = swipeArea._samples.length > 0 ? swipeArea._samples[0] : [now, mouse.x]
                const speed = (mouse.x - first[1]) / Math.max(16, now - first[0])
                const fast = Math.abs(speed) >= swipeArea.flickSpeed && Math.sign(speed) === Math.sign(deltaX)
                if (swipeArea.isHorizontalSwipe && fast && deltaX < 0 && swipeArea.canSwipeLeft)
                    swipeArea.swipedLeft()
                else if (swipeArea.isHorizontalSwipe && fast && deltaX > 0 && swipeArea.canSwipeRight)
                    swipeArea.swipedRight()
            } else if (swipeArea.isHorizontalSwipe) {
                if (deltaX < -swipeArea.swipeThreshold && swipeArea.canSwipeLeft) {
                    swipeArea.swipedLeft()
                } else if (deltaX > swipeArea.swipeThreshold && swipeArea.canSwipeRight) {
                    swipeArea.swipedRight()
                }
            }

            swipeArea.isHorizontalSwipe = false
            resetAnimation.start()
        }

        onClicked: function(mouse) {
            swipeArea.tapped(mouse.x, mouse.y)
        }

        onCanceled: {
            swipeArea.tracking = false
            swipeArea.isHorizontalSwipe = false
            resetAnimation.start()
        }
    }
}
