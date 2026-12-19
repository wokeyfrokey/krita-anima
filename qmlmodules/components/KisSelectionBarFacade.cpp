/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisSelectionBarFacade.h"

KisSelectionBarFacade::KisSelectionBarFacade(QObject *parent)
    : QObject(parent)
{
}

bool KisSelectionBarFacade::active() const { return m_active; }
void KisSelectionBarFacade::setActive(bool active)
{
    if (m_active != active) {
        m_active = active;
        Q_EMIT activeChanged();
    }
}

QString KisSelectionBarFacade::activeMode() const { return m_activeMode; }
void KisSelectionBarFacade::setActiveMode(const QString &mode)
{
    if (m_activeMode != mode) {
        m_activeMode = mode;
        Q_EMIT activeModeChanged();
    }
}

void KisSelectionBarFacade::selectMode(const QString &mode)
{
    setActiveMode(mode);
    Q_EMIT sigModeSelected(mode);
}

void KisSelectionBarFacade::triggerAction(const QString &actionId)
{
    Q_EMIT sigActionTriggered(actionId);
    if (actionId == QStringLiteral("done")) {
        setActive(false);
    }
}
