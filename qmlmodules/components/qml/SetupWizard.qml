/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * 4-step touch-first First-Run Setup Wizard for krita-anima (v2.0.0-beta.1-setup).
 * Step 0: Welcome (Get Started / Skip)
 * Step 1: Default Studio Mode (Illustration | Animation | Comic)
 * Step 2: Handedness (Left/Right ThumbSidebar) & live UI Scale (75%-150%)
 * Step 3: Input / Gesture guidance & optional /krita-anima Cloud Sync notice
 */
Item {
    id: root

    property var wizardFacade: null
    property var studioModeFacade: null
    property var actionsFacade: null
    property real uiScale: actionsFacade ? actionsFacade.uiScale : 1.0

    readonly property bool isCompact: width < 600
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property int step: wizardFacade ? wizardFacade.currentStep : 0
    readonly property bool isOpen: wizardFacade ? !wizardFacade.completed : false

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color colorScrim: Qt.rgba(AnimaTokens.canvasWell.r, AnimaTokens.canvasWell.g, AnimaTokens.canvasWell.b, 0.667)

    anchors.fill: parent
    visible: opacity > 0.01
    opacity: isOpen ? 1.0 : 0.0
    enabled: isOpen
    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

    // Scrim backdrop
    Rectangle {
        anchors.fill: parent
        color: root.colorScrim
        MouseArea { anchors.fill: parent }
    }

    // Centered adaptive wizard card
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: root.isCompact ? parent.width - 24 : Math.min(parent.width - 48, 560)
        height: Math.min(parent.height - 32, root.isCompact ? 560 : 500)
        radius: 22
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.isCompact ? 16 : 24
            spacing: 14

            // Top progress dots & Skip button
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Row {
                    spacing: 8
                    Repeater {
                        model: 4
                        Rectangle {
                            width: index === root.step ? 22 : 8
                            height: 8
                            radius: 4
                            color: index <= root.step ? root.colorAccent : AnimaTokens.controlFillStrong
                            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: qsTr("Skip")
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(64, skipLbl.implicitWidth + 20)
                    onClicked: if (root.wizardFacade) root.wizardFacade.skipWizard()
                    background: Rectangle {
                        radius: 12
                        color: parent.pressed ? AnimaTokens.borderHairline : "transparent"
                    }
                    contentItem: Label {
                        id: skipLbl
                        text: parent.text
                        color: root.colorTextSecondary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // Step content area
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                // Step 0 — Welcome
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    opacity: root.step === 0 ? 1.0 : 0.0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Item { Layout.fillHeight: true }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Welcome to Krita Anima")
                        color: root.colorTextPrimary
                        font.pixelSize: root.isCompact ? 22 : 26
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Configure your canvas mode, sidebar handedness, UI scale, and touch controls in under 30 seconds.")
                        color: root.colorTextSecondary
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 1 — Default Studio Mode
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    opacity: root.step === 1 ? 1.0 : 0.0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Choose Your Default Mode")
                        color: root.colorTextPrimary
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: [
                            { id: 0, title: qsTr("Illustration"), desc: qsTr("Full-bleed canvas, brush studio, adjustments, and layers.") },
                            { id: 1, title: qsTr("Animation"),    desc: qsTr("Adds the collapsible filmstrip timeline and onion skinning.") },
                            { id: 2, title: qsTr("Comic"),        desc: qsTr("Surfaces panel cut, word balloons, halftone, and colorize mask.") }
                        ]
                        delegate: Rectangle {
                            readonly property bool selected: root.studioModeFacade && root.studioModeFacade.activeMode === modelData.id
                            Layout.fillWidth: true
                            implicitHeight: Math.max(64, modeCardCol.implicitHeight + 20)
                            radius: 14
                            color: selected ? root.accentTint : root.colorSurfaceCard
                            border.width: selected ? 2 : 1
                            border.color: selected ? root.colorAccent : root.colorHairline

                            MouseArea {
                                anchors.fill: parent
                                onClicked: if (root.studioModeFacade) root.studioModeFacade.activeMode = modelData.id
                            }

                            ColumnLayout {
                                id: modeCardCol
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 2

                                Label {
                                    text: modelData.title
                                    color: parent.parent.selected ? root.colorAccent : root.colorTextPrimary
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.desc
                                    color: root.colorTextSecondary
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 2 — Handedness & Live UI Scale
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    opacity: root.step === 2 ? 1.0 : 0.0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Handedness & UI Scale")
                        color: root.colorTextPrimary
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }

                    Label {
                        text: qsTr("Thumb Sidebar Placement")
                        color: root.colorTextSecondary
                        font.pixelSize: 13
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [
                                { right: false, label: qsTr("Left Edge") },
                                { right: true,  label: qsTr("Right Edge") }
                            ]
                            delegate: Button {
                                readonly property bool active: root.actionsFacade ? (root.actionsFacade.sidebarOnRight === modelData.right) : (!modelData.right)
                                Layout.fillWidth: true
                                implicitHeight: root.minTouch
                                onClicked: if (root.actionsFacade) root.actionsFacade.sidebarOnRight = modelData.right
                                background: Rectangle {
                                    radius: 12
                                    color: parent.active ? root.accentTint : root.colorSurfaceCard
                                    border.width: 1
                                    border.color: parent.active ? root.colorAccent : root.colorHairline
                                }
                                contentItem: Label {
                                    text: modelData.label
                                    color: parent.active ? root.colorAccent : root.colorTextPrimary
                                    font.pixelSize: 13
                                    font.weight: parent.active ? Font.DemiBold : Font.Normal
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    Label {
                        text: qsTr("UI Scale: ") + Math.round(root.uiScale * 100) + "%"
                        color: root.colorTextSecondary
                        font.pixelSize: 13
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { val: 0.75, label: "75%" },
                                { val: 1.00, label: "100%" },
                                { val: 1.25, label: "125%" },
                                { val: 1.50, label: "150%" }
                            ]
                            delegate: Button {
                                readonly property bool active: Math.abs(root.uiScale - modelData.val) < 0.025
                                Layout.fillWidth: true
                                implicitHeight: root.minTouch
                                onClicked: if (root.actionsFacade) root.actionsFacade.setUiScale(modelData.val)
                                background: Rectangle {
                                    radius: 12
                                    color: parent.active ? root.accentTint : root.colorSurfaceCard
                                    border.width: 1
                                    border.color: parent.active ? root.colorAccent : root.colorHairline
                                }
                                contentItem: Label {
                                    text: modelData.label
                                    color: parent.active ? root.colorAccent : root.colorTextPrimary
                                    font.pixelSize: 13
                                    font.weight: parent.active ? Font.DemiBold : Font.Normal
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 3 — Input, Gestures & Optional Cloud Sync Notice
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    opacity: root.step === 3 ? 1.0 : 0.0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Input & Optional Cloud Sync")
                        color: root.colorTextPrimary
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }

                    IosSwitch {
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        text: qsTr("Touch Gestures (2/3-Finger Undo/Redo, 4-Finger Fullscreen)")
                        checked: root.actionsFacade ? root.actionsFacade.touchGesturesEnabled : true
                        onToggled: if (root.actionsFacade) root.actionsFacade.touchGesturesEnabled = checked
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: palmLbl.implicitHeight + 24
                        radius: 12
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline

                        Label {
                            id: palmLbl
                            anchors.fill: parent
                            anchors.margins: 12
                            text: qsTr("Stylus Palm Rejection: Active automatically when a stylus is in proximity. Hold one finger on canvas for the eyedropper loupe.")
                            color: root.colorTextSecondary
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: cloudLbl.implicitHeight + 24
                        radius: 12
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline

                        Label {
                            id: cloudLbl
                            anchors.fill: parent
                            anchors.margins: 12
                            text: qsTr("Cloud Sync (/krita-anima): Disabled by default. Optional sync for projects, brushes, and palettes will activate once configured in Track C.")
                            color: root.colorTextSecondary
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // Bottom navigation row
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    visible: root.step > 0
                    text: qsTr("Back")
                    implicitHeight: root.minTouch
                    implicitWidth: 96
                    onClicked: if (root.wizardFacade) root.wizardFacade.prevStep()
                    background: Rectangle {
                        radius: 14
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: root.step === 0 ? qsTr("Get Started") : (root.step === 3 ? qsTr("Start Drawing") : qsTr("Next"))
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(132, primaryLbl.implicitWidth + 32)
                    onClicked: {
                        if (!root.wizardFacade) return
                        if (root.step === 3) root.wizardFacade.completeWizard()
                        else root.wizardFacade.nextStep()
                    }
                    background: Rectangle {
                        radius: 14
                        color: parent.pressed ? Qt.darker(root.colorAccent, 1.15) : root.colorAccent
                    }
                    contentItem: Label {
                        id: primaryLbl
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
