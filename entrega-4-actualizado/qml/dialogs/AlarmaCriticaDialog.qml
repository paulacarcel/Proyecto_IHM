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

    Rectangle {
        anchors.fill: parent
        color: "#88151412"
    }

    MouseArea {
        anchors.fill: parent
    }

    Rectangle {
        width: 470
        height: cardCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.critText
        border.width: 2.5

        ColumnLayout {
            id: cardCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 44
                    height: 44
                    radius: 12
                    color: theme.critBg
                    border.color: theme.critBorder
                    BotanicalIcon {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        iconType: "alarm"
                        strokeColor: theme.critText
                    }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: "ALARMA CRÍTICA · HELADA"
                        font.pixelSize: 18
                        font.bold: true
                        color: theme.critText
                    }
                    Text {
                        text: "Invernadero 2 (Lechuga) · 04:12 · Señal persistente"
                        font.pixelSize: 12
                        color: theme.textSecondary
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: infoCol.implicitHeight + 20
                radius: 11
                color: theme.critBg
                border.color: theme.critBorder

                Column {
                    id: infoCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 5
                    Text {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "<b>Causa:</b> la temperatura interior (1,8 °C) ha caído por debajo del mínimo seguro (5,0 °C)."
                        textFormat: Text.RichText
                        font.pixelSize: 12
                        color: theme.textPrimary
                    }
                    Text {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "<b>Riesgo:</b> pérdida de cosecha de lechuga por congelación."
                        textFormat: Text.RichText
                        font.pixelSize: 12
                        color: theme.textPrimary
                    }
                    Text {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "<b>Acción recomendada:</b> activar la calefacción de emergencia."
                        textFormat: Text.RichText
                        font.pixelSize: 12
                        color: theme.textPrimary
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    text: root.acknowledged ? "Reconocida" : "1. Reconocer"
                    background: Rectangle {
                        radius: 10
                        color: root.acknowledged ? theme.pineSoft : theme.bgCardSoft
                        border.color: root.acknowledged ? theme.pineBorder : theme.borderStrong
                        border.width: 1.5
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 14
                        font.bold: true
                        color: root.acknowledged ? theme.pine : theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        root.acknowledged = true
                        root.alarmAcknowledged()
                    }
                }

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    enabled: root.acknowledged
                    text: root.acknowledged ? "2. Ir a calefacción" : "Ir a calefacción (reconoce antes)"
                    background: Rectangle {
                        radius: 10
                        color: root.acknowledged ? theme.critText : theme.bgTrack
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        font.bold: true
                        color: root.acknowledged ? "#FFFFFF" : theme.textSecondary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        root.close()
                        root.goToHeating()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: "Reconocer silencia el aviso acústico; el fallo sigue activo hasta recuperar los 5,0 °C."
                font.pixelSize: 12
                color: theme.textSecondary
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }
}
