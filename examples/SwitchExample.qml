import QtQuick
import QmlDesignSystem

Row {
    spacing: Theme.space.xl

    DsSwitch { checked: true; Accessible.name: qsTr("Sharing") }
    DsSwitch { text: qsTr("Sync automatically") }
    DsSwitch { checked: true; enabled: false; Accessible.name: qsTr("Locked") }
}
