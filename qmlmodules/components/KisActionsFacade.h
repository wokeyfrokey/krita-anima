/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_ACTIONS_FACADE_H
#define KIS_ACTIONS_FACADE_H

#include <QObject>
#include <QPointer>
#include <QString>
#include <QtQml/qqmlregistration.h>

class KisView;

/**
 * @brief QML-facing facade for the v1.0.0 @c ActionsPopover (Canvas, Share/Export, Prefs).
 */
class KisActionsFacade : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool popoverOpen READ popoverOpen WRITE setPopoverOpen NOTIFY popoverOpenChanged)
    Q_PROPERTY(QString activeTab READ activeTab WRITE setActiveTab NOTIFY activeTabChanged)
    Q_PROPERTY(bool referenceVisible READ referenceVisible WRITE setReferenceVisible NOTIFY referenceVisibleChanged)
    Q_PROPERTY(bool guidesVisible READ guidesVisible WRITE setGuidesVisible NOTIFY guidesVisibleChanged)
    Q_PROPERTY(bool softProofEnabled READ softProofEnabled WRITE setSoftProofEnabled NOTIFY softProofEnabledChanged)
    Q_PROPERTY(bool transparentBackground READ transparentBackground WRITE setTransparentBackground NOTIFY transparentBackgroundChanged)
    Q_PROPERTY(bool sidebarOnRight READ sidebarOnRight WRITE setSidebarOnRight NOTIFY sidebarOnRightChanged)
    Q_PROPERTY(bool touchGesturesEnabled READ touchGesturesEnabled WRITE setTouchGesturesEnabled NOTIFY touchGesturesEnabledChanged)
    Q_PROPERTY(double uiScale READ uiScale WRITE setUiScale NOTIFY uiScaleChanged)
    Q_PROPERTY(bool pinDesktopPanels READ pinDesktopPanels WRITE setPinDesktopPanels NOTIFY pinDesktopPanelsChanged)
    Q_PROPERTY(QString docTitle READ docTitle WRITE setDocTitle NOTIFY docMetadataChanged)
    Q_PROPERTY(QString docAuthor READ docAuthor WRITE setDocAuthor NOTIFY docMetadataChanged)
    Q_PROPERTY(QString docNotes READ docNotes WRITE setDocNotes NOTIFY docMetadataChanged)

public:
    explicit KisActionsFacade(QObject *parent = nullptr);
    ~KisActionsFacade() override = default;

    bool popoverOpen() const;
    void setPopoverOpen(bool open);

    QString activeTab() const;
    void setActiveTab(const QString &tab);

    bool referenceVisible() const;
    void setReferenceVisible(bool visible);

    bool guidesVisible() const;
    void setGuidesVisible(bool visible);

    bool softProofEnabled() const;
    void setSoftProofEnabled(bool enabled);

    bool transparentBackground() const;
    void setTransparentBackground(bool enabled);

    bool sidebarOnRight() const;
    void setSidebarOnRight(bool right);

    bool touchGesturesEnabled() const;
    void setTouchGesturesEnabled(bool enabled);

    double uiScale() const;
    Q_INVOKABLE void setUiScale(double scale);

    bool pinDesktopPanels() const;
    void setPinDesktopPanels(bool pinned);

    QString docTitle() const;
    void setDocTitle(const QString &title);

    QString docAuthor() const;
    void setDocAuthor(const QString &author);

    QString docNotes() const;
    void setDocNotes(const QString &notes);

    /** @brief Persists the editable canvas metadata (Title / Author / Notes). */
    Q_INVOKABLE void saveDocumentMetadata();

    /** @brief Requests opening the Crop/Resize canvas dialog. */
    Q_INVOKABLE void requestCropResize();

    /** @brief Requests flipping the canvas view horizontally. */
    Q_INVOKABLE void flipHorizontal();

    /** @brief Requests flipping the canvas view vertically. */
    Q_INVOKABLE void flipVertical();

    /** @brief Requests showing document info (dimensions, DPI, color space). */
    Q_INVOKABLE void requestCanvasInfo();

    /** @brief Requests saving the active document in place (.kra). */
    Q_INVOKABLE void saveDocument();

    /**
     * @brief Requests rotating the canvas view.
     * @param degrees One of @c -90, @c 90, or @c 0 (reset).
     */
    Q_INVOKABLE void rotateCanvas(int degrees);

    /**
     * @brief Requests exporting the active document in the specified format.
     * @param format One of @c "png", @c "jpg", @c "psd", or @c "kra".
     */
    Q_INVOKABLE void exportDocument(const QString &format);

    /** @brief Requests opening the stylus pressure curve settings view. */
    Q_INVOKABLE void openPressureCurve();

    /** @brief Dismisses the popover on outside canvas touch. */
    Q_INVOKABLE void dismiss();

    /**
     * @brief Meta-visible host entry point: routes save, flip, rotate and
     * canvas-only style requests to the active view's action collection and
     * canvas controller (desktop mirroring only flips horizontally in Krita;
     * sigFlipVerticalRequested stays a no-op until a backend exists).
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* for
     *        meta-visible host attachment without a host->components link edge.
     */
    Q_INVOKABLE void attachView(QObject *view);

Q_SIGNALS:
    void popoverOpenChanged();
    void docMetadataChanged();
    void sigDocumentMetadataSaved(const QString &title, const QString &author, const QString &notes);
    void activeTabChanged();
    void referenceVisibleChanged();
    void guidesVisibleChanged();
    void softProofEnabledChanged();
    void transparentBackgroundChanged();
    void sidebarOnRightChanged();
    void touchGesturesEnabledChanged();
    void uiScaleChanged();
    void pinDesktopPanelsChanged();

    void sigCropResizeRequested();
    void sigFlipHorizontalRequested();
    void sigFlipVerticalRequested();
    void sigCanvasInfoRequested();
    void sigSaveRequested();
    void sigRotateCanvasRequested(int degrees);
    void sigExportRequested(const QString &format, bool transparentBackground);
    void sigPressureCurveRequested();

private Q_SLOTS:
    void slotTriggerSave();
    void slotTriggerMirrorView();
    void slotRotateCanvas(int degrees);

private:
    QPointer<KisView> m_view;
    bool m_popoverOpen = false;
    QString m_activeTab = QStringLiteral("Canvas");
    bool m_referenceVisible = false;
    bool m_guidesVisible = false;
    bool m_softProofEnabled = false;
    bool m_transparentBackground = false;
    bool m_sidebarOnRight = false;
    bool m_touchGesturesEnabled = true;
    double m_uiScale = 1.0;
    bool m_pinDesktopPanels = false;
    QString m_docTitle;
    QString m_docAuthor;
    QString m_docNotes;
};

#endif // KIS_ACTIONS_FACADE_H
