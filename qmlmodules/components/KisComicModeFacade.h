/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_COMIC_MODE_FACADE_H
#define KIS_COMIC_MODE_FACADE_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the v2.0.0 @c ComicModePill contextual bar.
 *
 * Exposes comic page layout, vector node editing, speech balloon typography
 * (designed to reuse @c plugins/dockers/textproperties and
 * @c plugins/tools/svgtexttool), screentone/halftone, Colorize Mask
 * update/convert triggers, and Perspective/Panel Assistant toggle.
 */
class KisComicModeFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString activeComicTool READ activeComicTool WRITE setActiveComicTool NOTIFY activeComicToolChanged)
    Q_PROPERTY(bool assistantsEnabled READ assistantsEnabled WRITE setAssistantsEnabled NOTIFY assistantsEnabledChanged)
    Q_PROPERTY(bool colorizeMaskActive READ colorizeMaskActive WRITE setColorizeMaskActive NOTIFY colorizeMaskActiveChanged)

public:
    explicit KisComicModeFacade(QObject *parent = nullptr);
    ~KisComicModeFacade() override = default;

    QString activeComicTool() const;
    void setActiveComicTool(const QString &toolId);

    bool assistantsEnabled() const;
    void setAssistantsEnabled(bool enabled);

    bool colorizeMaskActive() const;
    void setColorizeMaskActive(bool active);

    /**
     * @brief Selects a comic tool (@c "panel_cut", @c "vector_node", @c "text_balloon", @c "screentone").
     */
    Q_INVOKABLE void selectTool(const QString &toolId);

    /** @brief Requests updating the active Colorize Mask preview. */
    Q_INVOKABLE void updateColorizeMask();

    /** @brief Requests converting the active Colorize Mask into a paint layer. */
    Q_INVOKABLE void convertColorizeMaskToPaint();

Q_SIGNALS:
    void activeComicToolChanged();
    void assistantsEnabledChanged();
    void colorizeMaskActiveChanged();
    void sigComicToolSelected(const QString &toolId);
    void sigColorizeMaskUpdateRequested();
    void sigColorizeMaskConvertRequested();

private:
    QString m_activeComicTool = QStringLiteral("panel_cut");
    bool m_assistantsEnabled = false;
    bool m_colorizeMaskActive = false;
};

#endif // KIS_COMIC_MODE_FACADE_H
