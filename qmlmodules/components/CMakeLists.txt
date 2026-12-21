include(ECMQmlModule)

if (QT_MAJOR_VERSION STREQUAL "6")

    ecm_add_qml_module(kritaqmlcomponents
        URI "org.krita.components"
        VERSION 1.0
        SHARED
        GENERATE_PLUGIN_SOURCE
    )

    target_sources(kritaqmlcomponents
        PRIVATE
            SvgTextLabel.cpp
            SvgTextLabel.h
            KisNumParser.cpp
            KisNumParser.h
            KisCubicCurveQMLWrapper.cpp
            KisCubicCurveQMLWrapper.h
            KisTheme.cpp
            KisTheme.h
            KisFontFunctions.cpp
            KisFontFunctions.h
            KoShapeQtQuickLabel.cpp
            KoShapeQtQuickLabel.h
            TagFilterProxyModelQmlWrapper.cpp
            TagFilterProxyModelQmlWrapper.h
            KisQmlPopupWidgetManager.cpp
            KisQmlPopupWidgetManager.h
            KisGalleryModel.cpp
            KisGalleryModel.h
            KisThumbSidebarFacade.cpp
            KisThumbSidebarFacade.h
            KisLayersDrawerModel.cpp
            KisLayersDrawerModel.h
            KisBrushLibraryModel.cpp
            KisBrushLibraryModel.h
            KisColorStudioFacade.cpp
            KisColorStudioFacade.h
            KisRadialMenuFacade.cpp
            KisRadialMenuFacade.h
            KisEyedropperLoupeFacade.cpp
            KisEyedropperLoupeFacade.h
            KisTopBarFacade.cpp
            KisTopBarFacade.h
            KisActionsFacade.cpp
            KisActionsFacade.h
            KisAdjustmentsFacade.cpp
            KisAdjustmentsFacade.h
            KisSelectionBarFacade.cpp
            KisSelectionBarFacade.h
            KisTransformBarFacade.cpp
            KisTransformBarFacade.h
            KisLegacyDialogBridge.cpp
            KisLegacyDialogBridge.h
            KisToolOptionsFacade.cpp
            KisToolOptionsFacade.h
            KisStudioModeFacade.cpp
            KisStudioModeFacade.h
            AnimaBrushKeys.h
            AnimaFeatureFlags.h
            CloudSyncProvider.h
            KisAnimationTimelineFacade.cpp
            KisAnimationTimelineFacade.h
            KisComicModeFacade.cpp
            KisComicModeFacade.h
            KisComicPagesModel.cpp
            KisComicPagesModel.h
            KisComicDialogueModel.cpp
            KisComicDialogueModel.h
            KisPerspectiveFacade.cpp
            KisPerspectiveFacade.h
            KisSetupWizardFacade.cpp
            KisSetupWizardFacade.h

    )

else ()
    ecm_add_qml_module(kritaqmlcomponents
        URI "org.krita.components"
        VERSION 1.0
        CLASSNAME KritaQmlComponentsPlugin
    )

    target_sources(kritaqmlcomponents
        PRIVATE
            KritaQmlComponentsPlugin.cpp
            KritaQmlComponentsPlugin.h
            SvgTextLabel.cpp
            SvgTextLabel.h
            KisNumParser.cpp
            KisNumParser.h
            KisCubicCurveQMLWrapper.cpp
            KisCubicCurveQMLWrapper.h
            KisTheme.cpp
            KisTheme.h
            KisFontFunctions.cpp
            KisFontFunctions.h
            KoShapeQtQuickLabel.cpp
            KoShapeQtQuickLabel.h
            TagFilterProxyModelQmlWrapper.cpp
            TagFilterProxyModelQmlWrapper.h
            KisQmlPopupWidgetManager.cpp
            KisQmlPopupWidgetManager.h
    )

endif ()

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH textinput SOURCES
    qml/textinput/TextInputWithSelectionRange.qml
    qml/textinput/TextInputWithPrefixAndSuffix.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH overlays SOURCES
    qml/overlays/WarningOverlay.qml
    qml/overlays/SliderOverlay.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH spinbox SOURCES
    qml/spinbox/ParseSpinBoxContentItem.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH sliderspinbox SOURCES
    qml/sliderspinbox/SliderSpinBoxManipulator.qml
    qml/sliderspinbox/SliderSpinBoxRangeSwitch.qml
    qml/sliderspinbox/SliderSpinBoxContentItem.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH angleselector SOURCES
    qml/angleselector/AngleSelectorUtil.js
    qml/angleselector/AngleGauge.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH +Fusion SOURCES
    qml/themedComponents/+Fusion/TabButtonBase.qml
    qml/themedComponents/+Fusion/ToolSeparatorBase.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH +qt5 SOURCES
    qml/+qt5/WindowFocusChecker.qml
)

