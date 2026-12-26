import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// One action of a DsMenu.
//
// While `visible` is false it takes no room.
//
// Category: Actions
T.MenuItem {
    id: item

    // The icon before the text. See DsIcon.
    property string iconName
    // Shows it in red, for what removes or deletes something. Such an entry comes last.
    property bool destructive: false

    readonly property color foreground: destructive ? Theme.color.dangerText : Theme.color.text

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: 34
    height: visible ? implicitHeight : 0
    leftPadding: Theme.space.md
    rightPadding: Theme.space.md
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    contentItem: RowLayout {
        spacing: Theme.space.md

        DsIcon {
            visible: item.iconName.length > 0
            name: item.iconName
            color: item.destructive ? item.foreground : Theme.color.textMuted
        }
        DsText {
            Layout.fillWidth: true
            text: item.text
            color: item.foreground
            elide: Text.ElideRight
        }
        DsIcon {
            visible: item.checkable && item.checked
            name: "check"
            color: Theme.color.accentText
        }
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: !item.highlighted && !item.hovered ? "transparent"
             : item.destructive ? Theme.color.dangerSoft
             : Theme.color.fill
    }
}
