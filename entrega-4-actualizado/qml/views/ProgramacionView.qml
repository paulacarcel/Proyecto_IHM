import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var greenhouses: []
    property int progGhId: 1
    property bool progDirty: false
    property real baseTemp: 22
    property int humMin: 35
    property int aguaMm: 4
    property int tempMinRiego: 15
    property string temporada: "Invierno"
    property string horario: "09:00 – 14:00"
    property int tempObj: 22
    property int luzMax: 600
    property bool isDesktopMode: false

    signal selectGh(int ghId)
    signal requestKeypad(string fieldKey, string title, string unit, int currentVal, int minVal, int maxVal)
    signal fieldEdited(string fieldKey, int newVal)
    signal temporadaSelected(string newTemp)
    signal horarioSelected(string newHor)
    signal requestExtraIrrigation(int ghId)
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
        anchors.margins: 16
        spacing: 12

        // Cabecera + selector de invernadero
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: "Ajustes de riego y clima"
                    font.family: theme.fontSerif
                    font.pixelSize: 22
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: root.isDesktopMode
                          ? "Modo Supervisor · Edita los campos numéricos con el teclado físico"
                          : "Modo Supervisor · Toca cualquier valor para ajustar con el teclado numérico"
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }

            Row {
                spacing: 6
                Repeater {
                    model: root.greenhouses
                    delegate: Button {
                        required property var modelData
                        readonly property bool isSel: root.progGhId === modelData.id
                        implicitHeight: 38
                        implicitWidth: ghBtnLbl.implicitWidth + 24
                        background: Rectangle {
                            radius: 9
                            color: isSel ? theme.pine : theme.bgCard
                            border.color: isSel ? theme.pine : theme.borderDefault
                            border.width: 1
                        }
                        contentItem: Text {
                            id: ghBtnLbl
                            text: "Inv. " + modelData.id + " · " + modelData.crop
                            font.pixelSize: 12
                            font.bold: true
                            color: isSel ? "#FFFFFF" : theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.selectGh(modelData.id)
                    }
                }
            }
        }

        // Dos tarjetas principales: Riego condicional y Clima / sombreo
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Tarjeta 1: Riego condicional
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
                    spacing: 10

                    // Esquina superior izquierda con dibujo botánico + "Suelo actual: X% humedad"
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Rectangle {
                            width: 42
                            height: 42
                            radius: 10
                            color: theme.pineSoft
                            border.color: theme.borderDefault
                            BotanicalIcon {
                                anchors.centerIn: parent
                                width: 30
                                height: 30
                                iconType: root.selectedGh ? root.selectedGh.crop : "Tomate"
                            }
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: "Riego condicional"
                                font.family: theme.fontSerif
                                font.pixelSize: 16
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Rectangle {
                                radius: 999
                                color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnBg : theme.pineSoft
                                border.color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnBorder : theme.pineBorder
                                implicitHeight: 24
                                implicitWidth: soilStLbl.implicitWidth + 16
                                Text {
                                    id: soilStLbl
                                    anchors.centerIn: parent
                                    text: root.selectedGh ? ("Suelo actual: " + root.selectedGh.soil + "% humedad") : ""
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnText : theme.pine
                                }
                            }
                        }
                    }

                    // Campos numéricos de riego
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 8

                        // Humedad mínima
                        Column {
                            Layout.fillWidth: true
                            spacing: 3
                            Text {
                                text: "Humedad mínima (15–80 %)"
                                font.pixelSize: 12
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Rectangle {
                                width: parent.width
                                height: 44
                                radius: 9
                                color: theme.bgCardSoft
                                border.color: theme.borderStrong
                                Text {
                                    visible: !root.isDesktopMode
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: Text.AlignVCenter
                                    text: root.humMin + " %"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                }
                                TextField {
                                    visible: root.isDesktopMode
                                    anchors.fill: parent
                                    text: String(root.humMin)
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                    validator: IntValidator { bottom: 15; top: 80 }
                                    background: Item {}
                                    onEditingFinished: {
                                        var v = parseInt(text, 10)
                                        if (!isNaN(v)) root.fieldEdited("humMin", Math.max(15, Math.min(80, v)))
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !root.isDesktopMode
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.requestKeypad("humMin", "Humedad mínima del suelo", "%", root.humMin, 15, 80)
                                }
                            }
                        }

                        // Cantidad de agua
                        Column {
                            Layout.fillWidth: true
                            spacing: 3
                            Text {
                                text: "Cantidad de agua (1–20 mm)"
                                font.pixelSize: 12
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Rectangle {
                                width: parent.width
                                height: 44
                                radius: 9
                                color: theme.bgCardSoft
                                border.color: theme.borderStrong
                                Text {
                                    visible: !root.isDesktopMode
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: Text.AlignVCenter
                                    text: root.aguaMm + " mm"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                }
                                TextField {
                                    visible: root.isDesktopMode
                                    anchors.fill: parent
                                    text: String(root.aguaMm)
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                    validator: IntValidator { bottom: 1; top: 20 }
                                    background: Item {}
                                    onEditingFinished: {
                                        var v = parseInt(text, 10)
                                        if (!isNaN(v)) root.fieldEdited("aguaMm", Math.max(1, Math.min(20, v)))
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !root.isDesktopMode
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.requestKeypad("aguaMm", "Cantidad de agua por riego", "mm", root.aguaMm, 1, 20)
                                }
                            }
                        }

                        // Temperatura mínima para riego
                        Column {
                            Layout.fillWidth: true
                            spacing: 3
                            Text {
                                text: "Temp. mínima riego (5–25 °C)"
                                font.pixelSize: 12
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Rectangle {
                                width: parent.width
                                height: 44
                                radius: 9
                                color: theme.bgCardSoft
                                border.color: theme.borderStrong
                                Text {
                                    visible: !root.isDesktopMode
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: Text.AlignVCenter
                                    text: root.tempMinRiego + " °C"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                }
                                TextField {
                                    visible: root.isDesktopMode
                                    anchors.fill: parent
                                    text: String(root.tempMinRiego)
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: theme.textPrimary
                                    validator: IntValidator { bottom: 5; top: 25 }
                                    background: Item {}
                                    onEditingFinished: {
                                        var v = parseInt(text, 10)
                                        if (!isNaN(v)) root.fieldEdited("tempMinRiego", Math.max(5, Math.min(25, v)))
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !root.isDesktopMode
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.requestKeypad("tempMinRiego", "Temperatura mínima para regar", "°C", root.tempMinRiego, 5, 25)
                                }
                            }
                        }

                        // Horario laboral
                        Column {
                            Layout.fillWidth: true
                            spacing: 3
                            Text {
                                text: "Horario laboral"
                                font.pixelSize: 12
                                font.bold: true
                                color: theme.textSecondary
                            }
                            ComboBox {
                                width: parent.width
                                height: 44
                                model: ["07:00 – 12:00", "09:00 – 14:00", "17:00 – 21:00", "24 horas"]
                                currentIndex: Math.max(0, model.indexOf(root.horario))
                                font.pixelSize: 13
                                font.bold: true
                                onActivated: root.horarioSelected(currentText)
                            }
                        }
                    }

                    // Temporada (verde pino traslúcido, nunca azul)
                    Column {
                        Layout.fillWidth: true
                        spacing: 4
                        Text {
                            text: "Temporada"
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textSecondary
                        }
                        RowLayout {
                            width: parent.width
                            spacing: 6
                            Repeater {
                                model: ["Invierno", "Primavera", "Verano", "Otoño"]
                                delegate: Button {
                                    required property string modelData
                                    readonly property bool isSel: root.temporada === modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 38
                                    background: Rectangle {
                                        radius: 9
                                        color: isSel ? theme.pineTranslucent : theme.bgCardSoft
                                        border.color: isSel ? theme.pine : theme.borderDefault
                                        border.width: isSel ? 1.5 : 1
                                    }
                                    contentItem: Text {
                                        text: modelData
                                        font.pixelSize: 12
                                        font.bold: isSel
                                        color: isSel ? theme.pine : theme.textSecondary
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: root.temporadaSelected(modelData)
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Riego manual extraordinario
                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 46
                        text: "Riego manual extraordinario (" + root.aguaMm + " mm)"
                        background: Rectangle {
                            radius: 10
                            color: theme.manualBg
                            border.color: theme.manualBorder
                            border.width: 1.5
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.manualText
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.requestExtraIrrigation(root.progGhId)
                    }
                }
            }

            // Tarjeta 2: Clima y sombreo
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
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Rectangle {
                            width: 42
                            height: 42
                            radius: 10
                            color: theme.pineSoft
                            border.color: theme.borderDefault
                            BotanicalIcon {
                                anchors.centerIn: parent
                                width: 30
                                height: 30
                                iconType: root.selectedGh ? root.selectedGh.crop : "Tomate"
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: "Clima y sombreo"
                                font.family: theme.fontSerif
                                font.pixelSize: 16
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Rectangle {
                                radius: 999
                                color: root.selectedGh && root.selectedGh.status === "crit" ? theme.critBg : theme.pineSoft
                                border.color: root.selectedGh && root.selectedGh.status === "crit" ? theme.critBorder : theme.pineBorder
                                implicitHeight: 24
                                implicitWidth: tmpStLbl.implicitWidth + 16
                                Text {
                                    id: tmpStLbl
                                    anchors.centerIn: parent
                                    text: root.selectedGh
                                          ? ("Temp. actual: " + (root.selectedGh.sensorLost ? "--,- °C" : root.selectedGh.temp.toFixed(1).replace(".", ",") + " °C"))
                                          : ""
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: root.selectedGh && root.selectedGh.status === "crit" ? theme.critText : theme.pine
                                }
                            }
                        }
                    }

                    // Temperatura objetivo (con comprobación de cambio brusco >= 10 °C)
                    Column {
                        Layout.fillWidth: true
                        spacing: 4
                        Text {
                            text: "Temperatura objetivo (5–40 °C · aviso si Δ ≥ 10 °C)"
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textSecondary
                        }
                        Rectangle {
                            width: parent.width
                            height: 48
                            radius: 10
                            color: theme.bgCardSoft
                            border.color: theme.borderStrong
                            Text {
                                visible: !root.isDesktopMode
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                verticalAlignment: Text.AlignVCenter
                                text: root.tempObj + " °C"
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            TextField {
                                visible: root.isDesktopMode
                                anchors.fill: parent
                                text: String(root.tempObj)
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                                validator: IntValidator { bottom: 5; top: 40 }
                                background: Item {}
                                onEditingFinished: {
                                    var v = parseInt(text, 10)
                                    if (!isNaN(v)) root.fieldEdited("tempObj", Math.max(5, Math.min(40, v)))
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !root.isDesktopMode
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.requestKeypad("tempObj", "Temperatura objetivo", "°C", root.tempObj, 5, 40)
                            }
                        }
                    }

                    // Umbral luz sombreo
                    Column {
                        Layout.fillWidth: true
                        spacing: 4
                        Text {
                            text: "Umbral de luz para desplegar mallas (100–1200 W/m²)"
                            font.pixelSize: 12
                            font.bold: true
                            color: theme.textSecondary
                        }
                        Rectangle {
                            width: parent.width
                            height: 48
                            radius: 10
                            color: theme.bgCardSoft
                            border.color: theme.borderStrong
                            Text {
                                visible: !root.isDesktopMode
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                verticalAlignment: Text.AlignVCenter
                                text: root.luzMax + " W/m²"
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            TextField {
                                visible: root.isDesktopMode
                                anchors.fill: parent
                                text: String(root.luzMax)
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                                validator: IntValidator { bottom: 100; top: 1200 }
                                background: Item {}
                                onEditingFinished: {
                                    var v = parseInt(text, 10)
                                    if (!isNaN(v)) root.fieldEdited("luzMax", Math.max(100, Math.min(1200, v)))
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !root.isDesktopMode
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.requestKeypad("luzMax", "Umbral de radiación", "W/m²", root.luzMax, 100, 1200)
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        radius: 10
                        color: root.progDirty ? theme.warnBg : theme.bgCardSoft
                        border.color: root.progDirty ? theme.warnBorder : theme.borderDefault
                        Text {
                            anchors.fill: parent
                            anchors.margins: 10
                            verticalAlignment: Text.AlignVCenter
                            text: root.progDirty
                                  ? "Hay cambios sin guardar. Si sales sin guardar se mostrará aviso."
                                  : "Consignas sincronizadas (referencia base: " + root.baseTemp + " °C)."
                            font.pixelSize: 12
                            font.bold: root.progDirty
                            color: root.progDirty ? theme.warnText : theme.textSecondary
                            elide: Text.ElideRight
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 48
                            text: "Cancelar"
                            background: Rectangle {
                                radius: 10
                                color: theme.bgCardSoft
                                border.color: theme.borderStrong
                                border.width: 1
                            }
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                font.bold: true
                                color: theme.textPrimary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: root.cancelChanges()
                        }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 48
                            text: "Guardar consignas"
                            background: Rectangle {
                                radius: 10
                                color: theme.pine
                            }
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                font.bold: true
                                color: "#FFFFFF"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: root.saveRequested()
                        }
                    }
                }
            }
        }
    }
}
