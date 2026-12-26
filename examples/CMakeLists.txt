# The examples as a QML module of their own, for the gallery.
file(GLOB example_files CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}" *.qml)

qt_add_qml_module(examples
    STATIC
    URI Examples
    VERSION 1.0
    DEPENDENCIES QtQuick
    QML_FILES ${example_files}
)
target_link_libraries(examples PRIVATE Qt6::Quick)
