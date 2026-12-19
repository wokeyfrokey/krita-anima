/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_COMIC_PAGES_MODEL_H
#define KIS_COMIC_PAGES_MODEL_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing model for the v2.0.0 @c ComicPagesDrawer (multi-page .kra
 * stack manager from the 09_Future_v2_Roadmap spec).
 *
 * Exposes the page list (label, active, spread, panelCount), LTR/RTL reading
 * order, and add/duplicate/delete/reorder hooks. Mirrors the
 * @c KisAnimationTimelineFacade QVariantList style so the preview MockData can
 * mirror it 1:1.
 */
class KisComicPagesModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool drawerOpen READ drawerOpen WRITE setDrawerOpen NOTIFY drawerOpenChanged)
    Q_PROPERTY(QString readingOrder READ readingOrder WRITE setReadingOrder NOTIFY readingOrderChanged)
    Q_PROPERTY(int currentPage READ currentPage WRITE setCurrentPage NOTIFY currentPageChanged)
    Q_PROPERTY(QVariantList pages READ pages NOTIFY pagesChanged)

public:
    explicit KisComicPagesModel(QObject *parent = nullptr);
    ~KisComicPagesModel() override = default;

    bool drawerOpen() const;
    void setDrawerOpen(bool open);

    /** @brief Either @c "ltr" or @c "rtl"; anything else is ignored. */
    QString readingOrder() const;
    void setReadingOrder(const QString &order);

    int currentPage() const;
    void setCurrentPage(int index);

    QVariantList pages() const;

    /** @brief Appends a new blank page after the current one and selects it. */
    Q_INVOKABLE void addPage();

    /** @brief Duplicates the current page right after itself. */
    Q_INVOKABLE void duplicateCurrentPage();

    /** @brief Removes the current page. No-op when only one page remains. */
    Q_INVOKABLE void deleteCurrentPage();

    /**
     * @brief Reorders a page (drag-to-reorder handle commit).
     * @param from Source row index.
     * @param to Destination row index.
     */
    Q_INVOKABLE void movePage(int from, int to);

    /** @brief Selects the page at @p index as the active editing page. */
    Q_INVOKABLE void selectPage(int index);

    /** @brief Flips between left-to-right and right-to-left reading order. */
    Q_INVOKABLE void toggleReadingOrder();

    /** @brief Collapses the drawer (canvas-touch dismiss hook). */
    Q_INVOKABLE void dismiss();

Q_SIGNALS:
    void drawerOpenChanged();
    void readingOrderChanged();
    void currentPageChanged();
    void pagesChanged();
    void sigReadingOrderRequested(const QString &order);
    void sigPageAdded(int index);
    void sigPageDeleted(int index);
    void sigPageMoved(int from, int to);
    void sigPageSelected(int index);

private:
    void relabelPages();

    QVariantList m_pages;
    QString m_readingOrder = QStringLiteral("ltr");
    int m_currentPage = 0;
    bool m_drawerOpen = false;
};

#endif // KIS_COMIC_PAGES_MODEL_H
