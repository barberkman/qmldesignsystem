import QtQuick
import QmlDesignSystem

Row {
    spacing: Theme.space.sm

    DsBadge { text: qsTr("Waiting") }
    DsBadge { text: qsTr("New"); tone: "accent" }
    DsBadge { text: qsTr("Connected"); tone: "success" }
    DsBadge { text: qsTr("Not ready"); tone: "warning" }
    DsBadge { text: qsTr("Failed"); tone: "danger" }
}
