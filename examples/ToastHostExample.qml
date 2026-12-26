import QtQuick
import QmlDesignSystem

Item {
    width: 480
    height: 220

    DsButton {
        text: qsTr("Save")
        onClicked: toasts.show({ text: qsTr("Saved"), tone: "success" })
    }

    // Last, so that it is in front of everything else.
    DsToastHost {
        id: toasts

        anchors.fill: parent
        Component.onCompleted: {
            show({ text: qsTr("Received holiday.jpg"), tone: "success" })
            show({ text: qsTr("The laptop did not answer."), tone: "danger", timeout: 0 })
        }
    }
}
