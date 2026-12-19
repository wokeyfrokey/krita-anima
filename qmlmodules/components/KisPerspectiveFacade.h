/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_PERSPECTIVE_FACADE_H
#define KIS_PERSPECTIVE_FACADE_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

/**
 * @brief QML-facing facade for the v2.0.0 @c PerspectivePopover (perspective
 * grid / panel assistant presets from the 09_Future_v2_Roadmap spec).
 *
 * Backs the compact touch popover triggered from ComicModePill and
 * ToolOptionsPopover: 1-Pt / 2-Pt / 3-Pt / Isometric / Fisheye presets,
 * guide visibility + snap toggles, and a reset action bridged to the desktop
 * Perspective Assistant (KisGridSettingsInterface).
 */
class KisPerspectiveFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(bool guidesVisible READ guidesVisible WRITE setGuidesVisible NOTIFY guidesVisibleChanged)
    Q_PROPERTY(bool snapEnabled READ snapEnabled WRITE setSnapEnabled NOTIFY snapEnabledChanged)
    Q_PROPERTY(QString preset READ preset NOTIFY presetChanged)
    Q_PROPERTY(QStringList presets READ presets CONSTANT)

public:
    explicit KisPerspectiveFacade(QObject *parent = nullptr);
    ~KisPerspectiveFacade() override = default;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    bool guidesVisible() const;
    void setGuidesVisible(bool visible);

    bool snapEnabled() const;
    void setSnapEnabled(bool enabled);

    QString preset() const;

    /** @brief Ordered preset ids: 1pt, 2pt, 3pt, isometric, fisheye. */
    QStringList presets() const;

    /**
     * @brief Switches the active perspective preset.
     * @param presetId One of the @c presets() ids; anything else is ignored.
     */
    Q_INVOKABLE void setPreset(const QString &presetId);

    /** @brief Resets guides to the default 2-point configuration. */
    Q_INVOKABLE void resetGuides();

    /** @brief Closes the popover (outside-touch dismiss hook). */
    Q_INVOKABLE void dismiss();

Q_SIGNALS:
    void popoverOpenChanged();
    void guidesVisibleChanged();
    void snapEnabledChanged();
    void presetChanged();
    void sigPresetRequested(const QString &presetId);
    void sigResetGuidesRequested();

private:
    bool m_popoverOpen = false;
    bool m_guidesVisible = false;
    bool m_snapEnabled = false;
    QString m_preset = QStringLiteral("2pt");
};

#endif // KIS_PERSPECTIVE_FACADE_H
