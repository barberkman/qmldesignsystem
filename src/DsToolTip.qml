import QtQuick
import QtQuick.Templates as T

// A short text about the control under the cursor.
//
// Put it into the control and bind `visible` to the control's `hovered`. Nothing that is needed to
// use the control belongs here, as there is no tooltip on a touch screen.
//
// Category: Feedback
T.ToolTip {
    id: tip

    x: parent ? (parent.width - width) / 2 : 0
    y: -height - Theme.space.xs
    implicitWidth: Math.min(implicitContentWidth + leftPadding + rightPadding, 280)
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    margins: Theme.space.xs
    horizontalPadding: 10
    verticalPadding: 6
    delay: 500
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent | T.Popup.CloseOnReleaseOutsideParent

    contentItem: DsText {
        text: tip.text
        variant: "caption"
        color: Theme.color.canvas
        wrapMode: Text.WordWrap
    }

    background: Rectangle {
        radius: Theme.radius.md
        color: Theme.color.text
    }

    enter: Transition {
        DsNumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.motion.fast }
    }
    exit: Transition {
        DsNumberAnimation { property: "opacity"; to: 0; duration: Theme.motion.fast }
    }
}
