import QtQuick
import QtQuick.Templates as T

// The scroll bar of a Flickable or a ListView: `T.ScrollBar.vertical: DsScrollBar {}`.
//
// It appears while something scrolls or the cursor is on it. DsPage has one already.
//
// Category: Navigation
T.ScrollBar {
    id: bar

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: 3
    minimumSize: 0.08
    visible: policy === T.ScrollBar.AlwaysOn || (policy === T.ScrollBar.AsNeeded && size < 1)

    contentItem: Rectangle {
        implicitWidth: 6
        implicitHeight: 6
        radius: 3
        color: bar.pressed ? Theme.color.textMuted : Theme.color.borderStrong
        opacity: bar.active || bar.policy === T.ScrollBar.AlwaysOn ? 0.75 : 0

        Behavior on opacity {
            DsNumberAnimation {}
        }
    }
}
