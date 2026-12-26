import QtQuick

// Holds one item, usually a control or a layout, and stretches it to the full width.
Item {
    id: slot

    readonly property Item item: children.length > 0 ? children[0] : null

    implicitWidth: item ? item.implicitWidth : 0
    implicitHeight: item ? item.implicitHeight : 0

    Binding {
        target: slot.item
        when: slot.item !== null
        property: "width"
        value: slot.width
    }
}
