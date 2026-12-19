/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisComicModeFacade.h"

KisComicModeFacade::KisComicModeFacade(QObject *parent)
    : QObject(parent)
{
}

QString KisComicModeFacade::activeComicTool() const { return m_activeComicTool; }
void KisComicModeFacade::setActiveComicTool(const QString &toolId)
{
    if (m_activeComicTool != toolId) {
        m_activeComicTool = toolId;
        Q_EMIT activeComicToolChanged();
    }
}

bool KisComicModeFacade::assistantsEnabled() const { return m_assistantsEnabled; }
void KisComicModeFacade::setAssistantsEnabled(bool enabled)
{
    if (m_assistantsEnabled != enabled) {
        m_assistantsEnabled = enabled;
        Q_EMIT assistantsEnabledChanged();
    }
}

bool KisComicModeFacade::colorizeMaskActive() const { return m_colorizeMaskActive; }
void KisComicModeFacade::setColorizeMaskActive(bool active)
{
    if (m_colorizeMaskActive != active) {
        m_colorizeMaskActive = active;
        Q_EMIT colorizeMaskActiveChanged();
    }
}

void KisComicModeFacade::selectTool(const QString &toolId)
{
    setActiveComicTool(toolId);
    Q_EMIT sigComicToolSelected(toolId);
}

void KisComicModeFacade::updateColorizeMask()
{
    Q_EMIT sigColorizeMaskUpdateRequested();
}

void KisComicModeFacade::convertColorizeMaskToPaint()
{
    Q_EMIT sigColorizeMaskConvertRequested();
}
