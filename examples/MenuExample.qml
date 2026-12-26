import QtQuick
import QmlDesignSystem

DsButton {
    id: button

    iconName: "ellipsis"
    variant: "ghost"
    Accessible.name: qsTr("Actions for laptop")
    onClicked: menu.open()

    DsMenu {
        id: menu

        y: button.height + Theme.space.xs

        DsMenuItem { text: qsTr("Edit"); iconName: "pencil" }
        DsMenuItem { text: qsTr("Test connection"); iconName: "check" }
        DsMenuSeparator {}
        DsMenuItem { text: qsTr("Remove"); iconName: "trash-2"; destructive: true }
    }
}
