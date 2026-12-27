import QtQuick
import Decenza

// Native adapter for the shared bottom bar. Navigation stays with each page's
// backClicked handler.
SharedBottomBar {
    id: nativeBottomBar
    property bool compact: false
    barStyle: NativeBottomBarStyle { compact: nativeBottomBar.compact }
    interaction: NativeButtonInteraction {}
    // `color` is the fill as drawn (glass replaces barColor). A "transparent" one would
    // measure as black, so those pages use the page behind it.
    resolvedContentColor: Theme.contentColorOn(color.a > 0 ? color : Theme.backgroundColor,
                                               Theme.iconColor)
    backAccessibleName: TranslationManager.translate(
        "bottombar.button.back.accessible",
        "Back. Return to previous screen")
}
