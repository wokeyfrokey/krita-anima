/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisAnimationTimelineFacade.h"

#include <QVariantMap>

KisAnimationTimelineFacade::KisAnimationTimelineFacade(QObject *parent)
    : QObject(parent)
{
    m_frames = {
        QVariantMap{ { "index", 0 }, { "isKey", true },  { "holdSpan", 2 }, { "label", "1" } },
        QVariantMap{ { "index", 1 }, { "isKey", false }, { "holdSpan", 1 }, { "label", "2" } },
        QVariantMap{ { "index", 2 }, { "isKey", true },  { "holdSpan", 1 }, { "label", "3" } },
        QVariantMap{ { "index", 3 }, { "isKey", true },  { "holdSpan", 3 }, { "label", "4" } },
        QVariantMap{ { "index", 4 }, { "isKey", false }, { "holdSpan", 1 }, { "label", "5" } },
        QVariantMap{ { "index", 5 }, { "isKey", false }, { "holdSpan", 1 }, { "label", "6" } }
    };
}

int KisAnimationTimelineFacade::currentFrame() const { return m_currentFrame; }
void KisAnimationTimelineFacade::setCurrentFrame(int frameIndex)
{
    const int clamped = qBound(0, frameIndex, qMax(0, m_frames.size() - 1));
    if (m_currentFrame != clamped) {
        m_currentFrame = clamped;
        Q_EMIT currentFrameChanged();
    }
}

int KisAnimationTimelineFacade::totalFrames() const { return m_frames.size(); }

int KisAnimationTimelineFacade::fps() const { return m_fps; }
void KisAnimationTimelineFacade::setFps(int value)
{
    const int clamped = qBound(1, value, 120);
    if (m_fps != clamped) {
        m_fps = clamped;
        Q_EMIT fpsChanged();
    }
}

bool KisAnimationTimelineFacade::playing() const { return m_playing; }
void KisAnimationTimelineFacade::setPlaying(bool enabled)
{
    if (m_playing != enabled) {
        m_playing = enabled;
        Q_EMIT playingChanged();
    }
}

bool KisAnimationTimelineFacade::looping() const { return m_looping; }
void KisAnimationTimelineFacade::setLooping(bool enabled)
{
    if (m_looping != enabled) {
        m_looping = enabled;
        Q_EMIT loopingChanged();
    }
}

bool KisAnimationTimelineFacade::collapsed() const { return m_collapsed; }
void KisAnimationTimelineFacade::setCollapsed(bool value)
{
    if (m_collapsed != value) {
        m_collapsed = value;
        Q_EMIT collapsedChanged();
    }
}

bool KisAnimationTimelineFacade::onionSkinOpen() const { return m_onionSkinOpen; }
void KisAnimationTimelineFacade::setOnionSkinOpen(bool open)
{
    if (m_onionSkinOpen != open) {
        m_onionSkinOpen = open;
        Q_EMIT onionSkinOpenChanged();
    }
}

bool KisAnimationTimelineFacade::onionSkinEnabled() const { return m_onionSkinEnabled; }
void KisAnimationTimelineFacade::setOnionSkinEnabled(bool enabled)
{
    if (m_onionSkinEnabled != enabled) {
        m_onionSkinEnabled = enabled;
        Q_EMIT onionSkinChanged();
    }
}

int KisAnimationTimelineFacade::onionPastFrames() const { return m_onionPastFrames; }
void KisAnimationTimelineFacade::setOnionPastFrames(int count)
{
    const int clamped = qBound(0, count, 6);
    if (m_onionPastFrames != clamped) {
        m_onionPastFrames = clamped;
        Q_EMIT onionSkinChanged();
    }
}

int KisAnimationTimelineFacade::onionFutureFrames() const { return m_onionFutureFrames; }
void KisAnimationTimelineFacade::setOnionFutureFrames(int count)
{
    const int clamped = qBound(0, count, 6);
    if (m_onionFutureFrames != clamped) {
        m_onionFutureFrames = clamped;
        Q_EMIT onionSkinChanged();
    }
}

