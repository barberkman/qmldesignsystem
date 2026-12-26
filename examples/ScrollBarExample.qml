import QtQuick
import QtQuick.Templates as T
import QmlDesignSystem

ListView {
    width: 240
    height: 140
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: 20
    T.ScrollBar.vertical: DsScrollBar { policy: T.ScrollBar.AlwaysOn }

    delegate: DsText {
        required property int index

        text: qsTr("Line %1").arg(index + 1)
        bottomPadding: Theme.space.sm
    }
}
