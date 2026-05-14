/*
 *   SPDX-FileCopyrightText: 2024 KDE Contributors
 *
 *   SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout
    property alias formLayout: root

    property var configDialog
    property var wallpaperConfiguration

    property real   cfg_HueRotation
    property string cfg_Pattern

    readonly property var patterns: [
        { id: "haenau",     label: "Haenau (Original)" },
        { id: "aurora",     label: "Aurora" },
        { id: "mountains",  label: "Mountains" },
        { id: "desert",     label: "Desert" },
        { id: "forest",     label: "Forest" },
        { id: "city",       label: "City" },
        { id: "ocean",      label: "Ocean" },
        { id: "nebula",     label: "Nebula" },
        { id: "geometric",  label: "Geometric" },
        { id: "minimal",    label: "Minimal" },
        { id: "volcanic",   label: "Volcanic" },
    ]

    // Twelve presets covering the full wheel at 30° intervals.
    readonly property var presets: [
        -1.0, -5/6, -2/3, -1/2, -1/3, -1/6,
         0.0,  1/6,  1/3,  1/2,  2/3,  5/6
    ]

    // Exact Rodrigues rotation around the neutral-grey axis (1,1,1)/√3, matching
    // the GPU shader.  Seeded with a representative mid-sky pixel from the SVG
    // (#230086 brightened slightly for swatch readability).
    function swatchColor(v) {
        const INV_SQRT3 = 0.57735026918962576

        // Reference sky pixel (purple-indigo, lightened for swatch clarity)
        let r = 0.25, g = 0.05, b = 0.90

        const angle = v * Math.PI
        const cosA = Math.cos(angle)
        const sinA = Math.sin(angle)

        const dot = INV_SQRT3 * (r + g + b)
        // cross(k, rgb)
        const cx = INV_SQRT3 * b - INV_SQRT3 * g
        const cy = INV_SQRT3 * r - INV_SQRT3 * b
        const cz = INV_SQRT3 * g - INV_SQRT3 * r

        const nr = Math.max(0, Math.min(1, r * cosA + cx * sinA + INV_SQRT3 * dot * (1 - cosA)))
        const ng = Math.max(0, Math.min(1, g * cosA + cy * sinA + INV_SQRT3 * dot * (1 - cosA)))
        const nb = Math.max(0, Math.min(1, b * cosA + cz * sinA + INV_SQRT3 * dot * (1 - cosA)))

        return Qt.rgba(nr, ng, nb, 1.0)
    }

    // True when a preset is "close enough" to the current value to show as selected.
    function isSelected(v) {
        return Math.abs(cfg_HueRotation - v) < 0.01
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: i18nd("plasma_wallpaper_org.kde.haenau", "Pattern:")
        model: root.patterns
        textRole: "label"
        currentIndex: {
            for (let i = 0; i < root.patterns.length; i++) {
                if (root.patterns[i].id === cfg_Pattern) return i
            }
            return 0
        }
        onActivated: cfg_Pattern = root.patterns[currentIndex].id
    }

    ColumnLayout {
        Kirigami.FormData.label: i18nd("plasma_wallpaper_org.kde.haenau", "Color:")
        Kirigami.FormData.buddyFor: swatchRow
        spacing: Kirigami.Units.smallSpacing

        // ── Swatch row ──────────────────────────────────────────────────────
        RowLayout {
            id: swatchRow
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: root.presets
                delegate: QQC2.AbstractButton {
                    id: swatch
                    readonly property real presetValue: modelData
                    readonly property bool active: root.isSelected(presetValue)

                    implicitWidth:  Kirigami.Units.gridUnit * 1.75
                    implicitHeight: Kirigami.Units.gridUnit * 1.75

                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: {
                        const deg = Math.round(presetValue * 180)
                        return deg === 0
                            ? i18nd("plasma_wallpaper_org.kde.haenau", "Original")
                            : i18nd("plasma_wallpaper_org.kde.haenau", "%1°", deg > 0 ? "+" + deg : deg)
                    }

                    onClicked: cfg_HueRotation = presetValue

                    background: Item {
                        // Outer highlight ring (separate so it can overlap the circle edge)
                        Rectangle {
                            anchors.centerIn: parent
                            width:  parent.width  + (swatch.active ? 4 : 0)
                            height: parent.height + (swatch.active ? 4 : 0)
                            radius: width / 2
                            color: "transparent"
                            border.width: swatch.active ? 2 : (swatch.hovered ? 1 : 0)
                            border.color: swatch.active
                                ? Kirigami.Theme.highlightColor
                                : Kirigami.Theme.textColor

                            Behavior on width        { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                            Behavior on height       { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                            Behavior on border.width { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                            Behavior on border.color { ColorAnimation  { duration: Kirigami.Units.shortDuration } }
                        }

                        // Colour circle
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: root.swatchColor(swatch.presetValue)
                        }
                    }
                }
            }
        }

        // ── Fine-tune slider ─────────────────────────────────────────────────
        RowLayout {
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: hueSlider
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                from: -1.0
                to: 1.0
                stepSize: 0.005
                value: cfg_HueRotation
                onMoved: cfg_HueRotation = value
            }

            QQC2.Label {
                readonly property int deg: Math.round(hueSlider.value * 180)
                text: deg > 0 ? "+" + deg + "°" : deg + "°"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 3
            }

            QQC2.Button {
                icon.name: "edit-undo"
                display: QQC2.AbstractButton.IconOnly
                enabled: cfg_HueRotation !== 0.0
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: i18nd("plasma_wallpaper_org.kde.haenau", "Reset to default")
                onClicked: {
                    cfg_HueRotation = 0.0
                    hueSlider.value = 0.0
                }
            }
        }
    }
}
