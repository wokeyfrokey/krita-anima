/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisTransformBarFacade.h"

KisTransformBarFacade::KisTransformBarFacade(QObject *parent)
    : QObject(parent)
{
}

bool KisTransformBarFacade::active() const { return m_active; }
void KisTransformBarFacade::setActive(bool active)
{
    if (m_active != active) {
        m_active = active;
        Q_EMIT activeChanged();
    }
}

QString KisTransformBarFacade::activeMode() const { return m_activeMode; }
void KisTransformBarFacade::setActiveMode(const QString &mode)
{
    if (m_activeMode != mode) {
        m_activeMode = mode;
        Q_EMIT activeModeChanged();
    }
}

bool KisTransformBarFacade::nonDestructiveMask() const { return m_nonDestructiveMask; }
void KisTransformBarFacade::setNonDestructiveMask(bool enabled)
{
    if (m_nonDestructiveMask != enabled) {
        m_nonDestructiveMask = enabled;
        Q_EMIT nonDestructiveMaskChanged();
    }
}

void KisTransformBarFacade::selectMode(const QString &mode)
{
    setActiveMode(mode);
    Q_EMIT sigModeSelected(mode);
}

void KisTransformBarFacade::triggerAction(const QString &actionId)
{
    Q_EMIT sigActionTriggered(actionId, m_nonDestructiveMask);
    if (actionId == QStringLiteral("apply") || actionId == QStringLiteral("cancel")) {
        setActive(false);
    }
}
