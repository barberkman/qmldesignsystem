# The QML module QmlDesignSystem. An app links qmldesignsystemplugin and imports the plugin in C++:
#   Q_IMPORT_QML_PLUGIN(QmlDesignSystemPlugin)
set_source_files_properties(Icons.qml Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Parts of the components, not for apps.
set_source_files_properties(Elevation.qml FocusRing.qml Slot.qml PROPERTIES QT_QML_INTERNAL_TYPE TRUE)

qt_add_qml_module(qmldesignsystem
    STATIC
    URI QmlDesignSystem
    VERSION 1.0
    DEPENDENCIES QtQuick
    QML_FILES
        Theme.qml
        Icons.qml
        DsBadge.qml
        DsButton.qml
        DsCard.qml
        DsCheckBox.qml
        DsComboBox.qml
        DsDialog.qml
        DsDivider.qml
        DsFormField.qml
        DsIcon.qml
        DsListItem.qml
        DsMenu.qml
        DsMenuItem.qml
        DsMenuSeparator.qml
        DsNavItem.qml
        DsNumberAnimation.qml
        DsPage.qml
        DsProgressBar.qml
        DsRadioButton.qml
        DsScrollBar.qml
        DsSection.qml
        DsSegmentedControl.qml
        DsSlider.qml
        DsSpinner.qml
        DsSwitch.qml
        DsText.qml
        DsTextArea.qml
        DsTextField.qml
        DsToastHost.qml
        DsToolTip.qml
        Elevation.qml
        FocusRing.qml
        Slot.qml
    RESOURCES
        icons/lucide.ttf
)
target_link_libraries(qmldesignsystem PRIVATE Qt6::Quick)
