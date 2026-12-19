/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisEyedropperLoupeFacade.h"

KisEyedropperLoupeFacade::KisEyedropperLoupeFacade(QObject *parent)
    : QObject(parent)
{
}

bool KisEyedropperLoupeFacade::active() const
{
    return m_active;
}

QPointF KisEyedropperLoupeFacade::touchPoint() const
{
    return m_touchPoint;
}

QColor KisEyedropperLoupeFacade::sampledColor() const
{
    return m_sampledColor;
}

QColor KisEyedropperLoupeFacade::previousColor() const
{
    return m_previousColor;
}

qreal KisEyedropperLoupeFacade::verticalOffsetDp() const
{
    return m_verticalOffsetDp;
}

void KisEyedropperLoupeFacade::setVerticalOffsetDp(qreal offset)
{
    const qreal clamped = qMax(0.0, offset);
    if (qFuzzyCompare(m_verticalOffsetDp, clamped)) {
        return;
    }
    m_verticalOffsetDp = clamped;
    Q_EMIT verticalOffsetDpChanged();
}

void KisEyedropperLoupeFacade::beginSampling(const QPointF &screenPos, const QColor &previousColor)
{
    m_touchPoint = screenPos;
    if (previousColor.isValid()) {
        m_previousColor = previousColor;
        m_sampledColor = previousColor;
    }
    m_active = true;
    Q_EMIT touchPointChanged();
    Q_EMIT previousColorChanged();
    Q_EMIT sampledColorChanged();
    Q_EMIT activeChanged();
}

void KisEyedropperLoupeFacade::updateSampling(const QPointF &screenPos, const QColor &sampledColor)
{
    if (!m_active) {
        return;
    }
    if (m_touchPoint != screenPos) {
        m_touchPoint = screenPos;
        Q_EMIT touchPointChanged();
    }
    if (sampledColor.isValid() && m_sampledColor != sampledColor) {
        m_sampledColor = sampledColor;
        Q_EMIT sampledColorChanged();
    }
}

void KisEyedropperLoupeFacade::commitSampling()
{
    if (!m_active) {
        return;
    }
    m_active = false;
    Q_EMIT activeChanged();
    Q_EMIT sigColorCommitted(m_sampledColor);
}

void KisEyedropperLoupeFacade::cancelSampling()
{
    if (!m_active) {
        return;
    }
    m_active = false;
    Q_EMIT activeChanged();
    Q_EMIT sigSamplingCancelled();
}
