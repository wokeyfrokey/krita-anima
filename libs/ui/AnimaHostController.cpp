/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "AnimaHostController.h"

#include <QMetaObject>
#include <QMetaMethod>
#include <QSettings>

#include "KisMainWindow.h"
#include "KisView.h"
#include "KisViewManager.h"

namespace {
/// Mirrors AnimaFeatureFlags::kDefaultEnableAnimaShell; the QML singleton
/// remains the UI-side source of truth, this key only allows host-side opt-out.
constexpr auto kEnableShellKey = "anima/enableAnimaShell";
}

QPointer<AnimaHostController> AnimaHostController::s_active;
QList<QPointer<QObject>> AnimaHostController::s_pendingFacades;
bool AnimaHostController::s_shellOverrideSet = false;
bool AnimaHostController::s_shellOverrideValue = true;

AnimaHostController::AnimaHostController(KisMainWindow *window, QObject *parent)
    : QObject(parent)
    , m_window(window)
{
    if (m_window && m_window->viewManager()) {
        connect(m_window->viewManager(), &KisViewManager::viewChanged,
                this, &AnimaHostController::rebindActiveView);
    }

    // The Anima shell is single-window today: the most recently created host
    // owns the facade graph. Facades registered before this point are drained.
    s_active = this;
    drainPendingFacades();
}

AnimaHostController::~AnimaHostController()
{
    if (s_active == this) {
        s_active = nullptr;
    }
}

bool AnimaHostController::isEnabled()
{
    if (s_shellOverrideSet) {
        return s_shellOverrideValue;
    }
    QSettings settings;
    return settings.value(QLatin1String(kEnableShellKey), true).toBool();
}

void AnimaHostController::setShellEnabled(bool enabled)
{
    s_shellOverrideSet = true;
    s_shellOverrideValue = enabled;
    if (!enabled) {
        // Facades that never got attached must not leak into a later binding.
        s_pendingFacades.clear();
    }
}

void AnimaHostController::attachFacade(QObject *facade)
{
    if (!facade || m_facades.contains(facade)) {
        return;
    }
    m_facades.append(facade);

    // Deferred so registration during facade construction stays safe: the
    // queued call runs once the facade (and its QML bindings) are complete.
    QMetaObject::invokeMethod(this, "rebindActiveView", Qt::QueuedConnection);
}

void AnimaHostController::attachShellRoot(QObject *shellRoot)
{
    if (!shellRoot) {
        return;
    }
    m_shellRoot = shellRoot;
    rebindActiveView();
}

void AnimaHostController::registerFacade(QObject *facade)
{
    if (!facade || !isEnabled()) {
        return;
    }
    if (s_active) {
        s_active->attachFacade(facade);
        return;
    }
    if (!s_pendingFacades.contains(facade)) {
        s_pendingFacades.append(facade);
    }
}

int AnimaHostController::pendingFacadeCount()
{
    return s_pendingFacades.size();
}

void AnimaHostController::drainPendingFacades()
{
    const QList<QPointer<QObject>> pending = s_pendingFacades;
    s_pendingFacades.clear();
    for (const QPointer<QObject> &facade : pending) {
        if (facade) {
            attachFacade(facade);
        }
    }
}

void AnimaHostController::rebindActiveView()
{
    KisView *view = currentView();
    if (!view) {
        return;
    }

    const QList<QPointer<QObject>> facades = m_facades;
    for (const QPointer<QObject> &facade : facades) {
        if (facade) {
            invokeAttachView(facade, view);
        }
    }

    if (m_shellRoot) {
        const QList<QObject *> children = m_shellRoot->findChildren<QObject *>();
        for (QObject *child : children) {
            invokeAttachView(child, view);
        }
        invokeAttachView(m_shellRoot.data(), view);
    }

    Q_EMIT facadesRebound();
}

KisView *AnimaHostController::currentView() const
{
    return m_window ? m_window->activeView() : nullptr;
}

void AnimaHostController::invokeAttachView(QObject *facade, KisView *view)
{
    if (!facade || !view) {
        return;
    }
    const QMetaObject *meta = facade->metaObject();
    if (meta->indexOfMethod(QMetaObject::normalizedSignature("attachView(QObject*)")) < 0) {
        return;
    }
    QMetaObject::invokeMethod(facade, "attachView",
                              Qt::DirectConnection,
                              Q_ARG(QObject *, view));
}
