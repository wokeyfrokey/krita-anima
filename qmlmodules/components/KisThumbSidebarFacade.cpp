/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisThumbSidebarFacade.h"

#include <kis_canvas_resource_provider.h>

KisThumbSidebarFacade::KisThumbSidebarFacade(QObject *parent)
    : QObject(parent)
{
}

void KisThumbSidebarFacade::setResourceProvider(KisCanvasResourceProvider *provider)
{
    if (m_provider == provider) {
        return;
    }

    if (m_provider) {
        disconnect(m_provider, nullptr, this, nullptr);
    }

    m_provider = provider;

    if (m_provider) {
        connect(m_provider,
                &KisCanvasResourceProvider::sigOpacityChanged,
                this,
                &KisThumbSidebarFacade::slotProviderOpacityChanged);
    }

    Q_EMIT brushSizeChanged();
    Q_EMIT brushOpacityChanged();
    Q_EMIT eraserModeChanged();
}

qreal KisThumbSidebarFacade::brushSize() const
{
    return m_provider ? m_provider->size() : 1.0;
}

void KisThumbSidebarFacade::setBrushSize(qreal size)
{
    if (!m_provider) {
        return;
    }
    const qreal clamped = qMax(1.0, size);
    if (!qFuzzyCompare(m_provider->size(), clamped)) {
        m_provider->setSize(clamped);
        Q_EMIT brushSizeChanged();
    }
}

qreal KisThumbSidebarFacade::brushOpacity() const
{
    return m_provider ? m_provider->opacity() : 1.0;
}

void KisThumbSidebarFacade::setBrushOpacity(qreal opacity)
{
    if (!m_provider) {
        return;
    }
    const qreal clamped = qBound(0.0, opacity, 1.0);
    if (!qFuzzyCompare(m_provider->opacity(), clamped)) {
        m_provider->setOpacity(clamped);
        Q_EMIT brushOpacityChanged();
    }
}

bool KisThumbSidebarFacade::eraserMode() const
{
    return m_provider ? m_provider->eraserMode() : false;
}

void KisThumbSidebarFacade::setEraserMode(bool enabled)
{
    if (!m_provider) {
        return;
    }
    if (m_provider->eraserMode() != enabled) {
        m_provider->setEraserMode(enabled);
        Q_EMIT eraserModeChanged();
    }
}

bool KisThumbSidebarFacade::canUndo() const
{
    return m_canUndo;
}

bool KisThumbSidebarFacade::canRedo() const
{
    return m_canRedo;
}

void KisThumbSidebarFacade::setUndoRedoAvailability(bool canUndo, bool canRedo)
{
    if (m_canUndo == canUndo && m_canRedo == canRedo) {
        return;
    }
    m_canUndo = canUndo;
    m_canRedo = canRedo;
    Q_EMIT undoRedoStateChanged();
}

bool KisThumbSidebarFacade::alignRight() const
{
    return m_alignRight;
}

void KisThumbSidebarFacade::setAlignRight(bool right)
{
    if (m_alignRight == right) {
        return;
    }
    m_alignRight = right;
    Q_EMIT alignRightChanged();
}

void KisThumbSidebarFacade::triggerEyedropper()
{
    Q_EMIT sigEyedropperRequested();
}

void KisThumbSidebarFacade::undo()
{
    if (m_canUndo) {
        Q_EMIT sigUndoRequested();
    }
}

void KisThumbSidebarFacade::redo()
{
    if (m_canRedo) {
        Q_EMIT sigRedoRequested();
    }
}

void KisThumbSidebarFacade::toggleEraserMode()
{
    setEraserMode(!eraserMode());
}

void KisThumbSidebarFacade::slotProviderOpacityChanged(qreal opacity)
{
    Q_UNUSED(opacity);
    Q_EMIT brushOpacityChanged();
}
