/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisRadialMenuFacade.h"

#include <QVariantMap>

KisRadialMenuFacade::KisRadialMenuFacade(QObject *parent)
    : QObject(parent)
{
    m_actionSlots = {
        QVariantMap{ { "id", "flip_horizontal" },  { "label", "Flip H" } },
        QVariantMap{ { "id", "alpha_lock" },       { "label", "Alpha Lock" } },
        QVariantMap{ { "id", "clear_layer" },      { "label", "Clear" } },
        QVariantMap{ { "id", "merge_down" },       { "label", "Merge" } },
        QVariantMap{ { "id", "copy_canvas" },      { "label", "Copy All" } },
        QVariantMap{ { "id", "reference_toggle" }, { "label", "Ref Toggle" } }
    };

    m_favoriteBrushes = {
        QVariantMap{ { "presetId", "fav_1" }, { "label", "1" } },
        QVariantMap{ { "presetId", "fav_2" }, { "label", "2" } },
        QVariantMap{ { "presetId", "fav_3" }, { "label", "3" } },
        QVariantMap{ { "presetId", "fav_4" }, { "label", "4" } },
        QVariantMap{ { "presetId", "fav_5" }, { "label", "5" } },
        QVariantMap{ { "presetId", "fav_6" }, { "label", "6" } }
    };
}

bool KisRadialMenuFacade::menuOpen() const
{
    return m_menuOpen;
}

void KisRadialMenuFacade::setMenuOpen(bool open)
{
    if (m_menuOpen == open) {
        return;
    }
    m_menuOpen = open;
    Q_EMIT menuOpenChanged();
}

QPointF KisRadialMenuFacade::anchorPoint() const
{
    return m_anchorPoint;
}

void KisRadialMenuFacade::setAnchorPoint(const QPointF &point)
{
    if (m_anchorPoint == point) {
        return;
    }
    m_anchorPoint = point;
    Q_EMIT anchorPointChanged();
}

QVariantList KisRadialMenuFacade::actionSlots() const
{
    return m_actionSlots;
}

QVariantList KisRadialMenuFacade::favoriteBrushes() const
{
    return m_favoriteBrushes;
}

void KisRadialMenuFacade::openAt(const QPointF &canvasPos)
{
    setAnchorPoint(canvasPos);
    setMenuOpen(true);
}

void KisRadialMenuFacade::dismiss()
{
    setMenuOpen(false);
}

void KisRadialMenuFacade::setActionSlots(const QVariantList &slots)
{
    m_actionSlots = slots;
    Q_EMIT actionSlotsChanged();
}

void KisRadialMenuFacade::setFavoriteBrushes(const QVariantList &brushes)
{
    m_favoriteBrushes = brushes;
    Q_EMIT favoriteBrushesChanged();
}

void KisRadialMenuFacade::triggerSlot(const QString &actionId)
{
    if (!actionId.isEmpty()) {
        Q_EMIT sigActionTriggered(actionId);
    }
    dismiss();
}

void KisRadialMenuFacade::selectFavoriteBrush(const QString &presetId)
{
    if (!presetId.isEmpty()) {
        Q_EMIT sigFavoriteBrushSelected(presetId);
    }
    dismiss();
}
