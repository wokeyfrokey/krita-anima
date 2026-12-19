/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "KisLegacyDialogBridge.h"

KisLegacyDialogBridge::KisLegacyDialogBridge(QObject *parent)
    : QObject(parent)
{
}

void KisLegacyDialogBridge::openConfigureKrita() { Q_EMIT sigOpenConfigureKrita(); }
void KisLegacyDialogBridge::openLayerProperties() { Q_EMIT sigOpenLayerProperties(); }
void KisLegacyDialogBridge::openLayerStyles() { Q_EMIT sigOpenLayerStyles(); }
void KisLegacyDialogBridge::openResourceManager() { Q_EMIT sigOpenResourceManager(); }
void KisLegacyDialogBridge::openGradientEditor() { Q_EMIT sigOpenGradientEditor(); }
void KisLegacyDialogBridge::openPatternSelector() { Q_EMIT sigOpenPatternSelector(); }
void KisLegacyDialogBridge::openAnimationRenderer() { Q_EMIT sigOpenAnimationRenderer(); }
void KisLegacyDialogBridge::openColorManagement() { Q_EMIT sigOpenColorManagement(); }
void KisLegacyDialogBridge::openTabletTester() { Q_EMIT sigOpenTabletTester(); }
