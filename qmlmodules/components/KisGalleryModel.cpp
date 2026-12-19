/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisGalleryModel.h"

#include <QVariantMap>

KisGalleryModel::KisGalleryModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int KisGalleryModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return m_entries.size();
}

QVariant KisGalleryModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size()) {
        return QVariant();
    }

    const Entry &entry = m_entries.at(index.row());
    switch (role) {
    case TitleRole:
        return entry.title;
    case FilePathRole:
        return entry.filePath;
    case ResolutionLabelRole:
        return entry.resolutionLabel;
    case AspectRatioRole:
        return entry.aspectRatio;
    case ThumbnailUrlRole:
        return entry.thumbnailUrl;
    case ModifiedLabelRole:
        return entry.modifiedLabel;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> KisGalleryModel::roleNames() const
{
    return {
        { TitleRole, "title" },
        { FilePathRole, "filePath" },
        { ResolutionLabelRole, "resolutionLabel" },
        { AspectRatioRole, "aspectRatio" },
        { ThumbnailUrlRole, "thumbnailUrl" },
        { ModifiedLabelRole, "modifiedLabel" }
    };
}

QVariantList KisGalleryModel::canvasPresets() const
{
    return {
        QVariantMap{ { "id", "screen" }, { "label", "Screen Size" }, { "width", 2560 }, { "height", 1600 }, { "dpi", 144 } },
        QVariantMap{ { "id", "square" }, { "label", "Square" },      { "width", 2048 }, { "height", 2048 }, { "dpi", 300 } },
        QVariantMap{ { "id", "a4" },     { "label", "A4 Print" },    { "width", 2480 }, { "height", 3508 }, { "dpi", 300 } },
        QVariantMap{ { "id", "4k" },     { "label", "4K Cinema" },   { "width", 3840 }, { "height", 2160 }, { "dpi", 144 } },
        QVariantMap{ { "id", "custom" }, { "label", "Custom…" },     { "width", 1920 }, { "height", 1080 }, { "dpi", 300 } }
    };
}

QStringList KisGalleryModel::colorSpaceOptions() const
{
    return {
        QStringLiteral("sRGB"),
        QStringLiteral("Display P3"),
        QStringLiteral("Adobe RGB"),
        QStringLiteral("CMYK"),
        QStringLiteral("Grayscale")
    };
}

QStringList KisGalleryModel::bitDepthOptions() const
{
    return {
        QStringLiteral("8-bit"),
        QStringLiteral("16-bit"),
        QStringLiteral("32-bit float")
    };
}

void KisGalleryModel::setEntries(const QList<Entry> &entries)
{
    beginResetModel();
    m_entries = entries;
    endResetModel();
    Q_EMIT countChanged();
}

void KisGalleryModel::openDocument(const QString &filePath)
{
    if (!filePath.isEmpty()) {
        Q_EMIT sigOpenDocumentRequested(filePath);
    }
}

void KisGalleryModel::createCanvasFromPreset(const QString &presetId, int width, int height, int dpi,
                                             const QString &colorSpace, const QString &bitDepth)
{
    const QString space = colorSpace.isEmpty() ? QStringLiteral("sRGB") : colorSpace;
    const QString depth = bitDepth.isEmpty() ? QStringLiteral("8-bit") : bitDepth;
    Q_EMIT sigCreateCanvasRequested(presetId, qMax(1, width), qMax(1, height), qMax(1, dpi), space, depth);
}
