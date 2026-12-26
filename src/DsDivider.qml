import QtQuick

// A line between two things.
//
// Give a horizontal one a width and a vertical one a height. Prefer space where that is enough.
//
// Category: Layout
Rectangle {
    // One of: Qt.Horizontal, Qt.Vertical.
    property int orientation: Qt.Horizontal

    implicitWidth: orientation === Qt.Vertical ? Theme.size.hairline : 100
    implicitHeight: orientation === Qt.Vertical ? 100 : Theme.size.hairline
    color: Theme.color.border
}
