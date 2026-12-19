/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_EYEDROPPER_LOUPE_FACADE_H
#define KIS_EYEDROPPER_LOUPE_FACADE_H

#include <QColor>
#include <QObject>
#include <QPointF>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the Phase 4 Long-Press Finger Eyedropper Loupe.
 *
 * Exposes hook slots designed to connect directly to @c KisTouchHoldEventsPostponer
 * (@c OneFingerHold) and @c KisAsyncColorSamplerHelper without coupling QML to
 * desktop cursor preview widgets.
 */
class KisEyedropperLoupeFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    Q_PROPERTY(QPointF touchPoint READ touchPoint NOTIFY touchPointChanged)
    Q_PROPERTY(QColor sampledColor READ sampledColor NOTIFY sampledColorChanged)
    Q_PROPERTY(QColor previousColor READ previousColor NOTIFY previousColorChanged)
    Q_PROPERTY(qreal verticalOffsetDp READ verticalOffsetDp WRITE setVerticalOffsetDp NOTIFY verticalOffsetDpChanged)

public:
    explicit KisEyedropperLoupeFacade(QObject *parent = nullptr);
    ~KisEyedropperLoupeFacade() override = default;

    bool active() const;
    QPointF touchPoint() const;
    QColor sampledColor() const;
    QColor previousColor() const;

    qreal verticalOffsetDp() const;
    void setVerticalOffsetDp(qreal offset);

    /**
     * @brief Begins loupe sampling when @c KisTouchHoldEventsPostponer completes a hold.
     * @param screenPos Current finger coordinates.
     * @param previousColor Active foreground color before sampling began.
     */
    Q_INVOKABLE void beginSampling(const QPointF &screenPos, const QColor &previousColor);

    /**
     * @brief Updates the loupe position and sampled color from @c KisAsyncColorSamplerHelper.
     * @param screenPos Current finger coordinates.
     * @param sampledColor Newly sampled canvas color.
     */
    Q_INVOKABLE void updateSampling(const QPointF &screenPos, const QColor &sampledColor);

    /**
     * @brief Commits the sampled color on release and hides the loupe.
     */
    Q_INVOKABLE void commitSampling();

    /**
     * @brief Cancels sampling without committing and hides the loupe.
     */
    Q_INVOKABLE void cancelSampling();

Q_SIGNALS:
    void activeChanged();
    void touchPointChanged();
    void sampledColorChanged();
    void previousColorChanged();
    void verticalOffsetDpChanged();

    void sigColorCommitted(const QColor &color);
    void sigSamplingCancelled();

private:
    bool m_active = false;
    QPointF m_touchPoint;
    QColor m_sampledColor = Qt::black;
    QColor m_previousColor = Qt::black;
    qreal m_verticalOffsetDp = 76.0;
};

#endif // KIS_EYEDROPPER_LOUPE_FACADE_H
