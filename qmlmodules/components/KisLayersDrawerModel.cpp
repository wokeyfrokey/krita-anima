/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisLayersDrawerModel.h"

#include <KisDocument.h>
#include <KisView.h>
#include <KisViewManager.h>
#include <AnimaHostController.h>
#include <KisSelectionActionsAdapter.h>
#include <kis_dummies_facade_base.h>
#include <kis_shape_controller.h>
#include <kis_node_manager.h>
#include <kis_node_model.h>
#include <kis_node.h>

KisLayersDrawerModel::KisLayersDrawerModel(QObject *parent)
    : QAbstractListModel(parent)
{
    AnimaHostController::registerFacade(this);
}

KisLayersDrawerModel::~KisLayersDrawerModel()
{
    // Order matters: KisNodeModel keeps a raw pointer to the selection
    // actions adapter, so it must die before the adapter does.
    setNodeModel(nullptr);
    if (m_ownedNodeModel) {
        delete m_ownedNodeModel.data();
        m_ownedNodeModel = nullptr;
    }
    delete m_selectionAdapter;
}

void KisLayersDrawerModel::attachView(QObject *view)
{
    KisView *kisView = qobject_cast<KisView *>(view);
    if (!kisView || !kisView->document() || !kisView->viewManager()) {
        return;
    }
    if (m_view == kisView && m_ownedNodeModel) {
        return; // already bound to this view
    }
    m_view = kisView;

    // Drop the previous binding (the model is parented to this facade).
    setNodeModel(nullptr);
    if (m_ownedNodeModel) {
        delete m_ownedNodeModel.data();
        m_ownedNodeModel = nullptr;
    }
    delete m_selectionAdapter;
    m_selectionAdapter = nullptr;

    // Replicate the desktop LayerBox docker binding recipe: a dedicated
    // KisNodeModel driven through the document's shape-controller dummies
    // facade, with the live node manager for activation signals.
    auto *nodeModel = new KisNodeModel(this, 2);

    KisShapeController *shapeController =
        dynamic_cast<KisShapeController *>(kisView->document()->shapeController());
    if (shapeController) {
        m_selectionAdapter =
            new KisSelectionActionsAdapter(kisView->viewManager()->selectionManager());

        nodeModel->setDummiesFacade(
            static_cast<KisDummiesFacadeBase *>(shapeController),
            kisView->document()->image(),
            shapeController,
            m_selectionAdapter,
            kisView->viewManager()->nodeManager());

        if (kisView->viewManager()->idleTasksManager()) {
            nodeModel->setIdleTaskManager(kisView->viewManager()->idleTasksManager());
        }
    }

    m_ownedNodeModel = nodeModel;
    setNodeModel(nodeModel);
}

void KisLayersDrawerModel::setNodeModel(KisNodeModel *nodeModel)
{
    if (m_nodeModel == nodeModel) {
        return;
    }

    if (m_nodeModel) {
        disconnect(m_nodeModel, nullptr, this, nullptr);
    }

    beginResetModel();
    m_nodeModel = nodeModel;
    endResetModel();

    if (m_nodeModel) {
        connect(m_nodeModel, &QAbstractItemModel::modelReset, this, &KisLayersDrawerModel::slotSourceModelChanged);
        connect(m_nodeModel, &QAbstractItemModel::rowsInserted, this, &KisLayersDrawerModel::slotSourceModelChanged);
        connect(m_nodeModel, &QAbstractItemModel::rowsRemoved, this, &KisLayersDrawerModel::slotSourceModelChanged);
        connect(m_nodeModel, &QAbstractItemModel::rowsMoved, this, &KisLayersDrawerModel::slotSourceModelChanged);
        connect(m_nodeModel, &QAbstractItemModel::dataChanged, this, &KisLayersDrawerModel::slotSourceModelChanged);
    }

    Q_EMIT countChanged();
    Q_EMIT activeRowChanged();
}

int KisLayersDrawerModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid() || !m_nodeModel) {
        return 0;
    }
    return m_nodeModel->rowCount();
}

