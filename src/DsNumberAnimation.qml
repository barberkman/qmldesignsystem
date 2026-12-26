import QtQuick

// The animation for anything that moves, grows or fades, so all of it moves alike.
//
// Category: Foundations
NumberAnimation {
    duration: Theme.motion.normal
    easing.type: Easing.OutCubic
}
