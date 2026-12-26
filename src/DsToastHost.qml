pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

// Shows short messages at the bottom of the window.
//
// An app has one, last in its window and with `anchors.fill: parent`, and calls
// `show({ text: qsTr("Saved"), tone: "success" })`. Errors stay until they are closed: `timeout: 0`.
// Clicks beside the messages reach what is behind it.
//
// Category: Feedback
Item {
    id: host

    // How many messages are shown at most; the oldest one makes room.
    property int maximumCount: 4
    // How many messages are shown.
    readonly property int count: toasts.count

    // Shows a message. `text` is needed; `tone` is "neutral", "accent", "success", "warning" or
    // "danger", and "neutral" when left out; `timeout` is in milliseconds, 5000 when left out, and 0
    // keeps the message until it is closed.
    function show(message: var) {
        if (toasts.count >= maximumCount)
            toasts.remove(0)
        toasts.append({
            message: String(message.text),
            tone: message.tone ?? "neutral",
            timeout: message.timeout ?? 5000
        })
    }

    ListModel {
        id: toasts
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.space.xl
        spacing: Theme.space.sm

        move: Transition {
            DsNumberAnimation { property: "y" }
        }
        add: Transition {
            DsNumberAnimation { property: "opacity"; from: 0; to: 1 }
        }

        Repeater {
            model: toasts

            Item {
                id: toast

                required property int index
                required property string message
                required property string tone
                required property int timeout

                anchors.horizontalCenter: parent?.horizontalCenter
                width: Math.min(row.implicitWidth + Theme.space.lg + Theme.space.sm,
                                host.width - Theme.space.xl * 2, 480)
                height: row.implicitHeight + Theme.space.sm * 2
                Accessible.role: Accessible.AlertMessage
                Accessible.name: message

                Elevation {
                    anchors.fill: parent
                }

                HoverHandler {
                    id: hover
                }

                // Not while someone may be reading it.
                Timer {
                    interval: toast.timeout
                    running: toast.timeout > 0 && !hover.hovered
                    onTriggered: toasts.remove(toast.index)
                }

                RowLayout {
                    id: row

                    anchors.verticalCenter: parent.verticalCenter
                    x: Theme.space.lg
                    width: parent.width - Theme.space.lg - Theme.space.sm
                    spacing: Theme.space.md

                    DsIcon {
                        visible: toast.tone !== "neutral"
                        name: toast.tone === "success" ? "circle-check"
                            : toast.tone === "warning" ? "triangle-alert"
                            : toast.tone === "danger" ? "circle-alert"
                            : "info"
                        size: Theme.size.iconMd
                        color: Theme.color.solid(toast.tone)
                    }
                    DsText {
                        Layout.fillWidth: true
                        text: toast.message
                        wrapMode: Text.Wrap
                    }
                    DsButton {
                        Layout.alignment: Qt.AlignTop
                        size: "sm"
                        variant: "ghost"
                        iconName: "x"
                        Accessible.name: qsTr("Close")
                        onClicked: toasts.remove(toast.index)
                    }
                }
            }
        }
    }
}
