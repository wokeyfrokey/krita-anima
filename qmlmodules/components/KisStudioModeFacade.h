/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_STUDIO_MODE_FACADE_H
#define KIS_STUDIO_MODE_FACADE_H

#include <QObject>
#include <QtQml/qqmlregistration.h>

/**
 * @brief Feature-flagged studio-mode hook preparing @c AnimaCanvasShell for v2.0.0.
 *
 * Defaults to @c StudioMode::Illustration with @c v2ModesEnabled set to @c false
 * so the first real Qt 6 build focuses on Illustration Mode while remaining
 * toggleable at runtime.
 */
class KisStudioModeFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(StudioMode activeMode READ activeMode WRITE setActiveMode NOTIFY activeModeChanged)
    Q_PROPERTY(bool v2ModesEnabled READ v2ModesEnabled WRITE setV2ModesEnabled NOTIFY v2ModesEnabledChanged)

public:
    enum class StudioMode {
        Illustration = 0,
        Animation = 1,
        Comic = 2
    };
    Q_ENUM(StudioMode)

    explicit KisStudioModeFacade(QObject *parent = nullptr);
    ~KisStudioModeFacade() override = default;

    StudioMode activeMode() const;
    void setActiveMode(StudioMode mode);

    bool v2ModesEnabled() const;
    void setV2ModesEnabled(bool enabled);

Q_SIGNALS:
    void activeModeChanged();
    void v2ModesEnabledChanged();

private:
    StudioMode m_activeMode = StudioMode::Illustration;
    bool m_v2ModesEnabled = false;
};

#endif // KIS_STUDIO_MODE_FACADE_H
