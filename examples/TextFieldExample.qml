import QtQuick
import QmlDesignSystem

Column {
    spacing: Theme.space.md

    DsTextField { width: 280; placeholderText: qsTr("Search"); Accessible.name: qsTr("Search") }
    DsTextField { width: 280; text: "C:\\Users\\me\\Documents"; readOnly: true; Accessible.name: qsTr("Folder") }
    DsTextField { width: 280; text: "192.168.1"; error: true; Accessible.name: qsTr("Address") }
    DsTextField { width: 120; size: "sm"; text: "47600"; Accessible.name: qsTr("Port") }
}