qreal KisAnimationTimelineFacade::onionOpacity() const { return m_onionOpacity; }
void KisAnimationTimelineFacade::setOnionOpacity(qreal opacity)
{
    const qreal clamped = qBound(0.0, opacity, 1.0);
    if (!qFuzzyCompare(m_onionOpacity, clamped)) {
        m_onionOpacity = clamped;
        Q_EMIT onionSkinChanged();
    }
}

bool KisAnimationTimelineFacade::onionTintEnabled() const { return m_onionTintEnabled; }
void KisAnimationTimelineFacade::setOnionTintEnabled(bool enabled)
{
    if (m_onionTintEnabled != enabled) {
        m_onionTintEnabled = enabled;
        Q_EMIT onionSkinChanged();
    }
}

QVariantList KisAnimationTimelineFacade::frames() const { return m_frames; }

void KisAnimationTimelineFacade::togglePlay()
{
    setPlaying(!m_playing);
}

void KisAnimationTimelineFacade::prevFrame()
{
    if (m_currentFrame > 0) {
        setCurrentFrame(m_currentFrame - 1);
    } else if (m_looping && !m_frames.isEmpty()) {
        setCurrentFrame(m_frames.size() - 1);
    }
}

void KisAnimationTimelineFacade::nextFrame()
{
    if (m_currentFrame + 1 < m_frames.size()) {
        setCurrentFrame(m_currentFrame + 1);
    } else if (m_looping && !m_frames.isEmpty()) {
        setCurrentFrame(0);
    }
}

int KisAnimationTimelineFacade::insertFrameAt(int insertPos, bool isKey, int holdSpan)
{
    const int clampedPos = qBound(0, insertPos, m_frames.size());
    m_frames.insert(clampedPos, QVariantMap{
        { "index", clampedPos },
        { "isKey", isKey },
        { "holdSpan", qMax(1, holdSpan) },
        { "label", QString::number(clampedPos + 1) }
    });
    for (int i = clampedPos; i < m_frames.size(); ++i) {
        QVariantMap map = m_frames.at(i).toMap();
        map["index"] = i;
        map["label"] = QString::number(i + 1);
        m_frames[i] = map;
    }
    m_currentFrame = clampedPos;
    Q_EMIT framesChanged();
    Q_EMIT currentFrameChanged();
    return clampedPos;
}

void KisAnimationTimelineFacade::addBlankFrame()
{
    const int insertPos = insertFrameAt(m_currentFrame + 1, true, 1);
    Q_EMIT sigAddBlankFrameRequested(insertPos - 1);
}

void KisAnimationTimelineFacade::duplicateCurrentFrame()
{
    const int srcIndex = m_currentFrame;
    bool isKey = true;
    int holdSpan = 1;
    if (srcIndex >= 0 && srcIndex < m_frames.size()) {
        const QVariantMap src = m_frames.at(srcIndex).toMap();
        isKey = src.value("isKey", true).toBool();
        holdSpan = src.value("holdSpan", 1).toInt();
    }
    insertFrameAt(srcIndex + 1, isKey, holdSpan);
    Q_EMIT sigDuplicateFrameRequested(srcIndex);
}

void KisAnimationTimelineFacade::deleteCurrentFrame()
{
    if (m_frames.size() <= 1 || m_currentFrame < 0 || m_currentFrame >= m_frames.size()) {
        return;
    }
    const int removedIndex = m_currentFrame;
    m_frames.removeAt(removedIndex);
    for (int i = removedIndex; i < m_frames.size(); ++i) {
        QVariantMap map = m_frames.at(i).toMap();
        map["index"] = i;
        map["label"] = QString::number(i + 1);
        m_frames[i] = map;
    }
    m_currentFrame = qBound(0, removedIndex, m_frames.size() - 1);
    Q_EMIT framesChanged();
    Q_EMIT currentFrameChanged();
    Q_EMIT sigDeleteFrameRequested(removedIndex);
}

void KisAnimationTimelineFacade::cycleFps()
{
    if (m_fps < 12) setFps(12);
    else if (m_fps == 12) setFps(24);
    else if (m_fps == 24) setFps(30);
    else setFps(12);
}

void KisAnimationTimelineFacade::toggleOnionSkinPopover()
{
    setOnionSkinOpen(!m_onionSkinOpen);
}
