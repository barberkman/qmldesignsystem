import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// A row of a list or of settings: a title, a subtitle, and controls at the right.
//
// The children go to the right end; put several into a Row. A row that does something when clicked
// has `interactive: true` and `onClicked`; a row that only holds controls keeps the default. It is as
// wide as its parent.
//
// Category: Layout
T.ItemDelegate {
    id: item

    // The text below the title. It wraps, and may have line breaks.
    property string subtitle
    // The icon before the title. See DsIcon.
    property string iconName
    // A short value at the right, when a control would be too much.
    property string trailingText
    // Reacts to the cursor and to clicks as a whole.
    property bool interactive: false
    // Draws a line below. The last row of a card has none.
    property bool separator: false
    default property alias trailing: trailingSlot.data

    width: parent ? parent.width : implicitWidth
    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Math.max(implicitContentHeight + topPadding + bottomPadding, 52)
    horizontalPadding: Theme.space.md
    verticalPadding: 10
    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.StrongFocus : Qt.NoFocus
    down: interactive && pressed
    opacity: enabled ? 1 : 0.45

    contentItem: RowLayout {
        spacing: Theme.space.md

        DsIcon {
            visible: item.iconName.length > 0
            name: item.iconName
            size: Theme.size.iconMd
            color: Theme.color.textMuted
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.space.xxs

            DsText {
                Layout.fillWidth: true
                text: item.text
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
            DsText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: item.subtitle
                variant: "small"
                color: Theme.color.textMuted
                wrapMode: Text.Wrap
            }
        }
        DsText {
            visible: text.length > 0
            text: item.trailingText
            variant: "small"
            color: Theme.color.textMuted
        }
        Row {
            id: trailingSlot

            visible: children.length > 0
            spacing: Theme.space.sm
        }
    }

    background: Item {
        Rectangle {
            anchors.fill: parent
            radius: Theme.radius.lg - Theme.space.xs
            visible: item.interactive && (item.hovered || item.down)
            color: item.down ? Theme.color.fillHover : Theme.color.fill
        }
        DsDivider {
            x: item.leftPadding
            y: parent.height - height
            width: parent.width - item.leftPadding - item.rightPadding
            visible: item.separator
        }
        FocusRing {
            anchors.margins: 0
            targetRadius: Theme.space.xs
            visible: item.interactive && item.visualFocus
        }
    }
}
