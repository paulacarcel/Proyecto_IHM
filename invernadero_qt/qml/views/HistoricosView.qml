import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property string histRange: "mensual" // "diaria", "mensual", "anual"
    property int histMonthIdx: 2         // Marzo por defecto
    property int histDay: 15
    property bool showTemp: true
    property bool showSoil: true
    property bool showEvents: true
    property int rightTab: 0             // 0: Campaña, 1: Acciones
    property int selectedHistRow: 0
    property string campAKey: "25-26"
    property string campBKey: "21-22"
    property int histGhId: 2
    property var greenhouses: []
    property var actionLog: []

    signal exportRequested(int ghId, string ghName, string campA, string campB, string range, var events)

    readonly property var campaigns: [
        { key: "25-26", label: "2025/26", tempShift: 0.0, soilShift: 0 },
        { key: "24-25", label: "2024/25", tempShift: -1.4, soilShift: 4 },
        { key: "23-24", label: "2023/24", tempShift: 1.2, soilShift: -6 },
        { key: "22-23", label: "2022/23", tempShift: 0.6, soilShift: -3 },
        { key: "21-22", label: "2021/22", tempShift: -0.9, soilShift: 5 },
        { key: "20-21", label: "2020/21", tempShift: -1.8, soilShift: 7 },
        { key: "19-20", label: "2019/20", tempShift: 0.9, soilShift: -4 },
        { key: "18-19", label: "2018/19", tempShift: -0.4, soilShift: 2 },
        { key: "17-18", label: "2017/18", tempShift: 1.5, soilShift: -8 },
        { key: "16-17", label: "2016/17", tempShift: 0.3, soilShift: -2 },
        { key: "15-16", label: "2015/16", tempShift: -1.1, soilShift: 3 }
    ]

    readonly property var monthNames: ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
    readonly property var monthShort: ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
    readonly property var ghLabels: {
        if (root.greenhouses && root.greenhouses.length >= 3) {
            var order = [2, 1, 3]
            var list = []
            for (var o = 0; o < order.length; o++) {
                for (var i = 0; i < root.greenhouses.length; i++) {
                    var g = root.greenhouses[i]
                    if (g.id === order[o]) {
                        var lbl = "Inv. " + g.id + " · " + g.crop
                        list.push({ id: g.id, shortName: lbl, comboLabel: lbl })
                    }
                }
            }
            if (list.length > 0) return list
        }
        return [
            { id: 2, shortName: "Inv. 2 · Lechuga", comboLabel: "Inv. 2 · Lechuga" },
            { id: 1, shortName: "Inv. 1 · Tomate", comboLabel: "Inv. 1 · Tomate" },
            { id: 3, shortName: "Inv. 3 · Pimiento", comboLabel: "Inv. 3 · Pimiento" }
        ]
    }

    readonly property string ghTitleText: {
        for (var i = 0; i < ghLabels.length; i++) {
            if (ghLabels[i].id === histGhId) return ghLabels[i].shortName
        }
        return "Invernadero 2 (Lechuga)"
    }

    readonly property var dataset: buildDataset(campAKey, campBKey, histGhId, histRange, histMonthIdx, histDay)

    function findCamp(k) {
        for (var i = 0; i < campaigns.length; i++) {
            if (campaigns[i].key === k) return campaigns[i]
        }
        return campaigns[0]
    }

    function stepPeriod(delta) {
        if (histRange === "mensual") {
            histMonthIdx = (histMonthIdx + delta + 12) % 12
        } else if (histRange === "diaria") {
            var nd = histDay + delta
            if (nd < 1) { histMonthIdx = (histMonthIdx + 11) % 12; nd = 28 }
            else if (nd > 28) { histMonthIdx = (histMonthIdx + 1) % 12; nd = 1 }
            histDay = nd
        }
        selectedHistRow = 0
    }

    function buildDataset(cAKey, cBKey, ghId, range, mIdx, day) {
        var cA = findCamp(cAKey)
        var cB = findCamp(cBKey)
        var ghOff = ghId === 1 ? 1.5 : (ghId === 2 ? -2.0 : 2.5)
        var ghSoilOff = ghId === 1 ? 3 : (ghId === 2 ? 6 : -7)
        var clampT = function(v) { return Math.max(-3, Math.min(34, Math.round(v * 10) / 10)) }
        var clampS = function(v) { return Math.max(22, Math.min(86, Math.round(v))) }

        var curT = [], oldT = [], curS = [], oldS = [], xLbls = [], evts = []
        var periodLbl = ""

        if (range === "anual") {
            var baseT = [11, 13, 17, 20, 23, 27, 30, 29, 25, 20, 15, 12]
            var baseS = [66, 63, 58, 54, 49, 44, 39, 41, 48, 56, 62, 65]
            for (var i = 0; i < 12; i++) {
                var wAT = Math.sin(i * 0.9 + ghId) * 1.1
                var wBT = Math.cos(i * 0.8 + ghId) * 1.6
                var wAS = Math.cos(i * 0.7 + ghId) * 3
                var wBS = Math.sin(i * 0.8 + ghId) * 4
                curT.push(clampT(baseT[i] + ghOff + cA.tempShift + wAT))
                oldT.push(clampT(baseT[i] + ghOff + cB.tempShift + wBT))
                curS.push(clampS(baseS[i] + ghSoilOff + cA.soilShift + wAS))
                oldS.push(clampS(baseS[i] + ghSoilOff + cB.soilShift + wBS))
                xLbls.push({ idx: i, text: monthShort[i] })
            }
            periodLbl = "Año completo (10 campañas)"
            evts = [
                { fecha: "12/01", idx: 0, evento: ghId === 2 ? "Helada nocturna" : "Frío intenso", valor: curT[0] + " °C" },
                { fecha: "03/03", idx: 2, evento: "Bomba averiada", valor: curS[2] + " %" },
                { fecha: "20/07", idx: 6, evento: "Pico radiación", valor: curT[6] + " °C" },
                { fecha: "08/10", idx: 9, evento: "Sensor sin datos", valor: "—" }
            ]
        } else if (range === "diaria") {
            for (var h = 0; h < 24; h++) {
                var curve = Math.sin(((h - 7) / 24.0) * Math.PI * 2) * 5.8
                curT.push(clampT(18.5 + curve + ghOff + cA.tempShift))
                oldT.push(clampT(17.8 + curve + ghOff + cB.tempShift))
                curS.push(clampS(58 - Math.sin(((h - 6) / 24.0) * Math.PI) * 9 + ghSoilOff + cA.soilShift))
                oldS.push(clampS(56 - Math.sin(((h - 6) / 24.0) * Math.PI) * 7 + ghSoilOff + cB.soilShift))
            }
            xLbls = [
                { idx: 0, text: "00h" }, { idx: 6, text: "06h" },
                { idx: 12, text: "12h" }, { idx: 18, text: "18h" }, { idx: 23, text: "23h" }
            ]
            periodLbl = day + " " + monthShort[mIdx]
            evts = [
                { fecha: "04:12", idx: 4, evento: ghId === 2 ? "Alarma helada" : "Mínima nocturna", valor: curT[4] + " °C" },
                { fecha: "13:30", idx: 13, evento: "Despliegue malla", valor: curT[13] + " °C" },
                { fecha: "18:10", idx: 18, evento: "Riego programado", valor: curS[18] + " %" }
            ]
        } else {
            var baseMonthT = 14 + Math.sin((mIdx / 12.0) * Math.PI * 2 - 1.2) * 8
            var baseMonthS = 58 - Math.sin((mIdx / 12.0) * Math.PI * 2 - 1.2) * 10
            for (var d = 0; d < 30; d++) {
                var waveT = Math.sin(d * 0.45 + ghId) * 2.2
                var waveS = Math.cos(d * 0.38 + ghId) * 5
                curT.push(clampT(baseMonthT + ghOff + cA.tempShift + waveT))
                oldT.push(clampT(baseMonthT + ghOff + cB.tempShift + waveT * 0.8 - 0.7))
                curS.push(clampS(baseMonthS + ghSoilOff + cA.soilShift + waveS))
                oldS.push(clampS(baseMonthS + ghSoilOff + cB.soilShift + waveS * 0.7))
            }
            xLbls = [
                { idx: 0, text: "1" }, { idx: 4, text: "5" }, { idx: 9, text: "10" },
                { idx: 14, text: "15" }, { idx: 19, text: "20" }, { idx: 24, text: "25" }, { idx: 29, text: "30" }
            ]
            periodLbl = monthNames[mIdx]
            var mNum = (mIdx + 1) < 10 ? ("0" + (mIdx + 1)) : String(mIdx + 1)
            evts = [
                { fecha: "04/" + mNum, idx: 4, evento: "Alerta térmica", valor: curT[4] + " °C" },
                { fecha: "12/" + mNum, idx: 11, evento: "Bomba revisada", valor: curS[11] + " %" },
                { fecha: "20/" + mNum, idx: 18, evento: "Bajada de humedad", valor: curS[18] + " %" },
                { fecha: "27/" + mNum, idx: 26, evento: "Ajuste de consigna", valor: curT[26] + " °C" }
            ]
        }

        return {
            campALabel: cA.label,
            campBLabel: cB.label,
            periodLabel: periodLbl,
            curTemp: curT,
            oldTemp: oldT,
            curSoil: curS,
            oldSoil: oldS,
            xLabels: xLbls,
            events: evts
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 10

        // Sub-barra compacta con desplegables blancos estilizados (40px altura)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                radius: 999
                color: theme.pineSoft
                implicitHeight: 28
                implicitWidth: hTagTxt.implicitWidth + 24
                Text {
                    id: hTagTxt
                    anchors.centerIn: parent
                    text: "HISTÓRICO"
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.pine
                }
            }

            StyledComboBox {
                implicitWidth: 118
                implicitHeight: 40
                font.pixelSize: 13
                model: root.campaigns
                textRole: "label"
                currentIndex: 0
                onActivated: {
                    root.campAKey = root.campaigns[currentIndex].key
                    root.selectedHistRow = 0
                }
            }

            Text {
                text: "vs"
                font.pixelSize: 13
                font.bold: true
                color: theme.textMuted
            }

            StyledComboBox {
                implicitWidth: 118
                implicitHeight: 40
                font.pixelSize: 13
                model: root.campaigns
                textRole: "label"
                currentIndex: 4 // 2021/22 para mostrar contraste claro de serie
                onActivated: {
                    root.campBKey = root.campaigns[currentIndex].key
                    root.selectedHistRow = 0
                }
            }

            StyledComboBox {
                implicitWidth: 184
                implicitHeight: 40
                font.pixelSize: 13
                model: root.ghLabels
                textRole: "comboLabel"
                currentIndex: 0
                onActivated: {
                    root.histGhId = root.ghLabels[currentIndex].id
                    root.selectedHistRow = 0
                }
            }

            Item { Layout.fillWidth: true }
        }

        // Split 61% / 39% exacto a .hist-grid
        RowLayout {
            id: histSplit
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // Tarjeta izquierda (61%): Gráfica comparativa
            Rectangle {
                Layout.preferredWidth: Math.round((histSplit.width - histSplit.spacing) * 0.61)
                Layout.fillHeight: true
                radius: 16
                color: theme.cardBg
                border.color: theme.borderCard
                border.width: 1
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    spacing: 8

                    // Fila superior: Inv. X (Cultivo) + < Marzo > | Diaria Mensual Anual
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: root.ghTitleText
                            font.family: theme.fontSerif
                            font.pixelSize: 16
                            font.bold: true
                            color: theme.textPrimary
                        }

                        // Stepper periodo < Marzo >
                        Rectangle {
                            visible: root.histRange !== "anual"
                            implicitHeight: 34
                            implicitWidth: perNavRow.implicitWidth + 8
                            radius: 8
                            color: theme.cardSoft
                            border.color: theme.borderCard
                            Row {
                                id: perNavRow
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    width: 28; height: 30
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: "‹"
                                    font.pixelSize: 16; font.bold: true; color: theme.textPrimary
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stepPeriod(-1) }
                                }
                                Text {
                                    width: 68; height: 30
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: root.dataset.periodLabel
                                    font.pixelSize: 12; font.bold: true; color: theme.textPrimary
                                }
                                Text {
                                    width: 28; height: 30
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: "›"
                                    font.pixelSize: 16; font.bold: true; color: theme.textPrimary
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stepPeriod(1) }
                                }
                            }
                        }

                        Text {
                            visible: root.histRange === "anual"
                            text: root.dataset.periodLabel
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textMuted
                        }

                        Item { Layout.fillWidth: true }

                        // Segmentado Diaria | Mensual | Anual
                        Rectangle {
                            radius: 10
                            color: theme.segGroupBg
                            implicitHeight: 40
                            implicitWidth: hSegRow.implicitWidth + 8
                            Row {
                                id: hSegRow
                                anchors.centerIn: parent
                                spacing: 3
                                Repeater {
                                    model: [
                                        { key: "diaria", label: "Diaria" },
                                        { key: "mensual", label: "Mensual" },
                                        { key: "anual", label: "Anual" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool isSel: root.histRange === modelData.key
                                        implicitHeight: 34
                                        implicitWidth: hSegTxt.implicitWidth + 16
                                        radius: 8
                                        color: isSel ? theme.cardBg : "transparent"
                                        Text {
                                            id: hSegTxt
                                            anchors.centerIn: parent
                                            text: modelData.label
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: isSel ? theme.textPrimary : "#6B665C"
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                root.histRange = modelData.key
                                                root.selectedHistRow = 0
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Fila centrada plana con checkboxes SVG idénticos a var-chip-row
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 14

                        MouseArea {
                            width: c1.implicitWidth + 12; height: 28; cursorShape: Qt.PointingHandCursor
                            onClicked: root.showTemp = !root.showTemp
                            Row {
                                id: c1; anchors.centerIn: parent; spacing: 6
                                SvgIcon { anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; iconName: root.showTemp ? "boxOn" : "boxOff" }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Temp (°C)"; font.pixelSize: 12; font.bold: root.showTemp; color: root.showTemp ? theme.pine : theme.textMuted }
                            }
                        }

                        MouseArea {
                            width: c2.implicitWidth + 12; height: 28; cursorShape: Qt.PointingHandCursor
                            onClicked: root.showSoil = !root.showSoil
                            Row {
                                id: c2; anchors.centerIn: parent; spacing: 6
                                SvgIcon { anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; iconName: root.showSoil ? "boxOn" : "boxOff" }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Suelo (%)"; font.pixelSize: 12; font.bold: root.showSoil; color: root.showSoil ? theme.pine : theme.textMuted }
                            }
                        }

                        MouseArea {
                            width: c3.implicitWidth + 12; height: 28; cursorShape: Qt.PointingHandCursor
                            onClicked: root.showEvents = !root.showEvents
                            Row {
                                id: c3; anchors.centerIn: parent; spacing: 6
                                SvgIcon { anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; iconName: root.showEvents ? "boxOn" : "boxOff" }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Averías"; font.pixelSize: 12; font.bold: root.showEvents; color: root.showEvents ? theme.pine : theme.textMuted }
                            }
                        }
                    }

                    ChartCanvas {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        chartMode: "history"
                        showTemp: root.showTemp
                        showSoil: root.showSoil
                        showEvents: root.showEvents
                        curTemp: root.dataset.curTemp
                        oldTemp: root.dataset.oldTemp
                        curSoil: root.dataset.curSoil
                        oldSoil: root.dataset.oldSoil
                        xLabels: root.dataset.xLabels
                        events: root.dataset.events
                        selectedEventIdx: root.selectedHistRow
                        onEventPointClicked: function(idx) { root.selectedHistRow = idx }
                    }

                    // Leyenda de líneas con colores exactos del HTML
                    Flow {
                        Layout.fillWidth: true
                        spacing: 14
                        Text { visible: root.showTemp; text: "<span style='color:#2D523A;'>━━</span> Temp " + root.dataset.campALabel; textFormat: Text.RichText; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                        Text { visible: root.showTemp; text: "<span style='color:#9A9488;'>┅┅</span> Temp " + root.dataset.campBLabel; textFormat: Text.RichText; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                        Text { visible: root.showSoil; text: "<span style='color:#2C6D8E;'>━━</span> Suelo " + root.dataset.campALabel; textFormat: Text.RichText; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                        Text { visible: root.showSoil; text: "<span style='color:#8BB5CA;'>┅┅</span> Suelo " + root.dataset.campBLabel; textFormat: Text.RichText; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                        Text { visible: root.showEvents; text: "<span style='color:#B83328;'>▼</span> Evento"; textFormat: Text.RichText; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                    }
                }
            }

            // Tarjeta derecha (39%): Registro (Campaña | Acciones) + tabla + Exportar CSV
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                color: theme.cardBg
                border.color: theme.borderCard
                border.width: 1
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Registro"
                            font.family: theme.fontSerif
                            font.pixelSize: 16
                            font.bold: true
                            color: theme.textPrimary
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 10
                            color: theme.segGroupBg
                            implicitHeight: 40
                            implicitWidth: rTabRow.implicitWidth + 8
                            Row {
                                id: rTabRow
                                anchors.centerIn: parent
                                spacing: 3
                                Repeater {
                                    model: ["Campaña", "Acciones (" + root.actionLog.length + ")"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        required property int index
                                        readonly property bool isSel: root.rightTab === index
                                        implicitHeight: 34
                                        implicitWidth: rTabLbl.implicitWidth + 18
                                        radius: 8
                                        color: isSel ? theme.cardBg : "transparent"
                                        Text {
                                            id: rTabLbl
                                            anchors.centerIn: parent
                                            text: modelData
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: isSel ? theme.textPrimary : "#6B665C"
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.rightTab = index
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Tabla Campaña (Fecha | Evento | Valor)
                    ColumnLayout {
                        visible: root.rightTab === 0
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        Rectangle {
                            Layout.fillWidth: true
                            height: 36
                            color: theme.cardSoft
                            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: theme.borderCard }
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                Text { Layout.preferredWidth: 56; text: "Fecha"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                                Text { Layout.fillWidth: true; text: "Evento"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                                Text { Layout.preferredWidth: 58; horizontalAlignment: Text.AlignRight; text: "Valor"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            model: root.dataset.events
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool isSel: root.selectedHistRow === index
                                width: ListView.view.width
                                height: 42
                                color: isSel ? theme.pineSoft : "transparent"
                                Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: "#EFECE4" }
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                    Text { Layout.preferredWidth: 56; text: modelData.fecha; font.pixelSize: 13; font.bold: isSel; color: theme.textPrimary }
                                    Text { Layout.fillWidth: true; text: modelData.evento; font.pixelSize: 13; font.bold: isSel; color: theme.textPrimary; elide: Text.ElideRight }
                                    Text { Layout.preferredWidth: 58; horizontalAlignment: Text.AlignRight; text: modelData.valor; font.pixelSize: 13; font.bold: true; color: theme.textPrimary }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.selectedHistRow = index
                                }
                            }
                        }
                    }

                    // Tabla Acciones (Hora | Inv. | Acción)
                    ColumnLayout {
                        visible: root.rightTab === 1
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        Rectangle {
                            Layout.fillWidth: true
                            height: 36
                            color: theme.cardSoft
                            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: theme.borderCard }
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                Text { Layout.preferredWidth: 48; text: "Hora"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                                Text { Layout.preferredWidth: 50; text: "Inv."; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                                Text { Layout.fillWidth: true; text: "Acción"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            model: root.actionLog
                            delegate: Rectangle {
                                required property var modelData
                                width: ListView.view.width
                                height: 48
                                color: "transparent"
                                Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: "#EFECE4" }
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                    Text { Layout.preferredWidth: 48; text: modelData.time; font.pixelSize: 12; font.bold: true; color: theme.textPrimary }
                                    Text { Layout.preferredWidth: 50; text: modelData.gh; font.pixelSize: 12; color: theme.textPrimary }
                                    Column {
                                        Layout.fillWidth: true
                                        Text { width: parent.width; elide: Text.ElideRight; text: modelData.title; font.pixelSize: 12; font.bold: true; color: theme.textPrimary }
                                        Text { width: parent.width; elide: Text.ElideRight; text: modelData.detail; font.pixelSize: 11; color: theme.textMuted }
                                    }
                                }
                            }
                        }
                    }

                    // Botón Exportar CSV
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: 11
                        color: theme.secondaryBg
                        border.color: theme.borderStrong
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "Exportar CSV"
                            font.pixelSize: 14
                            font.bold: true
                            color: theme.textPrimary
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.exportRequested(
                                root.histGhId,
                                root.ghTitleText,
                                root.dataset.campALabel,
                                root.dataset.campBLabel,
                                root.histRange,
                                root.dataset.events
                            )
                        }
                    }
                }
            }
        }
    }
}
