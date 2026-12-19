/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_ANIMATION_TIMELINE_FACADE_H
#define KIS_ANIMATION_TIMELINE_FACADE_H

#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the v2.0.0 @c AnimationTimelineDock filmstrip
 * and Onion Skin popover.
 *
 * Designed to bind to Krita's animation state (@c KisCanvasAnimationState)
 * without modifying upstream @c libs/ files.
 */
class KisAnimationTimelineFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int currentFrame READ currentFrame WRITE setCurrentFrame NOTIFY currentFrameChanged)
    Q_PROPERTY(int totalFrames READ totalFrames NOTIFY framesChanged)
    Q_PROPERTY(int fps READ fps WRITE setFps NOTIFY fpsChanged)
    Q_PROPERTY(bool playing READ playing WRITE setPlaying NOTIFY playingChanged)
    Q_PROPERTY(bool looping READ looping WRITE setLooping NOTIFY loopingChanged)
    Q_PROPERTY(bool collapsed READ collapsed WRITE setCollapsed NOTIFY collapsedChanged)
    Q_PROPERTY(bool onionSkinOpen READ onionSkinOpen WRITE setOnionSkinOpen NOTIFY onionSkinOpenChanged)
    Q_PROPERTY(bool onionSkinEnabled READ onionSkinEnabled WRITE setOnionSkinEnabled NOTIFY onionSkinChanged)
    Q_PROPERTY(int onionPastFrames READ onionPastFrames WRITE setOnionPastFrames NOTIFY onionSkinChanged)
    Q_PROPERTY(int onionFutureFrames READ onionFutureFrames WRITE setOnionFutureFrames NOTIFY onionSkinChanged)
    Q_PROPERTY(qreal onionOpacity READ onionOpacity WRITE setOnionOpacity NOTIFY onionSkinChanged)
    Q_PROPERTY(bool onionTintEnabled READ onionTintEnabled WRITE setOnionTintEnabled NOTIFY onionSkinChanged)
    Q_PROPERTY(QVariantList frames READ frames NOTIFY framesChanged)

public:
    explicit KisAnimationTimelineFacade(QObject *parent = nullptr);
    ~KisAnimationTimelineFacade() override = default;

    int currentFrame() const;
    void setCurrentFrame(int frameIndex);

    int totalFrames() const;

    int fps() const;
    void setFps(int value);

    bool playing() const;
    void setPlaying(bool enabled);

    bool looping() const;
    void setLooping(bool enabled);

    bool collapsed() const;
    void setCollapsed(bool value);

    bool onionSkinOpen() const;
    void setOnionSkinOpen(bool open);

    bool onionSkinEnabled() const;
    void setOnionSkinEnabled(bool enabled);

    int onionPastFrames() const;
    void setOnionPastFrames(int count);

    int onionFutureFrames() const;
    void setOnionFutureFrames(int count);

    qreal onionOpacity() const;
    void setOnionOpacity(qreal opacity);

    bool onionTintEnabled() const;
    void setOnionTintEnabled(bool enabled);

    QVariantList frames() const;

    /** @brief Toggles playback between playing and paused. */
    Q_INVOKABLE void togglePlay();

    /** @brief Steps one frame backward. */
    Q_INVOKABLE void prevFrame();

    /** @brief Steps one frame forward. */
    Q_INVOKABLE void nextFrame();

    /** @brief Inserts a new blank keyframe after the current frame. */
    Q_INVOKABLE void addBlankFrame();

    /** @brief Duplicates the current keyframe after itself. */
    Q_INVOKABLE void duplicateCurrentFrame();

    /**
     * @brief Removes the current frame. No-op when only one frame remains.
     */
    Q_INVOKABLE void deleteCurrentFrame();

    /** @brief Cycles FPS through common animation framerates (12, 24, 30). */
    Q_INVOKABLE void cycleFps();

    /** @brief Toggles the Onion Skin configuration popover. */
    Q_INVOKABLE void toggleOnionSkinPopover();

Q_SIGNALS:
    void currentFrameChanged();
    void fpsChanged();
    void playingChanged();
    void loopingChanged();
    void collapsedChanged();
    void onionSkinOpenChanged();
    void onionSkinChanged();
    void framesChanged();

    void sigAddBlankFrameRequested(int afterIndex);
    void sigDuplicateFrameRequested(int frameIndex);
    void sigDeleteFrameRequested(int frameIndex);

private:
    int insertFrameAt(int insertPos, bool isKey, int holdSpan);

    int m_currentFrame = 0;
    int m_fps = 12;
    bool m_playing = false;
    bool m_looping = true;
    bool m_collapsed = false;
    bool m_onionSkinOpen = false;
    bool m_onionSkinEnabled = true;
    int m_onionPastFrames = 2;
    int m_onionFutureFrames = 1;
    qreal m_onionOpacity = 0.4;
    bool m_onionTintEnabled = true;
    QVariantList m_frames;
};

#endif // KIS_ANIMATION_TIMELINE_FACADE_H
