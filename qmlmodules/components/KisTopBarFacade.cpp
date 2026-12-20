/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisTopBarFacade.h"

#include <KisDocument.h>
#include <KisView.h>
#include <KisViewManager.h>
#include <AnimaHostController.h>
#include <KoColor.h>
#include <KoToolManager.h>
#include <QAction>
#include <kactioncollection.h>
#include <kis_action.h>
#include <kis_action_manager.h>
#include <kis_canvas_resource_provider.h>

namespace {
/// KoToolFactoryBase id of the freehand brush default tool.
constexpr auto kBrushToolId = "KritaShape/KisToolBrush";

/// Maps a live KoToolManager tool id back to the TopBar model identifier.
QString topBarToolId(const QString &engineToolId, bool eraserMode)
{
    if (engineToolId == QLatin1String(kBrushToolId)) {
        return eraserMode ? QStringLiteral("eraser") : QStringLiteral("brush");
    }
    return engineToolId;
}

/**
 * @brief Resolves a view action by name (TouchDocker recipe: KisActionManager
 * first, view action collection as fallback).
 */
QAction *viewAction(KisViewManager *viewManager, const QString &name)
{
    if (!viewManager) {
        return nullptr;
    }
    if (KisActionManager *manager = viewManager->actionManager()) {
        if (KisAction *action = manager->actionByName(name)) {
            return action;
        }
    }
    if (KisKActionCollection *collection = viewManager->actionCollection()) {
        return collection->action(name);
    }
    return nullptr;
}
}

KisTopBarFacade::KisTopBarFacade(QObject *parent)
    : QObject(parent)
{
    AnimaHostController::registerFacade(this);
}

void KisTopBarFacade::attachView(QObject *view)
{
    KisView *kisView = qobject_cast<KisView *>(view);
    if (!kisView || !kisView->viewManager()) {
        return;
    }
    m_view = kisView;
    m_provider = kisView->resourceProvider();

    if (m_provider) {
        connect(m_provider, &KisCanvasResourceProvider::sigFGColorChanged,
                this, &KisTopBarFacade::slotForegroundColorChanged);
        setActiveColor(m_provider->fgColor().toQColor());
    }

    KoToolManager *toolManager = kisView->viewManager()->toolManager();
    if (toolManager) {
        connect(toolManager, &KoToolManager::changedTool,
                this, &KisTopBarFacade::slotToolChanged);
        setActiveTool(topBarToolId(toolManager->activeToolId(),
                                   m_provider ? m_provider->eraserMode() : false));
    }

    if (QAction *canvasOnly = viewAction(kisView->viewManager(),
                                         QStringLiteral("view_show_canvas_only"))) {
        connect(canvasOnly, &QAction::toggled,
                this, &KisTopBarFacade::slotCanvasOnlyToggled, Qt::UniqueConnection);
        setCanvasOnly(canvasOnly->isChecked());
    }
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

    if (m_view && m_view->viewManager()) {
        if (QAction *canvasOnly = viewAction(m_view->viewManager(),
                                             QStringLiteral("view_show_canvas_only"))) {
            if (canvasOnly->isChecked() != enabled) {
                canvasOnly->trigger();
            }
        }
    }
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
        return;
    }

    // Switch the real default tool when attached; eraser/smudge share the
    // freehand brush tool in Krita (eraser is a provider flag, smudge is a
    // paintop preset selected through the Brush Library).
    if (m_view && m_view->viewManager() && m_view->viewManager()->toolManager()) {
        m_view->viewManager()->toolManager()->switchToolRequested(QLatin1String(kBrushToolId));
    }
    if (m_provider) {
        m_provider->setEraserMode(toolId == QStringLiteral("eraser"));
    }

    setActiveTool(toolId);
}

void KisTopBarFacade::slotToolChanged(KoCanvasController *canvas)
{
    Q_UNUSED(canvas);
    if (m_view && m_view->viewManager() && m_view->viewManager()->toolManager()) {
        setActiveTool(topBarToolId(m_view->viewManager()->toolManager()->activeToolId(),
                                   m_provider ? m_provider->eraserMode() : false));
    }
}

void KisTopBarFacade::slotForegroundColorChanged(const KoColor &color)
{
    setActiveColor(color.toQColor());
}

void KisTopBarFacade::slotCanvasOnlyToggled(bool checked)
{
    setCanvasOnly(checked);
}

void KisTopBarFacade::toggleLayers()
{
    Q_EMIT sigLayersToggled();
}

void KisTopBarFacade::toggleColor()
{
    Q_EMIT sigColorToggled();
}
