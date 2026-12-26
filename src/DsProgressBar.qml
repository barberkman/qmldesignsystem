import QtQuick
import QtQuick.Templates as T

// How far something has come, from 0 to 1.
//
// Use `indeterminate` while that is not known, or a DsSpinner where there is little room.
//
// Category: Feedback
T.ProgressBar {
    id: bar

    implicitWidth: 160
    implicitHeight: 6

    background: Rectangle {
        radius: height / 2
        color: Theme.color.fillHover
    }

    contentItem: Item {
        clip: true

        Rectangle {
            visible: !bar.indeterminate
            // Never narrower than it is high, or its round ends would break.
            width: bar.position > 0 ? Math.max(parent.width * bar.position, height) : 0
            height: parent.height
            radius: height / 2
            color: Theme.color.accent

            Behavior on width {
                DsNumberAnimation {}
            }
        }
        Rectangle {
            id: runner

            visible: bar.indeterminate
            width: parent.width * 0.35
            height: parent.height
            radius: height / 2
            color: Theme.color.accent

            NumberAnimation on x {
                running: bar.indeterminate && bar.visible
                loops: Animation.Infinite
                from: -runner.width
                to: bar.width
                duration: 1300
                easing.type: Easing.InOutQuad
            }
        }
    }
}
