/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisStudioModeFacade.h"

KisStudioModeFacade::KisStudioModeFacade(QObject *parent)
    : QObject(parent)
{
}

KisStudioModeFacade::StudioMode KisStudioModeFacade::activeMode() const
{
    return m_activeMode;
}

void KisStudioModeFacade::setActiveMode(StudioMode mode)
{
    if (!m_v2ModesEnabled && mode != StudioMode::Illustration) {
        return;
    }
    if (m_activeMode != mode) {
        m_activeMode = mode;
        Q_EMIT activeModeChanged();
    }
}

bool KisStudioModeFacade::v2ModesEnabled() const
{
    return m_v2ModesEnabled;
}

void KisStudioModeFacade::setV2ModesEnabled(bool enabled)
{
    if (m_v2ModesEnabled == enabled) {
        return;
    }
    m_v2ModesEnabled = enabled;
    if (!m_v2ModesEnabled && m_activeMode != StudioMode::Illustration) {
        m_activeMode = StudioMode::Illustration;
        Q_EMIT activeModeChanged();
    }
    Q_EMIT v2ModesEnabledChanged();
}
