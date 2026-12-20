/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_LAYERS_DRAWER_MODEL_H
#define KIS_LAYERS_DRAWER_MODEL_H

#include <QAbstractListModel>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class KisNodeModel;
class KisSelectionActionsAdapter;
class KisView;

/**
 * @brief Thin QML-friendly facade wrapping @c KisNodeModel for the Phase 2
 * auto-dismissing Layers Drawer.
 *
 * Avoids rewriting @c plugins/dockers/layerdocker while exposing visibility,
 * selection, opacity, drag-to-reorder hooks, and thumbnail previews to QML.
 */
class KisLayersDrawerModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)
    Q_PROPERTY(int activeRow READ activeRow NOTIFY activeRowChanged)
    Q_PROPERTY(bool drawerOpen READ drawerOpen WRITE setDrawerOpen NOTIFY drawerOpenChanged)
    Q_PROPERTY(QStringList blendModes READ blendModes CONSTANT)

public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        ActiveRole,
        VisibleRole,
        OpacityRole,
        AspectRatioRole,
        InfoTextRole,
        LockedRole,
        AlphaLockedRole,
        InheritAlphaRole,
        BlendModeRole
    };
    Q_ENUM(Roles)

    explicit KisLayersDrawerModel(QObject *parent = nullptr);
    ~KisLayersDrawerModel() override;

    /**
     * @brief Attaches this facade to the active document's @c KisNodeModel.
     * @param nodeModel Non-owning pointer to @c KisNodeModel.
     */
    void setNodeModel(KisNodeModel *nodeModel);

    /**
     * @brief Meta-visible host entry point: creates a live @c KisNodeModel
     * bound to @p view's image/layer graph (same wiring recipe as the
     * desktop LayerBox docker) and attaches it to this facade.
     *
     * @param view Non-owning pointer to @c KisView, passed as @c QObject* for
     *        meta-visible host attachment without a host->components link edge.
     */
    Q_INVOKABLE void attachView(QObject *view);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int activeRow() const;
    QStringList blendModes() const;

    bool drawerOpen() const;
    void setDrawerOpen(bool open);

    /**
     * @brief Dismisses the drawer automatically on stylus/canvas touch outside its bounds.
     */
    Q_INVOKABLE void dismissOnCanvasTouch();

    /**
     * @brief Selects the layer at @p row via @c KisNodeModel::ActiveRole.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void selectLayer(int row);

    /**
     * @brief Toggles layer visibility for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void toggleVisibility(int row);

    /**
     * @brief Toggles lock state for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void toggleLock(int row);

    /**
     * @brief Toggles alpha lock state for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void toggleAlphaLock(int row);

    /**
     * @brief Toggles inherit-alpha (pass-through) for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void toggleInheritAlpha(int row);

    /**
     * @brief Requests changing the blend mode for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     * @param blendMode Composite operation display name.
     */
    Q_INVOKABLE void setLayerBlendMode(int row, const QString &blendMode);

    /**
     * @brief Requests duplicating the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void duplicateLayer(int row);

    /**
     * @brief Requests deleting the layer at @p row.
     * @param row Top-level row index in the drawer list.
     */
    Q_INVOKABLE void deleteLayer(int row);

    /**
     * @brief Requests adding a new standard or smart layer.
     * @param layerType One of @c "paint", @c "group", @c "filter", @c "vector",
     *        @c "clone", @c "colorize", or a mask attached to the active row:
     *        @c "paint_mask", @c "filter_mask", @c "transform_mask".
     */
    Q_INVOKABLE void addLayer(const QString &layerType);

    /**
     * @brief Updates the opacity (0.0–1.0) of the layer at @p row.
     * @param row Top-level row index in the drawer list.
     * @param opacity Normalized opacity value in range [0.0, 1.0].
     */
    Q_INVOKABLE void setLayerOpacity(int row, qreal opacity);

    /**
     * @brief Requests reordering a layer from @p fromRow to @p toRow.
     * @param fromRow Source row index.
     * @param toRow Destination row index.
     */
    Q_INVOKABLE void moveLayer(int fromRow, int toRow);

    /**
     * @brief Returns a scaled thumbnail @c QImage for the layer at @p row.
     * @param row Top-level row index in the drawer list.
     * @param maxDim Maximum thumbnail edge size in pixels.
     */
    Q_INVOKABLE QVariant thumbnailForRow(int row, int maxDim = 96) const;

Q_SIGNALS:
    void countChanged();
    void activeRowChanged();
    void drawerOpenChanged();
    void sigMoveLayerRequested(int fromRow, int toRow);
    void sigSetOpacityRequested(int row, qreal opacity);
    void sigSetBlendModeRequested(int row, const QString &blendMode);
    void sigToggleAlphaLockRequested(int row);
    void sigToggleInheritAlphaRequested(int row);
    void sigDuplicateLayerRequested(int row);
    void sigDeleteLayerRequested(int row);
    void sigAddLayerRequested(const QString &layerType);

private Q_SLOTS:
    void slotSourceModelChanged();

private:
    QPointer<KisNodeModel> m_nodeModel;
    QPointer<KisNodeModel> m_ownedNodeModel;
    QPointer<KisView> m_view;
    KisSelectionActionsAdapter *m_selectionAdapter = nullptr;
    bool m_drawerOpen = false;
};

#endif // KIS_LAYERS_DRAWER_MODEL_H
