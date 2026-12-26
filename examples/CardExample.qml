import QtQuick
import QmlDesignSystem

DsCard {
    width: 360

    Column {
        width: parent.width
        spacing: Theme.space.xs

        DsText { text: qsTr("Storage"); variant: "heading" }
        DsText {
            width: parent.width
            text: qsTr("Files are kept for 30 days after they were last opened.")
            color: Theme.color.textMuted
            wrapMode: Text.WordWrap
        }
    }
}
