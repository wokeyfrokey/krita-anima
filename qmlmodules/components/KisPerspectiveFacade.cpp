/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisPerspectiveFacade.h"

KisPerspectiveFacade::KisPerspectiveFacade(QObject *parent)
    : QObject(parent)
{
}

bool KisPerspectiveFacade::popoverOpen() const { return m_popoverOpen; }
void KisPerspectiveFacade::setPopoverOpen(bool open)
{
    if (m_popoverOpen != open) {
        m_popoverOpen = open;
        Q_EMIT popoverOpenChanged();
    }
}

bool KisPerspectiveFacade::guidesVisible() const { return m_guidesVisible; }
void KisPerspectiveFacade::setGuidesVisible(bool visible)
{
    if (m_guidesVisible != visible) {
        m_guidesVisible = visible;
        Q_EMIT guidesVisibleChanged();
    }
}

bool KisPerspectiveFacade::snapEnabled() const { return m_snapEnabled; }
void KisPerspectiveFacade::setSnapEnabled(bool enabled)
{
    if (m_snapEnabled != enabled) {
        m_snapEnabled = enabled;
        Q_EMIT snapEnabledChanged();
    }
}

QString KisPerspectiveFacade::preset() const { return m_preset; }

QStringList KisPerspectiveFacade::presets() const
{
    return {
        QStringLiteral("1pt"), QStringLiteral("2pt"), QStringLiteral("3pt"),
        QStringLiteral("isometric"), QStringLiteral("fisheye"),
    };
}

void KisPerspectiveFacade::setPreset(const QString &presetId)
{
    if (!presets().contains(presetId) || m_preset == presetId) {
        return;
    }
    m_preset = presetId;
    Q_EMIT presetChanged();
    Q_EMIT sigPresetRequested(presetId);
}

void KisPerspectiveFacade::resetGuides()
{
    setGuidesVisible(false);
    setSnapEnabled(false);
    if (m_preset != QLatin1String("2pt")) {
        m_preset = QStringLiteral("2pt");
        Q_EMIT presetChanged();
    }
    Q_EMIT sigResetGuidesRequested();
}

void KisPerspectiveFacade::dismiss() { setPopoverOpen(false); }
