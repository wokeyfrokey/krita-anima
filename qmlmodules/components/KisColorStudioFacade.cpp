/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisColorStudioFacade.h"

KisColorStudioFacade::KisColorStudioFacade(QObject *parent)
    : QObject(parent)
{
    m_paletteSwatches = {
        QColor("#F4F4F8"), QColor("#A9ABB8"), QColor("#4DA3FF"), QColor("#3CCB7F"),
        QColor("#F5B841"), QColor("#F06464"), QColor("#9B72FF"), QColor("#2A2A32")
    };
}

QColor KisColorStudioFacade::foregroundColor() const
{
    return m_fgColor;
}

void KisColorStudioFacade::setForegroundColor(const QColor &color)
{
    if (!color.isValid() || m_fgColor == color) {
        return;
    }
    m_fgColor = color;
    Q_EMIT foregroundColorChanged();
}

QColor KisColorStudioFacade::backgroundColor() const
{
    return m_bgColor;
}

void KisColorStudioFacade::setBackgroundColor(const QColor &color)
{
    if (!color.isValid() || m_bgColor == color) {
        return;
    }
    m_bgColor = color;
    Q_EMIT backgroundColorChanged();
}

QString KisColorStudioFacade::activeTab() const
{
    return m_activeTab;
}

void KisColorStudioFacade::setActiveTab(const QString &tab)
{
    if (m_activeTab == tab) {
        return;
    }
    m_activeTab = tab;
    Q_EMIT activeTabChanged();
}

QString KisColorStudioFacade::harmonyRule() const
{
    return m_harmonyRule;
}

void KisColorStudioFacade::setHarmonyRule(const QString &rule)
{
    if (m_harmonyRule == rule) {
        return;
    }
    m_harmonyRule = rule;
    Q_EMIT harmonyRuleChanged();
}

QStringList KisColorStudioFacade::harmonyRules() const
{
    return {
        QStringLiteral("Complementary"),
        QStringLiteral("Analogous"),
        QStringLiteral("Triadic"),
        QStringLiteral("Split Complementary")
    };
}

QVariantList KisColorStudioFacade::paletteSwatches() const
{
    return m_paletteSwatches;
}

bool KisColorStudioFacade::popoverOpen() const
{
    return m_popoverOpen;
}

void KisColorStudioFacade::setPopoverOpen(bool open)
{
    if (m_popoverOpen == open) {
        return;
    }
    m_popoverOpen = open;
    Q_EMIT popoverOpenChanged();
}

bool KisColorStudioFacade::miniPaletteDetached() const
{
    return m_miniPaletteDetached;
}

void KisColorStudioFacade::setMiniPaletteDetached(bool detached)
{
    if (m_miniPaletteDetached == detached) {
        return;
    }
    m_miniPaletteDetached = detached;
    Q_EMIT miniPaletteDetachedChanged();
}

void KisColorStudioFacade::swapColors()
{
    const QColor tmp = m_fgColor;
    m_fgColor = m_bgColor;
    m_bgColor = tmp;
    Q_EMIT foregroundColorChanged();
    Q_EMIT backgroundColorChanged();
}

void KisColorStudioFacade::setPaletteSwatches(const QVariantList &swatches)
{
    m_paletteSwatches = swatches;
    Q_EMIT paletteSwatchesChanged();
}

QVariantList KisColorStudioFacade::harmonyColors() const
{
    const float h = m_fgColor.hueF() < 0.0f ? 0.0f : m_fgColor.hueF();
    const float s = m_fgColor.saturationF();
    const float v = m_fgColor.valueF();
    auto shifted = [h, s, v](float delta) {
        float nh = h + delta;
        while (nh >= 1.0f) nh -= 1.0f;
        while (nh < 0.0f) nh += 1.0f;
        return QColor::fromHsvF(nh, s, v);
    };

    if (m_harmonyRule == QStringLiteral("Analogous")) {
        return { shifted(-1.0f / 12.0f), m_fgColor, shifted(1.0f / 12.0f) };
    }
    if (m_harmonyRule == QStringLiteral("Triadic")) {
        return { m_fgColor, shifted(1.0f / 3.0f), shifted(2.0f / 3.0f) };
    }
    if (m_harmonyRule == QStringLiteral("Split Complementary")) {
        return { m_fgColor, shifted(5.0f / 12.0f), shifted(7.0f / 12.0f) };
    }
    return { m_fgColor, shifted(0.5f) };
}

void KisColorStudioFacade::dismissOnCanvasTouch()
{
    setPopoverOpen(false);
}
