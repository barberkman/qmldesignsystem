import QtQuick
import QmlDesignSystem

Column {
    DsRadioButton { text: qsTr("Keep files that only the destination has"); checked: true }
    DsRadioButton { text: qsTr("Move them to the Recycle Bin") }
}
