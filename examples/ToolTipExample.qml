import QtQuick
import QmlDesignSystem

DsButton {
    id: button

    iconName: "refresh-cw"
    variant: "neutral"
    Accessible.name: qsTr("Refresh")

    DsToolTip {
        text: button.Accessible.name
        visible: button.hovered
    }
}
