import QtQuick

// Text in one of the styles of the system.
//
// Use the variant for what the text is, not for its size. Second-rank text gets
// `color: Theme.color.textMuted`. Set `wrapMode: Text.WordWrap` and a width for running text, and
// `elide: Text.ElideRight` for names that can be long.
//
// Category: Foundations
Text {
    id: label

    // What the text is. "display" names a page, "title" a dialog, "heading" a section; "strong"
    // stands out from body text, "small" and "caption" explain something else.
    // One of: "display", "title", "heading", "body", "strong", "small", "caption".
    property string variant: "body"

    color: Theme.color.text
    linkColor: Theme.color.accentText
    font.family: Theme.font.family
    font.pixelSize: Theme.textStyle(variant).pixelSize
    font.weight: Theme.textStyle(variant).weight
    font.letterSpacing: Theme.textStyle(variant).letterSpacing
}
