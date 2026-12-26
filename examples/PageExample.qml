import QtQuick
import QmlDesignSystem

DsPage {
    width: 560
    height: 320
    title: qsTr("Settings")
    description: qsTr("Changes apply immediately.")

    DsSection {
        title: qsTr("This PC")

        DsListItem {
            text: qsTr("Start with Windows")

            DsSwitch { checked: true; Accessible.name: qsTr("Start with Windows") }
        }
    }
}
