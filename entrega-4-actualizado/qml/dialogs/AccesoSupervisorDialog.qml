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
    property string pinBuffer: ""
    property bool errorVisible: false
    property bool isDesktopMode: false

    signal authenticated()

    function open() {
        pinBuffer = ""
        errorVisible = false
        opened = true
        forceActiveFocus()
    }
    function close() {
        opened = false
    }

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
        if (pinBuffer.length !== 4 || pinBuffer === "0000") {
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
            pressDigit(String(event.key - Qt.Key_0))
            event.accepted = true
        } else if (event.key === Qt.Key_Backspace) {
            backspace()
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            submitPin()
            event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            close()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#88151412"
    }

    MouseArea {
        anchors.fill: parent
    }

    Rectangle {
        width: 400
        height: pinCol.implicitHeight + 40
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.borderStrong
        border.width: 1.5

        ColumnLayout {
            id: pinCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    width: 40
                    height: 40
                    radius: 10
                    color: theme.pineSoft
                    border.color: theme.pineBorder
                    BotanicalIcon {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        iconType: "shield"
                        strokeColor: theme.pine
                    }
                }
                Column {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        text: "Acceso de supervisor"
                        font.family: theme.fontSerif
                        font.pixelSize: 18
                        font.bold: true
                        color: theme.textPrimary
                    }
                    Text {
                        text: "Requerido para modificar riegos y consignas climáticas"
                        font.pixelSize: 12
                        color: theme.textSecondary
                    }
                }
            }

            // Pantalla de puntos PIN
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 10
                color: theme.bgCardSoft
                border.color: root.errorVisible ? theme.critText : theme.borderStrong
                border.width: root.errorVisible ? 1.5 : 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14

                    Text {
                        text: "PIN (4 dígitos)"
                        font.pixelSize: 12
                        font.bold: true
                        color: theme.textSecondary
                    }
                    Item { Layout.fillWidth: true }
                    Row {
                        spacing: 10
                        Repeater {
                            model: 4
                            delegate: Rectangle {
                                required property int index
                                width: 14
                                height: 14
                                radius: 7
                                color: index < root.pinBuffer.length ? theme.pine : "transparent"
                                border.color: index < root.pinBuffer.length ? theme.pine : theme.borderStrong
                                border.width: 1.5
                            }
                        }
                    }
                }
            }

            Text {
                visible: root.errorVisible
                Layout.fillWidth: true
                text: "PIN incorrecto (0000 simula error). Introduce 4 dígitos válidos."
                font.pixelSize: 12
                font.bold: true
                color: theme.critText
            }

            // Teclado numérico táctil (en escritorio también admite teclado físico)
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
                        implicitHeight: 48
                        text: modelData
                        background: Rectangle {
                            radius: 10
                            color: modelData.length === 1 ? theme.bgCardSoft : theme.bgTrack
                            border.color: theme.borderDefault
                            border.width: 1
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
                            else if (modelData === "Limpiar") { root.pinBuffer = ""; root.errorVisible = false }
                            else root.pressDigit(modelData)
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
                    text: "Entrar"
                    background: Rectangle { radius: 10; color: theme.pine }
                    contentItem: Text { text: parent.text; font.pixelSize: 14; font.bold: true; color: "#FFFFFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.submitPin()
                }
            }
        }
    }
}
