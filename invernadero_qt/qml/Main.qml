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
    title: "Invernadero Automatizado · Entrega 5 (Qt Quick + C++)"
    color: theme.bgOuter

    Theme { id: theme }

    // ================= ESTADO DE NAVEGACIÓN UI =================
    property bool isDesktopMode: false
    property string activeView: "supervision" // "supervision", "detail", "alarmas", "emergencia", "programacion", "historicos"
    property int detailTab: 0                 // 0: Sensores, 1: Actuadores
    property int progTab: 0                   // 0: Riego, 1: Clima y sombreo
    property int selectedGhId: 2
    property string activeActuatorKey: ""
    property string pendingRouteAfterPin: ""
    property string pendingViewIfDirty: ""
    property int pendingGhIfDirty: -1
    property int selectedAlarmId: 1
    property string alarmFilter: "Todas"

    // Parámetros temporales para confirmaciones de actuadores
    property int pendingCmdGhId: 2
    property string pendingCmdKey: ""
    property int pendingCmdLevel: 0
    property bool pendingCmdOn: false
    property string toastText: ""

    // ================= PROPIEDADES REACTIVAS DESDE C++ (backend) =================
    readonly property var greenhouses: backend.greenhouses
    readonly property var alarms: backend.alarms
    readonly property var actionLog: backend.actionLog
    readonly property real extTemp: backend.extTemp
    readonly property int extHum: backend.extHum
    readonly property int critCount: backend.critCount
    readonly property int warnCount: backend.warnCount
    readonly property bool isSupervisor: backend.isSupervisor
    readonly property bool progDirty: backend.progDirty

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

    Connections {
        target: backend
        function onToastMessage(message) {
            appWindow.showToast(message)
        }
        function onCriticalAlarmRaised(alarm) {
            appWindow.selectedAlarmId = alarm.id
            if (!alarmaCriticaDialog.opened) {
                alarmaCriticaDialog.openWith(alarm)
            }
        }
    }

    function showToast(msg) {
        toastText = msg
        toastTimer.restart()
    }

    Timer { id: toastTimer; interval: 2600; onTriggered: appWindow.toastText = "" }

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
        if (ghId !== undefined) selectedGhId = ghId
        if (view === "detail" && activeView !== "detail") detailTab = 0
        activeView = view
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Barra superior de demostración y fallos del simulador (Entrega 5)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            color: theme.bgBar

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Rectangle {
                    radius: 999
                    color: "#2D4A35"
                    implicitHeight: 24
                    implicitWidth: envTag.implicitWidth + 16
                    Text { id: envTag; anchors.centerIn: parent; text: "Entrega 5"; font.pixelSize: 12; font.bold: true; color: "#E7EFE8" }
                }

                Row {
                    spacing: 4
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 108; radius: 6
                        color: !appWindow.isDesktopMode ? "#F4F1EA" : "#24221F"
                        Text { anchors.centerIn: parent; text: "Panel 1024×600"; font.pixelSize: 11; font.bold: true; color: !appWindow.isDesktopMode ? "#151412" : "#BDB7AA" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: appWindow.setResolution(false) }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 128; radius: 6
                        color: appWindow.isDesktopMode ? "#F4F1EA" : "#24221F"
                        Text { anchors.centerIn: parent; text: "Escritorio 1920×1080"; font.pixelSize: 11; font.bold: true; color: appWindow.isDesktopMode ? "#151412" : "#BDB7AA" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: appWindow.setResolution(true) }
                    }
                }

                Item { Layout.fillWidth: true }

                Row {
                    spacing: 4

                    Rectangle {
                        implicitHeight: 28; implicitWidth: 66; radius: 6
                        color: (!backend.faultFrost && !backend.faultPump && !backend.faultSensor && !backend.faultWater) ? "#F4F1EA" : "#24221F"
                        Text { anchors.centerIn: parent; text: "Normal"; font.pixelSize: 11; font.bold: true; color: (!backend.faultFrost && !backend.faultPump && !backend.faultSensor && !backend.faultWater) ? "#151412" : "#BDB7AA" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.resetNormal() }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 64; radius: 6
                        color: backend.faultFrost ? "#B22A1E" : "#3A2220"
                        border.color: backend.faultFrost ? "#F3A9A2" : "#6D3530"; border.width: 1
                        Text { anchors.centerIn: parent; text: "Helada"; font.pixelSize: 11; font.bold: true; color: backend.faultFrost ? "#FFFFFF" : "#F3CFCB" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.toggleFrostFault() }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 64; radius: 6
                        color: backend.faultPump ? "#B22A1E" : "#3A2220"
                        border.color: backend.faultPump ? "#F3A9A2" : "#6D3530"; border.width: 1
                        Text { anchors.centerIn: parent; text: "Bomba"; font.pixelSize: 11; font.bold: true; color: backend.faultPump ? "#FFFFFF" : "#F3CFCB" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.togglePumpFault() }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 74; radius: 6
                        color: backend.faultSensor ? "#9A5F0F" : "#382C1B"
                        border.color: backend.faultSensor ? "#F3CFA0" : "#695232"; border.width: 1
                        Text { anchors.centerIn: parent; text: "Sin datos"; font.pixelSize: 11; font.bold: true; color: backend.faultSensor ? "#FFFFFF" : "#F2DFC4" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.toggleSensorLostFault() }
                    }
                    Rectangle {
                        implicitHeight: 28; implicitWidth: 82; radius: 6
                        color: backend.faultWater ? "#B22A1E" : "#3A2220"
                        border.color: backend.faultWater ? "#F3A9A2" : "#6D3530"; border.width: 1
                        Text { anchors.centerIn: parent; text: "Corte agua"; font.pixelSize: 11; font.bold: true; color: backend.faultWater ? "#FFFFFF" : "#F3CFCB" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.toggleWaterCutFault() }
                    }
                }

                Rectangle {
                    implicitHeight: 28; implicitWidth: 78; radius: 6
                    color: backend.soundMuted ? "#2A2825" : (backend.soundActive ? "#2D4A35" : "#24221F")
                    border.color: backend.soundActive && !backend.soundMuted ? "#7AB08A" : "#44413B"; border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: backend.soundMuted ? "Silencio" : "Audio ON"
                        font.pixelSize: 11; font.bold: true
                        color: backend.soundMuted ? "#9D988C" : "#E7EFE8"
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.toggleSoundMute() }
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
                                backend.logoutSupervisor()
                                if (appWindow.activeView === "programacion" && !appWindow.progDirty) {
                                    appWindow.navigateTo("supervision")
                                }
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
                            childIcon: appWindow.activeView === "detail" && appWindow.selectedGhObj
                                       ? appWindow.selectedGhObj.crop
                                       : (appWindow.activeView === "emergencia" ? "heat" : "")
                            isEmergency: appWindow.activeView === "emergencia"
                            critCount: appWindow.critCount
                            warnCount: appWindow.warnCount
                            extTemp: appWindow.extTemp
                            extHum: appWindow.extHum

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
                                        backend.acknowledgeAlarm(alarmId)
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
                                onAcknowledgeAlarm: function(id) { backend.acknowledgeAlarm(id) }
                                onOpenHeatingEmergency: function(id) {
                                    backend.acknowledgeAlarm(id)
                                    appWindow.navigateTo("emergencia")
                                }
                                onReplaceWaterPump: function(id) {
                                    backend.replaceWaterPump(id)
                                }
                                onActivateBackupWaterTank: function(id) {
                                    backend.activateBackupWaterTank(id)
                                }
                                onOpenGreenhouseDetail: function(ghId) { appWindow.navigateTo("detail", ghId) }
                            }

                            // 4. CONTROL EMERGENCIA CALEFACCION
                            ControlCalefaccionView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "emergencia"
                                heatingOn: backend.emergHeatingOn
                                manualMode: backend.emergManual
                                sending: backend.emergSending
                                currentTemp: backend.emergTemp
                                tempHistory: backend.emergHistory
                                cropName: {
                                    for (var i = 0; i < appWindow.greenhouses.length; i++) {
                                        if (appWindow.greenhouses[i].id === backend.emergGhId)
                                            return appWindow.greenhouses[i].crop
                                    }
                                    return "Lechuga"
                                }

                                onBackClicked: appWindow.navigateTo("alarmas")
                                onToggleHeatingClicked: {
                                    if (backend.emergHeatingOn && backend.emergTemp < 5.0) {
                                        confirmDialog.openWith(
                                            "Riesgo de helada",
                                            "La temperatura sigue bajo 5,0 °C. ¿Seguro que quieres apagar la calefacción?",
                                            "Sí, apagar",
                                            "emerg_off"
                                        )
                                    } else {
                                        backend.toggleEmergencyHeating()
                                    }
                                }
                                onReturnAutoClicked: backend.returnEmergencyToAuto()
                                onCloseEmergencyClicked: {
                                    backend.closeEmergency()
                                    appWindow.navigateTo("supervision")
                                }
                            }

                            // 5. PROGRAMACION
                            ProgramacionView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "programacion"
                                greenhouses: appWindow.greenhouses
                                progGhId: backend.progGhId
                                progTab: appWindow.progTab
                                progDirty: backend.progDirty
                                baseTemp: backend.progBaseTemp
                                humMin: backend.progHumMin
                                aguaMm: backend.progAguaMm
                                tempMinRiego: backend.progTempMinRiego
                                temporada: backend.progTemporada
                                horario: backend.progHorario
                                tempObj: backend.progTempObj
                                luzMax: backend.progLuzMax
                                progCrop: backend.progCrop
                                availableCrops: backend.availableCrops
                                isDesktopMode: appWindow.isDesktopMode

                                onSelectGh: function(ghId) { backend.selectProgGh(ghId) }
                                onProgTabSelected: function(t) { appWindow.progTab = t }
                                onRequestKeypad: function(k, title, unit, cur, mn, mx) {
                                    keypadDialog.openField(k, title, unit, cur, mn, mx)
                                }
                                onFieldEdited: function(k, v) { backend.editProgField(k, v) }
                                onTemporadaSelected: function(t) { backend.setProgTemporada(t) }
                                onHorarioSelected: function(h) { backend.setProgHorario(h) }
                                onCropSelected: function(c) { backend.setProgCrop(c) }
                                onQuickTempSet: function(targetT) { backend.editProgField("tempObj", targetT) }
                                onRequestExtraIrrigation: function(ghId) {
                                    confirmDialog.openWith(
                                        "Riego manual extraordinario",
                                        "¿Lanzar riego extraordinario de <b>" + backend.progAguaMm + " mm</b> ahora en el <b>Invernadero " + ghId + "</b>?",
                                        "Lanzar riego",
                                        "extra_irr_prog"
                                    )
                                }
                                onCancelChanges: backend.cancelProgChanges()
                                onSaveRequested: {
                                    var result = backend.saveProgChanges(false)
                                    if (result === "brusco") {
                                        cambioBruscoDialog.oldTemp = backend.progBaseTemp
                                        cambioBruscoDialog.newTemp = backend.progTempObj
                                        cambioBruscoDialog.ghLabel = "Invernadero " + backend.progGhId
                                        cambioBruscoDialog.open()
                                    }
                                }
                            }

                            // 6. HISTORICOS Y TENDENCIAS
                            HistoricosView {
                                anchors.fill: parent
                                visible: appWindow.activeView === "historicos"
                                greenhouses: appWindow.greenhouses
                                actionLog: appWindow.actionLog
                                onExportRequested: function(ghId, ghName, campA, campB, range, events) {
                                    backend.exportHistoryCsv(ghId, ghName, campA, campB, range, events)
                                }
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
                    onAlarmAcknowledged: function(aId) { backend.acknowledgeAlarm(aId) }
                    onGoToPrimaryAction: function(aId, faultKind) {
                        if (faultKind === "frost") {
                            appWindow.navigateTo("emergencia")
                        } else if (faultKind === "pump") {
                            backend.replaceWaterPump(aId)
                            appWindow.selectedAlarmId = aId
                            appWindow.navigateTo("alarmas")
                        } else if (faultKind === "water") {
                            backend.activateBackupWaterTank(aId)
                            appWindow.selectedAlarmId = aId
                            appWindow.navigateTo("alarmas")
                        } else {
                            appWindow.selectedAlarmId = aId
                            appWindow.navigateTo("alarmas")
                        }
                    }
                }

                AccesoSupervisorDialog {
                    id: pinDialog
                    isDesktopMode: appWindow.isDesktopMode
                    pinValidator: function(pin) { return backend.verifySupervisorPin(pin) }
                    onAuthenticated: {
                        var next = appWindow.pendingRouteAfterPin
                        appWindow.pendingRouteAfterPin = ""
                        if (next !== "") appWindow.navigateTo(next)
                    }
                }

                ActuatorControlDialog {
                    id: actuatorDialog
                    ghTitle: appWindow.selectedGhObj ? (appWindow.selectedGhObj.name + " · " + appWindow.selectedGhObj.crop) : ""
                    actuator: appWindow.activeActuatorObj
                    aguaMm: backend.progAguaMm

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
                            backend.commandActuatorLevel(g.id, a.key, lvl, false)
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
                            backend.commandActuatorBinary(g.id, a.key, nextOn, false)
                        }
                    }

                    onExtraIrrigationRequested: {
                        var g = appWindow.selectedGhObj
                        if (!g) return
                        actuatorDialog.close()
                        appWindow.pendingCmdGhId = g.id
                        confirmDialog.openWith(
                            "Riego manual en el momento",
                            "¿Lanzar riego extraordinario de <b>" + backend.progAguaMm + " mm</b> ahora en <b>" + g.name + "</b> (humedad actual " + g.soil + "%)?",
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
                            backend.setActuatorMode(g.id, a.key, "Auto")
                        }
                    }
                }

                CambioBruscoDialog {
                    id: cambioBruscoDialog
                    onConfirmed: backend.saveProgChanges(true)
                }

                ConfirmActionDialog {
                    id: confirmDialog
                    onAccepted: function(tag) {
                        if (tag === "act_manual_only") {
                            backend.setActuatorMode(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, "Manual")
                            actuatorDialog.open()
                        } else if (tag === "act_level_from_auto") {
                            actuatorDialog.open()
                            backend.commandActuatorLevel(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, appWindow.pendingCmdLevel, true)
                        } else if (tag === "act_toggle_from_auto") {
                            actuatorDialog.open()
                            backend.commandActuatorBinary(appWindow.pendingCmdGhId, appWindow.pendingCmdKey, appWindow.pendingCmdOn, true)
                        } else if (tag === "extra_irr_modal") {
                            actuatorDialog.open()
                            backend.requestExtraIrrigation(appWindow.pendingCmdGhId, backend.progAguaMm)
                        } else if (tag === "extra_irr_prog") {
                            backend.requestExtraIrrigation(backend.progGhId, backend.progAguaMm)
                        } else if (tag === "emerg_off") {
                            backend.toggleEmergencyHeating()
                        } else if (tag === "discard_prog") {
                            backend.cancelProgChanges()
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
                    onValueApplied: function(k, v) { backend.editProgField(k, v) }
                }

                HelpDialog { id: helpDialog }
            }
        }
    }
}
