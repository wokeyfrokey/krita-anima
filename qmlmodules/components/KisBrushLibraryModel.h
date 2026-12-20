/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_BRUSH_LIBRARY_MODEL_H
#define KIS_BRUSH_LIBRARY_MODEL_H

#include <QAbstractListModel>
#include <QHash>
#include <QList>
#include <QPointer>
#include <QSharedPointer>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QtQml/qqmlregistration.h>

class KisCanvasResourceProvider;
class KisPaintOpPreset;
class KisResourceModel;
class KisView;

/**
 * @brief QML-facing model for the Phase 4 Brush Library & Studio popover.
 *
 * Supplies category filtering, brush preset cards, and active-engine studio
 * tab metadata designed to bind directly to existing @c lager:: paintop models
 * under @c plugins/paintops/libpaintop/.
 */
class KisBrushLibraryModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QStringList categories READ categories NOTIFY categoriesChanged)
    Q_PROPERTY(QString activeCategory READ activeCategory WRITE setActiveCategory NOTIFY activeCategoryChanged)
    Q_PROPERTY(QString activePresetId READ activePresetId NOTIFY activePresetChanged)
    Q_PROPERTY(QString activeEngineId READ activeEngineId NOTIFY activePresetChanged)
    Q_PROPERTY(QStringList studioTabs READ studioTabs NOTIFY activePresetChanged)
    Q_PROPERTY(QStringList tipShapes READ tipShapes CONSTANT)
    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(bool studioOpen READ studioOpen WRITE setStudioOpen NOTIFY studioOpenChanged)

public:
    enum Roles {
        PresetIdRole = Qt::UserRole + 1,
        NameRole,
        CategoryRole,
        EngineIdRole,
        StrokePreviewUrlRole
    };
    Q_ENUM(Roles)

    struct PresetEntry {
        QString presetId;
        QString name;
        QString category;
        QString engineId;
        QUrl strokePreviewUrl;
    };

    explicit KisBrushLibraryModel(QObject *parent = nullptr);
    ~KisBrushLibraryModel() override = default;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    QStringList categories() const;
    QString activeCategory() const;
    void setActiveCategory(const QString &category);

    QString activePresetId() const;
    QString activeEngineId() const;
    QStringList studioTabs() const;
    /** @brief Brush tip shape choices for the Studio Shape section. */
    QStringList tipShapes() const;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    bool studioOpen() const;
    void setStudioOpen(bool open);

    /**
     * @brief Replaces available categories and preset entries.
     * @param entries Full list of brush presets from the resource server.
     */
    void setPresets(const QList<PresetEntry> &entries);

    /**
     * @brief Selects the brush preset identified by @p presetId.
     * @param presetId Unique identifier of the preset.
     */
    Q_INVOKABLE void selectPreset(const QString &presetId);

    /**
     * @brief Meta-visible host entry point: binds the model to the live
     * paintop preset resource model and the view's canvas resource provider
     * so preset selection switches the active brush engine.
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* for
     *        meta-visible host attachment without a host->components link edge.
     */
    Q_INVOKABLE void attachView(QObject *view);

    /**
     * @brief Opens the compact Studio property drawer for the specified preset.
     * @param presetId Unique identifier of the preset to inspect/edit.
     */
    Q_INVOKABLE void openStudioForPreset(const QString &presetId);

    /**
     * @brief Dismisses the Brush Library/Studio popover on outside stylus touch.
     */
    Q_INVOKABLE void dismissOnCanvasTouch();

    /**
     * @brief Updates a compact Studio slider parameter to forward into @c lager:: paintop models.
     * @param tabName Active Studio tab (e.g. "Stroke Path", "Stabilization", "Dynamics", "Grain", "Shape").
     * @param paramKey Parameter key name.
     * @param value Normalized value in range [0.0, 1.0].
     */
    Q_INVOKABLE void setStudioParameter(const QString &tabName, const QString &paramKey, qreal value);

    /**
     * @brief Returns the stored value for a Studio parameter.
     * @param tabName Active Studio tab.
     * @param paramKey One of "flow", "spacing", "stabilizer", "tip", "grain",
     *                 "primary", "secondary", "smoothing".
     * @return Stored value, or the curated default when unset.
     */
    Q_INVOKABLE qreal studioParameter(const QString &tabName, const QString &paramKey) const;

Q_SIGNALS:
    void categoriesChanged();
    void activeCategoryChanged();
    void activePresetChanged();
    void popoverOpenChanged();
    void studioOpenChanged();

    void sigPresetSelected(const QString &presetId);
    void sigStudioParameterChanged(const QString &presetId, const QString &tabName, const QString &paramKey, qreal value);

private:
    void rebuildFiltered();
    void reloadFromResourceModel();

private Q_SLOTS:
    void slotPresetSelected(const QString &presetId);
    void slotProviderPresetChanged(const QSharedPointer<KisPaintOpPreset> &preset);

private:
    QPointer<KisCanvasResourceProvider> m_provider;
    QPointer<KisResourceModel> m_presetModel;
    QList<PresetEntry> m_allPresets;
    QList<PresetEntry> m_filteredPresets;
    QStringList m_categories;
    QString m_activeCategory;
    QString m_activePresetId;
    QString m_activeEngineId;
    QHash<QString, qreal> m_studioParams;
    bool m_popoverOpen = false;
    bool m_studioOpen = false;
};

#endif // KIS_BRUSH_LIBRARY_MODEL_H
