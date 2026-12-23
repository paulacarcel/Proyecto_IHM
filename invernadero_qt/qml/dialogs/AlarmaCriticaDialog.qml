import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root
    anchors.fill: parent
    visible: opened
    z: 100

    Theme { id: theme }

    property bool opened: false
    property bool acknowledged: false
    property int alarmId: 1
    property string alarmTitle: "ALARMA CRÍTICA · HELADA"
    property string alarmSubtitle: "Invernadero 2 (Lechuga) · Aviso sonoro persistente"
    property string alarmCause: "Temperatura interior (<b>1,8 °C</b>) bajo el mínimo seguro (5,0 °C)."
    property string alarmRisk: "Pérdida de cosecha por helada."
    property string alarmAction: "Reconocer la alarma y activar la calefacción de emergencia."
    property string faultKind: "frost"

    signal alarmAcknowledged(int alarmId)
    signal goToPrimaryAction(int alarmId, string faultKind)

    function openWith(alarm) {
        if (alarm) {
            alarmId = alarm.id !== undefined ? alarm.id : 1
            alarmTitle = "ALARMA CRÍTICA · " + (alarm.title ? String(alarm.title).toUpperCase() : "INCIDENCIA")
            alarmSubtitle = "Invernadero " + (alarm.ghId || 2) + " (" + (alarm.crop || "") + ") · " + (alarm.time || "") + " · Aviso sonoro persistente"
            alarmCause = alarm.cause || ""
            alarmRisk = alarm.risk || ""
            alarmAction = alarm.action || ""
            var fk = String(alarm.faultKey || "")
            if (fk.indexOf("frost") === 0) faultKind = "frost"
            else if (fk.indexOf("pump") === 0) faultKind = "pump"
            else if (fk.indexOf("water") === 0) faultKind = "water"
            else faultKind = "other"
        }
        acknowledged = false
        opened = true
        forceActiveFocus()
    }

    function open() {
        acknowledged = false
        opened = true
        forceActiveFocus()
    }
    function close() {
        opened = false
    }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 520
        height: cardCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.critRed
        border.width: 2

        ColumnLayout {
            id: cardCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                Rectangle {
                    width: 48; height: 48; radius: 12
                    color: theme.critRed
                    Text { anchors.centerIn: parent; text: "!"; font.pixelSize: 24; font.bold: true; color: "#FFFFFF" }
                }
                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: root.alarmTitle; font.pixelSize: 17; font.bold: true; color: theme.critText; width: parent.width; elide: Text.ElideRight }
                    Text { text: root.alarmSubtitle; font.pixelSize: 12; font.bold: true; color: "#6B665C"; width: parent.width; elide: Text.ElideRight }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c1.implicitHeight + 18; radius: 10; color: theme.cardSoft
                Column { id: c1; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "CAUSA"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; textFormat: Text.RichText; text: root.alarmCause }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c2.implicitHeight + 18; radius: 10; color: theme.cardSoft
                Column { id: c2; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "RIESGO"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: root.alarmRisk }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c3.implicitHeight + 18; radius: 10; color: theme.critBannerBg
                Column { id: c3; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "ACCIÓN RECOMENDADA"; font.pixelSize: 11; font.bold: true; color: theme.critText }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: root.alarmAction }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredWidth: 45; implicitHeight: 48; radius: 11
                    opacity: root.acknowledged ? 0.42 : 1.0
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: root.acknowledged ? "Reconocida" : "Reconocer alarma"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !root.acknowledged
                        cursorShape: !root.acknowledged ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: { root.acknowledged = true; root.alarmAcknowledged(root.alarmId) }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredWidth: 55; implicitHeight: 48; radius: 11
                    opacity: root.acknowledged ? 1.0 : 0.42
                    color: theme.critRed
                    Text {
                        anchors.centerIn: parent
                        text: {
                            if (root.acknowledged) {
                                if (root.faultKind === "frost") return "Ir a calefacción →"
                                if (root.faultKind === "pump") return "Cambiar bomba de agua →"
                                if (root.faultKind === "water") return "Activar depósito de reserva →"
                                return "Ver detalle alarma →"
                            } else {
                                if (root.faultKind === "frost") return "Ir a calefacción (tras reconocer)"
                                if (root.faultKind === "pump") return "Cambiar bomba (tras reconocer)"
                                if (root.faultKind === "water") return "Depósito reserva (tras reconocer)"
                                return "Ver alarma (tras reconocer)"
                            }
                        }
                        font.pixelSize: 13; font.bold: true; color: "#FFFFFF"
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.acknowledged
                        cursorShape: root.acknowledged ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: { root.close(); root.goToPrimaryAction(root.alarmId, root.faultKind) }
                    }
                }
            }
        }
    }
}
