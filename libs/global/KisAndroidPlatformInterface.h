/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_ANDROID_PLATFORM_INTERFACE_H
#define KIS_ANDROID_PLATFORM_INTERFACE_H

#include <QString>

/**
 * @brief Lightweight platform abstraction header consolidating Android OS hooks.
 *
 * New UI and QML ViewModel code should depend on this interface rather than
 * adding new @c Q_OS_ANDROID blocks or direct JNI calls inside desktop dialogs
 * such as @c KisMainWindow or @c KisDlgAnimationRenderer.
 *
 * Existing helpers targeted for gradual routing behind this interface:
 *  - @c libs/global/KisAndroidUtils.*
 *  - @c libs/global/KisAndroidExitInfo.*
 *  - @c libs/global/KisAndroidCrashHandler.*
 *  - @c libs/global/KisAndroidLogHandler.*
 *  - @c libs/ui/KisAndroidFileProxy.*
 *  - @c libs/ui/KisAndroidScaling.*
 *  - @c libs/ui/KisAndroidDonations.*
 */
class KisAndroidPlatformInterface
{
public:
    virtual ~KisAndroidPlatformInterface() = default;

    /**
     * @brief Returns whether the current runtime provides Android platform services.
     * @return @c true when running on Android, @c false on desktop platforms.
     */
    virtual bool isAndroidRuntime() const = 0;

    /**
     * @brief Resolves an Android @c content:// URI into a readable local path.
     * @param contentUri The source content URI string returned by the system picker.
     * @return A local filesystem path, or an empty string if resolution fails.
     *
     * @note Phase 5 plans to replace @c KisAndroidFileProxy cloning with
     * zero-copy SAF file descriptor access.
     */
    virtual QString resolveContentUri(const QString &contentUri) const = 0;

    /**
     * @brief Returns the active device pixel ratio used for responsive QML layout tokens.
     * @return Positive scale factor (>= 1.0) on Android, or @c 1.0 if unavailable.
     */
    virtual qreal displayScaleFactor() const = 0;

    /**
     * @brief Toggles immersive fullscreen mode on the host Android activity.
     * @param enabled @c true to hide system bars, @c false to restore them.
     */
    virtual void setFullScreen(bool enabled) = 0;

    /**
     * @brief Requests opening the Android interface scaling dialog when supported.
     * @param startup @c true if invoked automatically during startup, @c false if user-initiated.
     */
    virtual void maybeShowScalingDialog(bool startup) = 0;

    /**
     * @brief Requests opening the supporter/donations dialog on Android builds.
     */
    virtual void showDonationsDialog() = 0;
};

#endif // KIS_ANDROID_PLATFORM_INTERFACE_H
