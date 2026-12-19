/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_THUMB_SIDEBAR_FACADE_H
#define KIS_THUMB_SIDEBAR_FACADE_H

#include <QObject>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class KisCanvasResourceProvider;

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

private:
    QPointer<KisCanvasResourceProvider> m_provider;
    bool m_canUndo = false;
    bool m_canRedo = false;
    bool m_alignRight = false;
};

#endif // KIS_THUMB_SIDEBAR_FACADE_H
