/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef ANIMA_HOST_CONTROLLER_H
#define ANIMA_HOST_CONTROLLER_H

#include <QList>
#include <QObject>
#include <QPointer>

#include "kritaui_export.h"

class KisMainWindow;
class KisView;
class AnimaShellOverlay;

/**
 * @brief Header-free host bridge between the krita-anima QML shell facades
 * and Krita's live view backends.
 *
 * This class deliberately references **no** @c kritaqmlcomponents symbols:
 * facades are received as plain @c QObject pointers and attached through
 * @c QMetaObject::invokeMethod("attachView", ...). That keeps the only link
 * edge in the legal direction (`kritaqmlcomponents -> kritaui PRIVATE`) and
 * avoids a shared-library export cycle between `libs/ui` and the QML module.
 *
 * Runtime feature gating belongs to @c AnimaFeatureFlags on the QML side; the
 * bridge additionally honours the `anima/enableAnimaShell` setting so hosts
 * can disable attachment entirely without a rebuild (mirrors
 * `AnimaFeatureFlags::kDefaultEnableAnimaShell`).
 */
class KRITAUI_EXPORT AnimaHostController : public QObject
{
    Q_OBJECT

public:
    explicit AnimaHostController(KisMainWindow *window, QObject *parent = nullptr);
    ~AnimaHostController() override;

    /** @brief Whether the krita-anima shell bridge is enabled for this run. */
    static bool isEnabled();

    /**
     * @brief Pushes a runtime shell-flag change from the QML side.
     *
     * Mirrors @c AnimaFeatureFlags::enableAnimaShell (the UI-side source of
     * truth). Disabling stops every later facade attachment; already-bound
     * facades keep their engine connections until the shell is reloaded,
     * because detaching arbitrary QML-owned objects is not safe.
     */
    Q_INVOKABLE static void setShellEnabled(bool enabled);

    /**
     * @brief Attaches a single shell facade (any QObject exposing the
     * meta-invokable `attachView(QObject*)` entry point) to the current view.
     * @param facade Facade instance owned by the QML shell.
     */
    Q_INVOKABLE void attachFacade(QObject *facade);

    /**
     * @brief Attaches every `attachView`-capable descendant of @p shellRoot.
     * @param shellRoot Root object of the loaded AnimaCanvasShell component.
     */
    Q_INVOKABLE void attachShellRoot(QObject *shellRoot);

    /**
     * @brief Self-registration entry used by shell facades (they live in
     * `kritaqmlcomponents`, which legally links @c kritaui, never the other
     * way round).
     *
     * Registers @p facade with the currently active controller (if any) and
     * attaches it to that controller's active view. When no controller is
     * active yet, the facade stays pending and is attached as soon as one
     * becomes active.
     *
     * @param facade Any QObject exposing a meta-invokable
     *               `attachView(QObject*)` entry point.
     */
    static void registerFacade(QObject *facade);

    /** @brief Number of facades waiting for a host controller to appear. */
    static int pendingFacadeCount();

    /** @brief Re-runs attachment for the window's currently active view. */
    Q_INVOKABLE void rebindActiveView();

Q_SIGNALS:
    /** @brief Emitted after facades were (re)attached to a new view. */
    void facadesRebound();

private:
    KisView *currentView() const;
    static void invokeAttachView(QObject *facade, KisView *view);
    void drainPendingFacades();
    /**
     * @brief Qt 6 only: ensures the AnimaCanvasShell overlay is mounted on the
     * active @c KisView (created once per controller, re-hosted on view
     * changes, hidden when no view is open).
     */
    void syncShellMount();

    QPointer<KisMainWindow> m_window;
    QPointer<QObject> m_shellRoot;
    QList<QPointer<QObject>> m_facades;

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    QPointer<AnimaShellOverlay> m_overlay;
    bool m_shellMountFailed = false;
#endif

    /// Facades created before any shell host existed (self-registration queue).
    static QPointer<AnimaHostController> s_active;
    static QList<QPointer<QObject>> s_pendingFacades;

    /// Runtime shell flag pushed from AnimaFeatureFlags (unset = QSettings default).
    static bool s_shellOverrideSet;
    static bool s_shellOverrideValue;
};

#endif // ANIMA_HOST_CONTROLLER_H
