/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_THUMB_SIDEBAR_FACADE_H
#define KIS_THUMB_SIDEBAR_FACADE_H

#include <QObject>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class KisCanvasResourceProvider;
class KisView;
class KUndo2Stack;

/**
 * @brief Thin QML-facing facade over @c KisCanvasResourceProvider for the
 * Floating Edge Thumb Sidebar.
 *
 * Exposes Brush Size, Opacity, Eraser mode, Eyedropper trigger, Undo, Redo,
 * and left/right edge placement without modifying @c KisOpenGLCanvasRenderer.
 */
class KisThumbSidebarFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qreal brushSize READ brushSize WRITE setBrushSize NOTIFY brushSizeChanged)
    Q_PROPERTY(qreal brushOpacity READ brushOpacity WRITE setBrushOpacity NOTIFY brushOpacityChanged)
    Q_PROPERTY(bool eraserMode READ eraserMode WRITE setEraserMode NOTIFY eraserModeChanged)
    Q_PROPERTY(bool canUndo READ canUndo NOTIFY undoRedoStateChanged)
    Q_PROPERTY(bool canRedo READ canRedo NOTIFY undoRedoStateChanged)
    Q_PROPERTY(bool alignRight READ alignRight WRITE setAlignRight NOTIFY alignRightChanged)

public:
    explicit KisThumbSidebarFacade(QObject *parent = nullptr);
    ~KisThumbSidebarFacade() override = default;

    /**
     * @brief Attaches the facade to the active window's resource provider.
     * @param provider Non-owning pointer to @c KisCanvasResourceProvider.
     */
    void setResourceProvider(KisCanvasResourceProvider *provider);

    /**
     * @brief Meta-visible host entry point: resolves @p view to a @c KisView,
     * attaches the resource provider, binds the live undo stack and wires
     * eyedropper / undo / redo requests to their engine backends.
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* so
     *        the host can call this via @c QMetaObject::invokeMethod without
     *        linking against @c kritaqmlcomponents (export-cycle-free host).
     */
    Q_INVOKABLE void attachView(QObject *view);

    qreal brushSize() const;
    void setBrushSize(qreal size);

    qreal brushOpacity() const;
    void setBrushOpacity(qreal opacity);

    bool eraserMode() const;
    void setEraserMode(bool enabled);

    bool canUndo() const;
    bool canRedo() const;
    void setUndoRedoAvailability(bool canUndo, bool canRedo);

    bool alignRight() const;
    void setAlignRight(bool right);

    /** @brief Requests activating the quick eyedropper color sampler tool. */
    Q_INVOKABLE void triggerEyedropper();

    /** @brief Requests undoing the last canvas command. */
    Q_INVOKABLE void undo();

    /** @brief Requests redoing the last undone canvas command. */
    Q_INVOKABLE void redo();

    /** @brief Toggles eraser mode on the active brush preset. */
    Q_INVOKABLE void toggleEraserMode();

Q_SIGNALS:
    void brushSizeChanged();
    void brushOpacityChanged();
    void eraserModeChanged();
    void undoRedoStateChanged();
    void alignRightChanged();

    void sigEyedropperRequested();
    void sigUndoRequested();
    void sigRedoRequested();

private Q_SLOTS:
    void slotProviderOpacityChanged(qreal opacity);
    void slotStackCanUndoChanged(bool canUndo);
    void slotStackCanRedoChanged(bool canRedo);
    void slotPerformUndo();
    void slotPerformRedo();
    void slotSwitchToColorSampler();

private:
    QPointer<KisCanvasResourceProvider> m_provider;
    QPointer<KisView> m_view;
    QPointer<KUndo2Stack> m_undoStack;
    bool m_canUndo = false;
    bool m_canRedo = false;
    bool m_alignRight = false;
};

#endif // KIS_THUMB_SIDEBAR_FACADE_H
