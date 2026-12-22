import QtQuick
import QtQuick.Layouts

Item {
    id: root
    implicitHeight: 54
    height: 54

    Theme { id: theme }

    property string primaryTitle: "Finca · Supervisión general"
    property string parentCrumb: ""
    property string childCrumb: ""
    property int critCount: 1
    property int warnCount: 2
    property real extTemp: 9.0
    property int extHum: 70

    signal parentCrumbClicked()
    signal alertPillClicked()

    readonly property bool hasParent: parentCrumb !== ""
    readonly property string alertState: critCount > 0 ? "crit" : (warnCount > 0 ? "warn" : "ok")
    readonly property string alertText: {
        if (critCount > 0) return critCount + " Crítica · " + warnCount + " Avisos"
        if (warnCount > 0) return warnCount + " Avisos"
        return "Todo normal"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.topMargin: 4
        spacing: 12

        // Breadcrumb izquierdo (Georgia 20px)
        Row {
            Layout.fillWidth: true
            spacing: 8

            Text {
                visible: !root.hasParent
                text: root.primaryTitle
                font.family: theme.fontSerif
                font.pixelSize: 20
                font.bold: true
                color: theme.textPrimary
            }

            Text {
                visible: root.hasParent
                text: root.parentCrumb
                font.family: theme.fontSerif
                font.pixelSize: 20
                font.bold: true
                color: theme.textMuted
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.parentCrumbClicked()
                }
            }

            Text {
                visible: root.hasParent
                text: "›"
                font.family: theme.fontSerif
                font.pixelSize: 20
                color: "#9A9488"
            }

            Text {
                visible: root.hasParent
                text: root.childCrumb
                font.family: theme.fontSerif
                font.pixelSize: 20
                font.bold: true
                color: theme.textPrimary
            }
        }

        // Píldoras derechas
        Row {
            spacing: 10

            // Ext. 9 °C · 70 % HR
            Rectangle {
                height: 36
                width: extRow.implicitWidth + 26
                radius: 18
                color: theme.railBg
                border.color: theme.borderDefault
                border.width: 1

                Row {
                    id: extRow
                    anchors.centerIn: parent
                    spacing: 7
                    SvgIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 15
                        height: 15
                        iconName: "sun"
                        color: theme.textMedium
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Ext. " + Math.round(root.extTemp) + " °C · " + root.extHum + " % HR"
                        font.pixelSize: 12
                        font.bold: true
                        color: theme.textMedium
                    }
                }
            }

            // Pill global de alertas
            Rectangle {
                height: 38
                width: alRow.implicitWidth + 28
                radius: 19
                color: root.alertState === "crit" ? theme.critBg : (root.alertState === "warn" ? theme.warnBg : theme.badgeOkBg)
                border.color: root.alertState === "crit" ? theme.critBorder : (root.alertState === "warn" ? theme.warnBorder : theme.badgeOkBorder)
                border.width: 1

                Row {
                    id: alRow
                    anchors.centerIn: parent
                    spacing: 7
                    SvgIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        iconName: root.alertState === "crit" ? "crit" : (root.alertState === "warn" ? "warn" : "check")
                        color: root.alertState === "crit" ? theme.critText : (root.alertState === "warn" ? "#945F11" : theme.badgeOkText)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.alertText
                        font.pixelSize: 12
                        font.bold: true
                        color: root.alertState === "crit" ? theme.critText : (root.alertState === "warn" ? "#945F11" : theme.badgeOkText)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.alertPillClicked()
                }
            }
        }
    }
}
