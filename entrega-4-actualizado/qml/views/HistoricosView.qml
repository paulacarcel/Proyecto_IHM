import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property string histRange: "mensual" // "diaria", "mensual", "anual"
    property int histMonthIdx: 2         // Marzo por defecto
    property int histDay: 15
    property bool showTemp: true
    property bool showSoil: false
    property bool showEvents: true
    property int selectedHistRow: 0
    property string campAKey: "25-26"
    property string campBKey: "24-25"
    property int histGhId: 2

    signal exportRequested()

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
            if (nd < 1) {
                histMonthIdx = (histMonthIdx + 11) % 12
                nd = 28
            } else if (nd > 28) {
                histMonthIdx = (histMonthIdx + 1) % 12
                nd = 1
            }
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
            periodLbl = "Vista anual (12 meses)"
            evts = [
                { fecha: "12/01", idx: 0, evento: ghId === 2 ? "Helada nocturna" : "Frío intenso", valor: curT[0] + " °C" },
                { fecha: "03/03", idx: 2, evento: "Bomba averiada", valor: curS[2] + "% suelo" },
                { fecha: "20/07", idx: 6, evento: "Pico radiación", valor: curT[6] + " °C" },
                { fecha: "08/10", idx: 9, evento: "Sensor sin datos", valor: "--" }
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
                { idx: 0, text: "00h" },
                { idx: 6, text: "06h" },
                { idx: 12, text: "12h" },
                { idx: 18, text: "18h" },
                { idx: 23, text: "23h" }
            ]
            periodLbl = day + " de " + monthNames[mIdx]
            evts = [
                { fecha: "04:12", idx: 4, evento: ghId === 2 ? "Alarma helada" : "Mínima nocturna", valor: curT[4] + " °C" },
                { fecha: "13:30", idx: 13, evento: "Despliegue malla", valor: curT[13] + " °C" },
                { fecha: "18:10", idx: 18, evento: "Riego programado", valor: curS[18] + "% suelo" }
            ]
        } else {
            // Vista mensual (días 1..28)
            var baseMonthT = 14 + Math.sin((mIdx / 12.0) * Math.PI * 2 - 1.2) * 8
            var baseMonthS = 58 - Math.sin((mIdx / 12.0) * Math.PI * 2 - 1.2) * 10
            for (var d = 0; d < 28; d++) {
                var waveT = Math.sin(d * 0.45 + ghId) * 2.2
                var waveS = Math.cos(d * 0.38 + ghId) * 5
                curT.push(clampT(baseMonthT + ghOff + cA.tempShift + waveT))
                oldT.push(clampT(baseMonthT + ghOff + cB.tempShift + waveT * 0.8 - 0.7))
                curS.push(clampS(baseMonthS + ghSoilOff + cA.soilShift + waveS))
                oldS.push(clampS(baseMonthS + ghSoilOff + cB.soilShift + waveS * 0.7))
            }
            xLbls = [
                { idx: 0, text: "1" },
                { idx: 6, text: "7" },
                { idx: 13, text: "14" },
                { idx: 20, text: "21" },
                { idx: 27, text: "28" }
            ]
            periodLbl = monthNames[mIdx]
            var dStr = monthShort[mIdx]
            evts = [
                { fecha: "04/" + dStr, idx: 3, evento: ghId === 2 ? "Helada madrugada" : "Descenso térmico", valor: curT[3] + " °C" },
                { fecha: "12/" + dStr, idx: 11, evento: "Bomba averiada", valor: curS[11] + "% suelo" },
                { fecha: "21/" + dStr, idx: 20, evento: "Corte de agua", valor: curS[20] + "% suelo" },
                { fecha: "26/" + dStr, idx: 25, evento: "Sensor sin datos", valor: "--" }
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
        anchors.margins: 16
        spacing: 10

        // Sub-barra compacta (desplegables de 40 px exactamente proporcionados)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                radius: 999
                color: theme.pineSoft
                implicitHeight: 28
                implicitWidth: hBadge.implicitWidth + 24
                Text {
                    id: hBadge
                    anchors.centerIn: parent
                    text: "HISTÓRICO"
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.pine
                }
            }

            ComboBox {
                id: campACombo
                implicitWidth: 112
                implicitHeight: 40
                model: root.campaigns
                textRole: "label"
                currentIndex: 0
                font.pixelSize: 14
                font.bold: true
                onActivated: {
                    root.campAKey = root.campaigns[currentIndex].key
                    root.selectedHistRow = 0
                }
            }

            Text {
                text: "vs"
                font.pixelSize: 13
                font.bold: true
                color: theme.textSecondary
            }

            ComboBox {
                id: campBCombo
                implicitWidth: 112
                implicitHeight: 40
                model: root.campaigns
                textRole: "label"
                currentIndex: 1
                font.pixelSize: 14
                font.bold: true
                onActivated: {
                    root.campBKey = root.campaigns[currentIndex].key
                    root.selectedHistRow = 0
                }
            }

            ComboBox {
                id: ghHistCombo
                implicitWidth: 224
                implicitHeight: 40
                model: [
                    { id: 2, label: "Invernadero 2 · Lechuga" },
                    { id: 1, label: "Invernadero 1 · Tomate" },
                    { id: 3, label: "Invernadero 3 · Pimiento" }
                ]
                textRole: "label"
                currentIndex: 0
                font.pixelSize: 14
                font.bold: true
                onActivated: {
                    var ids = [2, 1, 3]
                    root.histGhId = ids[currentIndex]
                    root.selectedHistRow = 0
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "10 años vista · Datos no tiempo real"
                font.pixelSize: 12
                color: theme.textSecondary
            }
        }

        // Cuerpo principal: Gráfica comparativa izquierda + Tabla derecha
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Caja de gráfica
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8

                    // Fila 1: Granularidad Diaria / Mensual / Anual + Navegación de periodo
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            radius: 9
                            color: theme.bgCardSoft
                            border.color: theme.borderDefault
                            implicitHeight: 36
                            implicitWidth: rangeRow.implicitWidth + 8
                            Row {
                                id: rangeRow
                                anchors.centerIn: parent
                                spacing: 4
                                Repeater {
                                    model: [
                                        { key: "diaria", label: "Diaria" },
                                        { key: "mensual", label: "Mensual" },
                                        { key: "anual", label: "Anual" }
                                    ]
                                    delegate: Button {
                                        required property var modelData
                                        readonly property bool isSel: root.histRange === modelData.key
                                        implicitHeight: 28
                                        implicitWidth: 72
                                        background: Rectangle {
                                            radius: 6
                                            color: isSel ? theme.pine : "transparent"
                                        }
                                        contentItem: Text {
                                            text: modelData.label
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: isSel ? "#FFFFFF" : theme.textSecondary
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        onClicked: {
                                            root.histRange = modelData.key
                                            root.selectedHistRow = 0
                                        }
                                    }
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Button {
                            visible: root.histRange !== "anual"
                            text: "<"
                            implicitWidth: 34
                            implicitHeight: 34
                            background: Rectangle { radius: 8; color: theme.bgCardSoft; border.color: theme.borderDefault }
                            contentItem: Text { text: parent.text; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            onClicked: root.stepPeriod(-1)
                        }

                        Text {
                            text: root.dataset.periodLabel
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.textPrimary
                        }

                        Button {
                            visible: root.histRange !== "anual"
                            text: ">"
                            implicitWidth: 34
                            implicitHeight: 34
                            background: Rectangle { radius: 8; color: theme.bgCardSoft; border.color: theme.borderDefault }
                            contentItem: Text { text: parent.text; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            onClicked: root.stepPeriod(1)
                        }
                    }

                    // Fila 2: Conmutadores planos centrados dentro de la caja (sin óvalos pesados)
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 16

                        // Temperatura
                        MouseArea {
                            width: tRow.implicitWidth + 8
                            height: 24
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.showTemp = !root.showTemp
                            Row {
                                id: tRow
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: root.showTemp ? theme.tempLineA : "transparent"
                                    border.color: theme.tempLineA
                                    border.width: 1.5
                                }
                                Text {
                                    text: "Temperatura"
                                    font.pixelSize: 12
                                    font.bold: root.showTemp
                                    color: root.showTemp ? theme.textPrimary : theme.textMuted
                                }
                            }
                        }

                        // Suelo
                        MouseArea {
                            width: sRow.implicitWidth + 8
                            height: 24
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.showSoil = !root.showSoil
                            Row {
                                id: sRow
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: root.showSoil ? theme.soilLineA : "transparent"
                                    border.color: theme.soilLineA
                                    border.width: 1.5
                                }
                                Text {
                                    text: "Suelo"
                                    font.pixelSize: 12
                                    font.bold: root.showSoil
                                    color: root.showSoil ? theme.textPrimary : theme.textMuted
                                }
                            }
                        }

                        // Averías
                        MouseArea {
                            width: eRow.implicitWidth + 8
                            height: 24
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.showEvents = !root.showEvents
                            Row {
                                id: eRow
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 5
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: root.showEvents ? theme.critText : "transparent"
                                    border.color: theme.critText
                                    border.width: 1.5
                                }
                                Text {
                                    text: "Averías"
                                    font.pixelSize: 12
                                    font.bold: root.showEvents
                                    color: root.showEvents ? theme.textPrimary : theme.textMuted
                                }
                            }
                        }
                    }

                    // Gráfica Canvas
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
                        campALabel: root.dataset.campALabel
                        campBLabel: root.dataset.campBLabel
                        onEventPointClicked: function(idx) { root.selectedHistRow = idx }
                    }

                    // Leyenda de líneas sólida vs discontinua
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 16
                        Text {
                            text: "— " + root.dataset.campALabel + " (sólida)   -- " + root.dataset.campBLabel + " (discontinua)   ▼ alarma/avería"
                            font.pixelSize: 12
                            color: theme.textSecondary
                        }
                    }
                }
            }

            // Tabla comparativa derecha + Exportar
            Rectangle {
                Layout.preferredWidth: 295
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Text {
                        text: "Incidencias del periodo"
                        font.family: theme.fontSerif
                        font.pixelSize: 16
                        font.bold: true
                        color: theme.textPrimary
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 6
                        model: root.dataset.events

                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool isSel: root.selectedHistRow === index
                            width: ListView.view.width
                            height: 54
                            radius: 9
                            color: isSel ? theme.critBg : theme.bgCardSoft
                            border.color: isSel ? theme.critBorder : theme.borderDefault
                            border.width: isSel ? 1.5 : 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8
                                Text {
                                    text: modelData.fecha
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: theme.textSecondary
                                    Layout.preferredWidth: 50
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.evento
                                    font.pixelSize: 12
                                    font.bold: isSel
                                    color: theme.textPrimary
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: modelData.valor
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: isSel ? theme.critText : theme.pine
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectedHistRow = index
                            }
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 46
                        text: "Exportar comparativa CSV"
                        background: Rectangle {
                            radius: 10
                            color: theme.bgCardSoft
                            border.color: theme.borderStrong
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.exportRequested()
                    }
                }
            }
        }
    }
}
