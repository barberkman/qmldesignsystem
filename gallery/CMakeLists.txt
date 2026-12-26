# Shows every example, in light and dark.  build/gallery/gallery
# With --render <folder> it writes a picture of each one instead, for the MCP server.
qt_add_executable(gallery WIN32
    main.cpp
)
qt_add_qml_module(gallery
    URI Gallery
    VERSION 1.0
    DEPENDENCIES QtQuick
    QML_FILES Main.qml
)
target_link_libraries(gallery PRIVATE Qt6::Quick Qt6::Test qmldesignsystemplugin examplesplugin)
