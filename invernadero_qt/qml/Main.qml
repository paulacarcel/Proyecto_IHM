import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import "components"
import "views"
import "dialogs"

ApplicationWindow {
    id: appWindow
    visible: true
    width: 1024
    height: 642
    minimumWidth: 1024
    minimumHeight: 642
    title: "Invernadero Automatizado · Sinóptico Botánico (Entrega 4)"
    color: theme.bgOuter

    Theme { id: theme }

    // ================= ESTADO SIMULADO DEL PROTOTIPO =================
    property string scenario: "incidents"    // "normal", "incidents", "nodata"
    property bool isDesktopMode: false
    property string activeView: "supervision" // "supervision", "detail", "alarmas", "emergencia", "programacion", "historicos"
    property int detailTab: 0                 // 0: Sensores, 1: Actuadores
    property int progTab: 0                   // 0: Riego, 1: Clima y sombreo
    property int selectedGhId: 2
    property string activeActuatorKey: ""
    property bool isSupervisor: false
    property string pendingRouteAfterPin: ""
    property string pendingViewIfDirty: ""
    property int pendingGhIfDirty: -1

    property var greenhouses: []
    property var alarms: []
    property var actionLog: []
    property int selectedAlarmId: 1
    property string alarmFilter: "Todas"

    // Emergencia calefacción (Invernadero 2)
    property bool emergHeatingOn: false
    property bool emergManual: true
    property bool emergSending: false
    property real emergTemp: 1.8
    property var emergHistory: [3.4, 2.9, 2.4, 2.0, 1.8]

    // Programación
    property int progGhId: 1
    property bool progDirty: false
    property int progBaseTemp: 22
    property int progHumMin: 35
    property int progAguaMm: 4
    property int progTempMinRiego: 15
    property string progTemporada: "Invierno"
    property string progHorario: "09:00 – 14:00"
    property int progTempObj: 22
    property int progLuzMax: 600

    // Toast y timer simulado de envío (650 ms como en HTML)
    property string toastText: ""
    property string pendingCmdKind: ""
    property int pendingCmdGhId: 2
    property string pendingCmdKey: ""
    property int pendingCmdLevel: 0
    property bool pendingCmdOn: false

    readonly property int critCount: {
        var c = 0
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active && alarms[i].level === "crit") c++
        }
        return c
    }

    readonly property int warnCount: {
        var c = 0
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active && alarms[i].level === "warn") c++
        }
        return c
    }

    readonly property int railTabIndex: {
        if (activeView === "alarmas" || activeView === "emergencia") return 1
        if (activeView === "programacion") return 2
        if (activeView === "historicos") return 3
        return 0
    }

    readonly property var selectedGhObj: {
        for (var i = 0; i < greenhouses.length; i++) {
            if (greenhouses[i].id === selectedGhId) return greenhouses[i]
        }
        return greenhouses.length > 0 ? greenhouses[0] : null
    }

    readonly property var activeActuatorObj: {
        if (!selectedGhObj || activeActuatorKey === "") return null
        var acts = selectedGhObj.actuators
        for (var i = 0; i < acts.length; i++) {
            if (acts[i].key === activeActuatorKey) return acts[i]
        }
        return null
    }

    readonly property string topPrimaryTitle: {
        if (activeView === "supervision") return "Finca · Supervisión general"
        if (activeView === "alarmas") return "Alarmas e incidencias"
        if (activeView === "programacion") return "Programación de riego y clima"
        if (activeView === "historicos") return "Históricos y tendencias"
        return ""
    }
    readonly property string topParentCrumb: activeView === "detail" ? "Supervisión" : (activeView === "emergencia" ? "Alarmas" : "")
    readonly property string topChildCrumb: {
        if (activeView === "detail" && selectedGhObj) return selectedGhObj.name + " · " + selectedGhObj.crop
        if (activeView === "emergencia") return "Calefacción de emergencia"
        return ""
    }

    readonly property real hmiBaseW: isDesktopMode ? 1066.0 : 1024.0
    readonly property real hmiBaseH: 600.0
    readonly property real stageScale: Math.max(0.75, Math.min(stage.width / hmiBaseW, stage.height / hmiBaseH))

    Component.onCompleted: loadScenario("incidents")

    function showToast(msg) {
        toastText = msg
        toastTimer.restart()
    }

    Timer { id: toastTimer; interval: 2500; onTriggered: appWindow.toastText = "" }

    Timer {
        id: cmdDelayTimer
        interval: 650
        onTriggered: {
            if (appWindow.pendingCmdKind === "level") {
                appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, function(a, g) {
                    a.sending = false
                    a.level = appWindow.pendingCmdLevel
                    a.on = (appWindow.pendingCmdLevel > 0)
                    var txt = appWindow.actuatorStateText(a)
                    appWindow.addActionLog("Inv. " + g.id, a.name + ": " + txt, "Ajuste inmediato en modo " + a.mode, "Manual")
                    appWindow.showToast(a.name + ": confirmado (" + txt + ")")
                })
            } else if (appWindow.pendingCmdKind === "toggle") {
                appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, function(a, g) {
                    a.sending = false
                    a.on = appWindow.pendingCmdOn
                    var txt = appWindow.actuatorStateText(a)
                    appWindow.addActionLog("Inv. " + g.id, a.name + ": " + txt, "Accionamiento inmediato en modo " + a.mode, "Manual")
                    appWindow.showToast(a.name + ": confirmado (" + txt + ")")
                })
            } else if (appWindow.pendingCmdKind === "extra_irr") {
                appWindow.finishExtraIrrigation(appWindow.pendingCmdGhId, appWindow.progAguaMm)
            } else if (appWindow.pendingCmdKind === "emerg_toggle") {
                appWindow.emergSending = false
                appWindow.emergHeatingOn = appWindow.pendingCmdOn
                appWindow.applyActuatorUpdate(2, "calef", function(a) {
                    a.on = appWindow.emergHeatingOn
                    a.mode = appWindow.emergManual ? "Manual" : "Auto"
                })
                appWindow.addActionLog(
                    "Inv. 2",
                    appWindow.emergHeatingOn ? "Calefacción emergencia encendida" : "Calefacción emergencia apagada",
                    "Modo " + (appWindow.emergManual ? "Manual" : "Auto") + " · Temp actual " + appWindow.emergTemp.toFixed(1).replace(".", ",") + " °C",
                    "Emergencia"
                )
                appWindow.showToast(appWindow.emergHeatingOn ? "Calefacción encendida y confirmada" : "Calefacción apagada")
            }
            appWindow.pendingCmdKind = ""
        }
    }

    function actuatorStateText(a) {
        if (a.key === "ventana") return a.level === 0 ? "Cerrada (0%)" : (a.level === 50 ? "Media (50%)" : "Abierta (100%)")
        if (a.key === "malla") return a.level === 0 ? "Recogida (0%)" : (a.level === 50 ? "Parcial (50%)" : "Desplegada (100%)")
        return a.on ? a.labelOn : a.labelOff
    }

    function nowTimeStr() {
        var d = new Date()
        var hh = (d.getHours() < 10 ? "0" : "") + d.getHours()
        var mm = (d.getMinutes() < 10 ? "0" : "") + d.getMinutes()
        return hh + ":" + mm
    }

    function addActionLog(ghLabel, title, detail, src) {
        var list = actionLog.slice(0)
        list.unshift({
            id: Date.now() + Math.random(),
            time: nowTimeStr(),
            gh: ghLabel,
            title: title,
            detail: detail,
            source: src || "Manual"
        })
        actionLog = list
    }

    function loadScenario(mode) {
        scenario = mode
        var isInc = (mode === "incidents")
        var isNoData = (mode === "nodata")

        greenhouses = [
            {
                id: 1, name: "Invernadero 1", crop: "Tomate", status: "ok", statusLabel: "Normal", sensorLost: false,
                temp: 23.0, tempMin: 15, tempMax: 28, spark: [19.5, 20.2, 21.0, 21.8, 22.5, 23.0],
                soil: 62, soilMin: 40, soilMax: 75, airHum: 55, rad: 410, radPhase: "Subida",
                actuators: [
                    { key: "bomba", icon: "water", name: "Bomba de riego", on: true, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 },
                    { key: "valvula", icon: "valve", name: "Válvula de riego", on: true, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false, level: 0 },
                    { key: "ventana", icon: "vent", name: "Ventana cenital", on: false, level: 0, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false },
                    { key: "malla", icon: "shade", name: "Malla sombreo", on: false, level: 0, labelOn: "Desplegada", labelOff: "Recogida", mode: "Auto", sending: false },
                    { key: "calef", icon: "heat", name: "Calefacción", on: false, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 }
                ]
            },
            {
                id: 2, name: "Invernadero 2", crop: "Lechuga",
                status: isInc ? "crit" : "ok", statusLabel: isInc ? "Helada" : "Normal", sensorLost: false,
                temp: isInc ? 1.8 : 19.5, tempMin: 12, tempMax: 24,
                spark: isInc ? [6.2, 4.8, 3.6, 2.7, 2.1, 1.8] : [17.2, 17.8, 18.1, 18.6, 19.0, 19.5],
                soil: 58, soilMin: 40, soilMax: 75, airHum: isInc ? 78 : 60, rad: 395, radPhase: "Subida",
                actuators: [
                    { key: "bomba", icon: "water", name: "Bomba de riego", on: false, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 },
                    { key: "valvula", icon: "valve", name: "Válvula de riego", on: false, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false, level: 0 },
                    { key: "ventana", icon: "vent", name: "Ventana cenital", on: false, level: 0, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false },
                    { key: "malla", icon: "shade", name: "Malla sombreo", on: false, level: 0, labelOn: "Desplegada", labelOff: "Recogida", mode: "Auto", sending: false },
                    { key: "calef", icon: "heat", name: "Calefacción", on: false, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 }
                ]
            },
            {
                id: 3, name: "Invernadero 3", crop: "Pimiento",
                status: isNoData ? "warn" : (isInc ? "warn" : "ok"),
                statusLabel: isNoData ? "Sin datos" : (isInc ? "Suelo seco" : "Normal"),
                sensorLost: isNoData,
                temp: isNoData ? 0.0 : 24.2, tempMin: 16, tempMax: 30,
                spark: isNoData ? [] : [20.1, 21.0, 22.0, 22.8, 23.6, 24.2],
                soil: isInc ? 31 : 65, soilMin: 40, soilMax: 75, airHum: 52, rad: 420, radPhase: "Pico",
                actuators: [
                    { key: "bomba", icon: "water", name: "Bomba de riego", on: !isInc, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 },
                    { key: "valvula", icon: "valve", name: "Válvula de riego", on: !isInc, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false, level: 0 },
                    { key: "ventana", icon: "vent", name: "Ventana cenital", on: true, level: 100, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false },
                    { key: "malla", icon: "shade", name: "Malla sombreo", on: false, level: 0, labelOn: "Desplegada", labelOff: "Recogida", mode: "Auto", sending: false },
                    { key: "calef", icon: "heat", name: "Calefacción", on: false, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 }
                ]
            }
        ]

        var resolvedDefaults = [
            {
                id: 5, level: "info", levelLabel: "RESUELTA", title: "Riego nocturno por bajada de humedad",
                ghId: 1, crop: "Tomate", time: "02:35", ack: true, active: false,
                cause: "Descenso puntual de humedad del suelo al 37 % antes del horario programado.",
                risk: "Posible deshidratación ligera si la radiación sube al amanecer.",
                action: "Lanzar ciclo breve de riego extraordinario y verificar sensor.",
                resolution: "Solucionado mediante riego manual extraordinario de 4 mm; humedad restablecida al 62 %."
            },
            {
                id: 4, level: "info", levelLabel: "RESUELTA", title: "Ajuste menor de ventana aplicado",
                ghId: 1, crop: "Tomate", time: "01:50", ack: true, active: false,
                cause: "Exceso puntual de humedad ambiental nocturna (79 % HR).",
                risk: "Sin riesgo inmediato. Riesgo menor de condensación.",
                action: "Ventilación breve automática hasta estabilizar humedad.",
                resolution: "Solucionado con apertura de ventana cenital al 50 % durante 20 min hasta estabilizar en 55 % HR."
            }
        ]

        if (isInc) {
            alarms = [
                {
                    id: 1, level: "crit", levelLabel: "CRÍTICA", title: "Helada en Invernadero 2",
                    ghId: 2, crop: "Lechuga", time: "04:12", ack: false, active: true,
                    cause: "La temperatura interior (1,8 °C) ha caído por debajo del mínimo seguro (5,0 °C).",
                    risk: "Pérdida de la cosecha de lechuga por congelación.",
                    action: "Activar la calefacción en modo emergencia y comprobar cierre de ventanas.",
                    resolution: ""
                },
                {
                    id: 2, level: "warn", levelLabel: "AVISO PREVIO", title: "Suelo seco en Invernadero 3",
                    ghId: 3, crop: "Pimiento", time: "06:45", ack: false, active: true,
                    cause: "La humedad del suelo ha bajado al 31 % (mínimo recomendado: 40 %).",
                    risk: "Estrés hídrico antes del pico de radiación.",
                    action: "Lanzar riego manual en el momento o ajustar programación.",
                    resolution: ""
                },
                {
                    id: 3, level: "warn", levelLabel: "AVISO PREVIO", title: "Tendencia térmica baja en Inv. 1",
                    ghId: 1, crop: "Tomate", time: "03:40", ack: false, active: true,
                    cause: "Descenso nocturno sostenido detectado.",
                    risk: "Posible enfriamiento si continúa bajando.",
                    action: "Vigilar consigna mínima en Programación.",
                    resolution: ""
                }
            ].concat(resolvedDefaults)
        } else if (isNoData) {
            alarms = [
                {
                    id: 6, level: "warn", levelLabel: "AVISO PREVIO", title: "Sensor de temperatura sin datos en Inv. 3",
                    ghId: 3, crop: "Pimiento", time: "08:15", ack: false, active: true,
                    cause: "Pérdida de comunicación con la sonda térmica interior de Invernadero 3.",
                    risk: "Regulación automática de clima retenida hasta restablecer lectura.",
                    action: "Revisar cableado/sonda y no usar la última cifra congelada como válida.",
                    resolution: ""
                }
            ].concat(resolvedDefaults)
        } else {
            alarms = resolvedDefaults
        }

        selectedAlarmId = alarms[0].id
        actionLog = [
            { id: 1, time: "02:35", gh: "Inv. 1", title: "Riego extraordinario (4 mm)", detail: "Humedad suelo restablecida al 62 %", source: "Manual" },
            { id: 2, time: "01:50", gh: "Inv. 1", title: "Ventana cenital al 50 %", detail: "Ventilación puntual por humedad nocturna", source: "Auto" }
        ]
        emergTemp = isInc ? 1.8 : 19.5
        emergHeatingOn = false
        emergManual = true
        emergHistory = isInc ? [3.4, 2.9, 2.4, 2.0, 1.8] : [18.5, 18.8, 19.0, 19.3, 19.5]
    }

    function setResolution(desktop) {
        isDesktopMode = desktop
        if (desktop) {
            keypadDialog.close()
            var scrW = (appWindow.Screen && appWindow.Screen.desktopAvailableWidth > 0)
                       ? appWindow.Screen.desktopAvailableWidth : 1440
            var scrH = (appWindow.Screen && appWindow.Screen.desktopAvailableHeight > 0)
                       ? appWindow.Screen.desktopAvailableHeight : 900
            var maxW = Math.max(1066, Math.min(1920, scrW - 24))
            var maxH = Math.max(642, Math.min(1122, scrH - 24))
            var targetW = maxW
            var targetH = Math.round(targetW * 600.0 / 1066.0) + 42
            if (targetH > maxH) {
                targetH = maxH
                targetW = Math.max(1066, Math.round((targetH - 42) * 1066.0 / 600.0))
            }
            appWindow.width = targetW
            appWindow.height = targetH
            if (scrW > targetW) appWindow.x = Math.round((scrW - targetW) / 2)
            if (scrH > targetH) appWindow.y = Math.round((scrH - targetH) / 2)
        } else {
            appWindow.width = 1024
            appWindow.height = 642
        }
    }

    function navigateTo(view, ghId) {
        if (activeView === "programacion" && view !== "programacion" && progDirty) {
            pendingViewIfDirty = view
            pendingGhIfDirty = (ghId !== undefined) ? ghId : -1
            confirmDialog.openWith(
                "Cambios sin guardar",
                "Tienes modificaciones pendientes en Programación. ¿Descartar cambios y salir?",
                "Descartar y salir",
                "discard_prog"
            )
            return
        }
        if (view === "programacion" && !isSupervisor) {
            pendingRouteAfterPin = "programacion"
            pinDialog.open()
            return
        }
        if (ghId !== undefined && ghId >= 1) selectedGhId = ghId
        activeView = view
    }

    function applyActuatorUpdate(ghId, actKey, updater) {
        var nextGhs = greenhouses.slice(0)
        for (var i = 0; i < nextGhs.length; i++) {
            if (nextGhs[i].id === ghId) {
                var g = Object.assign({}, nextGhs[i])
                var acts = g.actuators.slice(0)
                for (var j = 0; j < acts.length; j++) {
                    if (acts[j].key === actKey) {
                        var a = Object.assign({}, acts[j])
                        updater(a, g)
                        acts[j] = a
                    }
                }
                g.actuators = acts
                nextGhs[i] = g
            }
        }
        greenhouses = nextGhs
    }

    function finishExtraIrrigation(ghId, mm) {
        var nextGhs = greenhouses.slice(0)
        var newSoilVal = 62
        var prevSoilVal = 31
        for (var i = 0; i < nextGhs.length; i++) {
            if (nextGhs[i].id === ghId) {
                var g = Object.assign({}, nextGhs[i])
                prevSoilVal = g.soil
                newSoilVal = Math.min(82, g.soil + 14)
                g.soil = newSoilVal
                if (g.soil >= g.soilMin && g.status === "warn") {
                    g.status = "ok"
                    g.statusLabel = "Normal"
                }
                var acts = g.actuators.slice(0)
                for (var j = 0; j < acts.length; j++) {
                    if (acts[j].key === "bomba" || acts[j].key === "valvula") {
                        var a = Object.assign({}, acts[j])
                        a.sending = false; a.on = true; a.mode = "Manual"
                        acts[j] = a
                    }
                }
                g.actuators = acts
                nextGhs[i] = g
            }
        }
        greenhouses = nextGhs

        var nextAlarms = alarms.slice(0)
        for (var k = 0; k < nextAlarms.length; k++) {
            if (nextAlarms[k].ghId === ghId && nextAlarms[k].id === 2 && nextAlarms[k].active) {
                var al = Object.assign({}, nextAlarms[k])
                al.active = false
                al.ack = true
                al.level = "info"
                al.levelLabel = "RESUELTA"
                al.resolution = "Solucionado mediante riego manual extraordinario de " + mm + " mm (suelo pasó de " + prevSoilVal + "% a " + newSoilVal + "%)."
                nextAlarms[k] = al
            }
        }
        alarms = nextAlarms
        addActionLog("Inv. " + ghId, "Riego extraordinario (" + mm + " mm)", "Suelo de " + prevSoilVal + "% a " + newSoilVal + "% · Bomba y válvula abiertas", "Manual")
        showToast("Riego de " + mm + " mm confirmado en Inv. " + ghId + " (" + newSoilVal + "%)")
    }

    function ackAlarm(alarmId) {
        var next = alarms.slice(0)
        for (var i = 0; i < next.length; i++) {
            if (next[i].id === alarmId && !next[i].ack) {
                var a = Object.assign({}, next[i])
                a.ack = true
                next[i] = a
                addActionLog("Inv. " + a.ghId, "Alarma reconocida: " + a.title, "Aviso acústico silenciado por operario", "Alarma")
            }
        }
        alarms = next
        showToast("Alarma reconocida · Sonido silenciado")
    }

    function simulateEmergRise() {
        var nextT = Math.min(9.5, Math.round((emergTemp + 2.0) * 10) / 10)
        emergTemp = nextT
        var hist = emergHistory.slice(0)
        hist.push(nextT)
        if (hist.length > 7) hist.shift()
        emergHistory = hist

        var nextGhs = greenhouses.slice(0)
        for (var i = 0; i < nextGhs.length; i++) {
            if (nextGhs[i].id === 2) {
                var g = Object.assign({}, nextGhs[i])
                g.temp = nextT
                g.spark = hist.slice(Math.max(0, hist.length - 6))
                if (nextT >= 5.0) { g.status = "ok"; g.statusLabel = "Normal" }
                nextGhs[i] = g
            }
        }
        greenhouses = nextGhs
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Barra superior discreta del estudio (1024x600 / Escritorio 1920x1080 + escenarios)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            color: theme.bgBar

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Rectangle {
                    radius: 999
                    color: "#2D4A35"
                    implicitHeight: 24
                    implicitWidth: envTag.implicitWidth + 16
                    Text { id: envTag; anchors.centerIn: parent; text: "Entrega 4"; font.pixelSize: 12; font.bold: true; color: "#E7EFE8" }
                }

                Row {
                    spacing: 4
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 118; radius: 6
                        color: !appWindow.isDesktopMode ? "#F4F1EA" : "#24221F"
                        Text { anchors.centerIn: parent; text: "Panel 1024×600"; font.pixelSize: 12; font.bold: true; color: !appWindow.isDesktopMode ? "#151412" : "#BDB7AA" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: appWindow.setResolution(false) }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 138; radius: 6
                        color: appWindow.isDesktopMode ? "#F4F1EA" : "#24221F"
                        Text { anchors.centerIn: parent; text: "Escritorio 1920×1080"; font.pixelSize: 12; font.bold: true; color: appWindow.isDesktopMode ? "#151412" : "#BDB7AA" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: appWindow.setResolution(true) }
                    }
                }

                Item { Layout.fillWidth: true }

                Row {
                    spacing: 4
                    Repeater {
                        model: [
                            { key: "normal", label: "Normal" },
                            { key: "incidents", label: "Incidencias" },
                            { key: "nodata", label: "Sensor sin datos" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isSel: appWindow.scenario === modelData.key
                            implicitHeight: 28; implicitWidth: scLbl.implicitWidth + 18; radius: 6
                            color: isSel ? "#F4F1EA" : "#24221F"
                            Text { id: scLbl; anchors.centerIn: parent; text: modelData.label; font.pixelSize: 12; font.bold: true; color: isSel ? "#151412" : "#BDB7AA" }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    appWindow.loadScenario(modelData.key)
                                    appWindow.showToast(modelData.key === "incidents" ? "Escenario con incidencias cargado" : (modelData.key === "nodata" ? "Simulación: sensor sin datos en Inv. 3" : "Escenario todo Normal cargado"))
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    implicitHeight: 28; implicitWidth: 114; radius: 6
                    color: "#5A241F"; border.color: "#D96B5F"; border.width: 1
                    Text { anchors.centerIn: parent; text: "Simular Helada"; font.pixelSize: 12; font.bold: true; color: "#FAD9D5" }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { appWindow.loadScenario("incidents"); alarmaCriticaDialog.open() }
                    }
                }
            }
        }

        // Escenario HMI centrado (1024x600 o 1066x600 16:9 proporcional)
        Item {
            id: stage
            Layout.fillWidth: true
            Layout.fillHeight: true

            Rectangle {
                id: hmiFrame
                width: appWindow.hmiBaseW
                height: appWindow.hmiBaseH
                anchors.centerIn: parent
                radius: 14
                color: theme.bgCanvas
                border.color: theme.borderCard
                border.width: 1
                clip: true

                transform: Scale {
                    origin.x: hmiFrame.width / 2
                    origin.y: hmiFrame.height / 2
                    xScale: appWindow.stageScale
                    yScale: appWindow.stageScale
                }

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    // Barra lateral izquierda fina (88px)
                    NavigationRail {
                        Layout.fillHeight: true
                        currentTab: appWindow.railTabIndex
                        isSupervisor: appWindow.isSupervisor
                        activeAlarmCount: appWindow.critCount + appWindow.warnCount
                        hasCriticalAlarm: appWindow.critCount > 0

                        onTabSelected: function(idx) {
                            if (idx === 0) appWindow.navigateTo("supervision")
                            else if (idx === 1) appWindow.navigateTo("alarmas")
                            else if (idx === 2) appWindow.navigateTo("programacion")
                            else if (idx === 3) appWindow.navigateTo("historicos")
                        }
                        onRoleClicked: {
                            if (appWindow.isSupervisor) {
                                appWindow.isSupervisor = false
                                if (appWindow.activeView === "programacion" && !appWindow.progDirty) {
                                    appWindow.navigateTo("supervision")
                                }
                                appWindow.showToast("Sesión cerrada (modo Operario)")
                            } else {
                                appWindow.pendingRouteAfterPin = ""
                                pinDialog.open()
                            }
                        }
                        onHelpClicked: helpDialog.open()
                    }

                    // Cuerpo derecho: TopBar global única + Vistas
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        TopBar {
                            Layout.fillWidth: true
                            primaryTitle: appWindow.topPrimaryTitle
                            parentCrumb: appWindow.topParentCrumb
                            childCrumb: appWindow.topChildCrumb
                            critCount: appWindow.critCount
                            warnCount: appWindow.warnCount

                            onParentCrumbClicked: {
                                if (appWindow.activeView === "detail") appWindow.navigateTo("supervision")
                                else if (appWindow.activeView === "emergencia") appWindow.navigateTo("alarmas")
                            }
                            onAlertPillClicked: appWindow.navigateTo("alarmas")
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            // 1. SUPERVISION NIVEL 1
                            SupervisionView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "supervision"
                                greenhouses: appWindow.greenhouses
                                alarms: appWindow.alarms
                                isDesktopMode: appWindow.isDesktopMode

                                onSelectGreenhouse: function(ghId) {
                                    appWindow.navigateTo("detail", ghId)
                                }
                                onHandleBannerAlarm: function(alarmId, isCritFrost) {
                                    if (isCritFrost) {
                                        appWindow.ackAlarm(1)
                                        appWindow.navigateTo("emergencia")
                                    } else {
                                        appWindow.selectedAlarmId = alarmId
                                        appWindow.navigateTo("alarmas")
                                    }
                                }
                            }

                            // 2. DETALLE INVERNADERO NIVEL 2
                            DetalleView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "detail"
                                greenhouses: appWindow.greenhouses
                                selectedGhId: appWindow.selectedGhId
                                detailTab: appWindow.detailTab

                                onBackClicked: appWindow.navigateTo("supervision")
                                onSelectGreenhouse: function(ghId) { appWindow.navigateTo("detail", ghId) }
                                onTabChanged: function(tabIdx) { appWindow.detailTab = tabIdx }
                                onActuatorTileClicked: function(actKey) {
                                    appWindow.activeActuatorKey = actKey
                                    actuatorDialog.open()
                                }
                            }

                            // 3. ALARMAS E INCIDENCIAS
                            AlarmasView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "alarmas"
                                alarms: appWindow.alarms
                                selectedAlarmId: appWindow.selectedAlarmId
                                alarmFilter: appWindow.alarmFilter

                                onSelectAlarm: function(id) { appWindow.selectedAlarmId = id }
                                onFilterChanged: function(f) { appWindow.alarmFilter = f }
                                onAcknowledgeAlarm: function(id) { appWindow.ackAlarm(id) }
                                onOpenHeatingEmergency: function(id) {
                                    appWindow.ackAlarm(id)
                                    appWindow.navigateTo("emergencia")
                                }
                                onOpenGreenhouseDetail: function(ghId) { appWindow.navigateTo("detail", ghId) }
                            }

                            // 4. CONTROL EMERGENCIA CALEFACCION
                            ControlCalefaccionView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "emergencia"
                                heatingOn: appWindow.emergHeatingOn
                                manualMode: appWindow.emergManual
                                sending: appWindow.emergSending
                                currentTemp: appWindow.emergTemp
                                tempHistory: appWindow.emergHistory

                                onBackClicked: appWindow.navigateTo("alarmas")
                                onToggleHeatingClicked: {
                                    if (appWindow.emergHeatingOn && appWindow.emergTemp < 5.0) {
                                        confirmDialog.openWith(
                                            "Riesgo de helada",
                                            "La temperatura sigue bajo 5,0 °C. ¿Seguro que quieres apagar la calefacción?",
                                            "Sí, apagar",
                                            "emerg_off"
                                        )
                                    } else {
                                        appWindow.emergSending = true
                                        appWindow.pendingCmdKind = "emerg_toggle"
                                        appWindow.pendingCmdOn = !appWindow.emergHeatingOn
                                        cmdDelayTimer.restart()
                                    }
                                }
                                onSimulateRiseClicked: appWindow.simulateEmergRise()
                                onReturnAutoClicked: {
                                    appWindow.emergManual = false
                                    appWindow.applyActuatorUpdate(2, "calef", function(a) { a.mode = "Auto" })
                                    appWindow.addActionLog("Inv. 2", "Calefacción devuelta a Automático", "Temperatura segura alcanzada (" + appWindow.emergTemp.toFixed(1).replace(".", ",") + " °C)", "Auto")
                                    appWindow.showToast("Calefacción devuelta a Automático")
                                }
                                onCloseEmergencyClicked: {
                                    var next = appWindow.alarms.slice(0)
                                    for (var i = 0; i < next.length; i++) {
                                        if (next[i].id === 1) {
                                            var a = Object.assign({}, next[i])
                                            a.active = false; a.ack = true; a.level = "info"; a.levelLabel = "RESUELTA"
                                            a.resolution = "Solucionado activando calefacción manual de emergencia hasta alcanzar " + appWindow.emergTemp.toFixed(1).replace(".", ",") + " °C y devolviendo el sistema a Automático."
                                            next[i] = a
                                        }
                                    }
                                    appWindow.alarms = next
                                    appWindow.addActionLog("Inv. 2", "Alarma de helada cerrada", "Cierre verificado a " + appWindow.emergTemp.toFixed(1).replace(".", ",") + " °C", "Emergencia")
                                    appWindow.showToast("Emergencia cerrada y guardada en histórico")
                                    appWindow.navigateTo("supervision")
                                }
                            }

                            // 5. PROGRAMACION
                            ProgramacionView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "programacion"
                                greenhouses: appWindow.greenhouses
                                progGhId: appWindow.progGhId
                                progTab: appWindow.progTab
                                progDirty: appWindow.progDirty
                                baseTemp: appWindow.progBaseTemp
                                humMin: appWindow.progHumMin
                                aguaMm: appWindow.progAguaMm
                                tempMinRiego: appWindow.progTempMinRiego
                                temporada: appWindow.progTemporada
                                horario: appWindow.progHorario
                                tempObj: appWindow.progTempObj
                                luzMax: appWindow.progLuzMax
                                isDesktopMode: appWindow.isDesktopMode

                                onSelectGh: function(ghId) { appWindow.progGhId = ghId }
                                onProgTabSelected: function(t) { appWindow.progTab = t }
                                onRequestKeypad: function(k, title, unit, cur, mn, mx) {
                                    keypadDialog.openField(k, title, unit, cur, mn, mx)
                                }
                                onFieldEdited: function(k, v) {
                                    if (k === "humMin") appWindow.progHumMin = v
                                    else if (k === "aguaMm") appWindow.progAguaMm = v
                                    else if (k === "tempMinRiego") appWindow.progTempMinRiego = v
                                    else if (k === "tempObj") appWindow.progTempObj = v
                                    else if (k === "luzMax") appWindow.progLuzMax = v
                                    appWindow.progDirty = true
                                }
                                onTemporadaSelected: function(t) { appWindow.progTemporada = t; appWindow.progDirty = true }
                                onHorarioSelected: function(h) { appWindow.progHorario = h; appWindow.progDirty = true }
                                onQuickTempSet: function(targetT) {
                                    appWindow.progTempObj = targetT
                                    appWindow.progDirty = true
                                }
                                onRequestExtraIrrigation: function(ghId) {
                                    confirmDialog.openWith(
                                        "Riego manual extraordinario",
                                        "¿Lanzar riego extraordinario de <b>" + appWindow.progAguaMm + " mm</b> ahora en el <b>Invernadero " + ghId + "</b>?",
                                        "Lanzar riego",
                                        "extra_irr_prog"
                                    )
                                }
                                onCancelChanges: {
                                    appWindow.progTempObj = appWindow.progBaseTemp
                                    appWindow.progDirty = false
                                    appWindow.showToast("Cambios descartados")
                                }
                                onSaveRequested: {
                                    if (Math.abs(appWindow.progTempObj - appWindow.progBaseTemp) >= 10) {
                                        cambioBruscoDialog.oldTemp = appWindow.progBaseTemp
                                        cambioBruscoDialog.newTemp = appWindow.progTempObj
                                        cambioBruscoDialog.ghLabel = "Invernadero " + appWindow.progGhId
                                        cambioBruscoDialog.open()
                                    } else {
                                        appWindow.progBaseTemp = appWindow.progTempObj
                                        appWindow.progDirty = false
                                        appWindow.addActionLog("Inv. " + appWindow.progGhId, "Consignas actualizadas", "Temp obj: " + appWindow.progTempObj + " °C · Hum min: " + appWindow.progHumMin + "%", "Manual")
                                        appWindow.showToast("Consignas guardadas correctamente")
                                    }
                                }
                            }

                            // 6. HISTORICOS Y TENDENCIAS
                            HistoricosView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "historicos"
                                actionLog: appWindow.actionLog
                                onExportRequested: appWindow.showToast("Histórico exportado a CSV")
                            }

                            // Toast
                            Rectangle {
                                visible: appWindow.toastText !== ""
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottomMargin: 18
                                height: 38
                                width: toastLbl.implicitWidth + 32
                                radius: 19
                                color: "#2A2925"
                                z: 50
                                Text { id: toastLbl; anchors.centerIn: parent; text: appWindow.toastText; font.pixelSize: 13; font.bold: true; color: "#FCFBF8" }
                            }
                        }
                    }
                }

                // MODALES (contenidos en hmiFrame para escalar proporcionalmente)
                AlarmaCriticaDialog {
                    id: alarmaCriticaDialog
                    onAlarmAcknowledged: appWindow.ackAlarm(1)
                    onGoToHeating: appWindow.navigateTo("emergencia")
                }

                AccesoSupervisorDialog {
                    id: pinDialog
                    isDesktopMode: appWindow.isDesktopMode
                    onAuthenticated: {
                        appWindow.isSupervisor = true
                        var next = appWindow.pendingRouteAfterPin
                        appWindow.pendingRouteAfterPin = ""
                        if (next !== "") appWindow.navigateTo(next)
                        appWindow.showToast("Acceso concedido: Rol Supervisor")
                    }
                }

                ActuatorControlDialog {
                    id: actuatorDialog
                    ghTitle: appWindow.selectedGhObj ? (appWindow.selectedGhObj.name + " · " + appWindow.selectedGhObj.crop) : ""
                    actuator: appWindow.activeActuatorObj
                    aguaMm: appWindow.progAguaMm

                    onLevelSelected: function(lvl) {
                        var a = appWindow.activeActuatorObj
                        var g = appWindow.selectedGhObj
                        if (!a || !g || a.level === lvl) return
                        if (a.mode === "Auto") {
                            actuatorDialog.close()
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            appWindow.pendingCmdLevel = lvl
                            confirmDialog.openWith(
                                "Ajustar " + a.name + " al " + lvl + "%",
                                "<b>" + a.name + "</b> está en Automático. ¿Pasar a Manual y aplicar <b>" + lvl + "%</b> ahora en " + g.name + "?",
                                "Confirmar cambio",
                                "act_level_from_auto"
                            )
                        } else {
                            appWindow.applyActuatorUpdate(g.id, a.key, function(x) { x.sending = true })
                            appWindow.pendingCmdKind = "level"
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            appWindow.pendingCmdLevel = lvl
                            cmdDelayTimer.restart()
                        }
                    }

                    onToggleBinaryRequested: {
                        var a = appWindow.activeActuatorObj
                        var g = appWindow.selectedGhObj
                        if (!a || !g) return
                        var nextOn = !a.on
                        var word = (a.key === "bomba" || a.key === "calef") ? (nextOn ? "Encender" : "Apagar") : (nextOn ? "Abrir" : "Cerrar")
                        if (a.key === "calef" && !nextOn && g.temp < 5.0) {
                            actuatorDialog.close()
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            appWindow.pendingCmdOn = false
                            confirmDialog.openWith("Riesgo de helada", g.name + " sigue por debajo de 5,0 °C. ¿Seguro que quieres apagar la calefacción?", "Sí, apagar", "act_toggle_from_auto")
                            return
                        }
                        if (a.mode === "Auto") {
                            actuatorDialog.close()
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            appWindow.pendingCmdOn = nextOn
                            confirmDialog.openWith(word + " " + a.name.toLowerCase(), "El subsistema está en Automático. ¿Pasar a Manual y <b>" + word.toLowerCase() + "</b> ahora en " + g.name + "?", word + " ahora", "act_toggle_from_auto")
                        } else {
                            appWindow.applyActuatorUpdate(g.id, a.key, function(x) { x.sending = true })
                            appWindow.pendingCmdKind = "toggle"
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            appWindow.pendingCmdOn = nextOn
                            cmdDelayTimer.restart()
                        }
                    }

                    onExtraIrrigationRequested: {
                        var g = appWindow.selectedGhObj
                        if (!g) return
                        actuatorDialog.close()
                        appWindow.pendingCmdGhId = g.id
                        confirmDialog.openWith(
                            "Riego manual en el momento",
                            "¿Lanzar riego extraordinario de <b>" + appWindow.progAguaMm + " mm</b> ahora en <b>" + g.name + "</b> (humedad actual " + g.soil + "%)?",
                            "Lanzar riego ahora",
                            "extra_irr_modal"
                        )
                    }

                    onSwitchModeRequested: {
                        var a = appWindow.activeActuatorObj
                        var g = appWindow.selectedGhObj
                        if (!a || !g) return
                        if (a.mode === "Auto") {
                            actuatorDialog.close()
                            appWindow.pendingCmdGhId = g.id
                            appWindow.pendingCmdKey = a.key
                            confirmDialog.openWith("Pasar \"" + a.name + "\" a modo Manual", "¿Confirmas desactivar el control automático para <b>" + a.name + "</b> en " + g.name + "?", "Pasar a Manual", "act_manual_only")
                        } else {
                            appWindow.applyActuatorUpdate(g.id, a.key, function(x) { x.mode = "Auto" })
                            appWindow.addActionLog("Inv. " + g.id, a.name + " a Automático", "Control automático restablecido", "Auto")
                            appWindow.showToast(a.name + " devuelto a Automático")
                        }
                    }
                }

                CambioBruscoDialog {
                    id: cambioBruscoDialog
                    onConfirmed: {
                        appWindow.progBaseTemp = appWindow.progTempObj
                        appWindow.progDirty = false
                        appWindow.addActionLog("Inv. " + appWindow.progGhId, "Cambio brusco confirmado", "Temp objetivo: " + appWindow.progTempObj + " °C", "Manual")
                        appWindow.showToast("Cambio brusco confirmado y guardado")
                    }
                }

                ConfirmActionDialog {
                    id: confirmDialog
                    onAccepted: function(tag) {
                        if (tag === "act_manual_only") {
                            appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, function(a, g) {
                                a.mode = "Manual"
                                appWindow.addActionLog("Inv. " + g.id, a.name + " a Manual", "Control manual habilitado por operario", "Manual")
                                appWindow.showToast(a.name + " en modo Manual")
                            })
                            actuatorDialog.open()
                        } else if (tag === "act_level_from_auto") {
                            appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, function(a) { a.mode = "Manual"; a.sending = true })
                            actuatorDialog.open()
                            appWindow.pendingCmdKind = "level"
                            cmdDelayTimer.restart()
                        } else if (tag === "act_toggle_from_auto") {
                            appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, function(a) { a.mode = "Manual"; a.sending = true })
                            actuatorDialog.open()
                            appWindow.pendingCmdKind = "toggle"
                            cmdDelayTimer.restart()
                        } else if (tag === "extra_irr_modal") {
                            appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, "bomba", function(a) { a.sending = true; a.mode = "Manual" })
                            appWindow.applyActuatorUpdate(appWindow.pendingCmdGhId, "valvula", function(a) { a.sending = true; a.mode = "Manual" })
                            actuatorDialog.open()
                            appWindow.pendingCmdKind = "extra_irr"
                            cmdDelayTimer.restart()
                        } else if (tag === "extra_irr_prog") {
                            appWindow.finishExtraIrrigation(appWindow.progGhId, appWindow.progAguaMm)
                        } else if (tag === "emerg_off") {
                            appWindow.emergSending = true
                            appWindow.pendingCmdKind = "emerg_toggle"
                            appWindow.pendingCmdOn = false
                            cmdDelayTimer.restart()
                        } else if (tag === "discard_prog") {
                            appWindow.progTempObj = appWindow.progBaseTemp
                            appWindow.progDirty = false
                            var nextV = appWindow.pendingViewIfDirty
                            var nextG = appWindow.pendingGhIfDirty
                            appWindow.pendingViewIfDirty = ""
                            appWindow.pendingGhIfDirty = -1
                            appWindow.navigateTo(nextV !== "" ? nextV : "supervision", nextG >= 1 ? nextG : undefined)
                        }
                    }
                }

                KeypadDialog {
                    id: keypadDialog
                    onValueApplied: function(k, v) {
                        if (k === "humMin") appWindow.progHumMin = v
                        else if (k === "aguaMm") appWindow.progAguaMm = v
                        else if (k === "tempMinRiego") appWindow.progTempMinRiego = v
                        else if (k === "tempObj") appWindow.progTempObj = v
                        else if (k === "luzMax") appWindow.progLuzMax = v
                        appWindow.progDirty = true
                    }
                }

                HelpDialog { id: helpDialog }
            }
        }
    }
}
