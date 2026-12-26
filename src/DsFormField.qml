import QtQuick

// A label above a control, with a helper or an error text below.
//
// Put one item into it: a control, or a layout of controls. It gets the full width, and a control
// also gets the label as its accessible name.
//
// Category: Inputs
Column {
    id: field

    // What the control is for, in one or two words.
    property string label
    // What to know before filling it in.
    property string helperText
    // What is wrong. While there is one it takes the place of the helper text.
    property string errorText
    default property alias content: slot.data

    spacing: 6

    DsText {
        width: parent.width
        visible: text.length > 0
        text: field.label
        variant: "small"
        font.weight: Font.Medium
        elide: Text.ElideRight
        Accessible.ignored: true

        TapHandler {
            onTapped: {
                if (slot.item)
                    slot.item.forceActiveFocus(Qt.MouseFocusReason)
            }
        }
    }

    Slot {
        id: slot

        width: parent.width
        Component.onCompleted: {
            if (item && item.Accessible.name.length === 0)
                item.Accessible.name = Qt.binding(() => field.label)
        }
    }

    DsText {
        width: parent.width
        visible: text.length > 0
        text: field.errorText.length > 0 ? field.errorText : field.helperText
        variant: "caption"
        color: field.errorText.length > 0 ? Theme.color.dangerText : Theme.color.textMuted
        wrapMode: Text.WordWrap
    }
}
