import QtQuick

// The ring around the control that has the keyboard focus. Goes into the control's background.
Rectangle {
    // The corner radius of what it surrounds.
    property real targetRadius: Theme.radius.md

    anchors.fill: parent
    anchors.margins: -(Theme.size.focusRing + 1)
    radius: targetRadius + Theme.size.focusRing + 1
    color: "transparent"
    border.width: Theme.size.focusRing
    border.color: Theme.color.accent
}
