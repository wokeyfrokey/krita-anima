/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisBrushLibraryModel.h"

KisBrushLibraryModel::KisBrushLibraryModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_categories = { QStringLiteral("All"), QStringLiteral("Sketch"), QStringLiteral("Ink"),
                     QStringLiteral("Paint"), QStringLiteral("Smudge"), QStringLiteral("Texture") };
    m_activeCategory = m_categories.first();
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
