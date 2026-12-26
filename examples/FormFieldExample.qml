import QtQuick
import QtQuick.Layouts
import QmlDesignSystem

ColumnLayout {
    width: 420
    spacing: Theme.space.lg

    DsFormField {
        Layout.fillWidth: true
        label: qsTr("Name")

        DsTextField { placeholderText: qsTr("Laptop") }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.space.md

        DsFormField {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            label: qsTr("Address")
            helperText: qsTr("Shown in the settings of the other PC.")

            DsTextField { placeholderText: "192.168.1.20" }
        }
        DsFormField {
            Layout.preferredWidth: 130
            Layout.alignment: Qt.AlignTop
            label: qsTr("Port")
            errorText: port.acceptableInput ? "" : qsTr("From 1 to 65535.")

            DsTextField {
                id: port

                text: "0"
                error: !acceptableInput
                validator: IntValidator { bottom: 1; top: 65535 }
            }
        }
    }
}
