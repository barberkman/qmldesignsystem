import QtQuick
import QtQuick.Templates as T

// One choice that is on or off, in a form or in a list of several.
//
// For a setting that applies right away use a DsSwitch.
//
// Category: Inputs
T.CheckBox {
    id: control

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Math.max(implicitIndicatorHeight, implicitContentHeight) + topPadding + bottomPadding
    verticalPadding: Theme.space.xs
    spacing: Theme.space.sm
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    indicator: Rectangle {
        readonly property bool filled: control.checkState !== Qt.Unchecked

        y: (control.height - height) / 2
        implicitWidth: 18
        implicitHeight: 18
        radius: Theme.radius.sm
        color: filled ? (control.hovered ? Theme.color.accentHover : Theme.color.accent) : Theme.color.surface
        border.width: filled ? 0 : Theme.size.hairline
        border.color: control.hovered ? Theme.color.textMuted : Theme.color.borderStrong

        DsIcon {
            anchors.centerIn: parent
            visible: parent.filled
            name: control.checkState === Qt.PartiallyChecked ? "minus" : "check"
            size: 14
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
