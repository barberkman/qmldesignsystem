pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QmlDesignSystem

T.ApplicationWindow {
    id: window

    // Names of the examples: "Button" for ButtonExample.qml.
    required property list<string> examples
    property int currentIndex: 0

    width: 980
    height: 720
    minimumWidth: 720
    minimumHeight: 480
    visible: true
    title: qsTr("QML design system")
    color: Theme.color.canvas

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 220
            color: Theme.color.surface

            ListView {
                id: list

                anchors.fill: parent
                anchors.margins: Theme.space.md
                clip: true
                spacing: Theme.space.xxs
                boundsBehavior: Flickable.StopAtBounds
                model: window.examples
                T.ScrollBar.vertical: DsScrollBar {}

                delegate: DsNavItem {
                    required property string modelData
                    required property int index

                    width: list.width
                    text: modelData
                    selected: window.currentIndex === index
                    onClicked: window.currentIndex = index
                }
            }
            DsDivider {
                anchors.right: parent.right
                height: parent.height
                orientation: Qt.Vertical
            }
        }

        DsPage {
            Layout.fillWidth: true
            Layout.fillHeight: true
            title: "Ds" + window.examples[window.currentIndex]

            DsSegmentedControl {
                size: "sm"
                model: [qsTr("System"), qsTr("Light"), qsTr("Dark")]
                Accessible.name: qsTr("Colours")
                onActivated: (index) => Theme.mode = ["system", "light", "dark"][index]
            }
            Loader {
                source: "qrc:/qt/qml/Examples/" + window.examples[window.currentIndex] + "Example.qml"
            }
        }
    }
}
