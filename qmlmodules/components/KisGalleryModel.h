/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_GALLERY_MODEL_H
#define KIS_GALLERY_MODEL_H

#include <QAbstractListModel>
#include <QList>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QtQml/qqmlregistration.h>

/**
 * @brief Lightweight list model backing the QML Gallery / Welcome Screen.
 *
 * Wraps recent document entries alongside built-in New Canvas presets so the
 * Phase 2 MVP Gallery can replace @c KisWelcomePageWidget behind a toggle
 * without modifying @c KisMainWindow.
 */
class KisGalleryModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)
    Q_PROPERTY(QVariantList canvasPresets READ canvasPresets CONSTANT)
    Q_PROPERTY(QStringList colorSpaceOptions READ colorSpaceOptions CONSTANT)
    Q_PROPERTY(QStringList bitDepthOptions READ bitDepthOptions CONSTANT)

public:
    enum Roles {
        TitleRole = Qt::UserRole + 1,
        FilePathRole,
        ResolutionLabelRole,
        AspectRatioRole,
        ThumbnailUrlRole,
        ModifiedLabelRole
    };
    Q_ENUM(Roles)

    struct Entry {
        QString title;
        QString filePath;
        QString resolutionLabel;
        qreal aspectRatio = 16.0 / 9.0;
        QUrl thumbnailUrl;
        QString modifiedLabel;
    };

    explicit KisGalleryModel(QObject *parent = nullptr);
    ~KisGalleryModel() override = default;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    /**
     * @brief Returns built-in New Canvas preset definitions for the preset sheet.
     */
    QVariantList canvasPresets() const;

    /** @brief Color spaces offered in the New Canvas preset sheet. */
    QStringList colorSpaceOptions() const;
    /** @brief Bit depth modes offered in the New Canvas preset sheet. */
    QStringList bitDepthOptions() const;

    /**
     * @brief Replaces the displayed recent document list.
     * @param entries Ordered list of gallery artwork entries.
     */
    void setEntries(const QList<Entry> &entries);

    /**
     * @brief Requests opening an existing document from the gallery.
     * @param filePath Local path or URI of the artwork file.
     */
    Q_INVOKABLE void openDocument(const QString &filePath);

    /**
     * @brief Requests creating a new canvas using a preset key.
     * @param presetId Identifier such as @c "screen", @c "square", @c "a4", @c "4k", or @c "custom".
     * @param width Target canvas width in pixels.
     * @param height Target canvas height in pixels.
     * @param dpi Target resolution in dots per inch.
     * @param colorSpace Color space id (e.g. "sRGB"); empty falls back to "sRGB".
     * @param bitDepth Bit depth label (e.g. "16-bit"); empty falls back to "8-bit".
     */
    Q_INVOKABLE void createCanvasFromPreset(const QString &presetId, int width, int height, int dpi,
                                            const QString &colorSpace = QString(),
                                            const QString &bitDepth = QString());

Q_SIGNALS:
    void countChanged();
    void sigOpenDocumentRequested(const QString &filePath);
    void sigCreateCanvasRequested(const QString &presetId, int width, int height, int dpi,
                                  const QString &colorSpace, const QString &bitDepth);

private:
    QList<Entry> m_entries;
};

#endif // KIS_GALLERY_MODEL_H
