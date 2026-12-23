import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var alarms: []
    property int selectedAlarmId: 1
    property string alarmFilter: "Todas" // "Todas", "Críticas", "Avisos previos", "Normales"

    signal selectAlarm(int alarmId)
    signal filterChanged(string nextFilter)
    signal acknowledgeAlarm(int alarmId)
    signal openHeatingEmergency(int alarmId)
    signal replaceWaterPump(int alarmId)
    signal activateBackupWaterTank(int alarmId)
    signal openGreenhouseDetail(int ghId)

    readonly property var filteredAlarms: {
        var out = []
        for (var i = 0; i < alarms.length; i++) {
            var a = alarms[i]
            if (alarmFilter === "Críticas" && a.level !== "crit") continue
            if (alarmFilter === "Avisos previos" && a.level !== "warn") continue
            if (alarmFilter === "Normales" && a.level !== "info") continue
            out.push(a)
        }
        return out
    }

    readonly property var currentAlarm: {
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].id === selectedAlarmId) return alarms[i]
        }
        return filteredAlarms.length > 0 ? filteredAlarms[0] : (alarms.length > 0 ? alarms[0] : null)
    }

    readonly property string currentFaultKind: {
        if (!currentAlarm) return "other"
        var fk = String(currentAlarm.faultKey || "")
        if (fk.indexOf("frost") === 0) return "frost"
        if (fk.indexOf("pump") === 0) return "pump"
        if (fk.indexOf("water") === 0) return "water"
        return "other"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 10

        // Filtros en píldoras redondas exactos a 03_alarmas_resuelta.png
        Row {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: ["Todas", "Críticas", "Avisos previos", "Normales"]
                delegate: Rectangle {
                    required property string modelData
                    readonly property bool isSel: root.alarmFilter === modelData
                    implicitHeight: 44
                    implicitWidth: fTxt.implicitWidth + 28
                    radius: 22
                    color: isSel ? theme.pine : theme.cardBg
                    border.color: isSel ? theme.pine : theme.borderCard
                    border.width: 1

                    Text {
                        id: fTxt
                        anchors.centerIn: parent
                        text: modelData
                        font.pixelSize: 13
                        font.bold: true
                        color: isSel ? "#FFFFFF" : theme.textMedium
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.filterChanged(modelData)
                    }
                }
            }
        }

        // Split 56% / 44%
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // Lista izquierda con franja izquierda gruesa de 5px
            ListView {
                Layout.fillWidth: true
                Layout.preferredWidth: 56
                Layout.fillHeight: true
                clip: true
                spacing: 9
                model: root.filteredAlarms

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isSel: root.currentAlarm && root.currentAlarm.id === modelData.id
                    readonly property color leftStripeCol: modelData.level === "crit" ? theme.critRed : (modelData.level === "warn" ? theme.warnAmber : "#9A9488")

                    width: ListView.view.width
                    height: 68
                    radius: 13
                    opacity: modelData.level === "info" ? 0.78 : 1.0
                    color: modelData.level === "crit" ? theme.critCardBg : (modelData.level === "warn" ? theme.warnCardBg : theme.cardBg)
                    border.color: isSel ? theme.pine : theme.borderCard
                    border.width: isSel ? 2 : 1
                    clip: true

                    // Franja izquierda gruesa 5px
                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: 5
                        color: leftStripeCol
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 17
                        anchors.rightMargin: 14
                        spacing: 10

                        SvgIcon {
                            width: 18
                            height: 18
                            iconName: modelData.level === "crit" ? "crit" : (modelData.level === "warn" ? "warn" : "check")
                            color: modelData.level === "crit" ? theme.critText : (modelData.level === "warn" ? theme.warnText : theme.textMuted)
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: modelData.title
                                font.pixelSize: 14
                                font.bold: true
                                color: theme.textPrimary
                                elide: Text.ElideRight
                                width: parent.width
                            }
                            Text {
                                text: "Inv. " + modelData.ghId + " (" + modelData.crop + ") · " + modelData.time
                                font.pixelSize: 12
                                color: theme.textMuted
                            }
                        }

                        // Botón Reconocer o badge Cerrada/Reconocida
                        Rectangle {
                            visible: modelData.active && !modelData.ack
                            implicitHeight: 42
                            implicitWidth: recLbl.implicitWidth + 24
                            radius: 11
                            color: theme.secondaryBg
                            border.color: theme.borderStrong
                            border.width: 1
                            Text {
                                id: recLbl
                                anchors.centerIn: parent
                                text: "Reconocer"
                                font.pixelSize: 13
                                font.bold: true
                                color: theme.textPrimary
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.acknowledgeAlarm(modelData.id)
                            }
                        }

                        Rectangle {
                            visible: !(modelData.active && !modelData.ack)
                            implicitHeight: 26
                            implicitWidth: doneBadgeLbl.implicitWidth + 20
                            radius: 13
                            color: modelData.active ? theme.warnBg : theme.badgeOkBg
                            Text {
                                id: doneBadgeLbl
                                anchors.centerIn: parent
                                text: modelData.active ? "Reconocida" : "Cerrada"
                                font.pixelSize: 12
                                font.bold: true
                                color: modelData.active ? theme.warnText : theme.badgeOkText
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        z: -1
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectAlarm(modelData.id)
                    }
                }
            }

            // Panel derecho: Cajas separadas CAUSA / RIESGO / ACCIÓN / CÓMO SE SOLUCIONÓ + SVG cultivo 44px
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 44
                Layout.fillHeight: true
                radius: 16
                color: theme.cardBg
                border.color: theme.borderCard
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 9
                    visible: root.currentAlarm !== null

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                width: parent.width
                                wrapMode: Text.WordWrap
                                text: root.currentAlarm ? root.currentAlarm.title : ""
                                font.family: theme.fontSerif
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Text {
                                text: root.currentAlarm ? ("Inv. " + root.currentAlarm.ghId + " · " + root.currentAlarm.crop + " · " + root.currentAlarm.time) : ""
                                font.pixelSize: 12
                                color: theme.textMuted
                            }
                        }
                        SvgIcon {
                            width: 44
                            height: 44
                            iconName: root.currentAlarm ? root.currentAlarm.crop : "Tomate"
                        }
                    }

                    // Caja CAUSA
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: causaCol.implicitHeight + 18
                        radius: 10
                        color: theme.cardSoft
                        Column {
                            id: causaCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "CAUSA"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                            Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: root.currentAlarm ? root.currentAlarm.cause : "" }
                        }
                    }

                    // Caja RIESGO
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: riesgoCol.implicitHeight + 18
                        radius: 10
                        color: theme.cardSoft
                        Column {
                            id: riesgoCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "RIESGO"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                            Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: root.currentAlarm ? root.currentAlarm.risk : "" }
                        }
                    }

                    // Caja ACCIÓN
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: accCol.implicitHeight + 18
                        radius: 10
                        color: theme.cardSoft
                        Column {
                            id: accCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "ACCIÓN"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                            Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: root.currentAlarm ? root.currentAlarm.action : "" }
                        }
                    }

                    // Caja verde CÓMO SE SOLUCIONÓ cuando está resuelta
                    Rectangle {
                        visible: root.currentAlarm && !root.currentAlarm.active && root.currentAlarm.resolution !== ""
                        Layout.fillWidth: true
                        Layout.preferredHeight: solCol.implicitHeight + 18
                        radius: 10
                        color: "#E9F0EA"
                        border.color: theme.badgeOkBorder
                        border.width: 1
                        Column {
                            id: solCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "CÓMO SE SOLUCIONÓ"; font.pixelSize: 11; font.bold: true; color: theme.badgeOkText }
                            Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: "#1E3F29"; text: root.currentAlarm ? root.currentAlarm.resolution : "" }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // CTA inferior para incidencias activas
                    Rectangle {
                        visible: root.currentAlarm && root.currentAlarm.active
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: 11
                        color: root.currentAlarm && root.currentAlarm.level === "crit" ? theme.critRed : theme.pine

                        Text {
                            anchors.centerIn: parent
                            text: {
                                if (!root.currentAlarm) return ""
                                if (root.currentFaultKind === "frost") {
                                    return root.currentAlarm.ack ? "Abrir calefacción de emergencia →" : "Reconocer y abrir calefacción →"
                                }
                                if (root.currentFaultKind === "pump") {
                                    return root.currentAlarm.ack ? "Cambiar bomba de agua →" : "Reconocer y cambiar bomba de agua →"
                                }
                                if (root.currentFaultKind === "water") {
                                    return root.currentAlarm.ack ? "Activar depósito de reserva →" : "Reconocer y activar depósito de reserva →"
                                }
                                return "Ir a Invernadero " + root.currentAlarm.ghId + " →"
                            }
                            font.pixelSize: 13
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!root.currentAlarm) return
                                if (root.currentFaultKind === "frost") {
                                    root.openHeatingEmergency(root.currentAlarm.id)
                                } else if (root.currentFaultKind === "pump") {
                                    root.replaceWaterPump(root.currentAlarm.id)
                                } else if (root.currentFaultKind === "water") {
                                    root.activateBackupWaterTank(root.currentAlarm.id)
                                } else {
                                    root.openGreenhouseDetail(root.currentAlarm.ghId)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
