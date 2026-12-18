import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    radius: 16
    color: status === "crit" ? theme.critCardBg : (status === "warn" ? theme.warnCardBg : theme.cardBg)
    border.width: (status === "crit" || status === "warn") ? 2 : 1
    border.color: status === "crit" ? "#C94A3E" : (status === "warn" ? theme.warnAmber : theme.borderCard)
    clip: true

    Theme { id: theme }

    property int ghId: 1
    property string name: "Invernadero 1"
    property string crop: "Tomate"
    property string status: "ok" // "ok", "warn", "crit"
    property string statusLabel: "Normal"
    property bool sensorLost: false
    property real temp: 23.0
    property real tempMin: 15.0
    property real tempMax: 28.0
    property int soil: 62
    property int soilMin: 40
    property int soilMax: 75
    property int airHum: 55
    property int rad: 410
    property var actuators: []
    property bool isDesktopMode: false

    signal cardClicked()

    readonly property int ventLevel: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "ventana") return actuators[i].level
        }
        return 0
    }
    readonly property int shadeLevel: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "malla") return actuators[i].level
        }
        return 0
    }
    readonly property bool pumpOn: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "bomba") return actuators[i].on
        }
        return false
    }
    readonly property bool heatOn: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "calef") return actuators[i].on
        }
        return false
    }
    readonly property int manualCount: {
        var c = 0
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].mode === "Manual") c++
        }
        return c
    }

    readonly property string tempStatus: sensorLost ? "warn" : (temp < 5 ? "crit" : ((temp < tempMin || temp > tempMax) ? "warn" : "ok"))
    readonly property string soilStatus: (soil < soilMin || soil > soilMax) ? "warn" : "ok"

    readonly property string stripKind: {
        if (sensorLost) return "dry"
        if (status === "crit") return "frost"
        if (status === "warn") return "dry"
        if (pumpOn) return "watering"
        return "default"
    }
    readonly property color stripBg: stripKind === "watering" ? theme.blueBg : (stripKind === "dry" ? theme.warnStripBg : (stripKind === "frost" ? theme.critBannerBg : theme.cardSoft))
    readonly property color stripBorder: stripKind === "watering" ? theme.blueBorder : (stripKind === "dry" ? "#EAD6B5" : (stripKind === "frost" ? "#E8C2BE" : "#E5E0D5"))
    readonly property color stripTextCol: stripKind === "watering" ? theme.blueText : (stripKind === "dry" ? "#8A560F" : (stripKind === "frost" ? "#A6271C" : theme.textMedium))
    readonly property string stripIconName: {
        if (sensorLost || status === "warn") return "warn"
        if (status === "crit") return heatOn ? "heat" : "frost"
        if (pumpOn) return "water"
        return "sun"
    }
    readonly property string stripMessage: {
        var base = "Radiación " + rad + " W/m²"
        if (sensorLost) base = "Sin datos · Sensor desconectado"
        else if (status === "crit") base = heatOn ? "Calefacción encendida · Recuperando" : "Calefacción apagada · Bajo 5 °C"
        else if (status === "warn") base = "Suelo seco · Revisar riego"
        else if (pumpOn) base = "Riego activo · " + rad + " W/m²"
        return manualCount > 0 ? (manualCount + " en Manual · " + base) : base
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1. Cubierta arquitectónica a todo el ancho (62px)
        RoofSchematic {
            Layout.fillWidth: true
            Layout.preferredHeight: 62
            status: root.status
            ventLevel: root.ventLevel
            shadeLevel: root.shadeLevel
        }

        // 2. Cuerpo de la tarjeta
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 15
            Layout.rightMargin: 15
            Layout.topMargin: 10
            Layout.bottomMargin: 10
            spacing: 6

            // Cabecera: título, cultivo, badges a la izquierda + SVG botánico limpio 52x52 a la derecha
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: root.name
                        font.family: theme.fontSerif
                        font.pixelSize: 17
                        font.bold: true
                        color: theme.textPrimary
                    }
                    Text {
                        text: root.crop
                        font.pixelSize: 12
                        color: theme.textMuted
                    }
                    Row {
                        topPadding: 3
                        spacing: 5
                        Rectangle {
                            radius: 999
                            color: root.status === "crit" ? theme.critBg : (root.status === "warn" ? theme.warnBg : theme.badgeOkBg)
                            implicitHeight: 24
                            implicitWidth: stRow.implicitWidth + 18
                            Row {
                                id: stRow
                                anchors.centerIn: parent
                                spacing: 5
                                SvgIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 12
                                    height: 12
                                    iconName: root.status === "ok" ? "check" : root.status
                                    color: root.status === "crit" ? theme.critText : (root.status === "warn" ? theme.warnText : theme.badgeOkText)
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: root.statusLabel
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: root.status === "crit" ? theme.critText : (root.status === "warn" ? theme.warnText : theme.badgeOkText)
                                }
                            }
                        }

                        Rectangle {
                            visible: root.manualCount > 0
                            radius: 999
                            color: theme.manualBg
                            implicitHeight: 24
                            implicitWidth: manRow.implicitWidth + 16
                            Row {
                                id: manRow
                                anchors.centerIn: parent
                                spacing: 4
                                SvgIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 11
                                    height: 11
                                    iconName: "hand"
                                    color: theme.manualText
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Manual"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: theme.manualText
                                }
                            }
                        }
                    }
                }

                SvgIcon {
                    width: 52
                    height: 52
                    iconName: root.crop
                }
            }

            Item { Layout.fillHeight: true }

            // Bloque 1: TEMP. INTERIOR apilado en vertical a todo el ancho
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.alignment: Qt.AlignBottom
                        text: "TEMP. INTERIOR"
                        font.pixelSize: 11
                        font.bold: true
                        color: theme.textMuted
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.sensorLost ? "--,-°" : (root.temp.toFixed(1).replace(".", ",") + "°")
                        font.pixelSize: root.isDesktopMode ? 46 : 42
                        font.bold: true
                        lineHeight: 0.94
                        color: root.sensorLost ? theme.textMuted : (root.tempStatus === "crit" ? theme.critText : (root.tempStatus === "warn" ? theme.warnText : theme.textPrimary))
                    }
                }

                PrecisionRangeBar {
                    Layout.fillWidth: true
                    value: root.sensorLost ? 0 : root.temp
                    minOpt: root.tempMin
                    maxOpt: root.tempMax
                    scaleMin: 0
                    scaleMax: 36
                    dangerMax: 5
                    sensorLost: root.sensorLost
                    status: root.tempStatus
                    scaleLabels: [root.sensorLost ? "Sin señal" : "0°", root.tempMin + "°", root.tempMax + "°", "36°C"]
                }
            }

            Item { Layout.preferredHeight: 4 }

            // Bloque 2: HUMEDAD SUELO apilado en vertical a todo el ancho
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.alignment: Qt.AlignBottom
                        text: "HUMEDAD SUELO"
                        font.pixelSize: 11
                        font.bold: true
                        color: theme.textMuted
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.soil + "%"
                        font.pixelSize: root.isDesktopMode ? 46 : 42
                        font.bold: true
                        lineHeight: 0.94
                        color: root.soilStatus === "warn" ? theme.warnText : theme.textPrimary
                    }
                }

                PrecisionRangeBar {
                    Layout.fillWidth: true
                    value: root.soil
                    minOpt: root.soilMin
                    maxOpt: root.soilMax
                    scaleMin: 0
                    scaleMax: 100
                    dangerMax: -1
                    sensorLost: false
                    status: root.soilStatus
                    scaleLabels: ["0%", root.soilMin + "%", root.soilMax + "%", "100%"]
                }
            }

            Item { Layout.fillHeight: true }
        }

        // 3. Pie semántico inferior (38px)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            color: root.stripBg

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: root.stripBorder
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15
                anchors.rightMargin: 15

                Row {
                    Layout.fillWidth: true
                    spacing: 7
                    SvgIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        iconName: root.stripIconName
                        color: root.stripTextCol
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.stripMessage
                        font.pixelSize: 12
                        font.bold: true
                        color: root.stripTextCol
                        elide: Text.ElideRight
                    }
                }

                Text {
                    text: "›"
                    font.pixelSize: 16
                    font.bold: true
                    color: root.stripTextCol
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.cardClicked()
    }
}
