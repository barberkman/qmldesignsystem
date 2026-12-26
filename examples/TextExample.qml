import QtQuick
import QmlDesignSystem

Column {
    width: 420
    spacing: Theme.space.sm

    DsText { text: qsTr("Display, for a page"); variant: "display" }
    DsText { text: qsTr("Title, for a dialog"); variant: "title" }
    DsText { text: qsTr("Heading, for a section"); variant: "heading" }
    DsText { text: qsTr("Strong, next to body text"); variant: "strong" }
    DsText {
        width: parent.width
        text: qsTr("Body, for everything without a reason to look different. Running text wraps at the width it gets.")
        wrapMode: Text.WordWrap
    }
    DsText { text: qsTr("Small, for descriptions"); variant: "small"; color: Theme.color.textMuted }
    DsText { text: qsTr("Caption, for helper texts"); variant: "caption"; color: Theme.color.textMuted }
}
