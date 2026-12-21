/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "AnimaShellOverlay.h"

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)

#include <QApplication>
#include <QDebug>
#include <QEvent>
#include <QMouseEvent>
#include <QOpenGLWidget>
#include <QQmlComponent>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSinglePointEvent>
#include <QTabletEvent>
#include <QWheelEvent>

namespace {

/**
 * Inline shell composition (kept in C++ on purpose: it is host wiring, not a
 * design-system component, so it bypasses the qmldir/AnimaTokens generation
 * pipeline). Instantiates the shell and injects every facade the shell
 * declares as an injectable `property var`, mirroring MockLauncher.qml on the
 * preview side. Facades are created in Component.onCompleted with the shell as
 * their QObject parent so they are destroyed with it deterministically.
 */
// clang-format off
const char *const kShellBindingQml = R"QML(
import QtQuick
import org.krita.components 1.0 as Anima

/*
 * Host container: the Anima design frames are authored for a 1180x820
 * simulated viewport (see krita-anima-figma/preview/MockLauncher.qml).
 * The shell renders at that exact design size, centered, so the live UI
 * matches the Figma frames 1:1 instead of re-flowing to arbitrary desktop
 * window geometry. The letterbox area holds no items, so canvas pointer
 * events pass straight through (AnimaShellOverlay::chromeAt).
 */
Item {
    id: host

    // Design viewport size, exposed for tests/host tuning.
    readonly property size designSize: Qt.size(1180, 820)

    Anima.AnimaCanvasShell {
        id: shell
        anchors.centerIn: parent
        width: Math.min(host.designSize.width, parent.width)
        height: Math.min(host.designSize.height, parent.height)

    property Component topBarProto: Component { Anima.KisTopBarFacade {} }
    property Component thumbSidebarProto: Component { Anima.KisThumbSidebarFacade {} }
    property Component layersProto: Component { Anima.KisLayersDrawerModel {} }
    property Component actionsProto: Component { Anima.KisActionsFacade {} }
    property Component adjustmentsProto: Component { Anima.KisAdjustmentsFacade {} }
    property Component selectionProto: Component { Anima.KisSelectionBarFacade {} }
    property Component transformProto: Component { Anima.KisTransformBarFacade {} }
    property Component brushProto: Component { Anima.KisBrushLibraryModel {} }
    property Component colorProto: Component { Anima.KisColorStudioFacade {} }
    property Component radialProto: Component { Anima.KisRadialMenuFacade {} }
    property Component loupeProto: Component { Anima.KisEyedropperLoupeFacade {} }
    property Component legacyProto: Component { Anima.KisLegacyDialogBridge {} }
    property Component toolOptionsProto: Component { Anima.KisToolOptionsFacade {} }
    property Component studioProto: Component { Anima.KisStudioModeFacade {} }
    property Component timelineProto: Component { Anima.KisAnimationTimelineFacade {} }
    property Component comicProto: Component { Anima.KisComicModeFacade {} }
    property Component wizardProto: Component { Anima.KisSetupWizardFacade {} }
    property Component comicPagesProto: Component { Anima.KisComicPagesModel {} }
    property Component comicDialogueProto: Component { Anima.KisComicDialogueModel {} }
    property Component perspectiveProto: Component { Anima.KisPerspectiveFacade {} }

    Component.onCompleted: {
        topBarFacade = topBarProto.createObject(shell)
        thumbSidebarFacade = thumbSidebarProto.createObject(shell)
        layersModel = layersProto.createObject(shell)
        actionsFacade = actionsProto.createObject(shell)
        adjustmentsFacade = adjustmentsProto.createObject(shell)
        selectionFacade = selectionProto.createObject(shell)
        transformFacade = transformProto.createObject(shell)
        brushModel = brushProto.createObject(shell)
        colorFacade = colorProto.createObject(shell)
        radialMenuFacade = radialProto.createObject(shell)
        loupeFacade = loupeProto.createObject(shell)
        legacyDialogBridge = legacyProto.createObject(shell)
        toolOptionsFacade = toolOptionsProto.createObject(shell)
        studioModeFacade = studioProto.createObject(shell)
        timelineFacade = timelineProto.createObject(shell)
        comicFacade = comicProto.createObject(shell)
        setupWizardFacade = wizardProto.createObject(shell)
        comicPagesModel = comicPagesProto.createObject(shell)
        comicDialogueModel = comicDialogueProto.createObject(shell)
        perspectiveFacade = perspectiveProto.createObject(shell)
        }
    }
}
)QML";
// clang-format on

