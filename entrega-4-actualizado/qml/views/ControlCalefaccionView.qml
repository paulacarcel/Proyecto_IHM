import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property bool heatingOn: false
    property bool manualMode: true
    property bool sending: false
    property real currentTemp: 1.8
    property var tempHistory: [3.4, 2.9, 2.4, 2.0, 1.8]

    readonly property bool safeTempReached: currentTemp >= 5.0

    signal toggleHeatingClicked()
    signal toggleAutoModeClicked()
    signal closeEmergencyClicked()
    signal backToAlarmsClicked()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Cabecera
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                implicitHeight: 44
                implicitWidth: 120
                background: Rectangle {
                    radius: 10
                    color: theme.bgCard
                    border.color: theme.borderStrong
                    border.width: 1
                }
                contentItem: Row {
                    anchors.centerIn: parent
                    spacing: 6
                    BotanicalIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        iconType: "back"
                        strokeColor: theme.textPrimary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Alarmas"
                        font.pixelSize: 13
                        font.bold: true
                        color: theme.textPrimary
                    }
                }
                onClicked: root.backToAlarmsClicked()
            }

            Column {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: "Control de emergencia · Calefacción Invernadero 2"
                    font.family: theme.fontSerif
                    font.pixelSize: 20
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: "Acceso rápido sin contraseña ante helada · Cultivo: Lechuga"
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }
        }

        // Banner modo MANUAL en púrpura pizarra (nunca ámbar)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            radius: 10
            color: root.manualMode ? theme.manualBg : theme.pineSoft
            border.color: root.manualMode ? theme.manualBorder : theme.pineBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                BotanicalIcon {
                    width: 18
                    height: 18
                    iconType: root.manualMode ? "heat" : "check"
                    strokeColor: root.manualMode ? theme.manualText : theme.pine
                }

                Text {
                    Layout.fillWidth: true
                    text: root.manualMode
                          ? "Calefacción en modo MANUAL. Recuerda devolverla a automático al superar los 5,0 °C."
                          : "Calefacción devuelta a modo AUTOMÁTICO."
                    font.pixelSize: 13
                    font.bold: true
                    color: root.manualMode ? theme.manualText : theme.pine
                }
            }
        }

        // Contenido en dos columnas
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Izquierda: Estado confirmado y botones de actuación
            Rectangle {
                Layout.preferredWidth: 330
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Column {
                            Layout.fillWidth: true
                            Text {
                                text: "Control de calefacción"
                                font.family: theme.fontSerif
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Text {
                                text: "Invernadero 2 · Lechuga"
                                font.pixelSize: 12
                                color: theme.textSecondary
                            }
                        }
                        BotanicalIcon {
                            width: 36
                            height: 36
                            iconType: "Lechuga"
                        }
                    }

                    // Tarjeta estado real confirmado
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: 11
                        color: theme.bgCardSoft
                        border.color: theme.borderDefault

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            Column {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "ESTADO REAL DEL ACTUADOR"
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: theme.textSecondary
                                }
                                Text {
                                    text: root.sending ? "Enviando..." : (root.heatingOn ? "Encendida" : "Apagada")
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: root.sending ? theme.warnText : (root.heatingOn ? theme.pine : theme.critText)
                                }
                            }
                            Rectangle {
                                radius: 999
                                color: root.sending ? theme.warnBg : (root.heatingOn ? theme.pineSoft : theme.critBg)
                                implicitHeight: 26
                                implicitWidth: confTxt.implicitWidth + 16
                                Text {
                                    id: confTxt
                                    anchors.centerIn: parent
                                    text: root.sending ? "Esperando" : "Confirmado"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: root.sending ? theme.warnText : (root.heatingOn ? theme.pine : theme.critText)
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 50
                        text: root.heatingOn ? "Apagar calefacción" : "Encender calefacción (+1,5 °C)"
                        background: Rectangle {
                            radius: 10
                            color: root.heatingOn ? theme.critBg : theme.pine
                            border.color: root.heatingOn ? theme.critBorder : theme.pine
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 14
                            font.bold: true
                            color: root.heatingOn ? theme.critText : "#FFFFFF"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.toggleHeatingClicked()
                    }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 46
                        text: root.manualMode ? "Volver a automático" : "Pasar a manual"
                        background: Rectangle {
                            radius: 10
                            color: root.manualMode ? theme.bgCardSoft : theme.manualBg
                            border.color: root.manualMode ? theme.borderStrong : theme.manualBorder
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 13
                            font.bold: true
                            color: root.manualMode ? theme.textPrimary : theme.manualText
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.toggleAutoModeClicked()
                    }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        enabled: root.safeTempReached
                        text: root.safeTempReached
                              ? "Cerrar emergencia (≥ 5,0 °C)"
                              : "Cerrar emergencia (bloqueado < 5,0 °C)"
                        background: Rectangle {
                            radius: 10
                            color: root.safeTempReached ? theme.pine : theme.bgTrack
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            font.bold: true
                            color: root.safeTempReached ? "#FFFFFF" : theme.textSecondary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.closeEmergencyClicked()
                    }
                }
            }

            // Derecha: Temperatura en tiempo real + gráfica térmica
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: "TEMPERATURA INTERIOR EN TIEMPO REAL"
                                font.pixelSize: 11
                                font.bold: true
                                color: theme.textSecondary
                            }
                            Row {
                                spacing: 8
                                Text {
                                    text: root.currentTemp.toFixed(1).replace(".", ",") + " °C"
                                    font.pixelSize: 34
                                    font.bold: true
                                    color: root.safeTempReached ? theme.pine : theme.critText
                                }
                                Text {
                                    anchors.baseline: parent.children[0].baseline
                                    text: root.safeTempReached ? "· Fuera de riesgo de helada" : "· Mínimo seguro: 5,0 °C"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: root.safeTempReached ? theme.pine : theme.critText
                                }
                            }
                        }
                    }

                    ChartCanvas {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        chartMode: "emergency"
                        emergHistory: root.tempHistory
                        safeThreshold: 5.0
                    }
                }
            }
        }
    }
}
