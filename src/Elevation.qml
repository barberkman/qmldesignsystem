pragma ComponentBehavior: Bound
import QtQuick

// The background of what floats: a raised surface with a soft shadow. The shadow is a few
// rectangles rather than an effect, so it also works where there is no GPU.
Item {
    id: elevation

    property real radius: Theme.radius.lg

    Repeater {
        model: 6

        Rectangle {
            required property int index

            anchors.fill: parent
            anchors.margins: -index * 2
            anchors.topMargin: -index * 2 + 5
            anchors.bottomMargin: -index * 2 - 5
            radius: elevation.radius + index * 2
            color: "#000000"
            opacity: Theme.dark ? 0.07 : 0.022
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: elevation.radius
        color: Theme.color.raised
        border.width: Theme.size.hairline
        border.color: Theme.color.border
    }
}
