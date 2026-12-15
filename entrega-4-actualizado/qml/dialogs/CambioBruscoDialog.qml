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
    property real oldTemp: 22
    property real newTemp: 12
    property string ghLabel: "Invernadero 1 · Tomate"

    signal confirmed()

    function open() { opened = true; forceActiveFocus() }
    function close() { opened = false }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 480
        height: brCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.warnAmber
        border.width: 2

        ColumnLayout {
            id: brCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text { text: "Cambio brusco de temperatura"; font.pixelSize: 18; font.bold: true; color: theme.textPrimary }
                Text { text: root.ghLabel + " · Consigna climática"; font.pixelSize: 13; color: theme.textMuted }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 80
                radius: 10
                color: theme.warnBg
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Variación ≥ 10 °C en pausa"; font.pixelSize: 13; font.bold: true; color: "#8A560F" }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.oldTemp + " °C → " + root.newTemp + " °C  (Δ " + Math.abs(root.newTemp - root.oldTemp) + " °C)"
                        font.pixelSize: 22; font.bold: true; color: theme.textPrimary
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: "Reajustar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.pine
                    Text { anchors.centerIn: parent; text: "Confirmar cambio"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.close(); root.confirmed() } }
                }
            }
        }
    }
}
