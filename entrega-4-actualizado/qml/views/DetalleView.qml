import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var greenhouses: []
    property int selectedGhId: 3
    property int detailTab: 0 // 0: Sensores, 1: Actuadores

    signal backClicked()
    signal selectGreenhouse(int ghId)
    signal tabChanged(int tabIdx)
    signal actuatorTileClicked(string actKey)

    readonly property var selectedGh: {
        for (var i = 0; i < greenhouses.length; i++) {
            if (greenhouses[i].id === selectedGhId) return greenhouses[i]
        }
        return greenhouses.length > 0 ? greenhouses[0] : null
    }

    function actuatorStateText(a) {
        if (!a) return ""
        if (a.key === "ventana") return a.level === 0 ? "Cerrada (0%)" : (a.level === 50 ? "Media (50%)" : "Abierta (100%)")
        if (a.key === "malla") return a.level === 0 ? "Recogida (0%)" : (a.level === 50 ? "Parcial (50%)" : "Desplegada (100%)")
        return a.on ? a.labelOn : a.labelOff
    }

    onSelectedGhChanged: sparkCanvas.requestPaint()
    onDetailTabChanged: if (detailTab === 0) sparkCanvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 10

        // Sub-barra exacta: <- Volver + Inv. 1/2/3 + Sensores | Actuadores
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                implicitHeight: 48
                implicitWidth: 106
                radius: 11
                color: theme.secondaryBg
                border.color: theme.borderStrong
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: "← Volver"
                    font.pixelSize: 14
                    font.bold: true
                    color: theme.textPrimary
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backClicked()
                }
            }

            Row {
                spacing: 6
                Repeater {
                    model: root.greenhouses
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSel: modelData.id === root.selectedGhId
                        implicitHeight: 44
                        implicitWidth: ghTabLbl.implicitWidth + 28
                        radius: 22
                        color: isSel ? theme.pine : theme.cardBg
                        border.color: isSel ? theme.pine : theme.borderCard
                        border.width: 1

                        Text {
                            id: ghTabLbl
                            anchors.centerIn: parent
                            text: "Inv. " + modelData.id + " · " + modelData.crop
                            font.pixelSize: 13
                            font.bold: true
                            color: isSel ? "#FFFFFF" : theme.textMedium
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectGreenhouse(modelData.id)
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Segmentado Sensores | Actuadores
            Rectangle {
                radius: 11
                color: theme.segGroupBg
                implicitHeight: 52
                implicitWidth: segRow.implicitWidth + 8

                Row {
                    id: segRow
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: ["Sensores", "Actuadores"]
                        delegate: Rectangle {
                            required property string modelData
                            required property int index
                            readonly property bool isSel: root.detailTab === index
                            implicitHeight: 44
                            implicitWidth: segLbl.implicitWidth + 30
                            radius: 8
                            color: isSel ? theme.cardBg : "transparent"

                            Text {
                                id: segLbl
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 14
                                font.bold: true
                                color: isSel ? theme.textPrimary : "#6B665C"
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.tabChanged(index)
                            }
                        }
                    }
                }
            }
        }

        // TAB 0: SENSORES (Grid 2x2 con fondos pastel suaves)
        GridLayout {
            visible: root.detailTab === 0 && root.selectedGh !== null
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 2
            rows: 2
            columnSpacing: 14
            rowSpacing: 14

            // Tarjeta 1: Temperatura interior (tint-temp)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                border.color: theme.borderCard
                border.width: 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#FCFBF8" }
                    GradientStop { position: 1.0; color: "#FAF2EB" }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    anchors.topMargin: 18
                    anchors.bottomMargin: 18
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "TEMPERATURA INTERIOR"
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textMuted
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: root.selectedGh ? ("Óptimo " + root.selectedGh.tempMin + "–" + root.selectedGh.tempMax + " °C") : ""
                            font.pixelSize: 12
                            color: theme.textMuted
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: root.selectedGh
                                  ? (root.selectedGh.sensorLost ? "--,- °C" : (root.selectedGh.temp.toFixed(1).replace(".", ",") + " °C"))
                                  : ""
                            font.pixelSize: 34
                            font.bold: true
                            color: root.selectedGh && root.selectedGh.sensorLost ? theme.textMuted : (root.selectedGh && root.selectedGh.status === "crit" ? theme.critText : theme.textPrimary)
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: root.selectedGh && root.selectedGh.sensorLost ? "Sin comunicación" : "Últimas 6 h"
                            font.pixelSize: 12
                            font.bold: true
                            color: root.selectedGh && root.selectedGh.sensorLost ? theme.warnText : theme.textMuted
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 56
                        radius: 9
                        color: root.selectedGh && root.selectedGh.sensorLost ? theme.cardSoft : "#FCFBF8"
                        border.color: root.selectedGh && root.selectedGh.sensorLost ? theme.warnBorder : "#E5E0D5"
                        border.width: 1

                        Row {
                            visible: root.selectedGh && root.selectedGh.sensorLost
                            anchors.centerIn: parent
                            spacing: 6
                            SvgIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 15; height: 15
                                iconName: "warn"
                                color: "#8A560F"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Sensor sin datos · Último valor descartado"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#8A560F"
                            }
                        }

                        Canvas {
                            id: sparkCanvas
                            visible: root.selectedGh && !root.selectedGh.sensorLost
                            anchors.fill: parent
                            anchors.margins: 6
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.reset()
                                if (!root.selectedGh || root.selectedGh.sensorLost || !root.selectedGh.spark || root.selectedGh.spark.length < 2) return
                                var pts = root.selectedGh.spark
                                var mn = pts[0], mx = pts[0]
                                for (var i = 1; i < pts.length; i++) {
                                    if (pts[i] < mn) mn = pts[i]
                                    if (pts[i] > mx) mx = pts[i]
                                }
                                mn -= 1; mx += 1
                                ctx.strokeStyle = root.selectedGh.status === "crit" ? "#B83328" : "#2D523A"
                                ctx.lineWidth = 2.6
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                for (var j = 0; j < pts.length; j++) {
                                    var px = 8 + (j / (pts.length - 1)) * (width - 16)
                                    var py = height - 6 - ((pts[j] - mn) / Math.max(1, mx - mn)) * (height - 12)
                                    if (j === 0) ctx.moveTo(px, py)
                                    else ctx.lineTo(px, py)
                                }
                                ctx.stroke()
                            }
                        }
                    }
                }
            }

            // Tarjeta 2: Humedad del suelo (tint-soil)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                border.color: theme.borderCard
                border.width: 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#FCFBF8" }
                    GradientStop { position: 1.0; color: "#EDF5F9" }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    anchors.topMargin: 18
                    anchors.bottomMargin: 18
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "HUMEDAD DEL SUELO"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                        Item { Layout.fillWidth: true }
                        Text { text: root.selectedGh ? ("Óptimo " + root.selectedGh.soilMin + "–" + root.selectedGh.soilMax + " %") : ""; font.pixelSize: 12; color: theme.textMuted }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Row {
                            spacing: 4
                            Text {
                                text: root.selectedGh ? String(root.selectedGh.soil) : ""
                                font.pixelSize: 38
                                font.bold: true
                                color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnText : theme.textPrimary
                            }
                            Text {
                                anchors.baseline: parent.children[0].baseline
                                text: "%"
                                font.pixelSize: 16
                                font.bold: true
                                color: theme.textMuted
                            }
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 999
                            color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnBg : theme.badgeOkBg
                            implicitHeight: 26
                            implicitWidth: sBadgeLbl.implicitWidth + 20
                            Text {
                                id: sBadgeLbl
                                anchors.centerIn: parent
                                text: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? "Suelo seco" : "Humedad óptima"
                                font.pixelSize: 12
                                font.bold: true
                                color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnText : theme.badgeOkText
                            }
                        }
                    }

                    PrecisionRangeBar {
                        Layout.fillWidth: true
                        rulerHeight: 14
                        value: root.selectedGh ? root.selectedGh.soil : 60
                        minOpt: root.selectedGh ? root.selectedGh.soilMin : 40
                        maxOpt: root.selectedGh ? root.selectedGh.soilMax : 75
                        scaleMin: 0
                        scaleMax: 100
                        status: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? "warn" : "ok"
                        scaleLabels: root.selectedGh ? ["0%", root.selectedGh.soilMin + "%", root.selectedGh.soilMax + "%", "100%"] : ["0%", "40%", "75%", "100%"]
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // Tarjeta 3: Humedad ambiental interior (tint-hum)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                border.color: theme.borderCard
                border.width: 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#FCFBF8" }
                    GradientStop { position: 1.0; color: "#EFF5F7" }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    anchors.topMargin: 18
                    anchors.bottomMargin: 18
                    spacing: 8

                    Text { text: "HUMEDAD AMBIENTAL INTERIOR"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                    Item { Layout.fillHeight: true }
                    Row {
                        spacing: 4
                        Text { text: root.selectedGh ? String(root.selectedGh.airHum) : ""; font.pixelSize: 38; font.bold: true; color: theme.textPrimary }
                        Text { anchors.baseline: parent.children[0].baseline; text: "% HR"; font.pixelSize: 16; font.bold: true; color: theme.textMuted }
                    }
                    Item { Layout.fillHeight: true }
                    Text { text: "Exterior de referencia: 70 % HR"; font.pixelSize: 13; color: theme.textMuted }
                }
            }

            // Tarjeta 4: Radiación solar (tint-rad)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                border.color: theme.borderCard
                border.width: 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#FCFBF8" }
                    GradientStop { position: 1.0; color: "#FAF4E6" }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    anchors.topMargin: 18
                    anchors.bottomMargin: 18
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "RADIACIÓN SOLAR"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 999
                            color: theme.warnBg
                            implicitHeight: 24
                            implicitWidth: radPhLbl.implicitWidth + 18
                            Text {
                                id: radPhLbl
                                anchors.centerIn: parent
                                text: root.selectedGh ? root.selectedGh.radPhase : "Subida"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#8C5E12"
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Row {
                        spacing: 4
                        Text { text: root.selectedGh ? String(root.selectedGh.rad) : ""; font.pixelSize: 38; font.bold: true; color: theme.textPrimary }
                        Text { anchors.baseline: parent.children[0].baseline; text: "W/m²"; font.pixelSize: 16; font.bold: true; color: theme.textMuted }
                    }
                    Item { Layout.fillHeight: true }
                    Text { text: "Fases solares: Subida · Pico · Bajada"; font.pixelSize: 13; color: theme.textMuted }
                }
            }
        }

        // TAB 1: ACTUADORES (Grid 3x2 limpio exacto a 02_detalle_actuadores.png)
        GridLayout {
            visible: root.detailTab === 1 && root.selectedGh !== null
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            columnSpacing: 14
            rowSpacing: 14

            Repeater {
                model: root.selectedGh ? root.selectedGh.actuators : []
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isMan: modelData.mode === "Manual"
                    readonly property bool isOn: modelData.on

                    Layout.fillWidth: true
                    Layout.preferredHeight: 162
                    radius: 16
                    color: isMan ? theme.manualTileBg : (isOn ? "#F7FAF7" : theme.cardBg)
                    border.color: isMan ? theme.manualTileBorder : (isOn ? "#9BBFA3" : theme.borderCard)
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 10

                        // Fila superior: caja icono 40x40 + pill Auto/Manual
                        RowLayout {
                            Layout.fillWidth: true
                            Rectangle {
                                width: 40
                                height: 40
                                radius: 10
                                color: theme.cardSoft
                                SvgIcon {
                                    anchors.centerIn: parent
                                    width: 20
                                    height: 20
                                    iconName: modelData.icon
                                    color: theme.textPrimary
                                }
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                radius: 999
                                color: isMan ? theme.manualBg : theme.badgeOkBg
                                implicitHeight: 24
                                implicitWidth: modeRow.implicitWidth + 18
                                Row {
                                    id: modeRow
                                    anchors.centerIn: parent
                                    spacing: 5
                                    SvgIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 12
                                        height: 12
                                        iconName: isMan ? "hand" : "auto"
                                        color: isMan ? theme.manualText : theme.badgeOkText
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.mode
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: isMan ? theme.manualText : theme.badgeOkText
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Column {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: modelData.name
                                font.pixelSize: 16
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Row {
                                spacing: 5
                                SvgIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 14
                                    height: 14
                                    iconName: "check"
                                    color: isOn ? theme.badgeOkText : theme.textMuted
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: root.actuatorStateText(modelData)
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: isOn ? theme.badgeOkText : theme.textMuted
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Text {
                            text: "Tocar para controlar ›"
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textMuted
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.actuatorTileClicked(modelData.key)
                    }
                }
            }
        }
    }
}