/// True if @p item itself consumes pointer input (MouseArea, pointer handler,
/// or an interactive Controls item). Plain layout containers return false so
/// clicks fall through to the canvas underneath.
bool isPointerReceiver(QQuickItem *item)
{
    if (!item->isEnabled()) {
        return false;
    }
    if (item->inherits("QQuickMouseArea")) {
        return true;
    }
    if (item->inherits("QQuickControl") || item->inherits("QQuickPopup")) {
        return true;
    }
    const QList<QObject *> children = item->children();
    for (QObject *child : children) {
        if (child->inherits("QQuickPointerHandler")) {
            return true;
        }
    }
    return false;
}

/// Depth-first search (front-to-back) for an interactive item covering @p pos
/// (coordinates local to @p item). @p root is excluded: shell-root containers
/// are pass-through by definition.
bool containsInteractiveItem(QQuickItem *item, QQuickItem *root, const QPointF &pos)
{
    if (!item->isVisible() || !item->isEnabled()) {
        return false;
    }
    const QList<QQuickItem *> childItems = item->childItems();
    for (auto it = childItems.rbegin(); it != childItems.rend(); ++it) {
        QQuickItem *child = *it;
        if (containsInteractiveItem(child, root, child->mapFromItem(item, pos))) {
            return true;
        }
    }
    if (item != root && isPointerReceiver(item)) {
        if (QRectF(QPointF(0, 0), item->size()).contains(pos)) {
            return true;
        }
    }
    return false;
}

} // namespace

AnimaShellOverlay::AnimaShellOverlay(QWidget *parent)
    : QQuickWidget(parent)
{
    setResizeMode(QQuickWidget::SizeRootObjectToView);
    setAutoFillBackground(false);
    quickWindow()->setColor(Qt::transparent);
    setAttribute(Qt::WA_NoSystemBackground, true);
    // Keep keyboard focus on Krita's own widgets: the shell is pointer-driven
    // and must not intercept document shortcuts (KritaGlobalShortcuts match).
    setFocusPolicy(Qt::NoFocus);

    QQmlComponent *component = new QQmlComponent(engine(), this);
    const QUrl url(QStringLiteral("qrc:/krita-anima/AnimaShellBinding.qml"));
    component->setData(QByteArray(kShellBindingQml), url);
    if (!component->isReady()) {
        qWarning() << "AnimaShellOverlay: failed to compile shell binding:"
                   << component->errorString();
        return;
    }
    QObject *shellObject = component->create(nullptr);
    if (!shellObject) {
        qWarning() << "AnimaShellOverlay: shell component could not be created:"
                   << component->errorString();
        return;
    }
    shellObject->setParent(this);
    setContent(url, component, shellObject);
}

AnimaShellOverlay::~AnimaShellOverlay() = default;

bool AnimaShellOverlay::hasShell() const
{
    return rootObject() != nullptr;
}

void AnimaShellOverlay::attachToHost(QWidget *host)
{
    if (!host) {
        return;
    }
    if (m_host && m_host != host) {
        m_host->removeEventFilter(this);
    }
    if (parentWidget() != host) {
        setParent(host);
    }
    if (m_host != host) {
        host->installEventFilter(this);
        m_host = host;
    }
    setGeometry(host->rect());
    show();
    raise();
}

