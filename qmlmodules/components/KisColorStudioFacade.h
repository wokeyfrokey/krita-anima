/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_COLOR_STUDIO_FACADE_H
#define KIS_COLOR_STUDIO_FACADE_H

#include <QColor>
#include <QObject>
#include <QPointer>
#include <QStringList>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Qt >= 6.8 moc data requires *complete* types for slot parameters:
// the KoColor& slots below must therefore include the header, not fwd-decl.
#include <KoColor.h>

class KisCanvasResourceProvider;
class KisView;

/**
 * @brief QML-facing color state facade for the Phase 4 Color Studio popover.
 *
 * Wraps active foreground/background color state, harmony rules, and swatch
 * palettes without coupling directly to desktop @c KisVisualColorSelector
 * widgets. When attached to a live @c KisView it mirrors and writes through
 * the engine's FG/BG @c KoColor pair.
 */
class KisColorStudioFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QColor foregroundColor READ foregroundColor WRITE setForegroundColor NOTIFY foregroundColorChanged)
    Q_PROPERTY(QColor backgroundColor READ backgroundColor WRITE setBackgroundColor NOTIFY backgroundColorChanged)
    Q_PROPERTY(QString activeTab READ activeTab WRITE setActiveTab NOTIFY activeTabChanged)
    Q_PROPERTY(QString harmonyRule READ harmonyRule WRITE setHarmonyRule NOTIFY harmonyRuleChanged)
    Q_PROPERTY(QStringList harmonyRules READ harmonyRules CONSTANT)
    Q_PROPERTY(QVariantList paletteSwatches READ paletteSwatches NOTIFY paletteSwatchesChanged)
    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(bool miniPaletteDetached READ miniPaletteDetached WRITE setMiniPaletteDetached NOTIFY miniPaletteDetachedChanged)

public:
    explicit KisColorStudioFacade(QObject *parent = nullptr);
    ~KisColorStudioFacade() override = default;

    QColor foregroundColor() const;
    void setForegroundColor(const QColor &color);

    QColor backgroundColor() const;
    void setBackgroundColor(const QColor &color);

    QString activeTab() const;
    void setActiveTab(const QString &tab);

    QString harmonyRule() const;
    void setHarmonyRule(const QString &rule);

    QStringList harmonyRules() const;
    QVariantList paletteSwatches() const;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    bool miniPaletteDetached() const;
    void setMiniPaletteDetached(bool detached);

    /**
     * @brief Meta-visible host entry point: binds the facade to the active
     * view's @c KisCanvasResourceProvider so FG/BG edits read/write live
     * engine colors instead of mock state.
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* for
     *        meta-visible @c QMetaObject::invokeMethod host attachment.
     */
    Q_INVOKABLE void attachView(QObject *view);

    /** @brief Swaps foreground and background colors. */
    Q_INVOKABLE void swapColors();

    /** @brief Replaces displayed palette swatches. */
    Q_INVOKABLE void setPaletteSwatches(const QVariantList &swatches);

    /** @brief Returns computed harmony colors for the active foreground color and rule. */
    Q_INVOKABLE QVariantList harmonyColors() const;

    /** @brief Dismisses the unpinned popover on outside stylus canvas touch. */
    Q_INVOKABLE void dismissOnCanvasTouch();

    /**
     * @brief Current picker hue in degrees (0-360). Achromatic foreground
     * colors fall back to the last hue the user picked.
     */
    Q_INVOKABLE qreal currentHue() const;

    /** @brief Current foreground saturation in [0, 1]. */
    Q_INVOKABLE qreal currentSaturation() const;

    /** @brief Current foreground value (brightness) in [0, 1]. */
    Q_INVOKABLE qreal currentValue() const;

    /**
     * @brief Live HSV update from the interactive Disc / Square pickers.
     * @param hueDegrees Hue in degrees; wrapped into [0, 360).
     * @param saturation Saturation in [0, 1] (clamped).
     * @param value Value in [0, 1] (clamped).
     * @param alpha Alpha in [0, 1] (clamped, default opaque).
     */
    Q_INVOKABLE void setColorHsv(qreal hueDegrees, qreal saturation, qreal value, qreal alpha = 1.0);

Q_SIGNALS:
    void foregroundColorChanged();
    void backgroundColorChanged();
    void activeTabChanged();
    void harmonyRuleChanged();
    void paletteSwatchesChanged();
    void popoverOpenChanged();
    void miniPaletteDetachedChanged();
    void sigColorPicked(const QColor &color);

private Q_SLOTS:
    /** @brief Live FG color mirror from the engine resource provider. */
    void slotProviderFgChanged(const KoColor &color);

    /** @brief Live BG color mirror from the engine resource provider. */
    void slotProviderBgChanged(const KoColor &color);

private:
    void pushForegroundColorToProvider();
    void pushBackgroundColorToProvider();

    QPointer<KisCanvasResourceProvider> m_provider;
    bool m_syncingFromProvider = false;
    QColor m_fgColor = QColor(77, 163, 255);
    QColor m_bgColor = Qt::white;
    QString m_activeTab = QStringLiteral("Disc");
    QString m_harmonyRule = QStringLiteral("Complementary");
    QVariantList m_paletteSwatches;
    bool m_popoverOpen = false;
    bool m_miniPaletteDetached = false;
    qreal m_lastHue = 217.0; // matches default swatch-blue, keeps achromatic fallback stable
};

#endif // KIS_COLOR_STUDIO_FACADE_H
