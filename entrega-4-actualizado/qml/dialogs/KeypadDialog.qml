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
    property string fieldKey: ""
    property string titleText: "Ajustar consigna"
    property string unitText: "°C"
    property int minVal: 5
    property int maxVal: 40
    property string bufferText: "22"
    property string errorText: ""

    signal valueApplied(string key, int val)

    function openField(key, title, unit, currentVal, minV, maxV) {
        fieldKey = key
        titleText = title
        unitText = unit
        minVal = minV
        maxVal = maxV
        bufferText = String(currentVal)
        errorText = ""
        opened = true
        forceActiveFocus()
    }
    function close() {
        opened = false
    }

    function tapDigit(d) {
        errorText = ""
        if (bufferText === "0") bufferText = d
        else if (bufferText.length < 4) bufferText = bufferText + d
    }

    function backspace() {
        errorText = ""
        if (bufferText.length > 0) bufferText = bufferText.slice(0, bufferText.length - 1)
    }

    function applyValue() {
        var n = parseInt(bufferText, 10)
        if (isNaN(n) || n < minVal || n > maxVal) {
            errorText = "Valor fuera de rango permitido (" + minVal + " – " + maxVal + " " + unitText + ")"
            return
        }
        var k = fieldKey
        close()
        valueApplied(k, n)
    }

    Rectangle { anchors.fill: parent; color: "#88151412" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 380
        height: kpCol.implicitHeight + 36
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.borderStrong
        border.width: 1.5

        ColumnLayout {
            id: kpCol
            anchors.fill: parent
            anchors.margins: 18
            spacing: 10

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: root.titleText
                    font.family: theme.fontSerif
                    font.pixelSize: 18
                    font.bold: true
                    color: theme.textPrimary
                }
                Text {
                    text: "Rango permitido: " + root.minVal + " – " + root.maxVal + " " + root.unitText
                    font.pixelSize: 12
                    color: theme.textSecondary
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                radius: 10
                color: theme.bgCardSoft
                border.color: root.errorText !== "" ? theme.critText : theme.borderStrong
                border.width: root.errorText !== "" ? 1.5 : 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    Text {
                        text: root.unitText
                        font.pixelSize: 13
                        font.bold: true
                        color: theme.textSecondary
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.bufferText === "" ? "—" : root.bufferText
                        font.pixelSize: 24
                        font.bold: true
                        color: theme.textPrimary
                    }
                }
            }

            Text {
                visible: root.errorText !== ""
                Layout.fillWidth: true
                text: root.errorText
                font.pixelSize: 12
                font.bold: true
                color: theme.critText
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0", "Limpiar"]
                    delegate: Button {
                        required property string modelData
                        Layout.fillWidth: true
                        implicitHeight: 46
                        text: modelData
                        background: Rectangle {
                            radius: 9
                            color: modelData.length === 1 ? theme.bgCardSoft : theme.bgTrack
                            border.color: theme.borderDefault
                        }
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: modelData.length === 1 ? 17 : 12.5
                            font.bold: true
                            color: theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: {
                            if (modelData === "Borrar") root.backspace()
                            else if (modelData === "Limpiar") { root.bufferText = ""; root.errorText = "" }
                            else root.tapDigit(modelData)
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: "Cancelar"
                    background: Rectangle { radius: 10; color: theme.bgCardSoft; border.color: theme.borderStrong }
                    contentItem: Text { text: parent.text; font.pixelSize: 13; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.close()
                }

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: "Aplicar"
                    background: Rectangle { radius: 10; color: theme.pine }
                    contentItem: Text { text: parent.text; font.pixelSize: 14; font.bold: true; color: "#FFFFFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.applyValue()
                }
            }
        }
    }
}
