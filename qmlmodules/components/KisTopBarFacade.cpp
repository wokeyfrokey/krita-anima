/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisTopBarFacade.h"

KisTopBarFacade::KisTopBarFacade(QObject *parent)
    : QObject(parent)
{
}

QString KisTopBarFacade::activeTool() const
{
    return m_activeTool;
}

void KisTopBarFacade::setActiveTool(const QString &toolId)
{
    if (m_activeTool == toolId) {
        return;
    }
    m_activeTool = toolId;
    Q_EMIT activeToolChanged();
}

QColor KisTopBarFacade::activeColor() const
{
    return m_activeColor;
}

void KisTopBarFacade::setActiveColor(const QColor &color)
{
    if (!color.isValid() || m_activeColor == color) {
        return;
    }
    m_activeColor = color;
    Q_EMIT activeColorChanged();
}

bool KisTopBarFacade::canvasOnly() const
{
    return m_canvasOnly;
}

void KisTopBarFacade::setCanvasOnly(bool enabled)
{
    if (m_canvasOnly == enabled) {
        return;
    }
    m_canvasOnly = enabled;
    Q_EMIT canvasOnlyChanged();
}

void KisTopBarFacade::requestGallery()
{
    Q_EMIT sigGalleryRequested();
}

void KisTopBarFacade::toggleActions()
{
    Q_EMIT sigActionsToggled();
}

void KisTopBarFacade::toggleAdjustments()
{
    Q_EMIT sigAdjustmentsToggled();
}

void KisTopBarFacade::toggleSelection()
{
    Q_EMIT sigSelectionToggled();
}

void KisTopBarFacade::toggleTransform()
{
    Q_EMIT sigTransformToggled();
}

void KisTopBarFacade::activateTool(const QString &toolId)
{
    if (m_activeTool == toolId) {
        Q_EMIT sigBrushPopoverRequested(toolId);
    } else {
        setActiveTool(toolId);
    }
}

void KisTopBarFacade::toggleLayers()
{
    Q_EMIT sigLayersToggled();
}

void KisTopBarFacade::toggleColor()
{
    Q_EMIT sigColorToggled();
}
