/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisToolOptionsFacade.h"

#include <QVariantMap>

KisToolOptionsFacade::KisToolOptionsFacade(QObject *parent)
    : QObject(parent)
{
    loadDefaultOptionsForTool(m_activeToolId);
}

bool KisToolOptionsFacade::popoverOpen() const { return m_popoverOpen; }
void KisToolOptionsFacade::setPopoverOpen(bool open)
{
    if (m_popoverOpen != open) {
        m_popoverOpen = open;
        Q_EMIT popoverOpenChanged();
    }
}

QString KisToolOptionsFacade::activeToolId() const { return m_activeToolId; }
void KisToolOptionsFacade::setActiveToolId(const QString &toolId)
{
    if (m_activeToolId == toolId) {
        return;
    }
    m_activeToolId = toolId;
    loadDefaultOptionsForTool(toolId);
    Q_EMIT activeToolChanged();
}

QString KisToolOptionsFacade::activeToolTitle() const { return m_activeToolTitle; }
QVariantList KisToolOptionsFacade::options() const { return m_options; }

void KisToolOptionsFacade::setOptions(const QVariantList &options)
{
    m_options = options;
    Q_EMIT optionsChanged();
}

void KisToolOptionsFacade::updateOption(const QString &key, const QVariant &value)
{
    Q_EMIT sigOptionUpdated(m_activeToolId, key, value);
}

void KisToolOptionsFacade::dismiss()
{
    setPopoverOpen(false);
}

void KisToolOptionsFacade::loadDefaultOptionsForTool(const QString &toolId)
{
    if (toolId == QStringLiteral("gradient")) {
        m_activeToolTitle = QStringLiteral("Gradient Options");
        m_options = {
            QVariantMap{ { "key", "shape" }, { "label", "Linear / Radial / Conical" }, { "type", "action" }, { "value", true } },
            QVariantMap{ { "key", "reverse" }, { "label", "Reverse Gradient" }, { "type", "toggle" }, { "value", false } },
            QVariantMap{ { "key", "dither" }, { "label", "Dither" }, { "type", "toggle" }, { "value", true } }
        };
    } else if (toolId == QStringLiteral("smart_patch")) {
        m_activeToolTitle = QStringLiteral("Smart Patch Options");
        m_options = {
            QVariantMap{ { "key", "patch_size" }, { "label", "Patch Size" }, { "type", "slider" }, { "value", 0.45 } },
            QVariantMap{ { "key", "accuracy" }, { "label", "Accuracy" }, { "type", "slider" }, { "value", 0.65 } }
        };
    } else if (toolId == QStringLiteral("assistant")) {
        m_activeToolTitle = QStringLiteral("Assistant Editor");
        m_options = {
            QVariantMap{ { "key", "snap_strength" }, { "label", "Snap Strength" }, { "type", "slider" }, { "value", 0.8 } },
            QVariantMap{ { "key", "preview" }, { "label", "Show Preview Handles" }, { "type", "toggle" }, { "value", true } }
        };
    } else if (toolId == QStringLiteral("vector_path")) {
        m_activeToolTitle = QStringLiteral("Vector Path Edit");
        m_options = {
            QVariantMap{ { "key", "stroke_width" }, { "label", "Stroke Width" }, { "type", "slider" }, { "value", 0.25 } },
            QVariantMap{ { "key", "smooth_node" }, { "label", "Smooth Selected Node" }, { "type", "action" }, { "value", true } }
        };
    } else if (toolId == QStringLiteral("text")) {
        m_activeToolTitle = QStringLiteral("Text Options");
        m_options = {
            QVariantMap{ { "key", "open_text_properties" }, { "label", "Open Text Properties Sheet" }, { "type", "action" }, { "value", true } },
            QVariantMap{ { "key", "align_center" }, { "label", "Center Alignment" }, { "type", "toggle" }, { "value", false } }
        };
    } else {
        m_activeToolTitle = QStringLiteral("Shape Options");
        m_options = {
            QVariantMap{ { "key", "fill_enabled" }, { "label", "Fill Shape" }, { "type", "toggle" }, { "value", false } },
            QVariantMap{ { "key", "stroke_width" }, { "label", "Outline Thickness" }, { "type", "slider" }, { "value", 0.3 } },
            QVariantMap{ { "key", "keep_vector" }, { "label", "Keep as Vector" }, { "type", "toggle" }, { "value", true } }
        };
    }
    Q_EMIT optionsChanged();
}
