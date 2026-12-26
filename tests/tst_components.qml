import QtQuick
import QtQuick.Layouts
import QtTest
import QmlDesignSystem

Item {
    id: root

    width: 800
    height: 600

    Component {
        id: spyComponent
        SignalSpy {}
    }

    component Case: TestCase {
        when: windowShown

        function watch(object, signalName) {
            return createTemporaryObject(spyComponent, root, { target: object, signalName: signalName })
        }
    }

    Component {
        id: buttonComponent
        DsButton {}
    }

    Case {
        name: "DsButton"

        function test_click() {
            const button = createTemporaryObject(buttonComponent, root, { text: "Save" })
            const spy = watch(button, "clicked")
            mouseClick(button)
            compare(spy.count, 1)
            button.enabled = false
            mouseClick(button)
            compare(spy.count, 1)
        }

        function test_iconOnlyIsSquare() {
            const button = createTemporaryObject(buttonComponent, root, { iconName: "x", size: "sm" })
            compare(button.width, button.height)
        }

        function test_longTextStaysInside() {
            const button = createTemporaryObject(buttonComponent, root,
                { text: "A text that is much longer than the button may be", iconName: "plus", width: 120 })
            const row = button.contentItem.children[0]
            verify(row.width <= button.availableWidth)
        }
    }

    Component {
        id: segmentedComponent

        DsSegmentedControl {
            property int value: 1

            model: ["One", "Two", "Three"]
            currentIndex: value
        }
    }

    Case {
        name: "DsSegmentedControl"

        function test_startsAtItsBinding() {
            const control = createTemporaryObject(segmentedComponent, root)
            compare(control.count, 3)
            compare(control.currentIndex, 1)
        }

        function test_clickKeepsTheBinding() {
            const control = createTemporaryObject(segmentedComponent, root)
            const spy = watch(control, "activated")
            waitForPolish(control.contentItem)
            mouseClick(control, control.width - 10, control.height / 2)
            compare(control.currentIndex, 2)
            compare(spy.count, 1)
            compare(spy.signalArguments[0][0], 2)
            control.value = 0
            compare(control.currentIndex, 0)
            compare(spy.count, 1) // only the user activates
        }

        function test_keys() {
            const control = createTemporaryObject(segmentedComponent, root)
            const spy = watch(control, "activated")
            control.forceActiveFocus()
            keyClick(Qt.Key_Right)
            compare(control.currentIndex, 2)
            keyClick(Qt.Key_Right)
            compare(control.currentIndex, 2)
            compare(spy.count, 1)
            keyClick(Qt.Key_Left)
            compare(control.currentIndex, 1)
        }

        function test_segmentsFillTheWidth() {
            const control = createTemporaryObject(segmentedComponent, root, { width: 400 })
            const last = control.itemAt(2)
            fuzzyCompare(last.x + last.width, control.availableWidth, 0.01)
        }
    }

    Component {
        id: formFieldComponent

        DsFormField {
            property alias input: textField

            width: 300
            label: "Name"
            helperText: "Any name."

            DsTextField {
                id: textField
            }
        }
    }

    Case {
        name: "DsFormField"

        function test_controlGetsWidthAndName() {
            const field = createTemporaryObject(formFieldComponent, root)
            compare(field.input.width, 300)
            compare(field.input.Accessible.name, "Name")
            field.label = "Address"
            compare(field.input.Accessible.name, "Address")
        }

        function test_labelFocusesTheControl() {
            const field = createTemporaryObject(formFieldComponent, root)
            mouseClick(field, 5, 5)
            verify(field.input.activeFocus)
        }

        function test_errorReplacesHelper() {
            const field = createTemporaryObject(formFieldComponent, root)
            const helper = field.children[field.children.length - 1]
            compare(helper.text, "Any name.")
            field.errorText = "Taken."
            compare(helper.text, "Taken.")
        }
    }

    Component {
        id: dialogComponent

        DsDialog {
            property alias input: textField

            title: "Rename"

            ColumnLayout {
                DsTextField {
                    id: textField
                    Layout.fillWidth: true
                }
            }
        }
    }

    Case {
        name: "DsDialog"

        function openDialog(properties) {
            const dialog = createTemporaryObject(dialogComponent, root, properties)
            dialog.open()
            tryCompare(dialog, "opened", true)
            dialog.input.forceActiveFocus()
            return dialog
        }

        function test_contentGetsTheWidth() {
            const dialog = openDialog({})
            compare(dialog.width, 400)
            compare(dialog.input.width, 400 - dialog.leftPadding - dialog.rightPadding)
        }

        function test_enterAccepts() {
            const dialog = openDialog({ acceptEnabled: false })
            const spy = watch(dialog, "accepted")
            keyClick(Qt.Key_Return)
            compare(spy.count, 0)
            verify(dialog.opened)
            dialog.acceptEnabled = true
            keyClick(Qt.Key_Return)
            compare(spy.count, 1)
            tryCompare(dialog, "visible", false)
        }

        function test_escapeRejects() {
            const dialog = openDialog({})
            const spy = watch(dialog, "rejected")
            keyClick(Qt.Key_Escape)
            compare(spy.count, 1)
            tryCompare(dialog, "visible", false)
        }

        function test_withoutRejectItHasToBeAnswered() {
            const dialog = openDialog({ rejectText: "" })
            keyClick(Qt.Key_Escape)
            wait(50)
            verify(dialog.opened)
        }

        function test_staysInsideALowWindow() {
            const dialog = openDialog({})
            dialog.input.Layout.preferredHeight = 2000
            tryVerify(() => dialog.height === root.height - Theme.space.lg * 2)
        }
    }

    Component {
        id: menuComponent

        DsMenu {
            property alias hideable: secondItem

            DsMenuItem { text: "Edit" }
            DsMenuItem { id: secondItem; text: "An entry that is quite a bit longer than the others" }
        }
    }

    Case {
        name: "DsMenu"

        function test_hiddenItemTakesNoRoom() {
            const menu = createTemporaryObject(menuComponent, root)
            menu.open()
            tryCompare(menu, "opened", true)
            const full = menu.height
            menu.hideable.visible = false
            tryCompare(menu, "height", full - menu.hideable.implicitHeight)
        }

        function test_asWideAsTheWidestItem() {
            const menu = createTemporaryObject(menuComponent, root)
            menu.open()
            tryCompare(menu, "opened", true)
            verify(menu.availableWidth >= Math.min(menu.hideable.implicitWidth, 360))
        }
    }

    Component {
        id: listItemComponent

        DsListItem {
            property alias button: rowButton

            text: "Laptop"

            DsButton {
                id: rowButton
                text: "Edit"
            }
        }
    }

    Case {
        name: "DsListItem"

        function test_controlsAreAtTheRight() {
            const item = createTemporaryObject(listItemComponent, root)
            compare(item.width, root.width)
            const right = item.button.mapToItem(item, item.button.width, 0).x
            fuzzyCompare(right, item.width - item.rightPadding, 0.01)
        }

        function test_growsWithItsSubtitle() {
            const item = createTemporaryObject(listItemComponent, root)
            const height = item.height
            item.subtitle = "One\nTwo\nThree"
            tryVerify(() => item.height > height)
        }

        function test_controlWorksInARowThatIsNotInteractive() {
            const item = createTemporaryObject(listItemComponent, root)
            const spy = watch(item.button, "clicked")
            mouseClick(item.button)
            compare(spy.count, 1)
        }
    }

    Component {
        id: sectionComponent
        DsSection { title: "Folders" }
    }

    Case {
        name: "DsSection"

        function test_isAsWideAsItsParent() {
            const section = createTemporaryObject(sectionComponent, root)
            compare(section.width, root.width)
        }
    }

    Component {
        id: comboComponent

        DsComboBox {
            property int value: 18

            model: [{ name: "One", code: 17 }, { name: "Two", code: 18 }]
            textRole: "name"
            valueRole: "code"
        }
    }

    Case {
        name: "DsComboBox"

        function test_choosing() {
            const box = createTemporaryObject(comboComponent, root)
            compare(box.displayText, "One")
            const spy = watch(box, "activated")
            mouseClick(box)
            tryCompare(box.popup, "opened", true)
            const entry = box.popup.contentItem.itemAtIndex(1)
            compare(entry.text, "Two")
            mouseClick(entry)
            compare(box.currentValue, 18)
            compare(spy.count, 1)
        }

        function test_listOfStrings() {
            const box = createTemporaryObject(comboComponent, root, { model: ["A", "B"], textRole: "", valueRole: "" })
            mouseClick(box)
            tryCompare(box.popup, "opened", true)
            compare(box.popup.contentItem.itemAtIndex(1).text, "B")
        }
    }

    Component {
        id: toastComponent
        DsToastHost { anchors.fill: parent }
    }

    Case {
        name: "DsToastHost"

        function test_goesAwayByItself() {
            const host = createTemporaryObject(toastComponent, root)
            host.show({ text: "Saved", timeout: 100 })
            compare(host.count, 1)
            tryCompare(host, "count", 0)
        }

        function test_errorStays() {
            const host = createTemporaryObject(toastComponent, root)
            host.show({ text: "Failed", tone: "danger", timeout: 0 })
            wait(200)
            compare(host.count, 1)
        }

        function test_oldestMakesRoom() {
            const host = createTemporaryObject(toastComponent, root)
            for (let i = 0; i < 6; ++i)
                host.show({ text: "Message " + i, timeout: 0 })
            compare(host.count, host.maximumCount)
        }

        function test_clicksReachWhatIsBehind() {
            const button = createTemporaryObject(buttonComponent, root, { text: "Behind" })
            createTemporaryObject(toastComponent, root)
            const spy = watch(button, "clicked")
            mouseClick(button)
            compare(spy.count, 1)
        }
    }
}
