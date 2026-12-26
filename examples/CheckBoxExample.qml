import QtQuick
import QmlDesignSystem

Column {
    DsCheckBox { text: qsTr("Include subfolders"); checked: true }
    DsCheckBox { text: qsTr("Overwrite newer files") }
    DsCheckBox { text: qsTr("Follow links"); enabled: false }
}
