import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    radius: theme.cardRadius
    color: theme.bgCard
    border.width: status === "crit" ? 2 : 1.5
    border.color: status === "crit" ? theme.critBorder : (status === "warn" ? theme.warnBorder : theme.borderDefault)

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
    property var spark: [19.5, 20.2, 21.0, 21.8, 22.5, 23.0]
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
    readonly property bool heatingOn: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "calef") return actuators[i].on
        }
        return false
    }
    readonly property bool irrigating: {
        for (var i = 0; i < actuators.length; i++) {
            if (actuators[i].key === "bomba") return actuators[i].on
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

    onSparkChanged: sparkCanvas.requestPaint()
    onSensorLostChanged: sparkCanvas.requestPaint()
    onStatusChanged: sparkCanvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        // Cabecera: icono botánico + nombre + estado
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: 38
                height: 38
                radius: 10
                color: theme.pineSoft
                border.color: theme.borderDefault
                border.width: 1
                BotanicalIcon {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    iconType: root.crop
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: root.name
                    font.family: theme.fontSerif
                    font.pixelSize: 16
                    font.bold: true
                    color: theme.textPrimary
                    elide: Text.ElideRight
                }
                Text {
                    text: root.crop
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.textSecondary
                }
            }

            Rectangle {
                radius: 999
                color: root.status === "crit" ? theme.critBg : (root.status === "warn" ? theme.warnBg : theme.pineSoft)
                border.color: root.status === "crit" ? theme.critBorder : (root.status === "warn" ? theme.warnBorder : theme.pineBorder)
                border.width: 1
                implicitHeight: 26
                implicitWidth: badgeTxt.implicitWidth + 18

                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: root.statusLabel
                    font.pixelSize: 12
                    font.bold: true
                    color: root.status === "crit" ? theme.critText : (root.status === "warn" ? theme.warnText : theme.pine)
                }
            }
        }

        // Esquemático sinóptico compacto + etiqueta "Ventana X% abierta"
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 62
            radius: 10
            color: theme.bgCardSoft
            border.color: theme.borderDefault
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10

                BotanicalIcon {
                    width: 78
                    height: 50
                    iconType: "greenhouse_roof"
                    ventLevel: root.ventLevel
                    shadeLevel: root.shadeLevel
                    heatingOn: root.heatingOn
                    irrigating: root.irrigating
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 3
                    Text {
                        text: "Ventana " + root.ventLevel + "% abierta"
                        font.pixelSize: 12
                        font.bold: true
                        color: root.ventLevel > 0 ? theme.pine : theme.textPrimary
                    }
                    Text {
                        text: "Malla " + root.shadeLevel + "% · " + (root.heatingOn ? "Calef. ON" : (root.irrigating ? "Riego ON" : "En espera"))
                        font.pixelSize: 12
                        color: root.heatingOn ? theme.critText : theme.textSecondary
                        elide: Text.ElideRight
                        width: parent.width
                    }
                }
            }
        }

        // Bloque principal KPI (Temperatura y Suelo GRANDES)
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Temperatura interior
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4

                Text {
                    text: "TEMP. INTERIOR"
                    font.pixelSize: 10
                    font.bold: true
                    color: theme.textSecondary
                }

                Row {
                    spacing: 2
                    Text {
                        text: root.sensorLost ? "--,-°" : root.temp.toFixed(1).replace(".", ",")
                        font.pixelSize: root.isDesktopMode ? 44 : 40
                        font.bold: true
                        color: root.sensorLost ? theme.warnText : (root.status === "crit" ? theme.critText : theme.textPrimary)
                        lineHeight: 0.95
                    }
                    Text {
                        visible: !root.sensorLost
                        text: "°C"
                        font.pixelSize: 16
                        font.bold: true
                        color: theme.textSecondary
                        anchors.baseline: parent.children[0].baseline
                    }
                }

                PrecisionRangeBar {
                    Layout.fillWidth: true
                    value: root.temp
                    minOpt: root.tempMin
                    maxOpt: root.tempMax
                    scaleMin: 0
                    scaleMax: 35
                    unit: "°"
                    sensorLost: root.sensorLost
                    status: root.status === "crit" ? "crit" : (root.temp < root.tempMin || root.temp > root.tempMax ? "warn" : "ok")
                }
            }

            // Divisor vertical sutil
            Rectangle {
                width: 1
                Layout.fillHeight: true
                color: theme.borderDefault
            }

            // Humedad del suelo (única por invernadero)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4

                Text {
                    text: "HUMEDAD SUELO"
                    font.pixelSize: 10
                    font.bold: true
                    color: theme.textSecondary
                }

                Row {
                    spacing: 2
                    Text {
                        text: String(root.soil)
                        font.pixelSize: root.isDesktopMode ? 44 : 40
                        font.bold: true
                        color: root.soil < root.soilMin ? theme.warnText : theme.textPrimary
                        lineHeight: 0.95
                    }
                    Text {
                        text: "%"
                        font.pixelSize: 16
                        font.bold: true
                        color: theme.textSecondary
                        anchors.baseline: parent.children[0].baseline
                    }
                }

                PrecisionRangeBar {
                    Layout.fillWidth: true
                    value: root.soil
                    minOpt: root.soilMin
                    maxOpt: root.soilMax
                    scaleMin: 0
                    scaleMax: 100
                    unit: "%"
                    sensorLost: false
                    status: root.soil < root.soilMin ? "warn" : "ok"
                }
            }
        }

        // Sparkline y lecturas secundarias
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Canvas {
                id: sparkCanvas
                width: 84
                height: 24
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    if (root.sensorLost || !root.spark || root.spark.length < 2) {
                        ctx.strokeStyle = "#C78E38"
                        ctx.lineWidth = 1.5
                        for (var x = 2; x < width - 2; x += 8) {
                            ctx.beginPath()
                            ctx.moveTo(x, height / 2)
                            ctx.lineTo(x + 4, height / 2)
                            ctx.stroke()
                        }
                        return
                    }
                    var pts = root.spark
                    var mn = pts[0], mx = pts[0]
                    for (var i = 1; i < pts.length; i++) {
                        if (pts[i] < mn) mn = pts[i]
                        if (pts[i] > mx) mx = pts[i]
                    }
                    var span = Math.max(2.0, mx - mn)
                    ctx.strokeStyle = root.status === "crit" ? "#B22A1E" : "#2D523A"
                    ctx.lineWidth = 2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    for (var j = 0; j < pts.length; j++) {
                        var px = 3 + (j / (pts.length - 1)) * (width - 6)
                        var py = height - 4 - ((pts[j] - mn) / span) * (height - 8)
                        if (j === 0) ctx.moveTo(px, py)
                        else ctx.lineTo(px, py)
                    }
                    ctx.stroke()
                }
            }

            Text {
                Layout.fillWidth: true
                text: "HR aire " + root.airHum + "% · Rad. " + root.rad + " W/m²"
                font.pixelSize: 12
                color: theme.textSecondary
                elide: Text.ElideRight
            }
        }

        // Pie de tarjeta: estado global de actuadores + affordance para Nivel 2
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            radius: 10
            color: root.manualCount > 0 ? theme.manualBg : theme.bgCardSoft
            border.color: root.manualCount > 0 ? theme.manualBorder : theme.borderDefault
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                Text {
                    Layout.fillWidth: true
                    text: root.manualCount > 0
                          ? (root.manualCount + (root.manualCount === 1 ? " actuador en MANUAL" : " actuadores en MANUAL"))
                          : "Actuadores en Automático"
                    font.pixelSize: 12
                    font.bold: true
                    color: root.manualCount > 0 ? theme.manualText : theme.textPrimary
                    elide: Text.ElideRight
                }

                Text {
                    text: "Control ›"
                    font.pixelSize: 12
                    font.bold: true
                    color: root.manualCount > 0 ? theme.manualText : theme.pine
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
