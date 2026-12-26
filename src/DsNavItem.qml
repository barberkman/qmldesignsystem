import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// An entry of a sidebar that shows a page.
//
// Set `selected` from the page that is shown and change that page in `onClicked`. While `collapsed`,
// only the icon is there and the text is in a tooltip.
//
// Category: Navigation
T.AbstractButton {
    id: item

    // The icon before the text. See DsIcon.
    property string iconName
    // Whether its page is the one that is shown.
    property bool selected: false
    // Shows the icon alone.
    property bool collapsed: false

    implicitWidth: collapsed ? implicitHeight : implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Theme.size.controlMd
    leftPadding: Theme.space.md
    rightPadding: Theme.space.md
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45
    Accessible.name: text
    Accessible.selectable: true
    Accessible.selected: selected

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row

            anchors.verticalCenter: parent.verticalCenter
            x: item.collapsed ? (parent.width - width) / 2 : 0
            width: item.collapsed ? implicitWidth : parent.width
            spacing: Theme.space.md

            DsIcon {
                visible: item.iconName.length > 0
                name: item.iconName
                color: item.selected ? Theme.color.accentText : Theme.color.textMuted
            }
            DsText {
                Layout.fillWidth: true
                visible: !item.collapsed
                text: item.text
                font.weight: item.selected ? Font.DemiBold : Font.Normal
                color: item.selected ? Theme.color.accentText : Theme.color.text
                elide: Text.ElideRight
            }
        }
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: item.selected ? Theme.color.accentSoft
             : item.down ? Theme.color.fillHover
             : item.hovered ? Theme.color.fill
             : Qt.alpha(Theme.color.fill, 0)

        Behavior on color {
            ColorAnimation { duration: Theme.motion.fast }
        }

        FocusRing {
            visible: item.visualFocus
        }
    }

    DsToolTip {
        x: item.width + Theme.space.sm
        y: (item.height - height) / 2
        text: item.text
        visible: item.collapsed && item.hovered
    }
}
