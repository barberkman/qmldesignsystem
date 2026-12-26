import QtQuick
import QmlDesignSystem

Row {
    spacing: Theme.space.lg

    DsIcon { name: "folder" }
    DsIcon { name: "monitor"; size: Theme.size.iconMd }
    DsIcon { name: "refresh-cw"; size: Theme.size.iconMd; color: Theme.color.textMuted }
    DsIcon { name: "triangle-alert"; size: 28; color: Theme.color.warning; Accessible.name: qsTr("Warning") }
}
