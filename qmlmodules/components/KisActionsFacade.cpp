/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisActionsFacade.h"

#include <QSettings>
#include <QtGlobal>

namespace {
constexpr double kMinUiScale = 0.75;
constexpr double kMaxUiScale = 1.50;
constexpr double kDefaultUiScale = 1.0;
const QString kUiScaleKey = QStringLiteral("anima/uiScale");
const QString kPinDesktopPanelsKey = QStringLiteral("anima/pinDesktopPanels");
}

KisActionsFacade::KisActionsFacade(QObject *parent)
    : QObject(parent)
{
    QSettings settings;
    const double saved = settings.value(kUiScaleKey, kDefaultUiScale).toDouble();
    m_uiScale = qBound(kMinUiScale, saved, kMaxUiScale);
    m_pinDesktopPanels = settings.value(kPinDesktopPanelsKey, false).toBool();
}

bool KisActionsFacade::popoverOpen() const { return m_popoverOpen; }
void KisActionsFacade::setPopoverOpen(bool open)
{
    if (m_popoverOpen != open) {
        m_popoverOpen = open;
        Q_EMIT popoverOpenChanged();
    }
}

QString KisActionsFacade::activeTab() const { return m_activeTab; }
void KisActionsFacade::setActiveTab(const QString &tab)
{
    if (m_activeTab != tab) {
        m_activeTab = tab;
        Q_EMIT activeTabChanged();
    }
}

bool KisActionsFacade::referenceVisible() const { return m_referenceVisible; }
void KisActionsFacade::setReferenceVisible(bool visible)
{
    if (m_referenceVisible != visible) {
        m_referenceVisible = visible;
        Q_EMIT referenceVisibleChanged();
    }
}

bool KisActionsFacade::guidesVisible() const { return m_guidesVisible; }
void KisActionsFacade::setGuidesVisible(bool visible)
{
    if (m_guidesVisible != visible) {
        m_guidesVisible = visible;
        Q_EMIT guidesVisibleChanged();
    }
}

bool KisActionsFacade::softProofEnabled() const { return m_softProofEnabled; }
void KisActionsFacade::setSoftProofEnabled(bool enabled)
{
    if (m_softProofEnabled != enabled) {
        m_softProofEnabled = enabled;
        Q_EMIT softProofEnabledChanged();
    }
}

bool KisActionsFacade::transparentBackground() const { return m_transparentBackground; }
void KisActionsFacade::setTransparentBackground(bool enabled)
{
    if (m_transparentBackground != enabled) {
        m_transparentBackground = enabled;
        Q_EMIT transparentBackgroundChanged();
    }
}

bool KisActionsFacade::sidebarOnRight() const { return m_sidebarOnRight; }
void KisActionsFacade::setSidebarOnRight(bool right)
{
    if (m_sidebarOnRight != right) {
        m_sidebarOnRight = right;
        Q_EMIT sidebarOnRightChanged();
    }
}

bool KisActionsFacade::touchGesturesEnabled() const { return m_touchGesturesEnabled; }
void KisActionsFacade::setTouchGesturesEnabled(bool enabled)
{
    if (m_touchGesturesEnabled != enabled) {
        m_touchGesturesEnabled = enabled;
        Q_EMIT touchGesturesEnabledChanged();
    }
}

double KisActionsFacade::uiScale() const { return m_uiScale; }
void KisActionsFacade::setUiScale(double scale)
{
    const double clamped = qBound(kMinUiScale, scale, kMaxUiScale);
    if (!qFuzzyCompare(m_uiScale, clamped)) {
        m_uiScale = clamped;
        QSettings settings;
        settings.setValue(kUiScaleKey, m_uiScale);
        Q_EMIT uiScaleChanged();
    }
}

bool KisActionsFacade::pinDesktopPanels() const { return m_pinDesktopPanels; }
void KisActionsFacade::setPinDesktopPanels(bool pinned)
{
    if (m_pinDesktopPanels != pinned) {
        m_pinDesktopPanels = pinned;
        QSettings settings;
        settings.setValue(kPinDesktopPanelsKey, m_pinDesktopPanels);
        Q_EMIT pinDesktopPanelsChanged();
    }
}

void KisActionsFacade::requestCropResize() { Q_EMIT sigCropResizeRequested(); dismiss(); }

QString KisActionsFacade::docTitle() const { return m_docTitle; }
void KisActionsFacade::setDocTitle(const QString &title)
{
    if (m_docTitle != title) {
        m_docTitle = title;
        Q_EMIT docMetadataChanged();
    }
}

QString KisActionsFacade::docAuthor() const { return m_docAuthor; }
void KisActionsFacade::setDocAuthor(const QString &author)
{
    if (m_docAuthor != author) {
        m_docAuthor = author;
        Q_EMIT docMetadataChanged();
    }
}

QString KisActionsFacade::docNotes() const { return m_docNotes; }
void KisActionsFacade::setDocNotes(const QString &notes)
{
    if (m_docNotes != notes) {
        m_docNotes = notes;
        Q_EMIT docMetadataChanged();
    }
}

void KisActionsFacade::saveDocumentMetadata()
{
    Q_EMIT sigDocumentMetadataSaved(m_docTitle, m_docAuthor, m_docNotes);
}
void KisActionsFacade::flipHorizontal() { Q_EMIT sigFlipHorizontalRequested(); }
void KisActionsFacade::flipVertical() { Q_EMIT sigFlipVerticalRequested(); }
void KisActionsFacade::requestCanvasInfo() { Q_EMIT sigCanvasInfoRequested(); dismiss(); }
void KisActionsFacade::saveDocument() { Q_EMIT sigSaveRequested(); }
void KisActionsFacade::rotateCanvas(int degrees)
{
    if (degrees == -90 || degrees == 90 || degrees == 0) {
        Q_EMIT sigRotateCanvasRequested(degrees);
    }
}
void KisActionsFacade::exportDocument(const QString &format) { Q_EMIT sigExportRequested(format, m_transparentBackground); dismiss(); }
void KisActionsFacade::openPressureCurve() { Q_EMIT sigPressureCurveRequested(); dismiss(); }
void KisActionsFacade::dismiss() { setPopoverOpen(false); }
