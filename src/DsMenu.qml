import QtQuick
import QtQuick.Templates as T

// A list of actions that opens from a button.
//
// Put it into the button that opens it, set `x` and `y` and call `open()`; or call `popup()` to
// open it at the cursor. Fill it with DsMenuItem and DsMenuSeparator.
//
// Category: Actions
T.Menu {
    id: menu

    implicitWidth: contentWidth + leftPadding + rightPadding
    implicitHeight: contentHeight + topPadding + bottomPadding
    // The widest entry decides.
    contentWidth: {
        let widest = 160
        for (let i = 0; i < count; ++i) {
            const entry = itemAt(i)
            if (entry && entry.implicitWidth > widest)
                widest = entry.implicitWidth
        }
        return Math.min(widest, 360)
    }
    margins: Theme.space.sm
    padding: Theme.space.xs

    delegate: DsMenuItem {}

    contentItem: ListView {
        implicitHeight: contentHeight
        model: menu.contentModel
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive
        currentIndex: menu.currentIndex
        T.ScrollBar.vertical: DsScrollBar {}
    }

    background: Elevation {
        radius: Theme.radius.lg
    }

    enter: Transition {
        DsNumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.motion.fast }
        DsNumberAnimation { property: "scale"; from: 0.97; to: 1; duration: Theme.motion.fast }
    }
    exit: Transition {
        DsNumberAnimation { property: "opacity"; to: 0; duration: Theme.motion.fast }
    }
}
