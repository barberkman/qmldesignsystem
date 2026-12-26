import QtQuick
import QtTest

// Every example has to load and be shown without a warning.
Item {
    id: root

    width: 800
    height: 600

    TestCase {
        name: "Examples"
        when: windowShown

        function test_loads_data() {
            return exampleFiles.map(file => ({ tag: file.split("/").pop(), file: file }))
        }

        function test_loads(data) {
            failOnWarning(/.?/)
            const component = Qt.createComponent("file:///" + data.file.replace(/^\//, ""))
            compare(component.status, Component.Ready, component.errorString())
            const example = createTemporaryObject(component, root)
            verify(example.width > 0 && example.height > 0)
            waitForRendering(root, 200)
        }
    }
}
