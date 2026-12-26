import QtQuick
import QtQuick.Templates as T

// One of several choices, of which one is on.
//
// Radio buttons in the same parent belong together. Use them when each choice needs a sentence; for
// short ones a DsSegmentedControl is easier to read.
//
// Category: Inputs
T.RadioButton {
    id: control

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Math.max(implicitIndicatorHeight, implicitContentHeight) + topPadding + bottomPadding
    verticalPadding: Theme.space.xs
    spacing: Theme.space.sm
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    indicator: Rectangle {
        y: (control.height - height) / 2
        implicitWidth: 18
        implicitHeight: 18
        radius: 9
        color: control.checked ? (control.hovered ? Theme.color.accentHover : Theme.color.accent) : Theme.color.surface
        border.width: control.checked ? 0 : Theme.size.hairline
        border.color: control.hovered ? Theme.color.textMuted : Theme.color.borderStrong

        Rectangle {
            anchors.centerIn: parent
            visible: control.checked
            width: 8
            height: 8
            radius: 4
            color: Theme.color.textOnAccent
        }
        FocusRing {
            targetRadius: parent.radius
            visible: control.visualFocus
        }
    }

    contentItem: DsText {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }
}
