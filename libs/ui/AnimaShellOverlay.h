/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef ANIMA_SHELL_OVERLAY_H
#define ANIMA_SHELL_OVERLAY_H

#include <QtGlobal>

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)

#include <QPointer>
#include <QQuickWidget>

class QEvent;
class QSinglePointEvent;

/**
 * @brief Translucent Qt Quick overlay that hosts the krita-anima canvas shell
 * across the whole Krita main window, leaving the live OpenGL canvas visible
 * through its transparent areas (Phase 3D full-window live host mount).
 *
 * The widget loads an inline binding component (declared in the .cpp) that
 * instantiates @c AnimaCanvasShell.qml and injects every C++ facade into the
 * shell's `property var` slots. Because the component is created through the
 * @c org.krita.components QML module, this class references **no** @c
 * kritaqmlcomponents C++ symbols: the `kritaui -> qml module` direction stays
 * link-free, matching the AnimaHostController bridge contract.
 *
 * Pointer events that hit no interactive chrome item are cloned and forwarded
 * to the canvas so drawing, panning and tablet input keep working through the
 * overlay (canvas pass-through).
 */
class AnimaShellOverlay : public QQuickWidget
{
    Q_OBJECT

public:
    explicit AnimaShellOverlay(QWidget *parent = nullptr);
    ~AnimaShellOverlay() override;

    /** @brief Whether the shell component loaded successfully. */
    bool hasShell() const;

    /** @brief Reparents the overlay onto @p host, syncs geometry, raises it. */
    void attachToHost(QWidget *host);

    /**
     * @brief Sets the exact canvas widget forwarded events target.
     *
     * Needed once the overlay is parented to the whole main window: a
     * findChild<QOpenGLWidget*> from there could hit a background subwindow's
     * canvas. Passing the active KisView's canvas keeps input on the right one.
     */
    void setCanvasHint(QWidget *canvas);

protected:
    bool event(QEvent *event) override;
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    /** @brief True if interactive QML chrome (buttons, drawers, popovers) is under @p scenePos. */
    bool chromeAt(const QPointF &scenePos);
    /** @brief Clones @p event, re-points it at the canvas and delivers it there. */
    void forwardToCanvas(QSinglePointEvent *event);

    QPointer<QWidget> m_host;
    QPointer<QWidget> m_canvasHint;
};

#endif // QT_VERSION >= 6.0.0

#endif // ANIMA_SHELL_OVERLAY_H
