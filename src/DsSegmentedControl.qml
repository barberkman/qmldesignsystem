pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T

// Two to four short choices side by side, of which one is on.
//
// `currentIndex` is the choice, and can be bound to a value of the app: a click changes it without
// ending the binding. Handle `onActivated`, which only the user causes. The left and right keys
// move the choice.
//
// Category: Inputs
T.TabBar {
    id: control

    // The texts, as a list of strings.
    property list<string> model
    // "sm" is for rows and toolbars. One of: "sm", "md".
    property string size: "md"

    // The user chose the text at this index.
    signal activated(int index)

    function choose(index: int) {
        if (index < 0 || index >= count || index === currentIndex)
            return
        setCurrentIndex(index)
        activated(index)
    }

    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: size === "sm" ? Theme.size.controlSm : Theme.size.controlMd
    padding: 3
    spacing: 2
    contentHeight: availableHeight // the bar centres the segments in it
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.PageTabList

    Keys.onLeftPressed: choose(currentIndex - 1)
    Keys.onRightPressed: choose(currentIndex + 1)

    contentItem: ListView {
        id: track

        readonly property real segmentWidth: (width - control.spacing * Math.max(control.count - 1, 0))
                                             / Math.max(control.count, 1)
        // All segments are as wide as the widest.
        implicitWidth: {
            let widest = 0
            for (let i = 0; i < control.count; ++i)
                widest = Math.max(widest, control.itemAt(i)?.implicitWidth ?? 0)
            return widest * control.count + control.spacing * Math.max(control.count - 1, 0)
        }

        model: control.contentModel
        currentIndex: control.currentIndex
        orientation: ListView.Horizontal
        spacing: control.spacing
        interactive: false
        highlightMoveDuration: Theme.motion.normal
        highlightMoveVelocity: -1
        highlightResizeDuration: 0

        highlight: Rectangle {
            radius: Theme.radius.md - control.padding + 1
            color: Theme.dark ? Theme.color.fillPressed : Theme.color.surface
            border.width: Theme.size.hairline
            border.color: Theme.dark ? Theme.color.fillPressed : Theme.color.border
        }
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: Theme.dark ? Theme.color.fill : Theme.color.fillHover

        FocusRing {
            visible: control.visualFocus
        }
    }

    Repeater {
        model: control.model

        T.TabButton {
            id: segment

            required property string modelData
            required property int index
            readonly property bool chosen: control.currentIndex === index

            width: track.segmentWidth
            height: track.height
            implicitWidth: implicitContentWidth + leftPadding + rightPadding
            leftPadding: control.size === "sm" ? 10 : 14
            rightPadding: leftPadding
            focusPolicy: Qt.NoFocus
            hoverEnabled: true
            text: modelData
            onClicked: control.activated(index)

            contentItem: DsText {
                text: segment.text
                variant: control.size === "sm" ? "small" : "body"
                font.weight: Font.Medium
                color: segment.chosen || segment.hovered ? Theme.color.text : Theme.color.textMuted
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}
