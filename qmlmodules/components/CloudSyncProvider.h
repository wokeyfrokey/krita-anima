/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef CLOUD_SYNC_PROVIDER_H
#define CLOUD_SYNC_PROVIDER_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

/**
 * @brief Pure abstract interface describing optional cloud synchronization for
 * @c /krita-anima/{projects,brushes,palettes}.
 *
 * Deliberately links zero cloud/OAuth SDKs. Implementations can be injected
 * in v2.0.0 without changing @c GalleryScreen or @c AnimaCanvasShell.
 */
class CloudSyncProvider : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("CloudSyncProvider is an abstract interface")

    Q_PROPERTY(SyncState syncState READ syncState NOTIFY syncStateChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    enum class SyncState {
        Offline = 0,
        Synced = 1,
        Syncing = 2,
        Error = 3
    };
    Q_ENUM(SyncState)

    explicit CloudSyncProvider(QObject *parent = nullptr)
        : QObject(parent)
    {
    }
    ~CloudSyncProvider() override = default;

    /** @brief Returns the current synchronization state. */
    virtual SyncState syncState() const = 0;

    /** @brief Returns the most recent sync error message, if any. */
    virtual QString lastError() const = 0;

    /**
     * @brief Requests synchronizing a remote folder subpath under @c /krita-anima/.
     * @param category Subfolder name: @c "projects", @c "brushes", or @c "palettes".
     */
    virtual void syncCategory(const QString &category) = 0;

    /**
     * @brief Returns the sync state for an individual artwork entry.
     * @param filePath Local document path or URI.
     * @return One of @c SyncState.
     */
    virtual SyncState documentSyncState(const QString &filePath) const = 0;

Q_SIGNALS:
    void syncStateChanged();
    void lastErrorChanged();
    void sigCategorySyncFinished(const QString &category, bool success);
};

#endif // CLOUD_SYNC_PROVIDER_H
