/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisComicPagesModel.h"

#include <QtGlobal>

namespace {
QVariantMap makePage(const QString &label, bool active, bool spread, int panelCount)
{
    QVariantMap map;
    map[QStringLiteral("label")] = label;
    map[QStringLiteral("active")] = active;
    map[QStringLiteral("spread")] = spread;
    map[QStringLiteral("panelCount")] = panelCount;
    return map;
}
}

KisComicPagesModel::KisComicPagesModel(QObject *parent)
    : QObject(parent)
{
    m_pages = {
        makePage(QStringLiteral("P1"), true, false, 3),
        makePage(QStringLiteral("P2"), false, true, 6),
        makePage(QStringLiteral("P3"), false, false, 4),
    };
}

bool KisComicPagesModel::drawerOpen() const { return m_drawerOpen; }
void KisComicPagesModel::setDrawerOpen(bool open)
{
    if (m_drawerOpen != open) {
        m_drawerOpen = open;
        Q_EMIT drawerOpenChanged();
    }
}

QString KisComicPagesModel::readingOrder() const { return m_readingOrder; }
void KisComicPagesModel::setReadingOrder(const QString &order)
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

int KisComicPagesModel::currentPage() const { return m_currentPage; }
void KisComicPagesModel::setCurrentPage(int index)
{
    const int clamped = qBound(0, index, m_pages.size() - 1);
    if (m_currentPage != clamped) {
        m_currentPage = clamped;
        Q_EMIT currentPageChanged();
    }
}

QVariantList KisComicPagesModel::pages() const { return m_pages; }

void KisComicPagesModel::addPage()
{
    const int insertPos = qBound(0, m_currentPage + 1, m_pages.size());
    m_pages.insert(insertPos, makePage(QString(), false, false, 1));
    relabelPages();
    setCurrentPage(insertPos);
    for (int i = 0; i < m_pages.size(); ++i) {
        QVariantMap map = m_pages.at(i).toMap();
        map[QStringLiteral("active")] = (i == insertPos);
        m_pages[i] = map;
    }
    Q_EMIT pagesChanged();
    Q_EMIT sigPageAdded(insertPos);
}

void KisComicPagesModel::duplicateCurrentPage()
{
    if (m_currentPage < 0 || m_currentPage >= m_pages.size()) {
        return;
    }
    QVariantMap src = m_pages.at(m_currentPage).toMap();
    src[QStringLiteral("active")] = false;
    src[QStringLiteral("spread")] = false;
    const int insertPos = m_currentPage + 1;
    m_pages.insert(insertPos, src);
    relabelPages();
    for (int i = 0; i < m_pages.size(); ++i) {
        QVariantMap map = m_pages.at(i).toMap();
        map[QStringLiteral("active")] = (i == insertPos);
        m_pages[i] = map;
    }
    setCurrentPage(insertPos);
    Q_EMIT pagesChanged();
    Q_EMIT sigPageAdded(insertPos);
}

void KisComicPagesModel::deleteCurrentPage()
{
    if (m_pages.size() <= 1 || m_currentPage < 0 || m_currentPage >= m_pages.size()) {
        return;
    }
    const int removedIndex = m_currentPage;
    m_pages.removeAt(removedIndex);
    relabelPages();
    setCurrentPage(qBound(0, removedIndex, m_pages.size() - 1));
    for (int i = 0; i < m_pages.size(); ++i) {
        QVariantMap map = m_pages.at(i).toMap();
        map[QStringLiteral("active")] = (i == m_currentPage);
        m_pages[i] = map;
    }
    Q_EMIT pagesChanged();
    Q_EMIT sigPageDeleted(removedIndex);
}

void KisComicPagesModel::movePage(int from, int to)
{
    if (from < 0 || from >= m_pages.size() || to < 0 || to >= m_pages.size() || from == to) {
        return;
    }
    const QVariant moved = m_pages.takeAt(from);
    m_pages.insert(to, moved);
    relabelPages();
    if (m_currentPage == from) {
        setCurrentPage(to);
    } else if (from < m_currentPage && to >= m_currentPage) {
        setCurrentPage(m_currentPage - 1);
    } else if (from > m_currentPage && to <= m_currentPage) {
        setCurrentPage(m_currentPage + 1);
    }
    Q_EMIT pagesChanged();
    Q_EMIT sigPageMoved(from, to);
}

void KisComicPagesModel::selectPage(int index)
{
    if (index < 0 || index >= m_pages.size()) {
        return;
    }
    for (int i = 0; i < m_pages.size(); ++i) {
        QVariantMap map = m_pages.at(i).toMap();
        map[QStringLiteral("active")] = (i == index);
        m_pages[i] = map;
    }
    setCurrentPage(index);
    Q_EMIT pagesChanged();
    Q_EMIT sigPageSelected(index);
}

void KisComicPagesModel::toggleReadingOrder()
{
    setReadingOrder(m_readingOrder == QLatin1String("ltr") ? QStringLiteral("rtl")
                                                           : QStringLiteral("ltr"));
}

void KisComicPagesModel::dismiss() { setDrawerOpen(false); }

void KisComicPagesModel::relabelPages()
{
    for (int i = 0; i < m_pages.size(); ++i) {
        QVariantMap map = m_pages.at(i).toMap();
        map[QStringLiteral("label")] = QStringLiteral("P%1").arg(i + 1);
        m_pages[i] = map;
    }
}
