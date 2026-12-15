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
    property real oldTemp: 22
    property real newTemp: 12
    property string ghLabel: "Invernadero 1 · Tomate"

    signal confirmed()

    function open() {
        opened = true
        forceActiveFocus()
    }
    function close() {
        opened = false
    }

    Rectangle { anchors.fill: parent; color: "#88151412" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 440
        height: brCol.implicitHeight + 40
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.warnText
        border.width: 2

        ColumnLayout {
            id: brCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    width: 40; height: 40; radius: 10
                    color: theme.warnBg; border.color: theme.warnBorder
                    BotanicalIcon { anchors.centerIn: parent; width: 22; height: 22; iconType: "warning"; strokeColor: theme.warnText }
                }
                Column {
                    Layout.fillWidth: true
                    Text {
                        text: "Cambio brusco de temperatura"
                        font.family: theme.fontSerif
                        font.pixelSize: 18
                        font.bold: true
                        color: theme.textPrimary
                    }
                    Text {
                        text: root.ghLabel + " · Consigna climática"
                        font.pixelSize: 12
                        color: theme.textSecondary
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                radius: 11
                color: theme.warnBg
                border.color: theme.warnBorder

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Variación ≥ 10 °C en pausa hasta confirmación"
                        font.pixelSize: 12
                        font.bold: true
                        color: theme.warnText
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.oldTemp + " °C  →  " + root.newTemp + " °C  (Δ " + Math.abs(root.newTemp - root.oldTemp) + " °C)"
                        font.pixelSize: 20
                        font.bold: true
                        color: theme.textPrimary
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: "Cancelar / reajustar"
                    background: Rectangle { radius: 10; color: theme.bgCardSoft; border.color: theme.borderStrong }
                    contentItem: Text { text: parent.text; font.pixelSize: 13; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.close()
                }

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: "Confirmar cambio"
                    background: Rectangle { radius: 10; color: theme.pine }
                    contentItem: Text { text: parent.text; font.pixelSize: 13; font.bold: true; color: "#FFFFFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: {
                        root.close()
                        root.confirmed()
                    }
                }
            }
        }
    }
}
