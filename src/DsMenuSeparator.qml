import QtQuick
import QtQuick.Templates as T

// A line between groups of a DsMenu.
//
// While `visible` is false it takes no room.
//
// Category: Actions
T.MenuSeparator {
    id: separator

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    height: visible ? implicitHeight : 0
    horizontalPadding: Theme.space.sm
    verticalPadding: Theme.space.xs

    contentItem: Rectangle {
        implicitWidth: 100
        implicitHeight: Theme.size.hairline
        color: Theme.color.border
    }
}
