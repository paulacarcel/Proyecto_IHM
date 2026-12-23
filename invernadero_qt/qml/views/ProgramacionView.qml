import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var greenhouses: []
    property int progGhId: 1
    property int progTab: 0 // 0: Riego, 1: Clima y sombreo
    property bool progDirty: false
    property int baseTemp: 22
    property int humMin: 35
    property int aguaMm: 4
    property int tempMinRiego: 15
    property string temporada: "Invierno"
    property string horario: "09:00 – 14:00"
    property int tempObj: 22
    property int luzMax: 600
    property string progCrop: "Tomate"
    property var availableCrops: ["Tomate", "Lechuga", "Pimiento", "Berenjena", "Calabacín", "Fresa", "Pepino"]
    property bool isDesktopMode: false

    signal selectGh(int ghId)
    signal progTabSelected(int tabIdx)
    signal requestKeypad(string fieldKey, string title, string unit, int currentVal, int minVal, int maxVal)
    signal fieldEdited(string fieldKey, int newVal)
    signal temporadaSelected(string newTemp)
    signal horarioSelected(string newHor)
    signal cropSelected(string newCrop)
    signal requestExtraIrrigation(int ghId)
    signal quickTempSet(int targetTemp)
    signal cancelChanges()
    signal saveRequested()

    readonly property var selectedGh: {
        for (var i = 0; i < greenhouses.length; i++) {
            if (greenhouses[i].id === progGhId) return greenhouses[i]
        }
        return greenhouses.length > 0 ? greenhouses[0] : null
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 10

        // Sub-barra: Inv. 1/2/3 pills + Segmentado Riego | Clima y sombreo
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Row {
                spacing: 6
                Repeater {
                    model: root.greenhouses
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSel: root.progGhId === modelData.id
                        implicitHeight: 44
                        implicitWidth: pGhLbl.implicitWidth + 28
                        radius: 22
                        color: isSel ? theme.pine : theme.cardBg
                        border.color: isSel ? theme.pine : theme.borderCard
                        border.width: 1
                        Text {
                            id: pGhLbl
                            anchors.centerIn: parent
                            text: "Inv. " + modelData.id + " · " + modelData.crop
                            font.pixelSize: 13
                            font.bold: true
                            color: isSel ? "#FFFFFF" : theme.textMedium
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectGh(modelData.id)
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                radius: 11
                color: theme.segGroupBg
                implicitHeight: 52
                implicitWidth: pSegRow.implicitWidth + 8

                Row {
                    id: pSegRow
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: ["Riego", "Clima y sombreo"]
                        delegate: Rectangle {
                            required property string modelData
                            required property int index
                            readonly property bool isSel: root.progTab === index
                            implicitHeight: 44
                            implicitWidth: pSegLbl.implicitWidth + 30
                            radius: 8
                            color: isSel ? theme.cardBg : "transparent"
                            Text {
                                id: pSegLbl
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 14
                                font.bold: true
                                color: isSel ? theme.textPrimary : "#6B665C"
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.progTabSelected(index)
                            }
                        }
                    }
                }
            }
        }

        // TARJETA UNICA AMPLA: RIEGO (exacta a 04_programacion_riego.png)
        Rectangle {
            visible: root.progTab === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 16
            color: theme.cardBg
            border.color: theme.borderCard
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                anchors.topMargin: 18
                anchors.bottomMargin: 18
                spacing: 12

                // Esquina superior izquierda: dibujo cultivo 40px + pill "Suelo actual: X% humedad" | derecha: Riego manual extraordinario
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    SvgIcon {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        iconName: root.progCrop
                    }

                    StyledComboBox {
                        id: cropCombo
                        implicitWidth: 146
                        implicitHeight: 38
                        model: root.availableCrops
                        currentIndex: {
                            var idx = root.availableCrops.indexOf(root.progCrop)
                            return idx >= 0 ? idx : 0
                        }
                        onActivated: function(index) {
                            if (index >= 0 && index < root.availableCrops.length) {
                                root.cropSelected(root.availableCrops[index])
                            }
                        }
                    }

                    Rectangle {
                        radius: 999
                        color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnBg : theme.badgeOkBg
                        implicitHeight: 26
                        implicitWidth: soilStTxt.implicitWidth + 20
                        Text {
                            id: soilStTxt
                            anchors.centerIn: parent
                            text: root.selectedGh ? ("Suelo actual: " + root.selectedGh.soil + "% humedad") : ""
                            font.pixelSize: 12
                            font.bold: true
                            color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnText : theme.badgeOkText
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitHeight: 44
                        implicitWidth: extIrrTxt.implicitWidth + 32
                        radius: 11
                        color: theme.blueBg
                        border.color: "#BBD4E3"
                        border.width: 1
                        Text {
                            id: extIrrTxt
                            anchors.centerIn: parent
                            text: "Riego manual extraordinario"
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.blueText
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.requestExtraIrrigation(root.progGhId)
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // Fila de 3 steppers - / +
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    StepperControl {
                        Layout.preferredWidth: 0
                        Layout.fillWidth: true
                        label: "Humedad mínima"
                        rangeHint: "20–80 %"
                        value: root.humMin
                        step: 2
                        minVal: 20
                        maxVal: 80
                        unit: "%"
                        isDesktopMode: root.isDesktopMode
                        onValueChangedByUser: function(nv) { root.fieldEdited("humMin", nv) }
                        onKeypadRequested: root.requestKeypad("humMin", "Humedad mínima", "%", root.humMin, 20, 80)
                    }

                    StepperControl {
                        Layout.preferredWidth: 0
                        Layout.fillWidth: true
                        label: "Cantidad de agua"
                        rangeHint: "1–20 mm"
                        value: root.aguaMm
                        step: 1
                        minVal: 1
                        maxVal: 20
                        unit: "mm"
                        isDesktopMode: root.isDesktopMode
                        onValueChangedByUser: function(nv) { root.fieldEdited("aguaMm", nv) }
                        onKeypadRequested: root.requestKeypad("aguaMm", "Cantidad de agua", "mm", root.aguaMm, 1, 20)
                    }

                    StepperControl {
                        Layout.preferredWidth: 0
                        Layout.fillWidth: true
                        label: "Temp. mínima riego"
                        rangeHint: "5–30 °C"
                        value: root.tempMinRiego
                        step: 1
                        minVal: 5
                        maxVal: 30
                        unit: "°C"
                        isDesktopMode: root.isDesktopMode
                        onValueChangedByUser: function(nv) { root.fieldEdited("tempMinRiego", nv) }
                        onKeypadRequested: root.requestKeypad("tempMinRiego", "Temperatura mínima riego", "°C", root.tempMinRiego, 5, 30)
                    }
                }

                Item { Layout.fillHeight: true }

                // Fila inferior: Temporada (1.5fr) + Horario laboral (1fr)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    Column {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 60
                        spacing: 6
                        Text {
                            text: "Temporada (revisión cada 2–4 semanas)"
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.textStrong
                        }
                        RowLayout {
                            width: parent.width
                            spacing: 8
                            Repeater {
                                model: ["Invierno", "Primavera", "Verano", "Otoño"]
                                delegate: Rectangle {
                                    required property string modelData
                                    readonly property bool isSel: root.temporada === modelData
                                    Layout.fillWidth: true
                                    height: 48
                                    radius: 10
                                    color: isSel ? theme.pineTranslucent : theme.bgCanvas
                                    border.color: isSel ? theme.pine : theme.borderStrong
                                    border.width: 1
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData
                                        font.pixelSize: 13
                                        font.bold: isSel
                                        color: isSel ? theme.pineDark : "#4A4842"
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.temporadaSelected(modelData)
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 40
                        spacing: 6
                        Text {
                            text: "Horario laboral"
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.textStrong
                        }
                        StyledComboBox {
                            width: parent.width
                            implicitHeight: 48
                            model: ["08:00 – 14:00", "09:00 – 14:00", "08:00 – 18:00"]
                            currentIndex: Math.max(0, model.indexOf(root.horario))
                            onActivated: root.horarioSelected(currentText)
                        }
                    }
                }
            }
        }

        // TARJETA UNICA AMPLIA: CLIMA Y SOMBREO
        Rectangle {
            visible: root.progTab === 1
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 16
            color: theme.cardBg
            border.color: theme.borderCard
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                anchors.topMargin: 18
                anchors.bottomMargin: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    SvgIcon {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        iconName: root.progCrop
                    }

                    StyledComboBox {
                        id: cropComboClima
                        implicitWidth: 146
                        implicitHeight: 38
                        model: root.availableCrops
                        currentIndex: {
                            var idx = root.availableCrops.indexOf(root.progCrop)
                            return idx >= 0 ? idx : 0
                        }
                        onActivated: function(index) {
                            if (index >= 0 && index < root.availableCrops.length) {
                                root.cropSelected(root.availableCrops[index])
                            }
                        }
                    }
                    Rectangle {
                        radius: 999
                        color: root.selectedGh && root.selectedGh.status === "crit" ? theme.critBg : (root.selectedGh && root.selectedGh.status === "warn" ? theme.warnBg : theme.badgeOkBg)
                        implicitHeight: 26
                        implicitWidth: tStTxt.implicitWidth + 20
                        Text {
                            id: tStTxt
                            anchors.centerIn: parent
                            text: root.selectedGh
                                  ? ("Temp. actual: " + (root.selectedGh.sensorLost ? "--,- °C" : (root.selectedGh.temp.toFixed(1).replace(".", ",") + " °C")))
                                  : ""
                            font.pixelSize: 12
                            font.bold: true
                            color: root.selectedGh && root.selectedGh.status === "crit" ? theme.critText : (root.selectedGh && root.selectedGh.status === "warn" ? theme.warnText : theme.badgeOkText)
                        }
                    }
                    Item { Layout.fillWidth: true }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 20

                    ColumnLayout {
                        Layout.preferredWidth: 0
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: 8
                        StepperControl {
                            Layout.fillWidth: true
                            ctrlHeight: 56
                            valueFontSize: 20
                            label: "Temperatura objetivo"
                            rangeHint: "Válido: 5–40 °C"
                            value: root.tempObj
                            step: 1
                            minVal: 5
                            maxVal: 40
                            unit: "°C"
                            isDesktopMode: root.isDesktopMode
                            onValueChangedByUser: function(nv) { root.fieldEdited("tempObj", nv) }
                            onKeypadRequested: root.requestKeypad("tempObj", "Temperatura objetivo", "°C", root.tempObj, 5, 40)
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8
                            Rectangle {
                                implicitHeight: 38
                                implicitWidth: qb1.implicitWidth + 22
                                radius: 19
                                color: theme.cardBg
                                border.color: theme.borderCard
                                Text { id: qb1; anchors.centerIn: parent; text: "Probar cambio brusco (→ 12 °C)"; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.quickTempSet(12) }
                            }
                            Rectangle {
                                implicitHeight: 38
                                implicitWidth: qb2.implicitWidth + 22
                                radius: 19
                                color: theme.cardBg
                                border.color: theme.borderCard
                                Text { id: qb2; anchors.centerIn: parent; text: "Restaurar 22 °C"; font.pixelSize: 12; font.bold: true; color: theme.textMedium }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.quickTempSet(22) }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.preferredWidth: 0
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        StepperControl {
                            Layout.fillWidth: true
                            ctrlHeight: 56
                            valueFontSize: 20
                            label: "Umbral de radiación (mallas de sombreo)"
                            rangeHint: "Válido: 200–1000 W/m²"
                            value: root.luzMax
                            step: 50
                            minVal: 200
                            maxVal: 1000
                            unit: "W/m²"
                            isDesktopMode: root.isDesktopMode
                            onValueChangedByUser: function(nv) { root.fieldEdited("luzMax", nv) }
                            onKeypadRequested: root.requestKeypad("luzMax", "Umbral de radiación", "W/m²", root.luzMax, 200, 1000)
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(44, protTxt.implicitHeight + 18)
                    radius: 10
                    color: theme.badgeOkBg
                    Text {
                        id: protTxt
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Text.WordWrap
                        text: "<b>Protección automática activa:</b> cualquier variación de temperatura ≥ 10 °C pedirá confirmación previa antes de aplicarse."
                        textFormat: Text.RichText
                        font.pixelSize: 13
                        color: theme.badgeOkText
                    }
                }
            }
        }

        // BARRA INFERIOR EN TARJETA SEPARADA (.prog-action-bar)
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 66
            radius: 13
            color: theme.cardBg
            border.color: theme.borderCard
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: root.progDirty ? "Cambios pendientes sin guardar" : "Todo guardado"
                    font.pixelSize: 13
                    font.bold: true
                    color: root.progDirty ? theme.warnText : theme.badgeOkText
                }

                Rectangle {
                    implicitHeight: 48
                    implicitWidth: 104
                    radius: 11
                    color: theme.secondaryBg
                    border.color: theme.borderStrong
                    border.width: 1
                    Text { anchors.centerIn: parent; text: "Cancelar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelChanges() }
                }

                Rectangle {
                    implicitHeight: 48
                    implicitWidth: 156
                    radius: 11
                    opacity: root.progDirty ? 1.0 : 0.42
                    color: theme.pine
                    Text { anchors.centerIn: parent; text: "Guardar cambios"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.progDirty
                        cursorShape: root.progDirty ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.saveRequested()
                    }
                }
            }
        }
    }
}
