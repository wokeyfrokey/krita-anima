/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisAdjustmentsFacade.h"

#include <QVariantMap>

KisAdjustmentsFacade::KisAdjustmentsFacade(QObject *parent)
    : QObject(parent)
{
    m_adjustments = {
        QVariantMap{ { "id", "hue_sat" },             { "label", "Hue / Saturation" } },
        QVariantMap{ { "id", "curves" },              { "label", "Color Curves" } },
        QVariantMap{ { "id", "brightness_contrast" }, { "label", "Brightness / Contrast" } },
        QVariantMap{ { "id", "levels" },              { "label", "Levels" } },
        QVariantMap{ { "id", "gaussian_blur" },       { "label", "Gaussian Blur" } },
        QVariantMap{ { "id", "motion_blur" },         { "label", "Motion Blur" } },
        QVariantMap{ { "id", "sharpen" },             { "label", "Sharpen" } },
        QVariantMap{ { "id", "liquify" },             { "label", "Liquify" } }
    };
}

bool KisAdjustmentsFacade::popoverOpen() const { return m_popoverOpen; }
void KisAdjustmentsFacade::setPopoverOpen(bool open)
{
    if (m_popoverOpen != open) {
        m_popoverOpen = open;
        Q_EMIT popoverOpenChanged();
    }
}

QVariantList KisAdjustmentsFacade::adjustments() const { return m_adjustments; }
QString KisAdjustmentsFacade::activeAdjustmentId() const { return m_activeAdjustmentId; }
QString KisAdjustmentsFacade::activeAdjustmentLabel() const { return m_activeAdjustmentLabel; }

qreal KisAdjustmentsFacade::intensity() const { return m_intensity; }
void KisAdjustmentsFacade::setIntensity(qreal value)
{
    const qreal clamped = qBound(0.0, value, 1.0);
    if (!qFuzzyCompare(m_intensity, clamped)) {
        m_intensity = clamped;
        Q_EMIT intensityChanged();
        if (!m_activeAdjustmentId.isEmpty()) {
            Q_EMIT sigAdjustmentPreviewChanged(m_activeAdjustmentId, m_intensity);
        }
    }
}

bool KisAdjustmentsFacade::addAsFilterLayer() const { return m_addAsFilterLayer; }
void KisAdjustmentsFacade::setAddAsFilterLayer(bool enabled)
{
    if (m_addAsFilterLayer != enabled) {
        m_addAsFilterLayer = enabled;
        Q_EMIT addAsFilterLayerChanged();
    }
}

void KisAdjustmentsFacade::selectAdjustment(const QString &adjustmentId)
{
    for (const QVariant &item : m_adjustments) {
        const QVariantMap map = item.toMap();
        if (map.value("id").toString() == adjustmentId) {
            m_activeAdjustmentId = adjustmentId;
            m_activeAdjustmentLabel = map.value("label").toString();
            m_intensity = 0.5;
            Q_EMIT activeAdjustmentChanged();
            Q_EMIT intensityChanged();
            Q_EMIT sigAdjustmentPreviewChanged(m_activeAdjustmentId, m_intensity);
            setPopoverOpen(false);
            return;
        }
    }
}

void KisAdjustmentsFacade::applyActiveAdjustment()
{
    if (m_activeAdjustmentId.isEmpty()) {
        return;
    }
    const QString id = m_activeAdjustmentId;
    m_activeAdjustmentId.clear();
    m_activeAdjustmentLabel.clear();
    Q_EMIT activeAdjustmentChanged();
    Q_EMIT sigAdjustmentApplied(id, m_intensity, m_addAsFilterLayer);
}

void KisAdjustmentsFacade::cancelActiveAdjustment()
{
    if (m_activeAdjustmentId.isEmpty()) {
        return;
    }
    m_activeAdjustmentId.clear();
    m_activeAdjustmentLabel.clear();
    Q_EMIT activeAdjustmentChanged();
    Q_EMIT sigAdjustmentCancelled();
}

void KisAdjustmentsFacade::dismiss()
{
    setPopoverOpen(false);
}
