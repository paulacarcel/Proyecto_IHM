import QtQuick
import QtQuick.Layouts

Item {
    id: root
    implicitHeight: showScale ? 26 : 14

    property real value: 23.0
    property real minOpt: 15.0
    property real maxOpt: 28.0
    property real scaleMin: 0.0
    property real scaleMax: 36.0
    property real dangerMax: -1.0 // > scaleMin para mostrar franja roja izquierda (p. ej. 5 °C)
    property bool sensorLost: false
    property string status: "ok" // "ok", "warn", "crit"
    property int rulerHeight: 9
    property bool showScale: true
    property var scaleLabels: ["0°", "15°", "28°", "36°C"]

    Theme { id: theme }

    readonly property real normVal: Math.max(0.03, Math.min(0.97, (value - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property real normSafeL: Math.max(0.0, Math.min(1.0, (minOpt - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property real normSafeW: Math.max(0.04, Math.min(1.0 - normSafeL, (maxOpt - minOpt) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property real normDangerW: dangerMax > scaleMin
                                      ? Math.max(0.0, Math.min(1.0, (dangerMax - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
                                      : 0.0

    readonly property color needleCol: status === "crit" ? theme.critRed : (status === "warn" ? "#B87214" : theme.pine)

    Column {
        anchors.fill: parent
        spacing: 3

        Item {
            width: parent.width
            height: root.rulerHeight

            // Pista base normal
            Rectangle {
                visible: !root.sensorLost
                anchors.fill: parent
                radius: 2
                color: theme.trackBg

                // Zona roja de peligro (ej. < 5 °C)
                Rectangle {
                    visible: root.normDangerW > 0
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: parent.width * root.normDangerW
                    radius: 2
                    color: theme.dangerZone
                }

                // Zona óptima verde suave
                Rectangle {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    x: parent.width * root.normSafeL
                    width: parent.width * root.normSafeW
                    color: theme.safeZone
                }
            }

            // Pista rayada sin datos
            Canvas {
                visible: root.sensorLost
                anchors.fill: parent
                onVisibleChanged: if (visible) requestPaint()
                onWidthChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.fillStyle = "#F4F1EA"
                    ctx.fillRect(0, 0, width, height)
                    ctx.fillStyle = "#E5E0D5"
                    for (var x = 0; x < width; x += 12) {
                        ctx.fillRect(x, 0, 6, height)
                    }
                }
            }

            // Aguja Dieter Rams que sobresale 3px arriba/abajo
            Rectangle {
                visible: !root.sensorLost
                x: Math.max(0, Math.min(parent.width - width, parent.width * root.normVal - width / 2))
                y: -3
                width: 4
                height: parent.height + 6
                radius: 1
                color: root.needleCol
            }
        }

        RowLayout {
            visible: root.showScale
            width: parent.width
            spacing: 0
            Repeater {
                model: root.scaleLabels
                delegate: Item {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: index < root.scaleLabels.length - 1
                    implicitWidth: lblItem.implicitWidth
                    implicitHeight: lblItem.implicitHeight
                    Text {
                        id: lblItem
                        text: modelData
                        font.pixelSize: 11
                        font.bold: true
                        color: theme.textScale
                    }
                }
            }
        }
    }
}
