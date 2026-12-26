import QtQuick
import QtQuick.Templates as T

// A page that scrolls: its name, a description, and the content in one column.
//
// The children go below the description, one below the other, with `width: parent.width`. DsSection
// has that width already. Dialogs can be children too.
//
// Category: Layout
Item {
    id: page

    // The name of the page.
    property string title
    // One or two sentences below the name.
    property string description
    // How wide the column gets in a wide window.
    property real maximumWidth: 720
    default property alias content: contentColumn.data

    Flickable {
        id: flickable

        anchors.fill: parent
        contentWidth: width
        contentHeight: column.implicitHeight + Theme.space.xl + Theme.space.xxxl
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        T.ScrollBar.vertical: DsScrollBar {}

        Column {
            id: column

            x: Theme.space.xxl
            y: Theme.space.xl
            width: Math.min(flickable.width - Theme.space.xxl * 2, page.maximumWidth)
            spacing: Theme.space.xxl

            Column {
                width: parent.width
                spacing: Theme.space.xs

                DsText {
                    width: parent.width
                    text: page.title
                    variant: "display"
                    elide: Text.ElideRight
                    Accessible.role: Accessible.Heading
                }
                DsText {
                    width: parent.width
                    visible: text.length > 0
                    text: page.description
                    color: Theme.color.textMuted
                    wrapMode: Text.WordWrap
                }
            }

            Column {
                id: contentColumn

                width: parent.width
                spacing: Theme.space.xxl
            }
        }
    }
}
