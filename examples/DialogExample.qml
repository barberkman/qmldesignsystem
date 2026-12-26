import QmlDesignSystem

DsButton {
    id: example

    signal removed()

    text: qsTr("Remove laptop")
    variant: "neutral"
    onClicked: dialog.open()

    DsDialog {
        id: dialog

        title: qsTr("Remove laptop?")
        text: qsTr("Its address and key are forgotten. The files on it stay where they are.")
        iconName: "trash-2"
        tone: "danger"
        acceptText: qsTr("Remove")
        acceptVariant: "danger"
        onAccepted: example.removed()
    }
}
