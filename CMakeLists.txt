cmake_minimum_required(VERSION 3.21)

project(QmlDesignSystem VERSION 0.1.0 LANGUAGES CXX)

# An app adds this repository with add_subdirectory and gets the module alone. The gallery and the
# tests belong to a build of this repository itself.
if(PROJECT_IS_TOP_LEVEL)
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickTest Test)
    qt_standard_project_setup(REQUIRES 6.5)
    # All QML modules of the build land in one import directory so qmllint resolves them.
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml")
else()
    find_package(Qt6 6.5 REQUIRED COMPONENTS Quick)
endif()

add_subdirectory(src)

if(PROJECT_IS_TOP_LEVEL)
    enable_testing()
    add_subdirectory(examples)
    add_subdirectory(gallery)
    add_subdirectory(tests)
endif()
