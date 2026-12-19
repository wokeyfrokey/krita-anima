/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisComicDialogueModel.h"

#include <QtGlobal>

namespace {
constexpr int kMinFontSize = 8;
constexpr int kMaxFontSize = 72;

QVariantMap makeEntry(int number, const QString &kind, const QString &text, int page)
{
    QVariantMap map;
    map[QStringLiteral("number")] = number;
    map[QStringLiteral("kind")] = kind;
    map[QStringLiteral("text")] = text;
    map[QStringLiteral("page")] = page;
    return map;
}
}

KisComicDialogueModel::KisComicDialogueModel(QObject *parent)
    : QObject(parent)
{
    m_entries = {
        makeEntry(1, QStringLiteral("Speech"), QStringLiteral("Almost at the ridge line!"), 1),
        makeEntry(2, QStringLiteral("Narration"), QStringLiteral("Two hours earlier..."), 1),
        makeEntry(3, QStringLiteral("Shout"), QStringLiteral("LOOK OUT!"), 2),
    };
}

bool KisComicDialogueModel::drawerOpen() const { return m_drawerOpen; }
void KisComicDialogueModel::setDrawerOpen(bool open)
{
    if (m_drawerOpen != open) {
        m_drawerOpen = open;
        Q_EMIT drawerOpenChanged();
    }
}

QString KisComicDialogueModel::viewMode() const { return m_viewMode; }
void KisComicDialogueModel::setViewMode(const QString &mode)
{
    if (mode != QStringLiteral("page") && mode != QStringLiteral("script")) {
        return;
    }
    if (m_viewMode != mode) {
        m_viewMode = mode;
        Q_EMIT viewModeChanged();
    }
}

QString KisComicDialogueModel::readingOrder() const { return m_readingOrder; }
void KisComicDialogueModel::setReadingOrder(const QString &order)
{
    if (order != QStringLiteral("ltr") && order != QStringLiteral("rtl")) {
        return;
    }
    if (m_readingOrder != order) {
        m_readingOrder = order;
        Q_EMIT readingOrderChanged();
        Q_EMIT sigReadingOrderRequested(order);
    }
}

int KisComicDialogueModel::fontSize() const { return m_fontSize; }
void KisComicDialogueModel::setFontSize(int size)
{
    const int clamped = qBound(kMinFontSize, size, kMaxFontSize);
    if (m_fontSize != clamped) {
        m_fontSize = clamped;
        Q_EMIT fontSizeChanged();
    }
}

QVariantList KisComicDialogueModel::entries() const { return m_entries; }

void KisComicDialogueModel::addBalloon(const QString &kind)
{
    static const QStringList kKnown = {
        QStringLiteral("Speech"), QStringLiteral("Shout"),
        QStringLiteral("Caption"), QStringLiteral("SFX"),
    };
    QString normalized = kind.isEmpty() ? QStringLiteral("Speech") : kind;
    normalized[0] = normalized.at(0).toUpper();
    if (!kKnown.contains(normalized)) {
        normalized = QStringLiteral("Speech");
    }
    const int index = m_entries.size();
    const int page = qMax(1, index / 3 + 1);
    m_entries.append(makeEntry(index + 1, normalized, QStringLiteral(""), page));
    Q_EMIT entriesChanged();
    Q_EMIT sigBalloonAdded(index, normalized);
}

void KisComicDialogueModel::removeEntry(int index)
{
    if (index < 0 || index >= m_entries.size()) {
        return;
    }
    m_entries.removeAt(index);
    renumber();
    Q_EMIT entriesChanged();
    Q_EMIT sigEntryRemoved(index);
}

void KisComicDialogueModel::setEntryText(int index, const QString &text)
{
    if (index < 0 || index >= m_entries.size()) {
        return;
    }
    QVariantMap map = m_entries.at(index).toMap();
    if (map.value(QStringLiteral("text")).toString() == text) {
        return;
    }
    map[QStringLiteral("text")] = text;
    m_entries[index] = map;
    Q_EMIT entriesChanged();
    Q_EMIT sigEntryEdited(index, text);
}

void KisComicDialogueModel::stepFontSize(int delta) { setFontSize(m_fontSize + delta); }

void KisComicDialogueModel::toggleReadingOrder()
{
    setReadingOrder(m_readingOrder == QLatin1String("ltr") ? QStringLiteral("rtl")
                                                           : QStringLiteral("ltr"));
}

void KisComicDialogueModel::dismiss() { setDrawerOpen(false); }

void KisComicDialogueModel::renumber()
{
    for (int i = 0; i < m_entries.size(); ++i) {
        QVariantMap map = m_entries.at(i).toMap();
        map[QStringLiteral("number")] = i + 1;
        m_entries[i] = map;
    }
}
