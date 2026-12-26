import QtQuick
import QtQuick.Templates as T

// A field for several lines of text.
//
// It grows with its text; give it a `height` or put it into a Flickable to limit that.
//
// Category: Inputs
T.TextArea {
    id: area

    // Shows that the text cannot be used. Say why in DsFormField.errorText.
    property bool error: false

    implicitWidth: 240
    implicitHeight: Math.max(contentHeight + topPadding + bottomPadding, 84)
    leftPadding: Theme.space.md
    rightPadding: Theme.space.md
    topPadding: Theme.space.sm
    bottomPadding: Theme.space.sm
    wrapMode: TextEdit.Wrap
    color: Theme.color.text
    selectionColor: Theme.color.accent
    selectedTextColor: Theme.color.textOnAccent
    placeholderTextColor: Theme.color.textFaint
    selectByMouse: true
    font.family: Theme.font.family
    font.pixelSize: Theme.font.body.pixelSize
    opacity: enabled ? 1 : 0.45

    DsText {
        x: area.leftPadding
        y: area.topPadding
        width: area.width - area.leftPadding - area.rightPadding
        visible: area.length === 0 && area.preeditText.length === 0
        text: area.placeholderText
        font: area.font
        color: area.placeholderTextColor
        wrapMode: Text.WordWrap
        Accessible.ignored: true
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: area.readOnly ? Theme.color.sunken : Theme.color.surface
        border.width: area.activeFocus ? Theme.size.focusRing : Theme.size.hairline
        border.color: area.error ? Theme.color.danger
                    : area.activeFocus ? Theme.color.accent
                    : area.readOnly ? Theme.color.border
                    : area.hovered ? Theme.color.textMuted
                    : Theme.color.borderStrong
    }
}
