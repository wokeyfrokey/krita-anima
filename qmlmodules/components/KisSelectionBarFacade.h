/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_SELECTION_BAR_FACADE_H
#define KIS_SELECTION_BAR_FACADE_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the contextual @c SelectionBar floating pill.
 */
class KisSelectionBarFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)
    Q_PROPERTY(QString activeMode READ activeMode WRITE setActiveMode NOTIFY activeModeChanged)

public:
    explicit KisSelectionBarFacade(QObject *parent = nullptr);
    ~KisSelectionBarFacade() override = default;

    bool active() const;
    void setActive(bool active);

    QString activeMode() const;
    void setActiveMode(const QString &mode);

    /**
     * @brief Selects a selection mode (@c "freehand", @c "rectangle", @c "ellipse", @c "automatic").
     */
    Q_INVOKABLE void selectMode(const QString &mode);

    /**
     * @brief Triggers a contextual selection action (@c "invert", @c "feather", @c "copy", @c "cut", @c "paste", @c "clear", @c "done").
     */
    Q_INVOKABLE void triggerAction(const QString &actionId);

Q_SIGNALS:
    void activeChanged();
    void activeModeChanged();
    void sigModeSelected(const QString &mode);
    void sigActionTriggered(const QString &actionId);

private:
    bool m_active = false;
    QString m_activeMode = QStringLiteral("freehand");
};

#endif // KIS_SELECTION_BAR_FACADE_H
