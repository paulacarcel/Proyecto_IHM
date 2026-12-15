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

    signal alarmAcknowledged()
    signal goToHeating()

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
                    Text { text: "ALARMA CRÍTICA · HELADA"; font.pixelSize: 18; font.bold: true; color: theme.critText }
                    Text { text: "Invernadero 2 (Lechuga) · 04:12 · Aviso sonoro persistente"; font.pixelSize: 13; font.bold: true; color: "#6B665C" }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c1.implicitHeight + 18; radius: 10; color: theme.cardSoft
                Column { id: c1; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "CAUSA"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; textFormat: Text.RichText; text: "Temperatura interior (<b>1,8 °C</b>) bajo el mínimo seguro (5,0 °C)." }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c2.implicitHeight + 18; radius: 10; color: theme.cardSoft
                Column { id: c2; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "RIESGO"; font.pixelSize: 11; font.bold: true; color: theme.textMuted }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: "Pérdida de cosecha por helada." }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: c3.implicitHeight + 18; radius: 10; color: theme.critBannerBg
                Column { id: c3; anchors.fill: parent; anchors.margins: 10; spacing: 2
                    Text { text: "ACCIÓN RECOMENDADA"; font.pixelSize: 11; font.bold: true; color: theme.critText }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 13; color: theme.textPrimary; text: "Reconocer la alarma y activar la calefacción de emergencia." }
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
                        onClicked: { root.acknowledged = true; root.alarmAcknowledged() }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredWidth: 55; implicitHeight: 48; radius: 11
                    opacity: root.acknowledged ? 1.0 : 0.42
                    color: theme.critRed
                    Text {
                        anchors.centerIn: parent
                        text: root.acknowledged ? "Ir a calefacción →" : "Ir a calefacción (tras reconocer)"
                        font.pixelSize: 14; font.bold: true; color: "#FFFFFF"
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.acknowledged
                        cursorShape: root.acknowledged ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: { root.close(); root.goToHeating() }
                    }
                }
            }
        }
    }
}
