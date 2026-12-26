import QtQuick
import QmlDesignSystem

Row {
    spacing: Theme.space.sm

    DsSpinner {}
    DsText { text: qsTr("Connecting\u2026"); color: Theme.color.textMuted }
}
