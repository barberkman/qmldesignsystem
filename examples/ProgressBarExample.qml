import QtQuick
import QmlDesignSystem

Column {
    spacing: Theme.space.lg

    DsProgressBar { width: 280; value: 0.6; Accessible.name: qsTr("Uploading") }
    DsProgressBar { width: 280; indeterminate: true; Accessible.name: qsTr("Connecting") }
}
