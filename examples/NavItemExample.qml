pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QmlDesignSystem

RowLayout {
    id: example

    readonly property var pages: [
        { title: qsTr("Settings"), icon: "settings" },
        { title: qsTr("Files"), icon: "files" },
        { title: qsTr("Sync"), icon: "folder-sync" }
    ]
    property int currentIndex: 0

    spacing: Theme.space.xxl

    ColumnLayout {
        Layout.preferredWidth: 180
        spacing: Theme.space.xxs

        Repeater {
            model: example.pages

            DsNavItem {
                required property var modelData
                required property int index

                Layout.fillWidth: true
                text: modelData.title
                iconName: modelData.icon
                selected: example.currentIndex === index
                onClicked: example.currentIndex = index
            }
        }
    }
    ColumnLayout {
        spacing: Theme.space.xxs

        Repeater {
            model: example.pages

            DsNavItem {
                required property var modelData
                required property int index

                collapsed: true
                text: modelData.title
                iconName: modelData.icon
                selected: example.currentIndex === index
                onClicked: example.currentIndex = index
            }
        }
    }
}
