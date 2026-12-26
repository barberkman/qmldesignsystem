import QtQuick
import QmlDesignSystem

Row {
    id: example

    property int input: 17

    spacing: Theme.space.sm

    DsComboBox {
        // The values an app works with, and the texts for them.
        model: [
            { name: qsTr("DisplayPort"), code: 15 },
            { name: qsTr("HDMI 1"), code: 17 },
            { name: qsTr("HDMI 2"), code: 18 }
        ]
        textRole: "name"
        valueRole: "code"
        Accessible.name: qsTr("Input")
        Component.onCompleted: currentIndex = indexOfValue(example.input)
        onActivated: example.input = currentValue
    }
    DsComboBox {
        size: "sm"
        model: [qsTr("Newest first"), qsTr("Oldest first")]
        Accessible.name: qsTr("Order")
    }
}
