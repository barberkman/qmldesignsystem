import QtQuick
import QmlDesignSystem

Column {
    id: example

    // Stands for a value of the app.
    property bool toSlave: true

    spacing: Theme.space.md

    DsSegmentedControl {
        model: [qsTr("To the laptop"), qsTr("From the laptop")]
        currentIndex: example.toSlave ? 0 : 1
        onActivated: (index) => example.toSlave = index === 0
        Accessible.name: qsTr("Direction")
    }
    DsSegmentedControl {
        size: "sm"
        model: [qsTr("Day"), qsTr("Week"), qsTr("Month")]
        currentIndex: 1
        Accessible.name: qsTr("Period")
    }
}
