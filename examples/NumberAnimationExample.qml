import QtQuick
import QmlDesignSystem

Item {
    id: example

    property bool open: true

    width: 280
    height: 80

    Rectangle {
        width: example.open ? example.width : 60
        height: 32
        radius: Theme.radius.md
        color: Theme.color.accentSoft

        Behavior on width {
            DsNumberAnimation {}
        }
    }
    DsButton {
        anchors.bottom: parent.bottom
        size: "sm"
        variant: "neutral"
        text: example.open ? qsTr("Close") : qsTr("Open")
        onClicked: example.open = !example.open
    }
}
