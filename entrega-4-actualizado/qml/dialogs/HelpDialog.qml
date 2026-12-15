import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root
    anchors.fill: parent
    visible: opened
    z: 100

    Theme { id: theme }

    property bool opened: false

    function open() {
        opened = true
        forceActiveFocus()
    }
    function close() {
        opened = false
    }

    Rectangle { anchors.fill: parent; color: "#88151412" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 560
        height: helpCol.implicitHeight + 36
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.borderStrong
        border.width: 1.5

        ColumnLayout {
            id: helpCol
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Guía rápida de uso"
                    font.family: theme.fontSerif
                    font.pixelSize: 19
                    font.bold: true
                    color: theme.textPrimary
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: "Cerrar"
                    implicitHeight: 36
                    implicitWidth: 84
                    background: Rectangle { radius: 9; color: theme.bgCardSoft; border.color: theme.borderStrong }
                    contentItem: Text { text: parent.text; font.pixelSize: 12; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.close()
                }
            }

            Text {
                text: "1. QUÉ SIGNIFICA CADA COLOR"
                font.pixelSize: 11
                font.bold: true
                color: theme.textSecondary
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 8

                Repeater {
                    model: [
                        { bg: "#ECEFE6", bd: "#B9CDBB", tc: "#2D523A", title: "Verde · Normal / Óptimo", desc: "Cultivo en rango seguro y automatismo activo." },
                        { bg: "#F7E8CC", bd: "#DEC08A", tc: "#8A560F", title: "Ámbar · Aviso / Sin señal", desc: "Precaución temprana o sensor sin datos (--,-°)." },
                        { bg: "#FBEAE8", bd: "#E8B7B2", tc: "#B22A1E", title: "Rojo · Alarma crítica", desc: "Riesgo grave (p. ej. helada): requiere actuación." },
                        { bg: "#EFEBF7", bd: "#D5CCE9", tc: "#5B4B8A", title: "Púrpura · Modo Manual", desc: "Control manual temporal; devolver a Auto tras actuar." }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 54
                        radius: 10
                        color: modelData.bg
                        border.color: modelData.bd
                        border.width: 1
                        Column {
                            anchors.fill: parent
                            anchors.margins: 9
                            spacing: 2
                            Text { text: modelData.title; font.pixelSize: 12; font.bold: true; color: modelData.tc }
                            Text { text: modelData.desc; font.pixelSize: 11; color: theme.textPrimary; width: parent.width; elide: Text.ElideRight }
                        }
                    }
                }
            }

            Text {
                text: "2. CÓMO OPERAR EN 3 PASOS"
                font.pixelSize: 11
                font.bold: true
                color: theme.textSecondary
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: stepsCol.implicitHeight + 16
                radius: 10
                color: theme.bgCardSoft
                border.color: theme.borderDefault

                Column {
                    id: stepsCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: theme.textPrimary; text: "• En Supervisión, toca cualquier invernadero para controlar ventana (% abierta), malla, bomba o calefacción al momento." }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: theme.textPrimary; text: "• En Alarmas, 'Reconocer' silencia el aviso; la incidencia sigue activa hasta solucionar la causa." }
                    Text { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: theme.textPrimary; text: "• Operario: supervisa y actúa en emergencia. Supervisor (PIN): edita consignas de riego y clima." }
                }
            }
        }
    }
}
