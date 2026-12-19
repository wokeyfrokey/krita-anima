/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_COMIC_DIALOGUE_MODEL_H
#define KIS_COMIC_DIALOGUE_MODEL_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing model for the v2.0.0 @c ComicDialogueDrawer (all-pages
 * dialogue/script manager from the 09_Future_v2_Roadmap spec).
 *
 * Tracks SVG text/balloon nodes only (@c svgtexttool), ordered per page in
 * LTR/RTL reading order, with a Page | Script view toggle, balloon creation by
 * style (speech / shout / caption / sfx), inline editing, and a font-size
 * stepper. Mirrors @c KisComicPagesModel's QVariantList style for MockData
 * 1:1 parity.
 */
class KisComicDialogueModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool drawerOpen READ drawerOpen WRITE setDrawerOpen NOTIFY drawerOpenChanged)
    Q_PROPERTY(QString viewMode READ viewMode WRITE setViewMode NOTIFY viewModeChanged)
    Q_PROPERTY(QString readingOrder READ readingOrder WRITE setReadingOrder NOTIFY readingOrderChanged)
    Q_PROPERTY(int fontSize READ fontSize WRITE setFontSize NOTIFY fontSizeChanged)
    Q_PROPERTY(QVariantList entries READ entries NOTIFY entriesChanged)

public:
    explicit KisComicDialogueModel(QObject *parent = nullptr);
    ~KisComicDialogueModel() override = default;

    bool drawerOpen() const;
    void setDrawerOpen(bool open);

    /** @brief Either @c "page" (grouped list) or @c "script" (flat script view). */
    QString viewMode() const;
    void setViewMode(const QString &mode);

    /** @brief Either @c "ltr" or @c "rtl" (matches the pages reading order). */
    QString readingOrder() const;
    void setReadingOrder(const QString &order);

    /** @brief Balloon font size, clamped to 8..72. */
    int fontSize() const;
    void setFontSize(int size);

    QVariantList entries() const;

    /**
     * @brief Appends a new balloon entry on the current page.
     * @param kind One of @c "speech", @c "shout", @c "caption", @c "sfx";
     *        anything else falls back to @c "speech".
     */
    Q_INVOKABLE void addBalloon(const QString &kind);

    /** @brief Removes the entry at @p index. */
    Q_INVOKABLE void removeEntry(int index);

    /** @brief Commits inline edits for the entry at @p index. */
    Q_INVOKABLE void setEntryText(int index, const QString &text);

    /**
     * @brief Stepper hook for the balloon font size.
     * @param delta Signed step (typ. +/-2).
     */
    Q_INVOKABLE void stepFontSize(int delta);

    /** @brief Flips the sort indicator between LTR and RTL. */
    Q_INVOKABLE void toggleReadingOrder();

    /** @brief Collapses the drawer (canvas-touch dismiss hook). */
    Q_INVOKABLE void dismiss();

Q_SIGNALS:
    void drawerOpenChanged();
    void viewModeChanged();
    void readingOrderChanged();
    void fontSizeChanged();
    void entriesChanged();
    void sigBalloonAdded(int index, const QString &kind);
    void sigEntryRemoved(int index);
    void sigEntryEdited(int index, const QString &text);
    void sigFontSizeRequested(int size);
    void sigReadingOrderRequested(const QString &order);

private:
    void renumber();

    QVariantList m_entries;
    QString m_viewMode = QStringLiteral("page");
    QString m_readingOrder = QStringLiteral("ltr");
    int m_fontSize = 16;
    bool m_drawerOpen = false;
};

#endif // KIS_COMIC_DIALOGUE_MODEL_H
