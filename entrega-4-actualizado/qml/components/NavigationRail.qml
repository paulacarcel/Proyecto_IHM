import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    width: 88
    color: theme.bgCard
    border.width: 0

    Theme { id: theme }

    property int currentTab: 0
    property bool isSupervisor: false
    property int activeAlarmCount: 0
    property bool hasCriticalAlarm: false

    signal tabSelected(int idx)
    signal roleClicked()
    signal helpClicked()

    // Borde derecho sutil
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: theme.borderDefault
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 8

        // Arriba a la izquierda: indicador de ROL muy visible
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            radius: 11
            color: root.isSupervisor ? theme.pineSoft : "#ECE8DF"
            border.color: root.isSupervisor ? theme.pineBorder : theme.borderStrong
            border.width: 1

            Column {
                anchors.centerIn: parent
                spacing: 3
                BotanicalIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 18
                    height: 18
                    iconType: root.isSupervisor ? "shield" : "user"
                    strokeColor: root.isSupervisor ? theme.pine : theme.textPrimary
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.isSupervisor ? "Supervisor" : "Operario"
                    font.pixelSize: 11
                    font.bold: true
                    color: root.isSupervisor ? theme.pine : theme.textPrimary
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.roleClicked()
            }
        }

        Item { Layout.fillHeight: true }

        // Navegación principal (4 botones >= 48x48 px)
        Column {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [
                    { idx: 0, label: "Supervisión", icon: "supervision" },
                    { idx: 1, label: "Alarmas", icon: "alarm" },
                    { idx: 2, label: "Ajustes", icon: "settings" },
                    { idx: 3, label: "Históricos", icon: "history" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isActive: root.currentTab === modelData.idx
                    width: 74
                    height: 62
                    anchors.horizontalCenter: parent.horizontalCenter
                    radius: 12
                    color: isActive ? theme.pineSoft : "transparent"
                    border.color: isActive ? theme.pineBorder : "transparent"
                    border.width: 1

                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        BotanicalIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 22
                            height: 22
                            iconType: modelData.icon
                            strokeColor: isActive ? theme.pine : theme.textSecondary
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            font.pixelSize: 11
                            font.bold: isActive
                            color: isActive ? theme.pine : theme.textSecondary
                        }
                    }

                    // Badge contador de alarmas activas
                    Rectangle {
                        visible: modelData.idx === 1 && root.activeAlarmCount > 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 5
                        anchors.rightMargin: 6
                        width: 20
                        height: 18
                        radius: 9
                        color: root.hasCriticalAlarm ? theme.critText : theme.warnText
                        Text {
                            anchors.centerIn: parent
                            text: String(root.activeAlarmCount)
                            font.pixelSize: 10
                            font.bold: true
                            color: "#FFFFFF"
                        }
                    }

                    // Candado si Ajustes requiere Supervisor
                    BotanicalIcon {
                        visible: modelData.idx === 2 && !root.isSupervisor
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 6
                        anchors.rightMargin: 7
                        width: 12
                        height: 12
                        iconType: "lock"
                        strokeColor: theme.textSecondary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tabSelected(modelData.idx)
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Abajo a la izquierda: Ayuda contextual (?)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 11
            color: theme.bgCardSoft
            border.color: theme.borderDefault
            border.width: 1

            Row {
                anchors.centerIn: parent
                spacing: 4
                BotanicalIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    iconType: "help"
                    strokeColor: theme.textPrimary
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Ayuda"
                    font.pixelSize: 12
                    font.bold: true
                    color: theme.textPrimary
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.helpClicked()
            }
        }
    }
}
