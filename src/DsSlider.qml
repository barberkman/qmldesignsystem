import QtQuick
import QtQuick.Templates as T

// A value between `from` and `to`, where the rough position matters more than the number.
//
// For an exact number use a DsTextField with a validator. Handle `onMoved`, which only the user causes.
//
// Category: Inputs
T.Slider {
    id: control

    implicitWidth: horizontal ? 200 : 20
    implicitHeight: horizontal ? 20 : 200
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    background: Rectangle {
        x: control.horizontal ? 0 : (control.width - width) / 2
        y: control.horizontal ? (control.height - height) / 2 : 0
        width: control.horizontal ? control.width : 4
        height: control.horizontal ? 4 : control.height
        radius: 2
        color: Theme.color.fillPressed

        Rectangle {
            readonly property real reach: control.horizontal
                ? control.handle.x + control.handle.width / 2
                : control.height - control.handle.y - control.handle.height / 2

            y: control.horizontal ? 0 : parent.height - height
            width: control.horizontal ? reach : parent.width
            height: control.horizontal ? parent.height : reach
            radius: 2
            color: Theme.color.accent
        }
    }

    handle: Rectangle {
        x: control.horizontal ? control.visualPosition * (control.width - width) : (control.width - width) / 2
        y: control.horizontal ? (control.height - height) / 2 : control.visualPosition * (control.height - height)
        implicitWidth: 18
        implicitHeight: 18
        radius: 9
        color: control.pressed ? Theme.color.accentPressed : control.hovered ? Theme.color.accentHover : Theme.color.accent
        border.width: 3
        border.color: Theme.color.surface

        FocusRing {
            targetRadius: parent.radius
            visible: control.visualFocus
        }
    }
}
