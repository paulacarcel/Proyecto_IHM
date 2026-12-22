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
    property string pinBuffer: ""
    property bool errorVisible: false
    property bool isDesktopMode: false
    property var pinValidator: null

    signal authenticated()

    function open() {
        pinBuffer = ""
        errorVisible = false
        opened = true
        forceActiveFocus()
    }
    function close() { opened = false }

    function pressDigit(d) {
        if (pinBuffer.length >= 4) return
        pinBuffer = pinBuffer + d
        errorVisible = false
    }
    function backspace() {
        if (pinBuffer.length > 0) {
            pinBuffer = pinBuffer.slice(0, pinBuffer.length - 1)
            errorVisible = false
        }
    }
    function submitPin() {
        var ok = false
        if (pinValidator) {
            ok = pinValidator(pinBuffer)
        } else {
            ok = (pinBuffer === "1234")
        }
        if (!ok) {
            errorVisible = true
            pinBuffer = ""
            return
        }
        close()
        authenticated()
    }

    Keys.onPressed: function(event) {
        if (!opened) return
        if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9) {
            pressDigit(String(event.key - Qt.Key_0)); event.accepted = true
        } else if (event.key === Qt.Key_Backspace) {
            backspace(); event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            submitPin(); event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            close(); event.accepted = true
        }
    }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 420
        height: pinCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.borderStrong
        border.width: 1

        ColumnLayout {
            id: pinCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text { text: "Acceso de supervisor"; font.pixelSize: 18; font.bold: true; color: theme.textPrimary }
                Text { text: "Requerido para modificar riegos y consignas climáticas."; font.pixelSize: 13; color: theme.textMuted }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: 11
                color: theme.bgCanvas
                border.color: root.errorVisible ? theme.critText : theme.borderStrong
                border.width: root.errorVisible ? 2 : 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    Text { text: "PIN (4 dígitos)"; font.pixelSize: 13; font.bold: true; color: theme.textMedium }
                    Item { Layout.fillWidth: true }
                    Row {
                        spacing: 10
                        Repeater {
                            model: 4
                            delegate: Rectangle {
                                required property int index
                                width: 14; height: 14; radius: 7
                                color: index < root.pinBuffer.length ? theme.pine : "transparent"
                                border.color: index < root.pinBuffer.length ? theme.pine : "#9A9488"
                                border.width: 2
                            }
                        }
                    }
                }
            }

            Text {
                visible: root.errorVisible
                Layout.fillWidth: true
                text: "PIN incorrecto. Inténtalo de nuevo."
                font.pixelSize: 13; font.bold: true; color: theme.critText
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar 1", "0", "Limpiar"]
                    delegate: Rectangle {
                        required property string modelData
                        Layout.fillWidth: true
                        height: 48
                        radius: 10
                        color: modelData.length === 1 ? theme.cardSoft : theme.secondaryBg
                        border.color: theme.borderStrong
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: modelData.length === 1 ? 18 : 13
                            font.bold: true
                            color: theme.textPrimary
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData === "Borrar 1") root.backspace()
                                else if (modelData === "Limpiar") { root.pinBuffer = ""; root.errorVisible = false }
                                else root.pressDigit(modelData)
                            }
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenters
                text: "El pin correcto es: <b>1234</b>, para el resto muestra error."
                textFormat: Text.RichText
                font.pixelSize: 12; color: theme.textMuted
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: "Cancelar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    opacity: root.pinBuffer.length === 4 ? 1.0 : 0.42
                    color: theme.pine
                    Text { anchors.centerIn: parent; text: "Entrar"; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.pinBuffer.length === 4
                        cursorShape: root.pinBuffer.length === 4 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.submitPin()
                    }
                }
            }
        }
    }
}
