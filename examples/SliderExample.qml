import QtQuick
import QmlDesignSystem

DsSlider {
    width: 280
    value: 0.4
    Accessible.name: qsTr("Volume")
    onMoved: console.log("volume", value)
}
