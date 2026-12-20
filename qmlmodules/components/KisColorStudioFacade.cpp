/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisColorStudioFacade.h"

#include <KoColor.h>
#include <KoColorSpaceRegistry.h>
#include <KisView.h>
#include <AnimaHostController.h>
#include <kis_canvas_resource_provider.h>

KisColorStudioFacade::KisColorStudioFacade(QObject *parent)
    : QObject(parent)
{
    m_paletteSwatches = {
        QColor("#F4F4F8"), QColor("#A9ABB8"), QColor("#4DA3FF"), QColor("#3CCB7F"),
        QColor("#F5B841"), QColor("#F06464"), QColor("#9B72FF"), QColor("#2A2A32")
    };
    AnimaHostController::registerFacade(this);
}

void KisColorStudioFacade::attachView(QObject *view)
{
    KisView *kisView = qobject_cast<KisView *>(view);
    if (!kisView || !kisView->resourceProvider()) {
        return;
    }

    if (m_provider) {
        disconnect(m_provider, nullptr, this, nullptr);
    }
    m_provider = kisView->resourceProvider();

    // Seed displayed state from the live engine colors.
    m_fgColor = m_provider->fgColor().toQColor();
    m_bgColor = m_provider->bgColor().toQColor();
    if (m_fgColor.hsvHue() >= 0) {
        m_lastHue = m_fgColor.hsvHue();
    }

    connect(m_provider, &KisCanvasResourceProvider::sigFGColorChanged,
            this, &KisColorStudioFacade::slotProviderFgChanged);
    connect(m_provider, &KisCanvasResourceProvider::sigBGColorChanged,
            this, &KisColorStudioFacade::slotProviderBgChanged);

    Q_EMIT foregroundColorChanged();
    Q_EMIT backgroundColorChanged();
}

void KisColorStudioFacade::slotProviderFgChanged(const KoColor &color)
{
    m_syncingFromProvider = true;
    setForegroundColor(color.toQColor());
    m_syncingFromProvider = false;
}

void KisColorStudioFacade::slotProviderBgChanged(const KoColor &color)
{
    m_syncingFromProvider = true;
    setBackgroundColor(color.toQColor());
    m_syncingFromProvider = false;
}

void KisColorStudioFacade::pushForegroundColorToProvider()
{
    if (m_provider && !m_syncingFromProvider) {
        m_provider->slotSetFGColor(KoColor(m_fgColor, KoColorSpaceRegistry::instance()->rgb8()));
    }
}

void KisColorStudioFacade::pushBackgroundColorToProvider()
{
    if (m_provider && !m_syncingFromProvider) {
        m_provider->slotSetBGColor(KoColor(m_bgColor, KoColorSpaceRegistry::instance()->rgb8()));
    }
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
    if (m_fgColor.hsvHue() >= 0) {
        m_lastHue = m_fgColor.hsvHue();
    }
    Q_EMIT foregroundColorChanged();
    pushForegroundColorToProvider();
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
    pushBackgroundColorToProvider();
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
    pushForegroundColorToProvider();
    pushBackgroundColorToProvider();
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

qreal KisColorStudioFacade::currentHue() const
{
    const int hue = m_fgColor.hsvHue();
    return hue < 0 ? m_lastHue : static_cast<qreal>(hue);
}

qreal KisColorStudioFacade::currentSaturation() const
{
    return m_fgColor.hsvSaturationF();
}

qreal KisColorStudioFacade::currentValue() const
{
    return m_fgColor.valueF();
}

void KisColorStudioFacade::setColorHsv(qreal hueDegrees, qreal saturation, qreal value, qreal alpha)
{
    qreal hue = hueDegrees;
    while (hue < 0.0) {
        hue += 360.0;
    }
    while (hue >= 360.0) {
        hue -= 360.0;
    }
    m_lastHue = hue;
    const QColor next = QColor::fromHsvF(hue / 360.0,
                                         qBound(0.0, saturation, 1.0),
                                         qBound(0.0, value, 1.0),
                                         qBound(0.0, alpha, 1.0));
    if (next == m_fgColor) {
        return;
    }
    m_fgColor = next;
    Q_EMIT foregroundColorChanged();
    Q_EMIT sigColorPicked(m_fgColor);
    pushForegroundColorToProvider();
}
