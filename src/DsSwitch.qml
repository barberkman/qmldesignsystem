import QtQuick
import QtQuick.Templates as T

// Turns something on or off right away.
//
// In a form that has to be saved use a DsCheckBox. Handle `onToggled`, which only the user causes,
// rather than `onCheckedChanged`.
//
// Category: Inputs
T.Switch {
    id: control

    implicitWidth: indicator.implicitWidth + (text.length > 0 ? implicitContentWidth + spacing : 0)
    implicitHeight: Math.max(indicator.implicitHeight, implicitContentHeight)
    spacing: Theme.space.sm
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    indicator: Rectangle {
        y: (control.height - height) / 2
        implicitWidth: 40
        implicitHeight: 22
        radius: height / 2
        color: control.checked ? (control.hovered ? Theme.color.accentHover : Theme.color.accent)
                               : (control.hovered ? Theme.color.textMuted : Theme.color.borderStrong)

        Behavior on color {
            ColorAnimation { duration: Theme.motion.fast }
        }

        Rectangle {
            x: 3 + control.visualPosition * (parent.width - width - 6)
            y: 3
            width: 16
            height: 16
            radius: 8
            color: control.checked ? Theme.color.textOnAccent : Theme.color.surface

            Behavior on x {
                enabled: !control.pressed
                DsNumberAnimation {}
            }
        }

        FocusRing {
            targetRadius: parent.radius
            visible: control.visualFocus
        }
    }

    contentItem: DsText {
        leftPadding: control.indicator.width + control.spacing
        visible: text.length > 0
        text: control.text
        verticalAlignment: Text.AlignVCenter
    }
}
