import QtQuick
import QmlDesignSystem

Column {
    spacing: Theme.space.md

    Row {
        spacing: Theme.space.sm

        DsButton { text: qsTr("Upload"); iconName: "upload" }
        DsButton { text: qsTr("Add folder"); iconName: "plus"; variant: "secondary" }
        DsButton { text: qsTr("Change"); variant: "neutral" }
        DsButton { text: qsTr("Clear finished"); variant: "ghost" }
        DsButton { text: qsTr("Remove"); variant: "danger" }
    }
    Row {
        spacing: Theme.space.sm

        DsButton { text: qsTr("Test"); size: "sm" }
        DsButton { text: qsTr("Turn off"); size: "sm"; variant: "neutral" }
        DsButton { text: qsTr("Not now"); size: "sm"; variant: "neutral"; enabled: false }
        // With an icon alone, the name says what the button does.
        DsButton { iconName: "ellipsis"; size: "sm"; variant: "ghost"; Accessible.name: qsTr("More actions") }
    }
}
