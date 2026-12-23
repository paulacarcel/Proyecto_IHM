import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root

    Theme { id: theme }

    property var greenhouses: []
    property var alarms: []
    property bool isDesktopMode: false

    signal selectGreenhouse(int ghId)
    signal handleBannerAlarm(int alarmId, bool isCriticalFrost)

    readonly property var activeAlarms: {
        var out = []
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].active) out.push(alarms[i])
        }
        return out
    }

    readonly property var topAlarm: {
        for (var i = 0; i < activeAlarms.length; i++) {
            if (activeAlarms[i].level === "crit") return activeAlarms[i]
        }
        return activeAlarms.length > 0 ? activeAlarms[0] : null
    }

    readonly property bool isTopCrit: topAlarm !== null && topAlarm.level === "crit"
    readonly property int extraCount: Math.max(0, activeAlarms.length - 1)

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 8
        anchors.bottomMargin: 14
        spacing: 10

        // Banner compacto (42px) cuando hay incidencias activas, idéntico a .sup-alarm-banner
        Rectangle {
            visible: root.topAlarm !== null
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 11
            color: root.isTopCrit ? theme.critBannerBg : "#FAF0DC"
            border.color: root.isTopCrit ? theme.critBannerBorder : theme.warnBorder
            border.width: 2

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 9
                    SvgIcon {
                        width: 17
                        height: 17
                        iconName: root.isTopCrit ? "crit" : "warn"
                        color: root.isTopCrit ? "#962218" : "#8A560F"
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.topAlarm
                              ? ((root.isTopCrit ? "ALARMA CRÍTICA" : "AVISO ACTIVO")
                                 + " · " + root.topAlarm.title + " (" + root.topAlarm.time + ")"
                                 + (root.extraCount > 0 ? (" · +" + root.extraCount + (root.extraCount === 1 ? " aviso" : " avisos")) : ""))
                              : ""
                        font.pixelSize: 13
                        font.bold: true
                        color: root.isTopCrit ? "#962218" : "#8A560F"
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    implicitHeight: 32
                    implicitWidth: actBtnLbl.implicitWidth + 24
                    radius: 9
                    color: root.isTopCrit ? theme.critRed : theme.secondaryBg
                    border.color: root.isTopCrit ? theme.critRed : theme.borderStrong
                    border.width: 1

                    Text {
                        id: actBtnLbl
                        anchors.centerIn: parent
                        text: "Atender alarma ›"
                        font.pixelSize: 12
                        font.bold: true
                        color: root.isTopCrit ? "#FFFFFF" : theme.textPrimary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.topAlarm) {
                                root.handleBannerAlarm(root.topAlarm.id, String(root.topAlarm.faultKey || "").indexOf("frost") === 0 && root.isTopCrit)
                            }
                        }
                    }
                }
            }
        }

        // Grid de las 3 tarjetas sinópticas (spacing: 16px, idéntico a .syn-grid)
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            Repeater {
                model: root.greenhouses
                delegate: GreenhouseCard {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ghId: modelData.id
                    name: modelData.name
                    crop: modelData.crop
                    status: modelData.status
                    statusLabel: modelData.statusLabel
                    sensorLost: modelData.sensorLost
                    temp: modelData.sensorLost ? 0.0 : modelData.temp
                    tempMin: modelData.tempMin
                    tempMax: modelData.tempMax
                    soil: modelData.soil
                    soilMin: modelData.soilMin
                    soilMax: modelData.soilMax
                    airHum: modelData.airHum
                    rad: modelData.rad
                    actuators: modelData.actuators
                    isDesktopMode: root.isDesktopMode
                    onCardClicked: root.selectGreenhouse(modelData.id)
                }
            }
        }
    }
}
