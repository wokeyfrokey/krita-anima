/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_TOP_BAR_FACADE_H
#define KIS_TOP_BAR_FACADE_H

#include <QColor>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QtQml/qqmlregistration.h>

// Qt >= 6.8 moc data requires complete types for slot parameters
// (slotToolChanged(KoCanvasController *), slotForegroundColorChanged(const KoColor &)).
#include <KoCanvasController.h>
#include <KoColor.h>

class KisCanvasResourceProvider;
class KisView;

/**
 * @brief QML-facing facade for the floating @c TopBar.
 *
 * Tracks the active primary tool and foreground color dot while dispatching
 * signals to toggle corresponding popovers and contextual tool bars. When
 * attached to a live @c KisView, the active-tool and active-color properties
 * mirror the engine state and @c activateTool switches the real default tool.
 */
class KisTopBarFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString activeTool READ activeTool WRITE setActiveTool NOTIFY activeToolChanged)
    Q_PROPERTY(QColor activeColor READ activeColor WRITE setActiveColor NOTIFY activeColorChanged)
    Q_PROPERTY(bool canvasOnly READ canvasOnly WRITE setCanvasOnly NOTIFY canvasOnlyChanged)

public:
    explicit KisTopBarFacade(QObject *parent = nullptr);
    ~KisTopBarFacade() override = default;

    QString activeTool() const;
    void setActiveTool(const QString &toolId);

    QColor activeColor() const;
    void setActiveColor(const QColor &color);

    bool canvasOnly() const;
    void setCanvasOnly(bool enabled);

    /** @brief Requests returning to the Gallery / Welcome screen. */
    Q_INVOKABLE void requestGallery();

    /** @brief Requests toggling the Actions / Settings popover. */
    Q_INVOKABLE void toggleActions();

    /** @brief Requests toggling the Adjustments / Filters popover. */
    Q_INVOKABLE void toggleAdjustments();

    /** @brief Activates or toggles the Selection contextual bar. */
    Q_INVOKABLE void toggleSelection();

    /** @brief Activates or toggles the Transform contextual bar. */
    Q_INVOKABLE void toggleTransform();

    /** @brief Activates the specified drawing tool (@c "brush", @c "smudge", @c "eraser"). */
    Q_INVOKABLE void activateTool(const QString &toolId);

    /** @brief Requests toggling the Layers Drawer. */
    Q_INVOKABLE void toggleLayers();

    /** @brief Requests toggling the Color Studio popover. */
    Q_INVOKABLE void toggleColor();

    /**
     * @brief Meta-visible host entry point: mirrors the active tool, FG color
     * and canvas-only state from @p view, and routes activateTool() to the
     * real default-tool activation pipeline.
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* for
     *        meta-visible host attachment without a host->components link edge.
     */
    Q_INVOKABLE void attachView(QObject *view);

Q_SIGNALS:
    void activeToolChanged();
    void activeColorChanged();
    void canvasOnlyChanged();

    void sigGalleryRequested();
    void sigActionsToggled();
    void sigAdjustmentsToggled();
    void sigSelectionToggled();
    void sigTransformToggled();
    void sigBrushPopoverRequested(const QString &toolId);
    void sigLayersToggled();
    void sigColorToggled();

private Q_SLOTS:
    /** @brief Re-reads KoToolManager::activeToolId() after a tool switch. */
    void slotToolChanged(KoCanvasController *canvas);

    /** @brief Mirrors the engine foreground color into activeColor. */
    void slotForegroundColorChanged(const KoColor &color);

    /** @brief Mirrors the view_show_canvas_only action state. */
    void slotCanvasOnlyToggled(bool checked);

private:
    QPointer<KisView> m_view;
    QPointer<KisCanvasResourceProvider> m_provider;
    QString m_activeTool = QStringLiteral("brush");
    QColor m_activeColor = QColor(77, 163, 255);
    bool m_canvasOnly = false;
};

#endif // KIS_TOP_BAR_FACADE_H
