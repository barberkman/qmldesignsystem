import QtQuick
import QmlDesignSystem

DsCard {
    width: 480
    padding: Theme.space.xs

    Column {
        width: parent.width

        DsListItem {
            text: qsTr("Share keyboard and mouse")
            subtitle: qsTr("Turn off to disconnect from every PC.")
            separator: true

            DsSwitch { checked: true; Accessible.name: qsTr("Share keyboard and mouse") }
        }
        DsListItem {
            text: qsTr("Laptop")
            subtitle: "192.168.1.20"
            iconName: "laptop"
            separator: true

            DsBadge { text: qsTr("Connected"); tone: "success"; anchors.verticalCenter: parent.verticalCenter }
            DsButton { text: qsTr("Edit"); size: "sm"; variant: "neutral" }
        }
        // The whole row can be clicked.
        DsListItem {
            text: qsTr("Received files")
            trailingText: qsTr("12 files")
            interactive: true
            onClicked: console.log("open the folder")
        }
    }
}
