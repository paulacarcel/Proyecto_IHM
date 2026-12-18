import QtQuick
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

    readonly property bool safeTemp: currentTemp >= 5.0

    signal backClicked()
    signal toggleHeatingClicked()
    signal returnAutoClicked()
    signal closeEmergencyClicked()
    signal simulateRiseClicked()

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 12

        // Fila superior: <- Volver + Banner modo MANUAL en púrpura (nunca ámbar)
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                implicitHeight: 48
                implicitWidth: 106
                radius: 11
                color: theme.secondaryBg
                border.color: theme.borderStrong
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: "← Volver"
                    font.pixelSize: 14
                    font.bold: true
                    color: theme.textPrimary
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backClicked()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 48
                radius: 11
                color: root.manualMode ? theme.manualBg : theme.badgeOkBg
                border.color: root.manualMode ? theme.manualBorder : theme.badgeOkBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    SvgIcon {
                        width: 16
                        height: 16
                        iconName: root.manualMode ? "hand" : "check"
                        color: root.manualMode ? theme.manualText : theme.badgeOkText
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.manualMode
                              ? "Calefacción en modo MANUAL. Recuerda devolverla a automático al superar 5,0 °C."
                              : "Calefacción devuelta a modo AUTOMÁTICO."
                        font.pixelSize: 13
                        font.bold: true
                        color: root.manualMode ? theme.manualText : theme.badgeOkText
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // Split 44% / 56% exacto a .emerg-grid
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // Panel izquierdo (44%)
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
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Column {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: "Calefacción · Invernadero 2"
                                font.family: theme.fontSerif
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Text {
                                text: "Acceso rápido de emergencia · Sin contraseña"
                                font.pixelSize: 12
                                color: theme.textMuted
                            }
                        }
                        SvgIcon {
                            width: 42
                            height: 42
                            iconName: "Lechuga"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: 10
                        color: theme.cardSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14

                            Column {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "ESTADO REAL"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: theme.textMuted
                                }
                                Text {
                                    text: root.sending ? "Enviando..." : (root.heatingOn ? "Encendida" : "Apagada")
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: root.heatingOn ? theme.badgeOkText : theme.critText
                                }
                            }

                            Rectangle {
                                radius: 999
                                color: root.sending ? theme.warnBg : (root.heatingOn ? theme.badgeOkBg : theme.critBg)
                                implicitHeight: 26
                                implicitWidth: cLbl.implicitWidth + 20
                                Text {
                                    id: cLbl
                                    anchors.centerIn: parent
                                    text: root.sending ? "Esperando" : "Confirmado"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: root.sending ? theme.warnText : (root.heatingOn ? theme.badgeOkText : theme.critText)
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Botón Encender/Apagar
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: 11
                        color: root.heatingOn ? theme.critBg : theme.pine
                        border.color: root.heatingOn ? theme.critBorder : theme.pine
                        border.width: 1

                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            SvgIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                iconName: "heat"
                                color: root.heatingOn ? theme.critText : "#FFFFFF"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.heatingOn ? "Apagar calefacción (confirmar)" : "Encender calefacción ahora"
                                font.pixelSize: 14
                                font.bold: true
                                color: root.heatingOn ? theme.critText : "#FFFFFF"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleHeatingClicked()
                        }
                    }

                    // Fila inferior: Volver a auto | Cerrar emergencia
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Rectangle {
                            readonly property bool canAuto: root.manualMode && root.safeTemp
                            Layout.fillWidth: true
                            implicitHeight: 48
                            radius: 11
                            opacity: canAuto ? 1.0 : 0.42
                            color: theme.badgeOkBg
                            border.color: theme.badgeOkBorder
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "Volver a auto"
                                font.pixelSize: 13
                                font.bold: true
                                color: theme.badgeOkText
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: parent.canAuto
                                cursorShape: parent.canAuto ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: root.returnAutoClicked()
                            }
                        }

                        Rectangle {
                            readonly property bool canClose: !root.manualMode && root.safeTemp
                            Layout.fillWidth: true
                            implicitHeight: 48
                            radius: 11
                            opacity: canClose ? 1.0 : 0.42
                            color: theme.pine
                            Text {
                                anchors.centerIn: parent
                                text: "Cerrar emergencia"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#FFFFFF"
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: parent.canClose
                                cursorShape: parent.canClose ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: root.closeEmergencyClicked()
                            }
                        }
                    }
                }
            }

            // Panel derecho (56%)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 56
                Layout.fillHeight: true
                radius: 16
                color: theme.cardBg
                border.color: theme.borderCard
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Column {
                            Layout.fillWidth: true
                            Text {
                                text: "Temperatura en tiempo real"
                                font.family: theme.fontSerif
                                font.pixelSize: 17
                                font.bold: true
                                color: theme.textPrimary
                            }
                            Text {
                                text: "Mínimo seguro: 5,0 °C"
                                font.pixelSize: 13
                                color: theme.textMuted
                            }
                        }

                        Row {
                            spacing: 4
                            Text {
                                text: root.currentTemp.toFixed(1).replace(".", ",")
                                font.pixelSize: 34
                                font.bold: true
                                color: root.safeTemp ? theme.badgeOkText : theme.critText
                            }
                            Text {
                                anchors.baseline: parent.children[0].baseline
                                text: "°C"
                                font.pixelSize: 16
                                font.bold: true
                                color: theme.textMuted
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

                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            implicitHeight: 42
                            implicitWidth: simUpLbl.implicitWidth + 28
                            radius: 11
                            color: theme.badgeOkBg
                            border.color: theme.badgeOkBorder
                            border.width: 1
                            Text {
                                id: simUpLbl
                                anchors.centerIn: parent
                                text: "+ Simular subida (+2,0 °C)"
                                font.pixelSize: 13
                                font.bold: true
                                color: theme.badgeOkText
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.simulateRiseClicked()
                            }
                        }
                    }
                }
            }
        }
    }
}
