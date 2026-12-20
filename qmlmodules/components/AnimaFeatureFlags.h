/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef ANIMA_FEATURE_FLAGS_H
#define ANIMA_FEATURE_FLAGS_H

#include <AnimaHostController.h>
#include <QObject>
#include <QtQml/qqmlregistration.h>

/**
 * @brief Centralized compile-time defaults and runtime toggles for @c krita-anima
 * features.
 *
 * Keeping all feature gates in one header allows toggling the custom QML shell,
 * v2.0.0 studio modes, cloud sync hooks, and legacy dialog escape hatch from a
 * single location after upstream Krita merges.
 */
class AnimaFeatureFlags : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool enableAnimaShell READ enableAnimaShell WRITE setEnableAnimaShell NOTIFY enableAnimaShellChanged)
    Q_PROPERTY(bool enableV2Modes READ enableV2Modes WRITE setEnableV2Modes NOTIFY enableV2ModesChanged)
    Q_PROPERTY(bool enableCloudSync READ enableCloudSync WRITE setEnableCloudSync NOTIFY enableCloudSyncChanged)
    Q_PROPERTY(bool enableLegacyDialogBridge READ enableLegacyDialogBridge WRITE setEnableLegacyDialogBridge NOTIFY enableLegacyDialogBridgeChanged)

public:
    static constexpr bool kDefaultEnableAnimaShell = true;
    static constexpr bool kDefaultEnableV2Modes = false;
    static constexpr bool kDefaultEnableCloudSync = false;
    static constexpr bool kDefaultEnableLegacyDialogBridge = true;

    explicit AnimaFeatureFlags(QObject *parent = nullptr)
        : QObject(parent)
    {
    }
    ~AnimaFeatureFlags() override = default;

    bool enableAnimaShell() const { return m_enableAnimaShell; }
    void setEnableAnimaShell(bool enabled)
    {
        if (m_enableAnimaShell != enabled) {
            m_enableAnimaShell = enabled;
            // Mirror the UI-side source of truth into the host bridge so it
            // stops (or resumes) attaching newly created facades to views.
            AnimaHostController::setShellEnabled(enabled);
            Q_EMIT enableAnimaShellChanged();
        }
    }

    bool enableV2Modes() const { return m_enableV2Modes; }
    void setEnableV2Modes(bool enabled)
    {
        if (m_enableV2Modes != enabled) {
            m_enableV2Modes = enabled;
            Q_EMIT enableV2ModesChanged();
        }
    }

    bool enableCloudSync() const { return m_enableCloudSync; }
    void setEnableCloudSync(bool enabled)
    {
        if (m_enableCloudSync != enabled) {
            m_enableCloudSync = enabled;
            Q_EMIT enableCloudSyncChanged();
        }
    }

    bool enableLegacyDialogBridge() const { return m_enableLegacyDialogBridge; }
    void setEnableLegacyDialogBridge(bool enabled)
    {
        if (m_enableLegacyDialogBridge != enabled) {
            m_enableLegacyDialogBridge = enabled;
            Q_EMIT enableLegacyDialogBridgeChanged();
        }
    }

Q_SIGNALS:
    void enableAnimaShellChanged();
    void enableV2ModesChanged();
    void enableCloudSyncChanged();
    void enableLegacyDialogBridgeChanged();

private:
    bool m_enableAnimaShell = kDefaultEnableAnimaShell;
    bool m_enableV2Modes = kDefaultEnableV2Modes;
    bool m_enableCloudSync = kDefaultEnableCloudSync;
    bool m_enableLegacyDialogBridge = kDefaultEnableLegacyDialogBridge;
};

#endif // ANIMA_FEATURE_FLAGS_H
