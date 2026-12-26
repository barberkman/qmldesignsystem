import QtQuick
import QtQuick.Templates as T

// A field for one line of text.
//
// Put it into a DsFormField, which gives it a label. Without one, set `Accessible.name`.
//
// Category: Inputs
T.TextField {
    id: field

    // "sm" is for rows and toolbars. One of: "sm", "md".
    property string size: "md"
    // Shows that the text cannot be used. Say why in DsFormField.errorText.
    property bool error: false

    implicitWidth: 200
    implicitHeight: size === "sm" ? Theme.size.controlSm : Theme.size.controlMd
    leftPadding: size === "sm" ? Theme.space.sm : Theme.space.md
    rightPadding: leftPadding
    verticalAlignment: TextInput.AlignVCenter
    color: Theme.color.text
    selectionColor: Theme.color.accent
    selectedTextColor: Theme.color.textOnAccent
    placeholderTextColor: Theme.color.textFaint
    selectByMouse: true
    font.family: Theme.font.family
    font.pixelSize: size === "sm" ? Theme.font.small.pixelSize : Theme.font.body.pixelSize
    opacity: enabled ? 1 : 0.45

    DsText {
        x: field.leftPadding
        width: field.width - field.leftPadding - field.rightPadding
        height: field.height
        verticalAlignment: Text.AlignVCenter
        visible: field.length === 0 && field.preeditText.length === 0
        text: field.placeholderText
        font: field.font
        color: field.placeholderTextColor
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: field.readOnly ? Theme.color.sunken : Theme.color.surface
        border.width: field.activeFocus ? Theme.size.focusRing : Theme.size.hairline
        border.color: field.error ? Theme.color.danger
                    : field.activeFocus ? Theme.color.accent
                    : field.readOnly ? Theme.color.border
                    : field.hovered ? Theme.color.textMuted
                    : Theme.color.borderStrong
    }
}
