/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_ADJUSTMENTS_FACADE_H
#define KIS_ADJUSTMENTS_FACADE_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the v1.0.0 @c AdjustmentsPopover.
 */
class KisAdjustmentsFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(bool browserOpen READ browserOpen WRITE setBrowserOpen NOTIFY browserOpenChanged)
    Q_PROPERTY(QVariantList adjustments READ adjustments CONSTANT)
    Q_PROPERTY(QVariantList filterGroups READ filterGroups CONSTANT)
    Q_PROPERTY(QString activeAdjustmentId READ activeAdjustmentId NOTIFY activeAdjustmentChanged)
    Q_PROPERTY(QString activeAdjustmentLabel READ activeAdjustmentLabel NOTIFY activeAdjustmentChanged)
    Q_PROPERTY(qreal intensity READ intensity WRITE setIntensity NOTIFY intensityChanged)
    Q_PROPERTY(bool addAsFilterLayer READ addAsFilterLayer WRITE setAddAsFilterLayer NOTIFY addAsFilterLayerChanged)

public:
    explicit KisAdjustmentsFacade(QObject *parent = nullptr);
    ~KisAdjustmentsFacade() override = default;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    bool browserOpen() const;
    void setBrowserOpen(bool open);

    QVariantList adjustments() const;
    /** @brief Full Krita filter categories for the "More Filters…" browse view. */
    QVariantList filterGroups() const;
    QString activeAdjustmentId() const;
    QString activeAdjustmentLabel() const;

    qreal intensity() const;
    void setIntensity(qreal value);

    bool addAsFilterLayer() const;
    void setAddAsFilterLayer(bool enabled);

    /** @brief Selects an adjustment to preview with the live bottom slider bar. */
    Q_INVOKABLE void selectAdjustment(const QString &adjustmentId);

    /** @brief Applies the active adjustment (destructively or as a Filter Layer). */
    Q_INVOKABLE void applyActiveAdjustment();

    /** @brief Cancels the active adjustment preview and clears selection. */
    Q_INVOKABLE void cancelActiveAdjustment();

    /** @brief Switches the popover list into the full filter-category browser. */
    Q_INVOKABLE void openBrowser();

    /** @brief Returns from the filter browser to the curated adjustments list. */
    Q_INVOKABLE void closeBrowser();

    /**
     * @brief Selects a non-curated filter from the browser. Emits
     * sigMoreFilterRequested so the host can route it into the matching
     * legacy Krita filter dialog instead of the live preview slider.
     */
    Q_INVOKABLE void selectMoreFilter(const QString &filterId, const QString &label);

    /** @brief Dismisses the popover on outside canvas touch. */
    Q_INVOKABLE void dismiss();

Q_SIGNALS:
    void popoverOpenChanged();
    void browserOpenChanged();
    void activeAdjustmentChanged();
    void intensityChanged();
    void addAsFilterLayerChanged();

    void sigAdjustmentPreviewChanged(const QString &adjustmentId, qreal intensity);
    void sigAdjustmentApplied(const QString &adjustmentId, qreal intensity, bool asFilterLayer);
    void sigAdjustmentCancelled();
    void sigMoreFilterRequested(const QString &filterId, const QString &label);

private:
    bool m_popoverOpen = false;
    bool m_browserOpen = false;
    QVariantList m_adjustments;
    QVariantList m_filterGroups;
    QString m_activeAdjustmentId;
    QString m_activeAdjustmentLabel;
    qreal m_intensity = 0.5;
    bool m_addAsFilterLayer = true;
};

#endif // KIS_ADJUSTMENTS_FACADE_H
