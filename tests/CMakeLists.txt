# The tests are the tst_*.qml files next to this one:  ctest --test-dir build --output-on-failure
qt_add_executable(tst_components
    main.cpp
)
target_compile_definitions(tst_components PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    EXAMPLES_DIR="${PROJECT_SOURCE_DIR}/examples"
)
target_link_libraries(tst_components PRIVATE Qt6::Quick Qt6::QuickTest qmldesignsystemplugin)
add_test(NAME tst_components COMMAND tst_components)
set_tests_properties(tst_components PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1"
    # The Qt DLLs are not next to the test on Windows.
    ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS}"
)
