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
    title: "Invernadero Automatizado · Prototipo Navegable (Entrega 4)"
    color: theme.bgOuter

    Theme { id: theme }

    // ================= ESTADO SIMULADO DE LA MAQUETA =================
    property string scenario: "incidents"    // "normal", "incidents", "nodata"
    property bool isDesktopMode: false
    property int currentTab: 0               // 0: Supervisión, 1: Alarmas, 2: Ajustes, 3: Históricos
    property bool emergencyViewOpen: false
    property int selectedGhId: -1            // -1: Nivel 1, >=1: Nivel 2
    property int detailTab: 0
    property bool isSupervisor: false
    property int pendingTabAfterPin: -1
    property int pendingTabIfDirty: -1

    property var greenhouses: []
    property var alarms: []
    property var actionLog: []
    property int selectedAlarmId: 1
    property string alarmFilter: "Todas"

    // Estado emergencia calefacción (Invernadero 2)
    property bool emergHeatingOn: false
    property bool emergManual: true
    property bool emergSending: false
    property real emergTemp: 1.8
    property var emergHistory: [3.4, 2.9, 2.4, 2.0, 1.8]

    // Estado programación (Ajustes)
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

    // Contexto pendiente para confirmación genérica
    property int pendingActGhId: -1
    property string pendingActKey: ""
    property int pendingActLevel: -1

    // Toast informativo temporal
    property string toastText: ""

    readonly property int activeAlarmCount: {
        var c = 0
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active) c++
        }
        return c
    }

    readonly property bool hasCriticalAlarm: {
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active && alarms[i].level === "crit") return true
        }
        return false
    }

    readonly property real hmiBaseW: isDesktopMode ? 1066.0 : 1024.0
    readonly property real hmiBaseH: 600.0
    readonly property real stageScale: Math.max(0.75, Math.min(stage.width / hmiBaseW, stage.height / hmiBaseH))

    Component.onCompleted: loadScenario("incidents")

    function showToast(msg) {
        toastText = msg
        toastTimer.restart()
    }

    Timer {
        id: toastTimer
        interval: 2800
        onTriggered: appWindow.toastText = ""
    }

    Timer {
        id: emergWarmTimer
        interval: 900
        repeat: true
        running: appWindow.emergHeatingOn && appWindow.emergTemp < 8.5
        onTriggered: {
            var nextT = Math.round((appWindow.emergTemp + 1.5) * 10) / 10
            appWindow.emergTemp = nextT
            var hist = appWindow.emergHistory.slice(0)
            hist.push(nextT)
            if (hist.length > 8) hist.shift()
            appWindow.emergHistory = hist

            var nextGhs = appWindow.greenhouses.slice(0)
            for (var i = 0; i < nextGhs.length; i++) {
                if (nextGhs[i].id === 2) {
                    var g = Object.assign({}, nextGhs[i])
                    g.temp = nextT
                    g.status = nextT >= 5.0 ? "ok" : "crit"
                    g.statusLabel = nextT >= 5.0 ? "Estable" : "Helada"
                    nextGhs[i] = g
                }
            }
            appWindow.greenhouses = nextGhs
        }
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
                id: 1, name: "Invernadero 1", crop: "Tomate",
                status: "ok", statusLabel: "Normal", sensorLost: false,
                temp: 23.0, tempMin: 15, tempMax: 28,
                spark: [19.5, 20.2, 21.0, 21.8, 22.5, 23.0],
                soil: 62, soilMin: 40, soilMax: 75, airHum: 55, rad: 410,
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
                soil: 58, soilMin: 40, soilMax: 75, airHum: isInc ? 78 : 60, rad: 395,
                actuators: [
                    { key: "bomba", icon: "water", name: "Bomba de riego", on: true, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 },
                    { key: "valvula", icon: "valve", name: "Válvula de riego", on: true, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false, level: 0 },
                    { key: "ventana", icon: "vent", name: "Ventana cenital", on: false, level: 0, labelOn: "Abierta", labelOff: "Cerrada", mode: "Auto", sending: false },
                    { key: "malla", icon: "shade", name: "Malla sombreo", on: false, level: 0, labelOn: "Desplegada", labelOff: "Recogida", mode: "Auto", sending: false },
                    { key: "calef", icon: "heat", name: "Calefacción", on: false, labelOn: "Encendida", labelOff: "Apagada", mode: "Auto", sending: false, level: 0 }
                ]
            },
            {
                id: 3, name: "Invernadero 3", crop: "Pimiento",
                status: (isNoData || isInc) ? "warn" : "ok",
                statusLabel: isNoData ? "Sin datos" : (isInc ? "Suelo seco" : "Normal"),
                sensorLost: isNoData,
                temp: isNoData ? 0.0 : 24.2, tempMin: 16, tempMax: 30,
                spark: isNoData ? [] : [20.1, 21.0, 22.0, 22.8, 23.6, 24.2],
                soil: isInc ? 31 : 65, soilMin: 40, soilMax: 75, airHum: 52, rad: 420,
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
                }
            ].concat(resolvedDefaults)
        } else if (isNoData) {
            alarms = [
                {
                    id: 3, level: "warn", levelLabel: "AVISO PREVIO", title: "Sensor temperatura sin datos (Inv. 3)",
                    ghId: 3, crop: "Pimiento", time: "07:10", ack: false, active: true,
                    cause: "Pérdida de comunicación con la sonda de temperatura interior.",
                    risk: "Lectura congelada o no fiable (--,-°); requiere verificación física.",
                    action: "Comprobar cableado de la sonda en Invernadero 3.",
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
        if (desktop) keypadDialog.close()
        var availW = Math.max(1066, Math.min(1920, Screen.desktopAvailableWidth - 40))
        var targetW = desktop ? availW : 1024
        var targetH = desktop ? Math.round(targetW * 600.0 / 1066.0) + 42 : 642
        if (desktop && targetH > Screen.desktopAvailableHeight - 40) {
            targetH = Screen.desktopAvailableHeight - 40
            targetW = Math.round((targetH - 42) * 1066.0 / 600.0)
        }
        appWindow.width = targetW
        appWindow.height = targetH
    }

    function navigateToTab(idx) {
        if (currentTab === 2 && progDirty && idx !== 2) {
            pendingTabIfDirty = idx
            confirmDialog.openWith(
                "Cambios sin guardar",
                "Has modificado consignas en Ajustes sin guardar. ¿Quieres descartar los cambios y salir?",
                "Descartar y salir",
                "discard_prog"
            )
            return
        }
        emergencyViewOpen = false
        if (idx === 2 && !isSupervisor) {
            pendingTabAfterPin = 2
            pinDialog.open()
            return
        }
        currentTab = idx
        if (idx === 0) selectedGhId = -1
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

    function ackAlarm(alarmId) {
        var next = alarms.slice(0)
        for (var i = 0; i < next.length; i++) {
            if (next[i].id === alarmId) {
                var a = Object.assign({}, next[i])
                a.ack = true
                next[i] = a
            }
        }
        alarms = next
        showToast("Alarma reconocida. El fallo sigue visible hasta su resolución.")
    }

    function resolveCriticalFrostAlarm() {
        var next = alarms.slice(0)
        for (var i = 0; i < next.length; i++) {
            if (next[i].id === 1 && next[i].active) {
                var a = Object.assign({}, next[i])
                a.active = false
                a.ack = true
                a.level = "info"
                a.levelLabel = "RESUELTA"
                a.resolution = "Solucionado activando calefacción manual hasta recuperar " + emergTemp.toFixed(1).replace(".", ",") + " °C."
                next[i] = a
            }
        }
        alarms = next
        addActionLog("Inv. 2", "Emergencia helada cerrada", "Temperatura recuperada a " + emergTemp.toFixed(1).replace(".", ",") + " °C", "Manual")
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Barra superior discreta del entorno de evaluación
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
                    Text {
                        id: envTag
                        anchors.centerIn: parent
                        text: "Qt Quick · Entrega 4"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#E7EFE8"
                    }
                }

                // Selector Panel / Escritorio
                Row {
                    spacing: 4
                    Button {
                        text: "Panel 1024×600"
                        implicitHeight: 28
                        implicitWidth: 118
                        background: Rectangle { radius: 6; color: !appWindow.isDesktopMode ? "#F4F1EA" : "#24221F" }
                        contentItem: Text { text: parent.text; font.pixelSize: 12; font.bold: true; color: !appWindow.isDesktopMode ? "#151412" : "#BDB7AA"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: appWindow.setResolution(false)
                    }
                    Button {
                        text: "Escritorio 1920×1080"
                        implicitHeight: 28
                        implicitWidth: 138
                        background: Rectangle { radius: 6; color: appWindow.isDesktopMode ? "#F4F1EA" : "#24221F" }
                        contentItem: Text { text: parent.text; font.pixelSize: 12; font.bold: true; color: appWindow.isDesktopMode ? "#151412" : "#BDB7AA"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: appWindow.setResolution(true)
                    }
                }

                Item { Layout.fillWidth: true }

                // Escenarios simulados
                Row {
                    spacing: 4
                    Repeater {
                        model: [
                            { key: "normal", label: "Normal" },
                            { key: "incidents", label: "Incidencias" },
                            { key: "nodata", label: "Sensor sin datos" }
                        ]
                        delegate: Button {
                            required property var modelData
                            readonly property bool isSel: appWindow.scenario === modelData.key
                            text: modelData.label
                            implicitHeight: 28
                            implicitWidth: scLbl.implicitWidth + 18
                            background: Rectangle { radius: 6; color: isSel ? "#F4F1EA" : "#24221F" }
                            contentItem: Text { id: scLbl; text: modelData.label; font.pixelSize: 12; font.bold: true; color: isSel ? "#151412" : "#BDB7AA"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            onClicked: {
                                appWindow.loadScenario(modelData.key)
                                appWindow.showToast("Escenario: " + modelData.label)
                            }
                        }
                    }
                }

                Button {
                    text: "Simular helada"
                    implicitHeight: 28
                    implicitWidth: 114
                    background: Rectangle { radius: 6; color: "#5A241F"; border.color: "#D96B5F" }
                    contentItem: Text { text: parent.text; font.pixelSize: 12; font.bold: true; color: "#FAD9D5"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: {
                        appWindow.loadScenario("incidents")
                        alarmaCriticaDialog.open()
                    }
                }
            }
        }

        // Escenario centrado con escalado proporcional 1024x600 / 16:9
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
                border.color: "#DDD7CA"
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

                    NavigationRail {
                        Layout.fillHeight: true
                        currentTab: appWindow.emergencyViewOpen ? 1 : appWindow.currentTab
                        isSupervisor: appWindow.isSupervisor
                        activeAlarmCount: appWindow.activeAlarmCount
                        hasCriticalAlarm: appWindow.hasCriticalAlarm

                        onTabSelected: function(idx) { appWindow.navigateToTab(idx) }
                        onRoleClicked: {
                            if (appWindow.isSupervisor) {
                                appWindow.isSupervisor = false
                                if (appWindow.currentTab === 2 && !appWindow.progDirty) {
                                    appWindow.currentTab = 0
                                }
                                appWindow.showToast("Rol cambiado a Operario")
                            } else {
                                appWindow.pendingTabAfterPin = -1
                                pinDialog.open()
                            }
                        }
                        onHelpClicked: helpDialog.open()
                    }

                    // Área principal de vistas
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        SupervisionView {
                            anchors.fill: parent
                            visible: !appWindow.emergencyViewOpen && appWindow.currentTab === 0
                            greenhouses: appWindow.greenhouses
                            alarms: appWindow.alarms
                            actionLog: appWindow.actionLog
                            selectedGhId: appWindow.selectedGhId
                            detailTab: appWindow.detailTab
                            isDesktopMode: appWindow.isDesktopMode

                            onSelectGreenhouse: function(ghId) {
                                appWindow.selectedGhId = ghId
                                appWindow.detailTab = 0
                            }
                            onBackToOverview: appWindow.selectedGhId = -1
                            onOpenAlarmsClicked: appWindow.navigateToTab(1)
                            onOpenEmergencyHeatingClicked: {
                                appWindow.currentTab = 1
                                appWindow.emergencyViewOpen = true
                            }
                            onToggleActuatorModeRequested: function(ghId, actKey) {
                                var targetMode = "Manual"
                                var actName = actKey
                                for (var i = 0; i < appWindow.greenhouses.length; i++) {
                                    if (appWindow.greenhouses[i].id === ghId) {
                                        var acts = appWindow.greenhouses[i].actuators
                                        for (var j = 0; j < acts.length; j++) {
                                            if (acts[j].key === actKey) {
                                                targetMode = acts[j].mode === "Auto" ? "Manual" : "Auto"
                                                actName = acts[j].name
                                            }
                                        }
                                    }
                                }
                                if (targetMode === "Manual") {
                                    appWindow.pendingActGhId = ghId
                                    appWindow.pendingActKey = actKey
                                    confirmDialog.openWith(
                                        "Pasar a modo Manual",
                                        "¿Confirmas pasar '" + actName + "' (Inv. " + ghId + ") a modo MANUAL?",
                                        "Pasar a Manual",
                                        "act_manual"
                                    )
                                } else {
                                    appWindow.applyActuatorUpdate(ghId, actKey, function(a) { a.mode = "Auto" })
                                    appWindow.addActionLog("Inv. " + ghId, actName + " a Automático", "Control devuelto al automatismo", "Auto")
                                    appWindow.showToast(actName + " devuelto a Automático")
                                }
                            }
                            onActuateBinaryRequested: function(ghId, actKey) {
                                appWindow.applyActuatorUpdate(ghId, actKey, function(a) {
                                    a.on = !a.on
                                    a.mode = "Manual"
                                    var lbl = a.on ? a.labelOn : a.labelOff
                                    appWindow.addActionLog("Inv. " + ghId, a.name + ": " + lbl, "Accionamiento inmediato desde Supervisión", "Manual")
                                    appWindow.showToast("Inv. " + ghId + " · " + a.name + " " + lbl)
                                })
                            }
                            onActuateLevelRequested: function(ghId, actKey, lvl) {
                                appWindow.applyActuatorUpdate(ghId, actKey, function(a) {
                                    a.level = lvl
                                    a.on = (lvl > 0)
                                    a.mode = "Manual"
                                    var desc = actKey === "ventana" ? ("Ventana " + lvl + "% abierta") : ("Malla al " + lvl + "%")
                                    appWindow.addActionLog("Inv. " + ghId, desc, "Ajuste manual inmediato", "Manual")
                                    appWindow.showToast("Inv. " + ghId + " · " + desc)
                                })
                            }
                        }

                        AlarmasView {
                            anchors.fill: parent
                            visible: !appWindow.emergencyViewOpen && appWindow.currentTab === 1
                            alarms: appWindow.alarms
                            selectedAlarmId: appWindow.selectedAlarmId
                            alarmFilter: appWindow.alarmFilter

                            onSelectAlarm: function(id) { appWindow.selectedAlarmId = id }
                            onFilterChanged: function(f) { appWindow.alarmFilter = f }
                            onAcknowledgeAlarm: function(id) { appWindow.ackAlarm(id) }
                            onOpenHeatingEmergency: appWindow.emergencyViewOpen = true
                            onSimulateCriticalAlarm: {
                                appWindow.loadScenario("incidents")
                                alarmaCriticaDialog.open()
                            }
                        }

                        ControlCalefaccionView {
                            anchors.fill: parent
                            visible: appWindow.emergencyViewOpen
                            heatingOn: appWindow.emergHeatingOn
                            manualMode: appWindow.emergManual
                            sending: appWindow.emergSending
                            currentTemp: appWindow.emergTemp
                            tempHistory: appWindow.emergHistory

                            onToggleHeatingClicked: {
                                appWindow.emergHeatingOn = !appWindow.emergHeatingOn
                                appWindow.emergManual = true
                                appWindow.applyActuatorUpdate(2, "calef", function(a) {
                                    a.on = appWindow.emergHeatingOn
                                    a.mode = "Manual"
                                })
                                appWindow.addActionLog(
                                    "Inv. 2",
                                    appWindow.emergHeatingOn ? "Calefacción emergencia encendida" : "Calefacción emergencia apagada",
                                    "Actuación desde vista de emergencia",
                                    "Manual"
                                )
                                appWindow.showToast(appWindow.emergHeatingOn ? "Calefacción encendida: subiendo temperatura..." : "Calefacción apagada")
                            }
                            onToggleAutoModeClicked: {
                                appWindow.emergManual = !appWindow.emergManual
                                appWindow.applyActuatorUpdate(2, "calef", function(a) {
                                    a.mode = appWindow.emergManual ? "Manual" : "Auto"
                                })
                                appWindow.addActionLog("Inv. 2", "Calefacción a " + (appWindow.emergManual ? "Manual" : "Automático"), "Cambio de modo en emergencia", appWindow.emergManual ? "Manual" : "Auto")
                            }
                            onCloseEmergencyClicked: {
                                appWindow.resolveCriticalFrostAlarm()
                                appWindow.emergencyViewOpen = false
                                appWindow.currentTab = 0
                                appWindow.selectedGhId = -1
                                appWindow.showToast("Emergencia cerrada y registrada en el historial")
                            }
                            onBackToAlarmsClicked: {
                                appWindow.emergencyViewOpen = false
                                appWindow.currentTab = 1
                            }
                        }

                        ProgramacionView {
                            anchors.fill: parent
                            visible: !appWindow.emergencyViewOpen && appWindow.currentTab === 2
                            greenhouses: appWindow.greenhouses
                            progGhId: appWindow.progGhId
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
                            onTemporadaSelected: function(t) {
                                appWindow.progTemporada = t
                                appWindow.progDirty = true
                            }
                            onHorarioSelected: function(h) {
                                appWindow.progHorario = h
                                appWindow.progDirty = true
                            }
                            onRequestExtraIrrigation: function(ghId) {
                                confirmDialog.openWith(
                                    "Riego manual extraordinario",
                                    "¿Lanzar ahora un riego extraordinario de " + appWindow.progAguaMm + " mm en el Invernadero " + ghId + "?",
                                    "Lanzar riego",
                                    "extra_irrigation"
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

                        HistoricosView {
                            anchors.fill: parent
                            visible: !appWindow.emergencyViewOpen && appWindow.currentTab === 3
                            onExportRequested: appWindow.showToast("Exportación CSV simulada (prototipo sin lógica)")
                        }

                        // Toast inferior dentro del HMI
                        Rectangle {
                            visible: appWindow.toastText !== ""
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottomMargin: 14
                            height: 36
                            width: toastLbl.implicitWidth + 28
                            radius: 999
                            color: "#2A2925"
                            z: 50
                            Text {
                                id: toastLbl
                                anchors.centerIn: parent
                                text: appWindow.toastText
                                font.pixelSize: 12
                                font.bold: true
                                color: "#FAF8F4"
                            }
                        }
                    }
                }

                // Diálogos modales contenidos dentro del marco HMI (escalan con él)
                AlarmaCriticaDialog {
                    id: alarmaCriticaDialog
                    onAlarmAcknowledged: appWindow.ackAlarm(1)
                    onGoToHeating: {
                        appWindow.currentTab = 1
                        appWindow.emergencyViewOpen = true
                    }
                }

                AccesoSupervisorDialog {
                    id: pinDialog
                    isDesktopMode: appWindow.isDesktopMode
                    onAuthenticated: {
                        appWindow.isSupervisor = true
                        if (appWindow.pendingTabAfterPin >= 0) {
                            appWindow.currentTab = appWindow.pendingTabAfterPin
                            appWindow.pendingTabAfterPin = -1
                        }
                        appWindow.showToast("Acceso concedido como Supervisor")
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
                        if (tag === "act_manual") {
                            appWindow.applyActuatorUpdate(appWindow.pendingActGhId, appWindow.pendingActKey, function(a) {
                                a.mode = "Manual"
                                appWindow.addActionLog("Inv. " + appWindow.pendingActGhId, a.name + " a Manual", "Control manual habilitado en Supervisión", "Manual")
                            })
                            appWindow.showToast("Actuador en modo Manual")
                        } else if (tag === "extra_irrigation") {
                            appWindow.addActionLog("Inv. " + appWindow.progGhId, "Riego extraordinario (" + appWindow.progAguaMm + " mm)", "Lanzado manualmente desde Ajustes", "Manual")
                            appWindow.showToast("Riego extraordinario activado en Inv. " + appWindow.progGhId)
                        } else if (tag === "discard_prog") {
                            appWindow.progTempObj = appWindow.progBaseTemp
                            appWindow.progDirty = false
                            var nextIdx = appWindow.pendingTabIfDirty
                            appWindow.pendingTabIfDirty = -1
                            appWindow.emergencyViewOpen = false
                            appWindow.currentTab = nextIdx >= 0 ? nextIdx : 0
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

                HelpDialog {
                    id: helpDialog
                }
            }
        }
    }
}
