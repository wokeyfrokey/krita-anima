/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_RADIAL_MENU_FACADE_H
#define KIS_RADIAL_MENU_FACADE_H

#include <QObject>
#include <QPointF>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the Phase 4 Radial Quick Menu.
 *
 * Provides a customizable radial action-slot replacement prototype for
 * @c KisPopupPalette (@c libs/ui/kis_popup_palette.h) while leaving the
 * legacy widget intact as a fallback.
 */
class KisRadialMenuFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool menuOpen READ menuOpen WRITE setMenuOpen NOTIFY menuOpenChanged)
    Q_PROPERTY(QPointF anchorPoint READ anchorPoint WRITE setAnchorPoint NOTIFY anchorPointChanged)
    Q_PROPERTY(QVariantList actionSlots READ actionSlots NOTIFY actionSlotsChanged)
    Q_PROPERTY(QVariantList favoriteBrushes READ favoriteBrushes NOTIFY favoriteBrushesChanged)

public:
    explicit KisRadialMenuFacade(QObject *parent = nullptr);
    ~KisRadialMenuFacade() override = default;

    bool menuOpen() const;
    void setMenuOpen(bool open);

    QPointF anchorPoint() const;
    void setAnchorPoint(const QPointF &point);

    QVariantList actionSlots() const;
    QVariantList favoriteBrushes() const;

    /**
     * @brief Opens the radial menu centered near @p canvasPos.
     * @param canvasPos Screen/canvas coordinates of the stylus or thumb tap.
     */
    Q_INVOKABLE void openAt(const QPointF &canvasPos);

    /** @brief Dismisses the radial menu. */
    Q_INVOKABLE void dismiss();

    /**
     * @brief Replaces the customizable radial action slot definitions.
     * @param slots List of maps containing @c id and @c label keys.
     */
    Q_INVOKABLE void setActionSlots(const QVariantList &slots);

    /**
     * @brief Replaces the compact favorite brush ring entries.
     * @param brushes List of maps containing @c presetId and @c label keys.
     */
    Q_INVOKABLE void setFavoriteBrushes(const QVariantList &brushes);

    /**
     * @brief Triggers the action associated with @p actionId and closes the menu.
     * @param actionId Action identifier (e.g. @c "flip_horizontal").
     */
    Q_INVOKABLE void triggerSlot(const QString &actionId);

    /**
     * @brief Selects the favorite brush identified by @p presetId and closes the menu.
     * @param presetId Brush preset identifier.
     */
    Q_INVOKABLE void selectFavoriteBrush(const QString &presetId);

Q_SIGNALS:
    void menuOpenChanged();
    void anchorPointChanged();
    void actionSlotsChanged();
    void favoriteBrushesChanged();
    void sigActionTriggered(const QString &actionId);
    void sigFavoriteBrushSelected(const QString &presetId);

private:
    bool m_menuOpen = false;
    QPointF m_anchorPoint;
    QVariantList m_actionSlots;
    QVariantList m_favoriteBrushes;
};

#endif // KIS_RADIAL_MENU_FACADE_H
