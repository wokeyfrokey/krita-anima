/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_TRANSFORM_BAR_FACADE_H
#define KIS_TRANSFORM_BAR_FACADE_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the contextual @c TransformBar floating pill.
 */
class KisTransformBarFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)
    Q_PROPERTY(QString activeMode READ activeMode WRITE setActiveMode NOTIFY activeModeChanged)
    Q_PROPERTY(bool nonDestructiveMask READ nonDestructiveMask WRITE setNonDestructiveMask NOTIFY nonDestructiveMaskChanged)

public:
    explicit KisTransformBarFacade(QObject *parent = nullptr);
    ~KisTransformBarFacade() override = default;

    bool active() const;
    void setActive(bool active);

    QString activeMode() const;
    void setActiveMode(const QString &mode);

    bool nonDestructiveMask() const;
    void setNonDestructiveMask(bool enabled);

    /**
     * @brief Selects a transform mode (@c "freeform", @c "uniform", @c "distort", @c "warp", @c "cage_mesh").
     */
    Q_INVOKABLE void selectMode(const QString &mode);

    /**
     * @brief Triggers a transform action (@c "flip_h", @c "flip_v", @c "reset", @c "apply", @c "cancel").
     */
    Q_INVOKABLE void triggerAction(const QString &actionId);

Q_SIGNALS:
    void activeChanged();
    void activeModeChanged();
    void nonDestructiveMaskChanged();
    void sigModeSelected(const QString &mode);
    void sigActionTriggered(const QString &actionId, bool nonDestructiveMask);

private:
    bool m_active = false;
    QString m_activeMode = QStringLiteral("freeform");
    bool m_nonDestructiveMask = false;
};

#endif // KIS_TRANSFORM_BAR_FACADE_H