ecm_target_qml_sources(kritaqmlcomponents PRIVATE PATH +qquickwidget SOURCES
    qml/+qquickwidget/PopupBase.qml
)

ecm_target_qml_sources(kritaqmlcomponents SOURCES
    qml/button/GroupButton.qml
    qml/button/OptionButtonStrip.qml

    qml/ThemedControl.qml
    qml/IntParseSpinBox.qml
    qml/DoubleSpinBox.qml
    qml/DoubleParseSpinBox.qml

    qml/IntSliderSpinBox.qml
    qml/DoubleSliderSpinBox.qml

    qml/themedComponents/ToolTipBase.qml
    qml/themedComponents/TabButtonBase.qml
    qml/themedComponents/ToolSeparatorBase.qml

    qml/curvewidget/CurveWidget.qml

    qml/AngleSelector.qml
    qml/InformingTextInput.qml

    qml/WindowFocusChecker.qml

    qml/ResourceView.qml
    qml/ResourcePopup.qml
    qml/resourceDelegates/ResourceDelegateBase.qml
    qml/resourceDelegates/FontFamilyDelegate.qml
    qml/PopupBase.qml
    qml/resourceDelegates/CssStylePresetDelegate.qml

)
if (QT_MAJOR_VERSION STREQUAL "6")
    # The module qmldir is GENERATED by qt_add_qml_module (ECM forwards to it),
    # so the hand-maintained qml/qmldir singleton line does not apply here:
    # without this property AnimaTokens lands as a plain creatable type and
    # every `AnimaTokens.<token>` access inside the shell resolves to undefined.
    set_source_files_properties(${CMAKE_CURRENT_SOURCE_DIR}/qml/AnimaTokens.qml
        PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
    set_source_files_properties(qml/AnimaTokens.qml
        PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
    ecm_target_qml_sources(kritaqmlcomponents SOURCES
        qml/AnimaIcon.qml
        qml/AnimaTokens.qml
        qml/PillButton.qml
        qml/CapsuleSlider.qml
        qml/IosSwitch.qml
        qml/GlassSurface.qml
        qml/PopoverCard.qml
        qml/GalleryScreen.qml
        qml/ThumbSidebar.qml
        qml/LayersDrawer.qml
        qml/BrushLibraryPopover.qml
        qml/ColorStudioPopover.qml
        qml/RadialQuickMenu.qml
        qml/EyedropperLoupe.qml
        qml/TopBar.qml
        qml/ActionsPopover.qml
        qml/AdjustmentsPopover.qml
        qml/SelectionBar.qml
        qml/TransformBar.qml
        qml/ColorDropOverlay.qml
        qml/StatusToast.qml
        qml/PhoneBottomBar.qml
        qml/AnimaCanvasShell.qml
        qml/ToolOptionsPopover.qml
        qml/AnimationTimelineDock.qml
        qml/ComicModePill.qml
        qml/ComicPagesDrawer.qml
        qml/ComicDialogueDrawer.qml
        qml/PerspectivePopover.qml
        qml/DrawerShell.qml
        qml/FloatingSurface.qml
        qml/ReadingOrderToggle.qml
        qml/SetupWizard.qml
        qml/DesktopShortcuts.qml
    )
    target_link_libraries(kritaqmlcomponents
        PRIVATE
        kritaui
        kritaqmlwidgets
        kritaresources
        kritacommand
        kritaflake
        Qt::Qml
        Qt::Quick
        Qt::QuickControls2
        KF${KF_MAJOR}::ColorScheme
    )
else ()
    target_link_libraries(kritaqmlcomponents
        PRIVATE
        kritaui
        kritaqmlwidgets
        Qt::Qml
        Qt::Quick
        Qt::QuickControls2
    )
endif ()


if (APPLE)
    # kritaqmlmodules lacks an RPATH which causes macdeployqt to ERROR
    set_target_properties(kritaqmlcomponents PROPERTIES INSTALL_RPATH "@loader_path/.;
        @executable_path/../Frameworks;
        @loader_path/../../../lib;
        @loader_path/../../lib;
        @loader_path/../../../../lib"
    )
endif()

ecm_finalize_qml_module(kritaqmlcomponents DESTINATION ${KDE_INSTALL_QMLDIR})

# Note: we don't need ecm_generate_qmltypes, in Qt6 it is autogenerated
# by ecm_finalize_qml_module

# Note: the ecm documentation prescribes this line but it is not needed,
# since all the installation work is done by ecm_finalize_qml_module
#
# install(TARGETS kritaqmlcomponents ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})



