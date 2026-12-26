import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// A button that starts an action.
//
// Say what happens in the text, with a verb: "Add folder", not "OK". One "primary" button per
// view at most. A button with only an icon needs an `Accessible.name`.
//
// Category: Actions
T.Button {
    id: button

    // How much it stands out. "primary" is the main action of a view, "secondary" the main action
    // of a section, "neutral" any other, "ghost" for toolbars and rows, "danger" for what cannot
    // be undone.
    // One of: "primary", "secondary", "neutral", "ghost", "danger".
    property string variant: "primary"
    // "sm" is for rows and toolbars. One of: "sm", "md".
    property string size: "md"
    // The icon before the text, or alone. See DsIcon.
    property string iconName

    QtObject {
        id: style

        readonly property bool small: button.size === "sm"
        readonly property bool iconOnly: button.text.length === 0
        readonly property color foreground: {
            switch (button.variant) {
            case "primary": return Theme.color.textOnAccent
            case "secondary": return Theme.color.accentText
            case "danger": return Theme.color.textOnDanger
            default: return Theme.color.text
            }
        }
        readonly property color background: {
            const c = Theme.color
            switch (button.variant) {
            case "primary": return button.down ? c.accentPressed : button.hovered ? c.accentHover : c.accent
            case "secondary": return button.down ? c.accentSoftPressed : button.hovered ? c.accentSoftHover : c.accentSoft
            case "danger": return button.down ? c.dangerPressed : button.hovered ? c.dangerHover : c.danger
            case "ghost": return button.down ? c.fillPressed : button.hovered ? c.fill : Qt.alpha(c.fill, 0)
            default: return button.down ? c.fillPressed : button.hovered ? c.fillHover : c.fill
            }
        }
    }

    implicitWidth: Math.max(implicitContentWidth + leftPadding + rightPadding, implicitHeight)
    implicitHeight: style.small ? Theme.size.controlSm : Theme.size.controlMd
    leftPadding: style.iconOnly ? 0 : style.small ? 10 : 14
    rightPadding: leftPadding
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row

            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            spacing: style.small ? 6 : Theme.space.sm

            DsIcon {
                visible: button.iconName.length > 0
                name: button.iconName
                color: style.foreground
            }
            DsText {
                Layout.fillWidth: true
                visible: !style.iconOnly
                text: button.text
                variant: style.small ? "small" : "body"
                font.weight: Font.Medium
                color: style.foreground
                elide: Text.ElideRight
            }
        }
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: style.background

        Behavior on color {
            ColorAnimation { duration: Theme.motion.fast }
        }

        FocusRing {
            visible: button.visualFocus
        }
    }
}
