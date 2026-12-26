import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// A question or a small form in front of the window.
//
// Put one item into it, usually a ColumnLayout of DsFormField; it gets the full width. For a question
// `title` and `text` are enough. Name the action on the button: "Remove", not "OK". Enter accepts,
// Escape rejects. Handle `onAccepted`. When a form opens, give its first field the focus in `onOpened`.
//
// Category: Overlays
T.Dialog {
    id: dialog

    // What it says below the title.
    property string text
    // An icon above the title, for questions. See DsIcon.
    property string iconName
    // The colour of the icon. One of: "neutral", "accent", "success", "warning", "danger".
    property string tone: "accent"
    // "sm" is for questions, "md" for forms. One of: "sm", "md", "lg".
    property string size: "sm"
    // The button that accepts. Empty for none.
    property string acceptText: qsTr("OK")
    // The button that rejects. Empty for none.
    property string rejectText: qsTr("Cancel")
    // Whether what was filled in can be accepted.
    property bool acceptEnabled: true
    // See DsButton.variant; "danger" for what cannot be undone.
    property string acceptVariant: "primary"
    default property alias content: slot.data

    function acceptIfEnabled() {
        if (acceptEnabled && acceptText.length > 0)
            accept()
    }

    parent: T.Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(size === "lg" ? 640 : size === "md" ? 500 : 400, parent ? parent.width - Theme.space.xl * 2 : 400)
    height: Math.min(implicitHeight, parent ? parent.height - Theme.space.lg * 2 : implicitHeight)
    implicitHeight: topPadding + bottomPadding + implicitContentHeight
                    + implicitHeaderHeight + implicitFooterHeight
    modal: true
    focus: true
    closePolicy: rejectText.length > 0 ? T.Popup.CloseOnEscape : T.Popup.NoAutoClose
    topPadding: body.implicitHeight > 0 ? Theme.space.lg : 0
    leftPadding: Theme.space.xl
    rightPadding: Theme.space.xl

    header: ColumnLayout {
        spacing: Theme.space.sm

        Rectangle {
            Layout.leftMargin: Theme.space.xl
            Layout.topMargin: Theme.space.xl
            Layout.bottomMargin: Theme.space.xs
            visible: dialog.iconName.length > 0
            implicitWidth: 40
            implicitHeight: 40
            radius: 20
            color: Theme.color.soft(dialog.tone)

            DsIcon {
                anchors.centerIn: parent
                name: dialog.iconName
                size: Theme.size.iconMd
                color: Theme.color.textOnSoft(dialog.tone)
            }
        }
        DsText {
            Layout.fillWidth: true
            Layout.leftMargin: Theme.space.xl
            Layout.rightMargin: Theme.space.xl
            Layout.topMargin: dialog.iconName.length > 0 ? 0 : Theme.space.xl
            text: dialog.title
            variant: "title"
            wrapMode: Text.WordWrap
            Accessible.role: Accessible.Heading
        }
        DsText {
            Layout.fillWidth: true
            Layout.leftMargin: Theme.space.xl
            Layout.rightMargin: Theme.space.xl
            visible: text.length > 0
            text: dialog.text
            color: Theme.color.textMuted
            wrapMode: Text.WordWrap
        }
    }

    // It scrolls when the window is too low for all of it.
    contentItem: Flickable {
        id: body

        implicitHeight: slot.implicitHeight
        contentWidth: width
        contentHeight: slot.implicitHeight
        interactive: contentHeight > height
        clip: interactive
        boundsBehavior: Flickable.StopAtBounds
        T.ScrollBar.vertical: DsScrollBar {}

        Keys.onReturnPressed: dialog.acceptIfEnabled()
        Keys.onEnterPressed: dialog.acceptIfEnabled()

        Slot {
            id: slot

            width: body.width
        }
    }

    footer: Item {
        implicitHeight: buttons.implicitHeight + Theme.space.xl * 2

        RowLayout {
            id: buttons

            anchors.right: parent.right
            anchors.rightMargin: Theme.space.xl
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width - Theme.space.xl * 2)
            spacing: Theme.space.sm

            DsButton {
                Layout.fillWidth: true
                visible: dialog.rejectText.length > 0
                variant: "neutral"
                text: dialog.rejectText
                onClicked: dialog.reject()
            }
            DsButton {
                Layout.fillWidth: true
                visible: dialog.acceptText.length > 0
                variant: dialog.acceptVariant
                text: dialog.acceptText
                enabled: dialog.acceptEnabled
                onClicked: dialog.accept()
            }
        }
    }

    background: Elevation {
        radius: Theme.radius.lg
    }

    T.Overlay.modal: Rectangle {
        color: Theme.color.scrim

        Behavior on opacity {
            DsNumberAnimation {}
        }
    }

    enter: Transition {
        DsNumberAnimation { property: "opacity"; from: 0; to: 1 }
        DsNumberAnimation { property: "scale"; from: 0.97; to: 1 }
    }
    exit: Transition {
        DsNumberAnimation { property: "opacity"; to: 0; duration: Theme.motion.fast }
    }
}
