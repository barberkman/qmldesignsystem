pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// A choice from a list that opens.
//
// For two to four short choices use a DsSegmentedControl, which shows them all. Give it a list of
// strings, or a model with `textRole` and `valueRole`.
//
// Category: Inputs
T.ComboBox {
    id: box

    // "sm" is for rows and toolbars. One of: "sm", "md".
    property string size: "md"

    implicitWidth: 180
    implicitHeight: size === "sm" ? Theme.size.controlSm : Theme.size.controlMd
    leftPadding: size === "sm" ? Theme.space.sm : Theme.space.md
    rightPadding: leftPadding + Theme.size.iconSm + Theme.space.xs
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    contentItem: DsText {
        text: box.displayText
        variant: box.size === "sm" ? "small" : "body"
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: DsIcon {
        x: box.width - width - box.leftPadding + Theme.space.xs
        y: (box.height - height) / 2
        name: "chevron-down"
        color: Theme.color.textMuted
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: box.down ? Theme.color.fill : Theme.color.surface
        border.width: Theme.size.hairline
        border.color: box.hovered || box.down ? Theme.color.textMuted : Theme.color.borderStrong

        FocusRing {
            visible: box.visualFocus
        }
    }

    delegate: T.ItemDelegate {
        id: entry

        required property var model
        required property int index

        width: ListView.view ? ListView.view.width : implicitWidth
        implicitHeight: 34
        leftPadding: Theme.space.md
        rightPadding: Theme.space.md
        text: model[box.textRole] ?? model.modelData ?? ""
        highlighted: box.highlightedIndex === index
        hoverEnabled: box.hoverEnabled

        contentItem: RowLayout {
            spacing: Theme.space.sm

            DsText {
                Layout.fillWidth: true
                text: entry.text
                elide: Text.ElideRight
            }
            DsIcon {
                visible: box.currentIndex === entry.index
                name: "check"
                color: Theme.color.accentText
            }
        }
        background: Rectangle {
            radius: Theme.radius.md
            color: entry.highlighted ? Theme.color.fill : "transparent"
        }
    }

    popup: T.Popup {
        y: box.height + Theme.space.xs
        width: Math.max(box.width, 140)
        height: Math.min(implicitHeight, box.Window.height - topMargin - bottomMargin)
        implicitHeight: Math.min(implicitContentHeight, 320) + topPadding + bottomPadding
        margins: Theme.space.sm
        padding: Theme.space.xs

        contentItem: ListView {
            implicitHeight: contentHeight
            clip: true
            model: box.delegateModel
            currentIndex: box.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
            T.ScrollBar.vertical: DsScrollBar {}
        }

        background: Elevation {
            radius: Theme.radius.lg
        }

        enter: Transition {
            DsNumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.motion.fast }
        }
        exit: Transition {
            DsNumberAnimation { property: "opacity"; to: 0; duration: Theme.motion.fast }
        }
    }
}
