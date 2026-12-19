/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_LEGACY_DIALOG_BRIDGE_H
#define KIS_LEGACY_DIALOG_BRIDGE_H

#include <QObject>
#include <QtQml/qqmlregistration.h>

/**
 * @brief Escape-hatch bridge exposing Krita's remaining desktop dialogs to the
 * touch-first QML shell.
 *
 * Emits focused request signals that the host @c KisMainWindow / @c KisViewManager
 * integration layer connects to existing desktop dialogs without coupling QML
 * directly to @c QtWidgets.
 */
class KisLegacyDialogBridge : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit KisLegacyDialogBridge(QObject *parent = nullptr);
    ~KisLegacyDialogBridge() override = default;

    /** @brief Requests opening Configure Krita preferences. */
    Q_INVOKABLE void openConfigureKrita();

    /** @brief Requests opening the active layer's properties dialog. */
    Q_INVOKABLE void openLayerProperties();

    /** @brief Requests opening the active layer's Layer Styles dialog. */
    Q_INVOKABLE void openLayerStyles();

    /** @brief Requests opening the Resource Manager dialog. */
    Q_INVOKABLE void openResourceManager();

    /** @brief Requests opening the Gradient Editor dialog. */
    Q_INVOKABLE void openGradientEditor();

    /** @brief Requests opening the Pattern Selector dialog. */
    Q_INVOKABLE void openPatternSelector();

    /** @brief Requests opening the Animation Renderer dialog. */
    Q_INVOKABLE void openAnimationRenderer();

    /** @brief Requests opening Color Management settings. */
    Q_INVOKABLE void openColorManagement();

    /** @brief Requests opening the Tablet Tester dialog. */
    Q_INVOKABLE void openTabletTester();

Q_SIGNALS:
    void sigOpenConfigureKrita();
    void sigOpenLayerProperties();
    void sigOpenLayerStyles();
    void sigOpenResourceManager();
    void sigOpenGradientEditor();
    void sigOpenPatternSelector();
    void sigOpenAnimationRenderer();
    void sigOpenColorManagement();
    void sigOpenTabletTester();
};

#endif // KIS_LEGACY_DIALOG_BRIDGE_H