void AnimaShellOverlay::setCanvasHint(QWidget *canvas)
{
    m_canvasHint = canvas;
}

bool AnimaShellOverlay::chromeAt(const QPointF &scenePos)
{
    QQuickItem *root = rootObject();
    if (!root) {
        return false;
    }
    return containsInteractiveItem(root, root, scenePos);
}

void AnimaShellOverlay::forwardToCanvas(QSinglePointEvent *event)
{
    QWidget *host = parentWidget();
    if (!host) {
        return;
    }
    // KisOpenGLCanvas2 is the QOpenGLWidget paint/input surface of a KisView.
    // Prefer the explicit hint (host is the main window, whose first child
    // canvas may belong to a background subwindow); fall back to a lookup.
    QWidget *canvas = m_canvasHint;
    if (!canvas) {
        canvas = host->findChild<QOpenGLWidget *>();
    }
    if (!canvas) {
        canvas = host;
    }
    const QPointF globalPosF = mapToGlobal(event->position().toPoint());
    const QPointF localPos = canvas->mapFromGlobal(globalPosF.toPoint());

    // Qt 6 point events are immutable: rebuild the matching event with
    // canvas-relative coordinates.
    switch (event->type()) {
    case QEvent::MouseButtonPress:
    case QEvent::MouseButtonRelease:
    case QEvent::MouseButtonDblClick:
    case QEvent::MouseMove: {
        auto *mouse = static_cast<QMouseEvent *>(event);
        QMouseEvent forwarded(mouse->type(), localPos, globalPosF,
                              mouse->button(), mouse->buttons(), mouse->modifiers());
        QApplication::sendEvent(canvas, &forwarded);
        break;
    }
    case QEvent::Wheel: {
        auto *wheel = static_cast<QWheelEvent *>(event);
        QWheelEvent forwarded(localPos, globalPosF, wheel->pixelDelta(),
                              wheel->angleDelta(), wheel->buttons(),
                              wheel->modifiers(), wheel->phase(),
                              wheel->inverted(), wheel->source());
        QApplication::sendEvent(canvas, &forwarded);
        break;
    }
    case QEvent::TabletPress:
    case QEvent::TabletRelease:
    case QEvent::TabletMove: {
        auto *tablet = static_cast<QTabletEvent *>(event);
        // A tablet event's device is always a QPointingDevice (Qt guarantees this).
        auto *pointingDevice = static_cast<const QPointingDevice *>(tablet->device());
        QTabletEvent forwarded(tablet->type(), pointingDevice, localPos, globalPosF,
                               tablet->pressure(), float(tablet->xTilt()), float(tablet->yTilt()),
                               float(tablet->tangentialPressure()), tablet->rotation(),
                               float(tablet->z()), tablet->modifiers(),
                               tablet->button(), tablet->buttons());
        QApplication::sendEvent(canvas, &forwarded);
        break;
    }
    default:
        break;
    }
}

bool AnimaShellOverlay::event(QEvent *event)
{
    switch (event->type()) {
    case QEvent::MouseButtonPress:
    case QEvent::MouseButtonRelease:
    case QEvent::MouseButtonDblClick:
    case QEvent::MouseMove:
    case QEvent::Wheel:
    case QEvent::TabletPress:
    case QEvent::TabletRelease:
    case QEvent::TabletMove: {
        auto *pointEvent = static_cast<QSinglePointEvent *>(event);
        if (!chromeAt(pointEvent->position())) {
            forwardToCanvas(pointEvent);
            return true;
        }
        break;
    }
    default:
        break;
    }
    return QQuickWidget::event(event);
}

bool AnimaShellOverlay::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == m_host) {
        if (event->type() == QEvent::Resize) {
            setGeometry(m_host->rect());
        } else if (event->type() == QEvent::Show) {
            show();
            raise();
        }
    }
    return QQuickWidget::eventFilter(watched, event);
}

#endif // QT_VERSION >= 6.0.0
