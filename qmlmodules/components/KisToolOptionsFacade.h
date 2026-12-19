/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_TOOL_OPTIONS_FACADE_H
#define KIS_TOOL_OPTIONS_FACADE_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the dynamic @c ToolOptionsPopover covering
 * non-brush tools (Shape, Gradient, Smart Patch, Assistant Editor,
 * Vector Path Edit, Text).
 */
class KisToolOptionsFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(QString activeToolId READ activeToolId WRITE setActiveToolId NOTIFY activeToolChanged)
    Q_PROPERTY(QString activeToolTitle READ activeToolTitle NOTIFY activeToolChanged)
    Q_PROPERTY(QVariantList options READ options NOTIFY optionsChanged)

public:
    explicit KisToolOptionsFacade(QObject *parent = nullptr);
    ~KisToolOptionsFacade() override = default;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    QString activeToolId() const;
    void setActiveToolId(const QString &toolId);

    QString activeToolTitle() const;
    QVariantList options() const;

    /**
     * @brief Replaces the active tool's dynamic option descriptors.
     * @param options List of maps containing @c key, @c label, @c type (@c "toggle" | @c "slider" | @c "action"), and @c value.
     */
    Q_INVOKABLE void setOptions(const QVariantList &options);

    /**
     * @brief Updates an option value and notifies the host tool controller.
     * @param key Option identifier.
     * @param value New option value.
     */
    Q_INVOKABLE void updateOption(const QString &key, const QVariant &value);

    /** @brief Dismisses the popover on outside canvas touch. */
    Q_INVOKABLE void dismiss();

Q_SIGNALS:
    void popoverOpenChanged();
    void activeToolChanged();
    void optionsChanged();
    void sigOptionUpdated(const QString &toolId, const QString &key, const QVariant &value);

private:
    void loadDefaultOptionsForTool(const QString &toolId);

    bool m_popoverOpen = false;
    QString m_activeToolId = QStringLiteral("shape");
    QString m_activeToolTitle = QStringLiteral("Shape Options");
    QVariantList m_options;
};

#endif // KIS_TOOL_OPTIONS_FACADE_H
