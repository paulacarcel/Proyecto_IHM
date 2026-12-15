import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var greenhouses: []
    property var alarms: []
    property var actionLog: []
    property int selectedGhId: -1 // -1 = Nivel 1 (Vista general), >=1 = Nivel 2 (Detalle)
    property int detailTab: 0     // 0 = Sensores y actuadores, 1 = Registro de acciones
    property bool isDesktopMode: false

    signal selectGreenhouse(int ghId)
    signal backToOverview()
    signal openAlarmsClicked()
    signal openEmergencyHeatingClicked()
    signal toggleActuatorModeRequested(int ghId, string actKey)
    signal actuateBinaryRequested(int ghId, string actKey)
    signal actuateLevelRequested(int ghId, string actKey, int level)

    readonly property var selectedGh: {
        for (var i = 0; i < greenhouses.length; i++) {
            if (greenhouses[i].id === selectedGhId) return greenhouses[i]
        }
        return greenhouses.length > 0 ? greenhouses[0] : null
    }

    readonly property var activeAlarms: {
        var out = []
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active) out.push(alarms[i])
        }
        return out
    }

    readonly property var topCriticalAlarm: {
        for (var i = 0; i < activeAlarms.length; i++) {
            if (activeAlarms[i].level === "crit") return activeAlarms[i]
        }
        return activeAlarms.length > 0 ? activeAlarms[0] : null
    }

    // ================= NIVEL 1: VISTA GENERAL SINOPTICO =================
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12
        visible: root.selectedGhId < 0

        // Cabecera
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: "Supervisión general"
                    font.family: theme.fontSerif
                    font.pixelSize: 22
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: "Vista sinóptica de los 3 invernaderos · Toca cualquier invernadero para control manual y registro"
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }

            Rectangle {
                radius: 999
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1
                implicitHeight: 34
                implicitWidth: extLbl.implicitWidth + 24
                Text {
                    id: extLbl
                    anchors.centerIn: parent
                    text: "Exterior 9,0 °C · 70 % HR"
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.textPrimary
                }
            }
        }

        // Notificación destacada en pantalla principal cuando hay alarma activa
        Rectangle {
            visible: root.activeAlarms.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            radius: 12
            color: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit" ? theme.critBg : theme.warnBg
            border.color: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit" ? theme.critBorder : theme.warnBorder
            border.width: 1.5

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 12
                spacing: 10

                BotanicalIcon {
                    width: 22
                    height: 22
                    iconType: "alarm"
                    strokeColor: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit" ? theme.critText : theme.warnText
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        text: root.topCriticalAlarm
                              ? (root.topCriticalAlarm.levelLabel + " · " + root.topCriticalAlarm.title)
                              : ""
                        font.pixelSize: 14
                        font.bold: true
                        color: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit" ? theme.critText : theme.warnText
                        elide: Text.ElideRight
                        width: parent.width
                    }
                    Text {
                        text: root.activeAlarms.length + (root.activeAlarms.length === 1 ? " incidencia activa en supervisión" : " incidencias activas en supervisión")
                        font.pixelSize: 12
                        color: theme.textPrimary
                        elide: Text.ElideRight
                        width: parent.width
                    }
                }

                Button {
                    visible: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit"
                    text: "Ir a calefacción"
                    implicitHeight: 38
                    implicitWidth: 136
                    background: Rectangle {
                        radius: 9
                        color: theme.critText
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 12
                        font.bold: true
                        color: "#FFFFFF"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: root.openEmergencyHeatingClicked()
                }

                Button {
                    text: "Ver alarmas"
                    implicitHeight: 38
                    implicitWidth: 110
                    background: Rectangle {
                        radius: 9
                        color: theme.bgCard
                        border.color: root.topCriticalAlarm && root.topCriticalAlarm.level === "crit" ? theme.critBorder : theme.warnBorder
                        border.width: 1
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 12
                        font.bold: true
                        color: theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: root.openAlarmsClicked()
                }
            }
        }

        // Tarjetas de los 3 invernaderos
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Repeater {
                model: root.greenhouses
                delegate: GreenhouseCard {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ghId: modelData.id
                    name: modelData.name
                    crop: modelData.crop
                    status: modelData.status
                    statusLabel: modelData.statusLabel
                    sensorLost: modelData.sensorLost
                    temp: modelData.sensorLost ? 0.0 : modelData.temp
                    tempMin: modelData.tempMin
                    tempMax: modelData.tempMax
                    soil: modelData.soil
                    soilMin: modelData.soilMin
                    soilMax: modelData.soilMax
                    airHum: modelData.airHum
                    rad: modelData.rad
                    spark: modelData.spark
                    actuators: modelData.actuators
                    isDesktopMode: root.isDesktopMode
                    onCardClicked: root.selectGreenhouse(modelData.id)
                }
            }
        }
    }

    // ================= NIVEL 2: DETALLE Y CONTROL MANUAL =================
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12
        visible: root.selectedGhId >= 0 && root.selectedGh !== null

        // Cabecera Nivel 2
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                implicitHeight: 44
                implicitWidth: 122
                background: Rectangle {
                    radius: 10
                    color: theme.bgCard
                    border.color: theme.borderStrong
                    border.width: 1
                }
                contentItem: Row {
                    anchors.centerIn: parent
                    spacing: 6
                    BotanicalIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        iconType: "back"
                        strokeColor: theme.textPrimary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Volver"
                        font.pixelSize: 13
                        font.bold: true
                        color: theme.textPrimary
                    }
                }
                onClicked: root.backToOverview()
            }

            Rectangle {
                width: 40
                height: 40
                radius: 10
                color: theme.pineSoft
                border.color: theme.borderDefault
                BotanicalIcon {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    iconType: root.selectedGh ? root.selectedGh.crop : "Tomate"
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: root.selectedGh ? (root.selectedGh.name + " · " + root.selectedGh.crop) : ""
                    font.family: theme.fontSerif
                    font.pixelSize: 20
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: root.selectedGh
                          ? ("Temp: " + (root.selectedGh.sensorLost ? "--,- °C" : root.selectedGh.temp.toFixed(1).replace(".", ",") + " °C")
                             + " · Suelo: " + root.selectedGh.soil + "% humedad · Aire: " + root.selectedGh.airHum + "% HR · Rad: " + root.selectedGh.rad + " W/m²")
                          : ""
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }

            // Pestañas internas Nivel 2
            Rectangle {
                radius: 10
                color: theme.bgCardSoft
                border.color: theme.borderDefault
                border.width: 1
                implicitHeight: 40
                implicitWidth: tabRow.implicitWidth + 8

                Row {
                    id: tabRow
                    anchors.centerIn: parent
                    spacing: 4

                    Repeater {
                        model: ["Sensores y actuadores", "Registro de acciones"]
                        delegate: Button {
                            required property string modelData
                            required property int index
                            implicitHeight: 32
                            implicitWidth: tLbl.implicitWidth + 20
                            background: Rectangle {
                                radius: 7
                                color: root.detailTab === index ? theme.pine : "transparent"
                            }
                            contentItem: Text {
                                id: tLbl
                                text: modelData
                                font.pixelSize: 12
                                font.bold: true
                                color: root.detailTab === index ? "#FFFFFF" : theme.textSecondary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: root.detailTab = index
                        }
                    }
                }
            }
        }

        // Contenido Tab 0: Lecturas + Actuación inmediata de los 5 subsistemas
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            visible: root.detailTab === 0

            // Panel izquierdo: resumen rápido y rangos
            Rectangle {
                Layout.preferredWidth: 265
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Text {
                        text: "Lecturas en tiempo real"
                        font.family: theme.fontSerif
                        font.pixelSize: 16
                        font.bold: true
                        color: theme.textPrimary
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 94
                        radius: 10
                        color: theme.bgCardSoft
                        border.color: theme.borderDefault
                        Column {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4
                            Text {
                                text: "TEMPERATURA INTERIOR"
                                font.pixelSize: 10
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Text {
                                text: root.selectedGh
                                      ? (root.selectedGh.sensorLost ? "--,- °C" : root.selectedGh.temp.toFixed(1).replace(".", ",") + " °C")
                                      : ""
                                font.pixelSize: 28
                                font.bold: true
                                color: root.selectedGh && root.selectedGh.sensorLost ? theme.warnText : (root.selectedGh && root.selectedGh.status === "crit" ? theme.critText : theme.textPrimary)
                            }
                            PrecisionRangeBar {
                                width: parent.width
                                value: root.selectedGh && !root.selectedGh.sensorLost ? root.selectedGh.temp : 0
                                minOpt: root.selectedGh ? root.selectedGh.tempMin : 15
                                maxOpt: root.selectedGh ? root.selectedGh.tempMax : 28
                                scaleMin: 0
                                scaleMax: 35
                                unit: "°"
                                sensorLost: root.selectedGh ? root.selectedGh.sensorLost : false
                                status: root.selectedGh ? root.selectedGh.status : "ok"
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 94
                        radius: 10
                        color: theme.bgCardSoft
                        border.color: theme.borderDefault
                        Column {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4
                            Text {
                                text: "HUMEDAD DEL SUELO"
                                font.pixelSize: 10
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Text {
                                text: root.selectedGh ? (root.selectedGh.soil + "% humedad") : ""
                                font.pixelSize: 24
                                font.bold: true
                                color: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? theme.warnText : theme.textPrimary
                            }
                            PrecisionRangeBar {
                                width: parent.width
                                value: root.selectedGh ? root.selectedGh.soil : 60
                                minOpt: root.selectedGh ? root.selectedGh.soilMin : 40
                                maxOpt: root.selectedGh ? root.selectedGh.soilMax : 75
                                scaleMin: 0
                                scaleMax: 100
                                unit: "%"
                                sensorLost: false
                                status: root.selectedGh && root.selectedGh.soil < root.selectedGh.soilMin ? "warn" : "ok"
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 62
                        radius: 10
                        color: theme.pineSoft
                        border.color: theme.pineBorder
                        Text {
                            anchors.fill: parent
                            anchors.margins: 10
                            wrapMode: Text.WordWrap
                            verticalAlignment: Text.AlignVCenter
                            text: "Toda actuación manual queda anotada automáticamente en el Registro de acciones."
                            font.pixelSize: 12
                            color: theme.pine
                        }
                    }
                }
            }

            // Panel derecho: control inmediato de los 5 subsistemas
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

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Actuación inmediata por subsistema"
                            font.family: theme.fontSerif
                            font.pixelSize: 16
                            font.bold: true
                            color: theme.textPrimary
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 999
                            color: theme.manualBg
                            border.color: theme.manualBorder
                            implicitHeight: 26
                            implicitWidth: manLegend.implicitWidth + 16
                            Text {
                                id: manLegend
                                anchors.centerIn: parent
                                text: "Púrpura = Modo Manual"
                                font.pixelSize: 11
                                font.bold: true
                                color: theme.manualText
                            }
                        }
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: root.selectedGh ? root.selectedGh.actuators : []

                        delegate: Rectangle {
                            id: actCard
                            required property var modelData
                            readonly property bool isLevel: modelData.key === "ventana" || modelData.key === "malla"
                            readonly property bool isManual: modelData.mode === "Manual"
                            readonly property string stateText: {
                                if (modelData.key === "ventana") {
                                    return "Ventana " + modelData.level + "% abierta"
                                }
                                if (modelData.key === "malla") {
                                    return modelData.level === 0 ? "Recogida (0%)" : (modelData.level === 50 ? "Parcial (50%)" : "Desplegada (100%)")
                                }
                                return modelData.on ? modelData.labelOn : modelData.labelOff
                            }

                            width: ListView.view.width
                            height: 62
                            radius: 11
                            color: isManual ? theme.manualBg : theme.bgCardSoft
                            border.color: isManual ? theme.manualBorder : theme.borderDefault
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 10
                                spacing: 10

                                BotanicalIcon {
                                    width: 22
                                    height: 22
                                    iconType: modelData.icon
                                    strokeColor: isManual ? theme.manualText : theme.pine
                                }

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        text: modelData.name
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: theme.textPrimary
                                    }
                                    Text {
                                        text: stateText + (modelData.sending ? " · Enviando..." : " · Confirmado")
                                        font.pixelSize: 12
                                        color: isManual ? theme.manualText : theme.textSecondary
                                    }
                                }

                                // Controles de nivel 0% / 50% / 100% para ventana y malla
                                Row {
                                    visible: isLevel
                                    spacing: 4
                                    Repeater {
                                        model: [0, 50, 100]
                                        delegate: Button {
                                            required property int modelData
                                            readonly property int targetLvl: modelData
                                            readonly property bool selectedLvl: actCard.modelData.level !== undefined && targetLvl === actCard.modelData.level
                                            implicitWidth: 50
                                            implicitHeight: 40
                                            background: Rectangle {
                                                radius: 8
                                                color: selectedLvl ? (actCard.isManual ? theme.manualText : theme.pine) : theme.bgCard
                                                border.color: theme.borderStrong
                                                border.width: selectedLvl ? 0 : 1
                                            }
                                            contentItem: Text {
                                                text: targetLvl + "%"
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: selectedLvl ? "#FFFFFF" : theme.textPrimary
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            onClicked: {
                                                root.actuateLevelRequested(root.selectedGh.id, actCard.modelData.key, targetLvl)
                                            }
                                        }
                                    }
                                }

                                // Botón On/Off inmediato para bomba, válvula, calefacción
                                Button {
                                    visible: !isLevel
                                    implicitWidth: 104
                                    implicitHeight: 40
                                    background: Rectangle {
                                        radius: 8
                                        color: modelData.on ? theme.pine : theme.bgCard
                                        border.color: modelData.on ? theme.pine : theme.borderStrong
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: modelData.on ? modelData.labelOff : modelData.labelOn
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: modelData.on ? "#FFFFFF" : theme.textPrimary
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: root.actuateBinaryRequested(root.selectedGh.id, modelData.key)
                                }

                                // Conmutador Auto / Manual
                                Button {
                                    implicitWidth: 84
                                    implicitHeight: 40
                                    background: Rectangle {
                                        radius: 8
                                        color: isManual ? theme.manualText : theme.bgCard
                                        border.color: isManual ? theme.manualText : theme.borderStrong
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: modelData.mode
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: isManual ? "#FFFFFF" : theme.textPrimary
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: root.toggleActuatorModeRequested(root.selectedGh.id, modelData.key)
                                }
                            }
                        }
                    }
                }
            }
        }

        // Contenido Tab 1: Registro cronológico de acciones
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.detailTab === 1
            radius: theme.cardRadius
            color: theme.bgCard
            border.color: theme.borderDefault
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Registro de actuaciones manuales y extraordinarias"
                        font.family: theme.fontSerif
                        font.pixelSize: 16
                        font.bold: true
                        color: theme.textPrimary
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.actionLog.length + " movimientos registrados"
                        font.pixelSize: 12
                        color: theme.textSecondary
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: root.actionLog

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isMan: modelData.source === "Manual"
                        width: ListView.view.width
                        height: 56
                        radius: 10
                        color: theme.bgCardSoft
                        border.color: theme.borderDefault

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Text {
                                text: modelData.time
                                font.pixelSize: 13
                                font.bold: true
                                color: theme.textSecondary
                                Layout.preferredWidth: 46
                            }

                            Rectangle {
                                radius: 999
                                color: isMan ? theme.manualBg : theme.pineSoft
                                border.color: isMan ? theme.manualBorder : theme.pineBorder
                                implicitHeight: 24
                                implicitWidth: 68
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.source
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: isMan ? theme.manualText : theme.pine
                                }
                            }

                            Text {
                                text: modelData.gh
                                font.pixelSize: 12
                                font.bold: true
                                color: theme.textPrimary
                                Layout.preferredWidth: 56
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: modelData.title
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: theme.textPrimary
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: modelData.detail
                                    font.pixelSize: 12
                                    color: theme.textSecondary
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
