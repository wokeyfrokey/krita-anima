/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisBrushLibraryModel.h"

#include <KisResourceModel.h>
#include <KisResourceTypes.h>
#include <KisView.h>
#include <AnimaHostController.h>
#include <KoResource.h>
#include <brushengine/kis_paintop_preset.h>
#include <brushengine/kis_paintop_settings.h>
#include <kis_canvas_resource_provider.h>
#include <kis_properties_configuration.h>
#include <kis_types.h>
#include <QModelIndex>

KisBrushLibraryModel::KisBrushLibraryModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_categories = { QStringLiteral("All"), QStringLiteral("Sketch"), QStringLiteral("Ink"),
                     QStringLiteral("Paint"), QStringLiteral("Smudge"), QStringLiteral("Texture") };
    m_activeCategory = m_categories.first();
    AnimaHostController::registerFacade(this);
}

int KisBrushLibraryModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return m_filteredPresets.size();
}

QVariant KisBrushLibraryModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_filteredPresets.size()) {
        return QVariant();
    }

    const PresetEntry &entry = m_filteredPresets.at(index.row());
    switch (role) {
    case PresetIdRole:
        return entry.presetId;
    case NameRole:
        return entry.name;
    case CategoryRole:
        return entry.category;
    case EngineIdRole:
        return entry.engineId;
    case StrokePreviewUrlRole:
        return entry.strokePreviewUrl;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> KisBrushLibraryModel::roleNames() const
{
    return {
        { PresetIdRole, "presetId" },
        { NameRole, "name" },
        { CategoryRole, "category" },
        { EngineIdRole, "engineId" },
        { StrokePreviewUrlRole, "strokePreviewUrl" }
    };
}

QStringList KisBrushLibraryModel::categories() const
{
    return m_categories;
}

QString KisBrushLibraryModel::activeCategory() const
{
    return m_activeCategory;
}

void KisBrushLibraryModel::setActiveCategory(const QString &category)
{
    if (m_activeCategory == category) {
        return;
    }
    m_activeCategory = category;
    rebuildFiltered();
    Q_EMIT activeCategoryChanged();
}

QString KisBrushLibraryModel::activePresetId() const
{
    return m_activePresetId;
}

QString KisBrushLibraryModel::activeEngineId() const
{
    return m_activeEngineId;
}

QStringList KisBrushLibraryModel::studioTabs() const
{
    return {
        QStringLiteral("Stroke Path"),
        QStringLiteral("Stabilization"),
        QStringLiteral("Dynamics"),
        QStringLiteral("Grain"),
        QStringLiteral("Shape")
    };
}

QStringList KisBrushLibraryModel::tipShapes() const
{
    return {
        QStringLiteral("Round"),
        QStringLiteral("Flat"),
        QStringLiteral("Chalk"),
        QStringLiteral("Rake")
    };
}

bool KisBrushLibraryModel::popoverOpen() const
{
    return m_popoverOpen;
}

void KisBrushLibraryModel::setPopoverOpen(bool open)
{
    if (m_popoverOpen == open) {
        return;
    }
    m_popoverOpen = open;
    if (!m_popoverOpen) {
        setStudioOpen(false);
    }
    Q_EMIT popoverOpenChanged();
}

bool KisBrushLibraryModel::studioOpen() const
{
    return m_studioOpen;
}

void KisBrushLibraryModel::setStudioOpen(bool open)
{
    if (m_studioOpen == open) {
        return;
    }
    m_studioOpen = open;
    Q_EMIT studioOpenChanged();
}

void KisBrushLibraryModel::setPresets(const QList<PresetEntry> &entries)
{
    m_allPresets = entries;

    QStringList cats = { QStringLiteral("All") };
    for (const PresetEntry &entry : m_allPresets) {
        if (!entry.category.isEmpty() && !cats.contains(entry.category)) {
            cats.append(entry.category);
        }
    }
    m_categories = cats;
    if (!m_categories.contains(m_activeCategory)) {
        m_activeCategory = m_categories.first();
    }

    rebuildFiltered();
    Q_EMIT categoriesChanged();
    Q_EMIT activeCategoryChanged();
}

void KisBrushLibraryModel::selectPreset(const QString &presetId)
{
    for (const PresetEntry &entry : m_allPresets) {
        if (entry.presetId == presetId) {
            m_activePresetId = entry.presetId;
            m_activeEngineId = entry.engineId;
            Q_EMIT activePresetChanged();
            Q_EMIT sigPresetSelected(presetId);
            return;
        }
    }
}

void KisBrushLibraryModel::openStudioForPreset(const QString &presetId)
{
    selectPreset(presetId);
    setStudioOpen(true);
}

void KisBrushLibraryModel::attachView(QObject *view)
{
    KisView *kisView = qobject_cast<KisView *>(view);
    if (!kisView || !kisView->resourceProvider() || m_presetModel) {
        return;
    }
    m_provider = kisView->resourceProvider();

    // KisResourceModel populates lazily from the shared store for the type.
    m_presetModel = new KisResourceModel(ResourceType::PaintOpPresets, this);

    connect(m_presetModel, &QAbstractItemModel::modelReset,
            this, &KisBrushLibraryModel::reloadFromResourceModel);
    connect(m_presetModel, &QAbstractItemModel::rowsInserted,
            this, &KisBrushLibraryModel::reloadFromResourceModel);
    connect(m_presetModel, &QAbstractItemModel::rowsRemoved,
            this, &KisBrushLibraryModel::reloadFromResourceModel);

    connect(this, &KisBrushLibraryModel::sigPresetSelected,
            this, &KisBrushLibraryModel::slotPresetSelected, Qt::UniqueConnection);
    connect(m_provider, &KisCanvasResourceProvider::sigPaintOpPresetChanged,
            this, &KisBrushLibraryModel::slotProviderPresetChanged);

    reloadFromResourceModel();
    slotProviderPresetChanged(m_provider->currentPreset());
}

void KisBrushLibraryModel::reloadFromResourceModel()
{
    if (!m_presetModel) {
        return;
    }

    QList<PresetEntry> entries;
    const int rows = m_presetModel->rowCount();
    entries.reserve(rows);
    for (int row = 0; row < rows; ++row) {
        const QModelIndex index = m_presetModel->index(row, 0);
        PresetEntry entry;
        entry.presetId = QString::number(index.data(Qt::UserRole + KisAbstractResourceModel::Id).toInt());
        entry.name = index.data(Qt::UserRole + KisAbstractResourceModel::Name).toString();
        entry.category = index.data(Qt::UserRole + KisAbstractResourceModel::Location).toString();

        const KoResourceSP resource = m_presetModel->resourceForId(entry.presetId.toInt());
        const KisPaintOpPresetSP preset = resource.dynamicCast<KisPaintOpPreset>();
        if (preset && preset->settings()) {
            entry.engineId = preset->settings()->getString("ID");
        }
        entries.append(entry);
    }
    setPresets(entries);
}

void KisBrushLibraryModel::slotPresetSelected(const QString &presetId)
{
    if (!m_provider || !m_presetModel) {
        return;
    }
    bool ok = false;
    const int resourceId = presetId.toInt(&ok);
    if (!ok) {
        return;
    }
    const KoResourceSP resource = m_presetModel->resourceForId(resourceId);
    const KisPaintOpPresetSP preset = resource.dynamicCast<KisPaintOpPreset>();
    if (preset) {
        m_provider->setPaintOpPreset(preset);
    }
}

void KisBrushLibraryModel::slotProviderPresetChanged(const KisPaintOpPresetSP &preset)
{
    if (preset.isNull()) {
        return;
    }
    const QString id = QString::number(preset->resourceId());
    if (id == m_activePresetId) {
        return;
    }
    m_activePresetId = id;
    if (preset->settings()) {
        m_activeEngineId = preset->settings()->getString("ID");
    }
    Q_EMIT activePresetChanged();
}

void KisBrushLibraryModel::dismissOnCanvasTouch()
{
    setPopoverOpen(false);
}

void KisBrushLibraryModel::setStudioParameter(const QString &tabName, const QString &paramKey, qreal value)
{
    if (m_activePresetId.isEmpty()) {
        return;
    }
    const qreal stored = qBound(0.0, value, 2.0); // raw units: normalized params [0,1], spacing up to 2.0, tip = shape index
    const QString key = tabName + QLatin1Char('/') + paramKey;
    if (m_studioParams.value(key, -1.0) != stored) {
        m_studioParams.insert(key, stored);
    }
    Q_EMIT sigStudioParameterChanged(m_activePresetId, tabName, paramKey, stored);
}

qreal KisBrushLibraryModel::studioParameter(const QString &tabName, const QString &paramKey) const
{
    const QString key = tabName + QLatin1Char('/') + paramKey;
    if (m_studioParams.contains(key)) {
        return m_studioParams.value(key);
    }
    if (paramKey == QLatin1String("spacing")) {
        return 0.2;
    }
    if (paramKey == QLatin1String("flow")) {
        return 0.9;
    }
    if (paramKey == QLatin1String("tip")) {
        return 0.0; // Round
    }
    return 0.5; // stabilizer / grain / generic strengths
}

void KisBrushLibraryModel::rebuildFiltered()
{
    beginResetModel();
    m_filteredPresets.clear();
    const bool showAll = m_activeCategory.isEmpty() || m_activeCategory == QStringLiteral("All");
    for (const PresetEntry &entry : m_allPresets) {
        if (showAll || entry.category == m_activeCategory) {
            m_filteredPresets.append(entry);
        }
    }
    endResetModel();
}
