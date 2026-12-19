/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef KIS_LAYERS_DRAWER_MODEL_H
#define KIS_LAYERS_DRAWER_MODEL_H

#include <QAbstractListModel>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class KisNodeModel;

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

public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        ActiveRole,
        VisibleRole,
        OpacityRole,
        AspectRatioRole,
        InfoTextRole
    };
    Q_ENUM(Roles)

    explicit KisLayersDrawerModel(QObject *parent = nullptr);
    ~KisLayersDrawerModel() override = default;

    /**
     * @brief Attaches this facade to the active document's @c KisNodeModel.
     * @param nodeModel Non-owning pointer to @c KisNodeModel.
     */
    void setNodeModel(KisNodeModel *nodeModel);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int activeRow() const;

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

private Q_SLOTS:
    void slotSourceModelChanged();

private:
    QPointer<KisNodeModel> m_nodeModel;
    bool m_drawerOpen = false;
};

#endif // KIS_LAYERS_DRAWER_MODEL_H