QVariant KisLayersDrawerModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || !m_nodeModel || index.row() < 0 || index.row() >= m_nodeModel->rowCount()) {
        return QVariant();
    }

    const QModelIndex srcIdx = m_nodeModel->index(index.row(), 0);
    const KisNodeSP node = m_nodeModel->nodeFromIndex(srcIdx);

    switch (role) {
    case NameRole:
        return m_nodeModel->data(srcIdx, Qt::DisplayRole);
    case ActiveRole:
        return m_nodeModel->data(srcIdx, KisNodeModel::ActiveRole).toBool();
    case VisibleRole:
        return node ? node->visible() : false;
    case OpacityRole:
        return node ? (static_cast<qreal>(node->opacity()) / 255.0) : 1.0;
    case AspectRatioRole:
        return m_nodeModel->data(srcIdx, KisNodeModel::AspectRatioRole);
    case InfoTextRole:
        return m_nodeModel->data(srcIdx, KisNodeModel::InfoTextRole);
    case LockedRole:
        return node ? node->userLocked() : false;
    case AlphaLockedRole:
        return false;
    case InheritAlphaRole:
        return false;
    case BlendModeRole:
        return node ? node->compositeOpId() : QStringLiteral("normal");
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> KisLayersDrawerModel::roleNames() const
{
    return {
        { NameRole, "name" },
        { ActiveRole, "active" },
        { VisibleRole, "visible" },
        { OpacityRole, "opacity" },
        { AspectRatioRole, "aspectRatio" },
        { InfoTextRole, "infoText" },
        { LockedRole, "locked" },
        { AlphaLockedRole, "alphaLocked" },
        { InheritAlphaRole, "inheritAlpha" },
        { BlendModeRole, "blendMode" }
    };
}

int KisLayersDrawerModel::activeRow() const
{
    if (!m_nodeModel) {
        return -1;
    }
    const int total = m_nodeModel->rowCount();
    for (int i = 0; i < total; ++i) {
        if (m_nodeModel->data(m_nodeModel->index(i, 0), KisNodeModel::ActiveRole).toBool()) {
            return i;
        }
    }
    return -1;
}

QStringList KisLayersDrawerModel::blendModes() const
{
    return {
        QStringLiteral("Normal"),
        QStringLiteral("Multiply"),
        QStringLiteral("Screen"),
        QStringLiteral("Overlay"),
        QStringLiteral("Darken"),
        QStringLiteral("Lighten"),
        QStringLiteral("Color Dodge"),
        QStringLiteral("Color Burn"),
        QStringLiteral("Soft Light"),
        QStringLiteral("Hard Light"),
        QStringLiteral("Add")
    };
}

bool KisLayersDrawerModel::drawerOpen() const
{
    return m_drawerOpen;
}

void KisLayersDrawerModel::setDrawerOpen(bool open)
{
    if (m_drawerOpen == open) {
        return;
    }
    m_drawerOpen = open;
    Q_EMIT drawerOpenChanged();
}

void KisLayersDrawerModel::dismissOnCanvasTouch()
{
    if (m_drawerOpen) {
        setDrawerOpen(false);
    }
}

void KisLayersDrawerModel::selectLayer(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    m_nodeModel->setData(m_nodeModel->index(row, 0), true, KisNodeModel::ActiveRole);
    Q_EMIT activeRowChanged();
}

void KisLayersDrawerModel::toggleVisibility(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    const QModelIndex srcIdx = m_nodeModel->index(row, 0);
    const KisNodeSP node = m_nodeModel->nodeFromIndex(srcIdx);
    if (node) {
        node->setVisible(!node->visible());
        Q_EMIT dataChanged(index(row, 0), index(row, 0), { VisibleRole });
    }
}

void KisLayersDrawerModel::toggleLock(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    const QModelIndex srcIdx = m_nodeModel->index(row, 0);
    const KisNodeSP node = m_nodeModel->nodeFromIndex(srcIdx);
    if (node) {
        node->setUserLocked(!node->userLocked());
        Q_EMIT dataChanged(index(row, 0), index(row, 0), { LockedRole });
    }
}

void KisLayersDrawerModel::toggleAlphaLock(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigToggleAlphaLockRequested(row);
}

void KisLayersDrawerModel::toggleInheritAlpha(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigToggleInheritAlphaRequested(row);
}

void KisLayersDrawerModel::setLayerBlendMode(int row, const QString &blendMode)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigSetBlendModeRequested(row, blendMode);
}

void KisLayersDrawerModel::duplicateLayer(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigDuplicateLayerRequested(row);
}

void KisLayersDrawerModel::deleteLayer(int row)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigDeleteLayerRequested(row);
}

void KisLayersDrawerModel::addLayer(const QString &layerType)
{
    if (!layerType.isEmpty()) {
        Q_EMIT sigAddLayerRequested(layerType);
    }
}

void KisLayersDrawerModel::setLayerOpacity(int row, qreal opacity)
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return;
    }
    const qreal clamped = qBound(0.0, opacity, 1.0);
    const QModelIndex srcIdx = m_nodeModel->index(row, 0);
    const KisNodeSP node = m_nodeModel->nodeFromIndex(srcIdx);
    if (node) {
        node->setOpacity(static_cast<quint8>(qRound(clamped * 255.0)));
        Q_EMIT dataChanged(index(row, 0), index(row, 0), { OpacityRole });
        Q_EMIT sigSetOpacityRequested(row, clamped);
    }
}

void KisLayersDrawerModel::moveLayer(int fromRow, int toRow)
{
    if (!m_nodeModel || fromRow == toRow || fromRow < 0 || toRow < 0
        || fromRow >= m_nodeModel->rowCount() || toRow >= m_nodeModel->rowCount()) {
        return;
    }
    Q_EMIT sigMoveLayerRequested(fromRow, toRow);
}

QVariant KisLayersDrawerModel::thumbnailForRow(int row, int maxDim) const
{
    if (!m_nodeModel || row < 0 || row >= m_nodeModel->rowCount()) {
        return QVariant();
    }
    const int role = KisNodeModel::BeginThumbnailRole + qMax(16, maxDim);
    return m_nodeModel->data(m_nodeModel->index(row, 0), role);
}

void KisLayersDrawerModel::slotSourceModelChanged()
{
    beginResetModel();
    endResetModel();
    Q_EMIT countChanged();
    Q_EMIT activeRowChanged();
}
