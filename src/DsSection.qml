import QtQuick
import QtQuick.Layouts

// A titled group: a heading, a description, buttons at the right, and a card with the content.
//
// The children go into the card, one below the other. The usual ones are DsListItem rows; for
// anything else set `padding: Theme.space.lg`. It is as wide as its parent.
//
// Category: Layout
Column {
    id: section

    // The heading.
    property string title
    // One or two sentences below the heading.
    property string description
    // The space between the edge of the card and the content.
    property real padding: Theme.space.xs
    // Controls beside the heading, usually one or two DsButton.
    property alias actions: actionRow.data
    default property alias content: contentColumn.data

    width: parent ? parent.width : implicitWidth
    spacing: Theme.space.md

    RowLayout {
        width: parent.width
        spacing: Theme.space.lg

        Column {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Theme.space.xs

            DsText {
                width: parent.width
                text: section.title
                variant: "heading"
                elide: Text.ElideRight
                Accessible.role: Accessible.Heading
            }
            DsText {
                width: parent.width
                visible: text.length > 0
                text: section.description
                variant: "small"
                color: Theme.color.textMuted
                wrapMode: Text.WordWrap
            }
        }
        Row {
            id: actionRow

            Layout.alignment: Qt.AlignBottom
            visible: children.length > 0
            spacing: Theme.space.sm
        }
    }

    DsCard {
        width: parent.width
        padding: section.padding

        Column {
            id: contentColumn

            width: parent.width
        }
    }
}
