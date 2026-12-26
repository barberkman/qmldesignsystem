import QtQuick
import QtQuick.Templates as T

// A bordered surface that holds what belongs together.
//
// Put one item into it, usually a Column or a layout with `width: parent.width`. Use
// `padding: Theme.space.xs` for a card of DsListItem rows. Do not put a card into a card.
//
// Category: Layout
T.Pane {
    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: Theme.space.lg

    background: Rectangle {
        radius: Theme.radius.lg
        color: Theme.color.surface
        border.width: Theme.size.hairline
        border.color: Theme.color.border
    }
}
