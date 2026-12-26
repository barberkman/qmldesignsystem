import QtQuick

// A status in one or two words.
//
// The text has to say it without the colour. For something to click use a DsButton.
//
// Category: Feedback
Rectangle {
    id: badge

    // The status.
    property string text
    // What the status means. One of: "neutral", "accent", "success", "warning", "danger".
    property string tone: "neutral"

    implicitWidth: label.implicitWidth + 9 * 2
    implicitHeight: 22
    radius: height / 2
    color: Theme.color.soft(tone)
    Accessible.role: Accessible.StaticText
    Accessible.name: text

    DsText {
        id: label

        anchors.centerIn: parent
        width: Math.min(implicitWidth, badge.width - 9 * 2)
        text: badge.text
        variant: "caption"
        font.weight: Font.Medium
        color: Theme.color.textOnSoft(badge.tone)
        elide: Text.ElideRight
    }
}
