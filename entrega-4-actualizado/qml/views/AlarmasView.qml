import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var alarms: []
    property int selectedAlarmId: 1
    property string alarmFilter: "Todas" // "Todas", "Activas", "Resueltas"

    signal selectAlarm(int alarmId)
    signal filterChanged(string nextFilter)
    signal acknowledgeAlarm(int alarmId)
    signal openHeatingEmergency()
    signal simulateCriticalAlarm()

    readonly property var filteredAlarms: {
        var out = []
        for (var i = 0; i < alarms.length; i++) {
            var a = alarms[i]
            if (alarmFilter === "Activas" && !a.active) continue
            if (alarmFilter === "Resueltas" && a.active) continue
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

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Cabecera y filtros
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: "Alarmas e incidencias"
                    font.family: theme.fontSerif
                    font.pixelSize: 22
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: "Prioridad ISA-18.2 · Reconocer silencia el aviso hasta resolver"
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }

            Row {
                spacing: 6
                Repeater {
                    model: ["Todas", "Activas", "Resueltas"]
                    delegate: Button {
                        required property string modelData
                        readonly property bool isSel: root.alarmFilter === modelData
                        implicitHeight: 38
                        implicitWidth: fLbl.implicitWidth + 24
                        background: Rectangle {
                            radius: 9
                            color: isSel ? theme.pine : theme.bgCard
                            border.color: isSel ? theme.pine : theme.borderDefault
                            border.width: 1
                        }
                        contentItem: Text {
                            id: fLbl
                            text: modelData
                            font.pixelSize: 12
                            font.bold: true
                            color: isSel ? "#FFFFFF" : theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.filterChanged(modelData)
                    }
                }
            }

            Button {
                text: "Simular alarma crítica"
                implicitHeight: 40
                implicitWidth: 168
                background: Rectangle {
                    radius: 10
                    color: theme.critBg
                    border.color: theme.critBorder
                    border.width: 1.5
                }
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.critText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: root.simulateCriticalAlarm()
            }
        }

        // Cuerpo en dos columnas
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Lista priorizada
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ListView {
                    anchors.fill: parent
                    anchors.margins: 10
                    clip: true
                    spacing: 8
                    model: root.filteredAlarms

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSel: root.currentAlarm && root.currentAlarm.id === modelData.id
                        readonly property color accentCol: modelData.level === "crit" ? theme.critText : (modelData.level === "warn" ? theme.warnText : theme.pine)
                        readonly property color pillBg: modelData.level === "crit" ? theme.critBg : (modelData.level === "warn" ? theme.warnBg : theme.pineSoft)

                        width: ListView.view.width
                        height: 76
                        radius: 11
                        color: isSel ? (modelData.level === "crit" ? "#FDF3F2" : (modelData.level === "warn" ? "#FCF4E4" : "#F2F5EE")) : theme.bgCardSoft
                        border.color: isSel ? accentCol : theme.borderDefault
                        border.width: isSel ? 2 : 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 8
                                color: pillBg
                                BotanicalIcon {
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    iconType: modelData.active ? "alarm" : "check"
                                    strokeColor: accentCol
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 3
                                Row {
                                    spacing: 6
                                    Rectangle {
                                        radius: 999
                                        color: pillBg
                                        implicitHeight: 20
                                        implicitWidth: lvTxt.implicitWidth + 14
                                        Text {
                                            id: lvTxt
                                            anchors.centerIn: parent
                                            text: modelData.levelLabel
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: accentCol
                                        }
                                    }
                                    Text {
                                        text: modelData.time + " · Inv. " + modelData.ghId + " (" + modelData.crop + ")"
                                        font.pixelSize: 12
                                        color: theme.textSecondary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                Text {
                                    text: modelData.title
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: theme.textPrimary
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                            }

                            Button {
                                visible: modelData.active && !modelData.ack
                                text: "Reconocer"
                                implicitWidth: 96
                                implicitHeight: 40
                                background: Rectangle {
                                    radius: 8
                                    color: theme.bgCard
                                    border.color: accentCol
                                    border.width: 1.5
                                }
                                contentItem: Text {
                                    text: parent.text
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: accentCol
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                onClicked: root.acknowledgeAlarm(modelData.id)
                            }

                            Text {
                                visible: modelData.active && modelData.ack
                                text: "Reconocida"
                                font.pixelSize: 12
                                font.bold: true
                                color: accentCol
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            onClicked: root.selectAlarm(modelData.id)
                        }
                    }
                }
            }

            // Panel derecho: Detalle + "Cómo se solucionó"
            Rectangle {
                Layout.preferredWidth: 345
                Layout.fillHeight: true
                radius: theme.cardRadius
                color: theme.bgCard
                border.color: theme.borderDefault
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10
                    visible: root.currentAlarm !== null

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Detalle de incidencia"
                            font.family: theme.fontSerif
                            font.pixelSize: 17
                            font.bold: true
                            color: theme.textPrimary
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 999
                            color: root.currentAlarm && root.currentAlarm.active ? theme.critBg : theme.pineSoft
                            implicitHeight: 24
                            implicitWidth: stBadge.implicitWidth + 14
                            Text {
                                id: stBadge
                                anchors.centerIn: parent
                                text: root.currentAlarm
                                      ? (root.currentAlarm.active ? (root.currentAlarm.ack ? "Activa · Reconocida" : "Activa · Sin reconocer") : "Resuelta")
                                      : ""
                                font.pixelSize: 11
                                font.bold: true
                                color: root.currentAlarm && root.currentAlarm.active ? theme.critText : theme.pine
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.currentAlarm ? root.currentAlarm.title : ""
                        font.pixelSize: 15
                        font.bold: true
                        color: theme.textPrimary
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: theme.borderDefault
                    }

                    Column {
                        Layout.fillWidth: true
                        spacing: 8
                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            text: root.currentAlarm ? ("<b>Causa:</b> " + root.currentAlarm.cause) : ""
                            textFormat: Text.RichText
                            font.pixelSize: 12
                            color: theme.textPrimary
                        }
                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            text: root.currentAlarm ? ("<b>Riesgo:</b> " + root.currentAlarm.risk) : ""
                            textFormat: Text.RichText
                            font.pixelSize: 12
                            color: theme.textPrimary
                        }
                        Text {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            text: root.currentAlarm ? ("<b>Acción recomendada:</b> " + root.currentAlarm.action) : ""
                            textFormat: Text.RichText
                            font.pixelSize: 12
                            color: theme.textPrimary
                        }
                    }

                    // Tarjeta verde: "Cómo se solucionó" en alarmas cerradas
                    Rectangle {
                        visible: root.currentAlarm && !root.currentAlarm.active && root.currentAlarm.resolution !== ""
                        Layout.fillWidth: true
                        Layout.preferredHeight: solCol.implicitHeight + 22
                        radius: 11
                        color: theme.pineSoft
                        border.color: theme.pineBorder
                        border.width: 1

                        Column {
                            id: solCol
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 4
                            Text {
                                text: "CÓMO SE SOLUCIONÓ"
                                font.pixelSize: 11
                                font.bold: true
                                color: theme.pine
                            }
                            Text {
                                width: parent.width
                                wrapMode: Text.WordWrap
                                text: root.currentAlarm ? root.currentAlarm.resolution : ""
                                font.pixelSize: 12
                                color: theme.textPrimary
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Button {
                        visible: root.currentAlarm && root.currentAlarm.active && !root.currentAlarm.ack
                        Layout.fillWidth: true
                        implicitHeight: 46
                        text: "Reconocer alarma"
                        background: Rectangle {
                            radius: 10
                            color: theme.bgCardSoft
                            border.color: theme.borderStrong
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 13
                            font.bold: true
                            color: theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: if (root.currentAlarm) root.acknowledgeAlarm(root.currentAlarm.id)
                    }

                    Button {
                        visible: root.currentAlarm && root.currentAlarm.active && root.currentAlarm.ghId === 2
                        Layout.fillWidth: true
                        implicitHeight: 48
                        text: "Abrir control de calefacción"
                        background: Rectangle {
                            radius: 10
                            color: theme.critText
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 14
                            font.bold: true
                            color: "#FFFFFF"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: root.openHeatingEmergency()
                    }
                }
            }
        }
    }
}
