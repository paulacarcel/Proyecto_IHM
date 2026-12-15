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

    function open() { opened = true; forceActiveFocus() }
    function close() { opened = false }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 560
        height: helpCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.borderStrong
        border.width: 1

        ColumnLayout {
            id: helpCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Guía rápida"; font.family: theme.fontSerif; font.pixelSize: 20; font.bold: true; color: theme.textPrimary }
                Item { Layout.fillWidth: true }
                Rectangle {
                    implicitHeight: 36; implicitWidth: 74; radius: 10
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: "Cerrar"; font.pixelSize: 13; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
                }
            }

            // 1. 5 Colores en 1 vistazo
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 7
                Text { text: "QUÉ SIGNIFICA CADA COLOR"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { bg: "#F9DCD9", bd: "#E5A9A2", tc: "#B22A1E", sc: "#7D1D14", t: "Rojo", s: "Emergencia" },
                            { bg: "#F7E8CC", bd: "#DFC08A", tc: "#9A5F0F", sc: "#6E4307", t: "Ámbar", s: "Aviso" },
                            { bg: "#E7EFE8", bd: "#C2D5C5", tc: "#2F5D3D", sc: "#22402C", t: "Verde", s: "Normal" },
                            { bg: "#E9F2F7", bd: "#BBD4E3", tc: "#2C5E7A", sc: "#1E475E", t: "Azul", s: "Riego" },
                            { bg: "#EFEBF7", bd: "#C9BFE3", tc: "#5B4B8A", sc: "#423469", t: "Morado", s: "Manual" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            height: 50
                            radius: 10
                            color: modelData.bg
                            border.color: modelData.bd
                            border.width: 1
                            Column {
                                anchors.centerIn: parent; spacing: 2
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.t; font.pixelSize: 13; font.bold: true; color: modelData.tc }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.s; font.pixelSize: 11; color: modelData.sc }
                            }
                        }
                    }
                }
            }

            // 2. Protocolo helada en 3 pasos
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 7
                Text { text: "SI SALTA UNA HELADA"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { tc: "#B22A1E", t: "1. Reconocer", s: "Toca <b>Atender alarma</b> y silencia el aviso." },
                            { tc: "#2A2925", t: "2. Calentar", s: "Enciende calefacción (sin contraseña)." },
                            { tc: "#2F5D3D", t: "3. Cerrar (> 5 °C)", s: "Devuelve a <b>Auto</b> y cierra emergencia." }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            height: 68
                            radius: 10
                            color: theme.cardSoft
                            Column {
                                anchors.fill: parent; anchors.margins: 10; spacing: 3
                                Text { text: modelData.t; font.pixelSize: 12; font.bold: true; color: modelData.tc }
                                Text { width: parent.width; wrapMode: Text.WordWrap; text: modelData.s; textFormat: Text.RichText; font.pixelSize: 12; color: "#4A4842" }
                            }
                        }
                    }
                }
            }

            // 3. Qué hace cada zona
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 7
                Text { text: "QUÉ HACE CADA ZONA"; font.pixelSize: 12; font.bold: true; color: theme.textMuted }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { t: "Tocar tarjeta", s: "Ver sensores o abrir ventana, malla o riego." },
                            { t: "ROL (arriba izq.)", s: "Cambiar a Supervisor con PIN para Ajustes." },
                            { t: "Ajustes", s: "Usa <b>− / +</b> o toca el número para escribir." }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            height: 66
                            radius: 10
                            color: theme.cardBg
                            border.color: theme.borderCard
                            border.width: 1
                            Column {
                                anchors.fill: parent; anchors.margins: 9; spacing: 2
                                Text { text: modelData.t; font.pixelSize: 12; font.bold: true; color: theme.textPrimary }
                                Text { width: parent.width; wrapMode: Text.WordWrap; text: modelData.s; textFormat: Text.RichText; font.pixelSize: 12; color: "#6B665C" }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; implicitHeight: 48; radius: 11
                color: theme.pine
                Text { anchors.centerIn: parent; text: "Entendido"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
            }
        }
    }
}
