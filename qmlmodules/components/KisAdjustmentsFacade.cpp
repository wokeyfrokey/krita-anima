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
        QVariantMap{ { "id", "halftone" },            { "label", "Halftone / Screentone" } },
        QVariantMap{ { "id", "liquify" },             { "label", "Liquify" } }
    };

    auto group = [](const QString &category, QVariantList filters) {
        return QVariantMap{ { "category", category }, { "filters", filters } };
    };
    auto filter = [](const QString &id, const QString &label) {
        return QVariantMap{ { "id", id }, { "label", label } };
    };
    m_filterGroups = {
        group(QStringLiteral("Adjust"), {
            filter("color_balance",         QStringLiteral("Color Balance")),
            filter("hue_saturation_lightness", QStringLiteral("Hue / Saturation / Lightness")),
            filter("invert",                QStringLiteral("Invert")),
            filter("equalize",              QStringLiteral("Equalize"))
        }),
        group(QStringLiteral("Artistic"), {
            filter("halftone_filter",       QStringLiteral("Halftone")),
            filter("brushifier",            QStringLiteral("Brushizer")),
            filter("cmyb_halftones",        QStringLiteral("CMYB HalfTones")),
            filter("oil_painting",          QStringLiteral("Oilpaint"))
        }),
        group(QStringLiteral("Blur"), {
            filter("box_blur",              QStringLiteral("Box Blur")),
            filter("radial_blur",           QStringLiteral("Radial Blur")),
            filter("smart_blur",            QStringLiteral("Smart Blur")),
            filter("zoom_blur",             QStringLiteral("Zoom Blur"))
        }),
        group(QStringLiteral("Colors"), {
            filter("color_to_alpha",        QStringLiteral("Color to Alpha")),
            filter("desaturate",            QStringLiteral("Desaturate")),
            filter("channel_mixer",         QStringLiteral("Channel Mixer")),
            filter("small_hue_change",      QStringLiteral("Small Hue Changes"))
        }),
        group(QStringLiteral("Edge Detection"), {
            filter("find_edges",            QStringLiteral("Find Edges")),
            filter("emboss",                QStringLiteral("Emboss")),
            filter("contour",               QStringLiteral("Contour")),
            filter("edge_operators",        QStringLiteral("Edge Operators"))
        }),
        group(QStringLiteral("Enhance"), {
            filter("despeckle",             QStringLiteral("Despeckle")),
            filter("noise_reduction",       QStringLiteral("Noise Reduction")),
            filter("uniformity",            QStringLiteral("Uniformity")),
            filter("histogram_comparison",  QStringLiteral("Histogram Comparison"))
        }),
        group(QStringLiteral("Map"), {
            filter("bump_map",              QStringLiteral("Bump Map")),
            filter("cubic_mapping",         QStringLiteral("Cubic Mapping")),
            filter("perspective_map",       QStringLiteral("Perspective")),
            filter("sinus_waving",          QStringLiteral("Sinus Waving Distortion"))
        }),
        group(QStringLiteral("Other"), {
            filter("offset",                QStringLiteral("Offset")),
            filter("crop_and_resize",       QStringLiteral("Crop and Resize")),
            filter("random_path",           QStringLiteral("Random Path")),
            filter("convert_16_to_8",       QStringLiteral("Convert 16-to-8-bit Layer"))
        })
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

bool KisAdjustmentsFacade::browserOpen() const { return m_browserOpen; }
void KisAdjustmentsFacade::setBrowserOpen(bool open)
{
    if (m_browserOpen != open) {
        m_browserOpen = open;
        Q_EMIT browserOpenChanged();
    }
}

QVariantList KisAdjustmentsFacade::filterGroups() const { return m_filterGroups; }

void KisAdjustmentsFacade::openBrowser()
{
    setBrowserOpen(true);
}

void KisAdjustmentsFacade::closeBrowser()
{
    setBrowserOpen(false);
}

void KisAdjustmentsFacade::selectMoreFilter(const QString &filterId, const QString &label)
{
    setBrowserOpen(false);
    setPopoverOpen(false);
    Q_EMIT sigMoreFilterRequested(filterId, label);
}
