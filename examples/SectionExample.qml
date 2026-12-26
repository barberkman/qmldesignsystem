import QmlDesignSystem

DsSection {
    width: 480
    title: qsTr("Synced folders")
    description: qsTr("Each folder is copied one way.")
    actions: DsButton { text: qsTr("Add folder"); iconName: "plus"; variant: "secondary" }

    DsListItem {
        text: qsTr("Documents")
        subtitle: qsTr("Last synced today at 14:05")
        separator: true

        DsButton { text: qsTr("Sync"); size: "sm"; variant: "neutral" }
    }
    DsListItem {
        text: qsTr("Pictures")
        subtitle: qsTr("Not synced yet")

        DsButton { text: qsTr("Sync"); size: "sm"; variant: "neutral" }
    }
}
