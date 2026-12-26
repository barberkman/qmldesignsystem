# QML design system

A theme and 29 components for Qt Quick apps on the desktop, in light and dark mode, and an MCP server through which Claude Code looks them up while it writes QML.

![A page made of the components](previews/DsListItem-light.png)

- `src/`: the QML module `QmlDesignSystem`. `Theme.qml` has the design tokens, `Ds*.qml` are the components.
- `examples/`: one example per component. They are documentation, tests and the content of the gallery.
- `gallery/`: an app that shows the examples.
- `mcp/`: the MCP server.

It needs Qt 6.5 or later. The module uses Qt Quick, Layouts and Templates only, so an app needs no Qt Quick Controls style.

## Use it in an app

Check out this repository next to the app's, and add it in the app's `CMakeLists.txt`, after `qt_standard_project_setup`:

```cmake
set(QMLDESIGNSYSTEM_DIR "${CMAKE_SOURCE_DIR}/../qmldesignsystem" CACHE PATH "QML design system checkout")
add_subdirectory("${QMLDESIGNSYSTEM_DIR}" "${CMAKE_BINARY_DIR}/qmldesignsystem")

target_link_libraries(MyApp PRIVATE qmldesignsystemplugin)
```

The module is linked into the app, which takes one line in a C++ file, usually `main.cpp`:

```cpp
#include <QtQml/qqmlextensionplugin.h>

Q_IMPORT_QML_PLUGIN(QmlDesignSystemPlugin)
```

Then import it in QML. The window is the plain one from Qt Quick Templates, with the colour of the theme:

```qml
import QtQuick
import QtQuick.Templates as T
import QmlDesignSystem

T.ApplicationWindow {
    width: 800
    height: 600
    visible: true
    color: Theme.color.canvas

    DsPage {
        anchors.fill: parent
        title: qsTr("Settings")

        DsSection {
            title: qsTr("General")

            DsListItem {
                text: qsTr("Start with Windows")

                DsSwitch { Accessible.name: qsTr("Start with Windows") }
            }
        }
    }
}
```

An app that checks its imports with qmllint sets `QT_QML_OUTPUT_DIRECTORY` to one folder for all modules.

## Use it with Claude Code

The MCP server needs [Node.js](https://nodejs.org) 18 or later on the `PATH`, and nothing to install or build. It reads the files of this checkout, so it always describes the version the app is built with.

For one project, put this into its `.mcp.json`. Everyone who opens the project with Claude Code gets asked once whether to use it:

```json
{
  "mcpServers": {
    "qmldesignsystem": {
      "command": "node",
      "args": ["${CLAUDE_PROJECT_DIR:-.}/../qmldesignsystem/mcp/server.mjs"]
    }
  }
}
```

For all your projects, run this once with the path of your checkout:

```
claude mcp add --scope user qmldesignsystem -- node C:/path/to/qmldesignsystem/mcp/server.mjs
```

`/mcp` in Claude Code shows whether it is connected. Claude then has these tools:

| Tool | What it does |
| --- | --- |
| `list_components` | Lists the components with what each is for |
| `get_component` | Guidance, properties with their allowed values and an example, with a picture if wanted |
| `get_tokens` | Colours, spaces, sizes, fonts and durations |
| `search_icons` | Finds an icon by what it shows or means |
| `check_qml` | Finds fixed colours, plain Qt controls, unknown names and values in QML files |
| `get_setup` | How to add the design system to a project |

## Build the gallery and the tests

```
cmake -S . -B build -DCMAKE_PREFIX_PATH=C:/Qt/6.7.3/msvc2019_64
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
node --test mcp/server.test.mjs
```

The gallery is `build/gallery/Release/gallery.exe`; it needs the `bin` folder of Qt on the `PATH`.

## Licences

The icons are from [Lucide](https://lucide.dev), under the licences in `src/icons/LICENSE`. An app that ships them has to include that text.
