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
    property string fieldKey: ""
    property string titleText: "Ajustar consigna"
    property string unitText: "°C"
    property int minVal: 5
    property int maxVal: 40
    property string bufferText: "22"
    property string errorText: ""

    signal valueApplied(string key, int val)

    function openField(key, title, unit, currentVal, minV, maxV) {
        fieldKey = key; titleText = title; unitText = unit
        minVal = minV; maxVal = maxV
        bufferText = String(currentVal); errorText = ""
        opened = true; forceActiveFocus()
    }
    function close() { opened = false }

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
            errorText = "Valor fuera de rango permitido (" + minVal + "–" + maxVal + " " + unitText + ")"
            return
        }
        var k = fieldKey
        close()
        valueApplied(k, n)
    }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 390
        height: kpCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.borderStrong
        border.width: 1

        ColumnLayout {
            id: kpCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text { text: root.titleText; font.family: theme.fontSerif; font.pixelSize: 19; font.bold: true; color: theme.textPrimary }
                Text { text: "Válido: " + root.minVal + "–" + root.maxVal + " " + root.unitText; font.pixelSize: 13; color: theme.textMuted }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 52; radius: 11
                color: theme.bgCanvas
                border.color: root.errorText !== "" ? theme.critText : theme.borderStrong
                border.width: root.errorText !== "" ? 2 : 1
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16
                    Text { text: root.unitText; font.pixelSize: 13; font.bold: true; color: theme.textMuted }
                    Item { Layout.fillWidth: true }
                    Text { text: root.bufferText === "" ? "—" : root.bufferText; font.pixelSize: 24; font.bold: true; color: theme.textPrimary }
                }
            }

            Text {
                visible: root.errorText !== ""
                Layout.fillWidth: true
                text: root.errorText
                font.pixelSize: 13; font.bold: true; color: theme.critText
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3; columnSpacing: 8; rowSpacing: 8
                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0", "Limpiar"]
                    delegate: Rectangle {
                        required property string modelData
                        Layout.fillWidth: true; height: 48; radius: 10
                        color: modelData.length === 1 ? theme.cardSoft : theme.secondaryBg
                        border.color: theme.borderStrong; border.width: 1
                        Text { anchors.centerIn: parent; text: modelData; font.pixelSize: modelData.length === 1 ? 18 : 13; font.bold: true; color: theme.textPrimary }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData === "Borrar") root.backspace()
                                else if (modelData === "Limpiar") { root.bufferText = ""; root.errorText = "" }
                                else root.tapDigit(modelData)
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 10
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: "Cancelar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.pine
                    Text { anchors.centerIn: parent; text: "Aplicar"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyValue() }
                }
            }
        }
    }
}
