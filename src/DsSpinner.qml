import QtQuick

// Turns while something is going on that has no known end.
//
// Say next to it what is going on, or set `Accessible.name`.
//
// Category: Feedback
DsIcon {
    id: spinner

    // Whether it is there and turns.
    property bool running: true

    name: "loader-circle"
    size: Theme.size.iconMd
    color: Theme.color.accent
    visible: running

    RotationAnimator on rotation {
        running: spinner.running && spinner.visible
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 900
    }
}
