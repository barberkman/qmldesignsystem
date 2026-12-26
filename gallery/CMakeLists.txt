# Shows every example, in light and dark.  build/gallery/gallery
# With --render <folder> it writes a picture of each one instead, for the MCP server.
qt_add_executable(gallery WIN32
    main.cpp
)

file(GLOB example_files CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/examples/*.qml")
foreach(qml_file IN LISTS example_files)
    get_filename_component(qml_name "${qml_file}" NAME)
    set_source_files_properties("${qml_file}" PROPERTIES QT_RESOURCE_ALIAS "${qml_name}")
endforeach()

qt_add_qml_module(gallery
    URI Gallery
    VERSION 1.0
    DEPENDENCIES QtQuick
    QML_FILES Main.qml ${example_files}
)
target_link_libraries(gallery PRIVATE Qt6::Quick Qt6::Test qmldesignsystemplugin)
