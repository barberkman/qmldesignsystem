import QtQuick
import QmlDesignSystem

Column {
    width: 280
    spacing: Theme.space.md

    DsText { text: qsTr("Above") }
    DsDivider { width: parent.width }
    DsText { text: qsTr("Below") }
}
