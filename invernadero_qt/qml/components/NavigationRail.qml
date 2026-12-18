import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    width: 88
    color: theme.railBg

    Theme { id: theme }

    property int currentTab: 0
    property bool isSupervisor: false
    property int activeAlarmCount: 0
    property bool hasCriticalAlarm: false

    signal tabSelected(int idx)
    signal roleClicked()
    signal helpClicked()

    // Borde derecho del rail
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: theme.borderDefault
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 14
        anchors.bottomMargin: 14
        anchors.leftMargin: 7
        anchors.rightMargin: 7
        spacing: 8

        // Arriba a la izquierda: ROL (74x60, verde pino sólido cuando Supervisor)
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 74
            height: 60
            radius: 12
            color: root.isSupervisor ? theme.pine : theme.cardSoft
            border.color: root.isSupervisor ? theme.pineDark : theme.borderStrong
            border.width: 2

            Column {
                anchors.centerIn: parent
                spacing: 3
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "ROL"
                    font.pixelSize: 9
                    font.bold: true
                    color: root.isSupervisor ? "#D5E5D9" : theme.textMedium
                }
                SvgIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 17
                    height: 17
                    iconName: root.isSupervisor ? "key" : "user"
                    color: root.isSupervisor ? "#FFFFFF" : theme.textStrong
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.isSupervisor ? "Supervisor" : "Operario"
                    font.pixelSize: 11
                    font.bold: true
                    color: root.isSupervisor ? "#FFFFFF" : theme.textStrong
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.roleClicked()
            }
        }

        Item { Layout.fillHeight: true }

        // Botones centrales de navegación (72x60)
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
                    width: 72
                    height: 60
                    anchors.horizontalCenter: parent.horizontalCenter
                    radius: 12
                    color: isActive ? theme.pineSoft : "transparent"
                    border.color: isActive ? theme.pineBorder : "transparent"
                    border.width: 1

                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        SvgIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 20
                            height: 20
                            iconName: modelData.icon
                            color: isActive ? theme.pine : theme.textMuted
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            font.pixelSize: 11
                            font.bold: isActive
                            color: isActive ? theme.pine : theme.textMuted
                        }
                    }

                    // Badge contador de alarmas activas
                    Rectangle {
                        visible: modelData.idx === 1 && root.activeAlarmCount > 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 5
                        anchors.rightMargin: 6
                        width: 18
                        height: 18
                        radius: 9
                        color: root.hasCriticalAlarm ? theme.critRed : theme.warnAmber
                        Text {
                            anchors.centerIn: parent
                            text: String(root.activeAlarmCount)
                            font.pixelSize: 11
                            font.bold: true
                            color: "#FFFFFF"
                        }
                    }

                    // Candado en Ajustes si Operario
                    SvgIcon {
                        visible: modelData.idx === 2 && !root.isSupervisor
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 6
                        anchors.rightMargin: 7
                        width: 11
                        height: 11
                        iconName: "lock"
                        color: "#8A8478"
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

        // Abajo: ? Ayuda (72x48)
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 72
            height: 48
            radius: 11
            color: theme.bgCanvas
            border.color: theme.borderDefault
            border.width: 1

            Column {
                anchors.centerIn: parent
                spacing: 2
                SvgIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 18
                    height: 18
                    iconName: "help"
                    color: theme.textMedium
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Ayuda"
                    font.pixelSize: 11
                    font.bold: true
                    color: theme.textMedium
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
