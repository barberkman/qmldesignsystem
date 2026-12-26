import QtQuick

// An icon by name, from the Lucide set.
//
// Controls with an `iconName` show their icon themselves. An icon that says something its
// surroundings do not needs an `Accessible.name`.
//
// Category: Foundations
Text {
    id: icon

    // The name of the icon, as on lucide.dev, such as "folder" or "trash-2".
    property string name
    // Width and height.
    property real size: Theme.size.iconSm

    width: size
    height: size
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    text: Icons.glyph(name)
    textFormat: Text.PlainText
    color: Theme.color.text
    font.family: Icons.family
    font.pixelSize: size
    Accessible.ignored: Accessible.name.length === 0
}
