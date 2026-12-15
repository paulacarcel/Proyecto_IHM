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
    property string ghTitle: "Invernadero 3 · Pimiento"
    property var actuator: null
    property int aguaMm: 4

    signal toggleBinaryRequested()
    signal levelSelected(int lvl)
    signal extraIrrigationRequested()
    signal switchModeRequested()

    readonly property bool isLevel: actuator !== null && (actuator.key === "ventana" || actuator.key === "malla")
    readonly property bool isManual: actuator !== null && actuator.mode === "Manual"
    readonly property bool isSending: actuator !== null && actuator.sending
    readonly property string stateText: {
        if (!actuator) return ""
        if (actuator.key === "ventana") return actuator.level === 0 ? "Cerrada (0%)" : (actuator.level === 50 ? "Media (50%)" : "Abierta (100%)")
        if (actuator.key === "malla") return actuator.level === 0 ? "Recogida (0%)" : (actuator.level === 50 ? "Parcial (50%)" : "Desplegada (100%)")
        return actuator.on ? actuator.labelOn : actuator.labelOff
    }
    readonly property string toggleVerb: {
        if (!actuator) return "Activar"
        if (actuator.key === "bomba" || actuator.key === "calef") return actuator.on ? "Apagar" : "Encender"
        return actuator.on ? "Cerrar" : "Abrir"
    }

    function open() { opened = true; forceActiveFocus() }
    function close() { opened = false }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 440
        height: actCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.borderStrong
        border.width: 1

        ColumnLayout {
            id: actCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14
            visible: root.actuator !== null

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    width: 42; height: 42; radius: 10; color: theme.cardSoft
                    SvgIcon { anchors.centerIn: parent; width: 22; height: 22; iconName: root.actuator ? root.actuator.icon : "water"; color: theme.textPrimary }
                }
                Column {
                    Layout.fillWidth: true
                    Text { text: root.actuator ? root.actuator.name : ""; font.pixelSize: 17; font.bold: true; color: theme.textPrimary }
                    Text { text: root.ghTitle; font.pixelSize: 13; color: theme.textMuted }
                }
                Rectangle {
                    radius: 999
                    color: root.isManual ? theme.manualBg : theme.badgeOkBg
                    implicitHeight: 26; implicitWidth: mTxt.implicitWidth + 20
                    Text { id: mTxt; anchors.centerIn: parent; text: root.actuator ? root.actuator.mode : "Auto"; font.pixelSize: 12; font.bold: true; color: root.isManual ? theme.manualText : theme.badgeOkText }
                }
            }

            Rectangle {
                Layout.fillWidth: true; height: 46; radius: 10; color: theme.cardSoft
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                    Text { text: "Estado real"; font.pixelSize: 13; font.bold: true; color: theme.textMedium }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.isSending ? "Enviando orden..." : ("Confirmado: " + root.stateText)
                        font.pixelSize: 15; font.bold: true
                        color: root.isSending ? theme.blueText : (root.actuator && root.actuator.on ? theme.badgeOkText : theme.textStrong)
                    }
                }
            }

            // Niveles 0/50/100% para ventana o malla
            RowLayout {
                visible: root.isLevel
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: root.actuator && root.actuator.key === "ventana"
                           ? [{ v: 0, l: "0% · Cerrada" }, { v: 50, l: "50% · Media" }, { v: 100, l: "100% · Abierta" }]
                           : [{ v: 0, l: "0% · Recogida" }, { v: 50, l: "50% · Parcial" }, { v: 100, l: "100% · Desplegada" }]
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isCur: root.actuator && root.actuator.level === modelData.v
                        Layout.fillWidth: true; height: 46; radius: 10
                        opacity: root.isSending ? 0.42 : 1.0
                        color: isCur ? theme.pine : theme.secondaryBg
                        border.color: isCur ? theme.pine : theme.borderStrong
                        Text { anchors.centerIn: parent; text: modelData.l; font.pixelSize: 12; font.bold: true; color: isCur ? "#FFFFFF" : theme.textPrimary }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !root.isSending
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.levelSelected(modelData.v)
                        }
                    }
                }
            }

            // Botón Encender/Apagar/Abrir/Cerrar
            Rectangle {
                visible: !root.isLevel
                Layout.fillWidth: true; height: 48; radius: 11
                opacity: root.isSending ? 0.42 : 1.0
                color: root.actuator && root.actuator.on ? theme.secondaryBg : theme.pine
                border.color: root.actuator && root.actuator.on ? theme.borderStrong : theme.pine
                Text {
                    anchors.centerIn: parent
                    text: root.actuator ? (root.toggleVerb + " " + root.actuator.name.toLowerCase() + " ahora") : ""
                    font.pixelSize: 14; font.bold: true
                    color: root.actuator && root.actuator.on ? theme.textPrimary : "#FFFFFF"
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: !root.isSending
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleBinaryRequested()
                }
            }

            // Riego extraordinario si bomba o válvula
            Rectangle {
                visible: root.actuator !== null && (root.actuator.key === "bomba" || root.actuator.key === "valvula")
                Layout.fillWidth: true; height: 48; radius: 11
                opacity: root.isSending ? 0.42 : 1.0
                color: theme.blueBg; border.color: "#BBD4E3"; border.width: 1
                Text { anchors.centerIn: parent; text: "Lanzar riego extraordinario ahora (" + root.aguaMm + " mm)"; font.pixelSize: 13; font.bold: true; color: theme.blueText }
                MouseArea {
                    anchors.fill: parent
                    enabled: !root.isSending
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.extraIrrigationRequested()
                }
            }

            // Cambiar modo Manual / Automático
            Rectangle {
                Layout.fillWidth: true; height: 48; radius: 11
                color: root.isManual ? theme.badgeOkBg : theme.manualBg
                border.color: root.isManual ? theme.badgeOkBorder : theme.manualBorder; border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: root.isManual ? "Devolver a Automático" : "Cambiar a modo Manual"
                    font.pixelSize: 14; font.bold: true
                    color: root.isManual ? theme.badgeOkText : theme.manualText
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.switchModeRequested() }
            }

            // Cerrar
            Rectangle {
                Layout.fillWidth: true; height: 48; radius: 11
                color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                Text { anchors.centerIn: parent; text: "Cerrar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
            }
        }
    }
}
