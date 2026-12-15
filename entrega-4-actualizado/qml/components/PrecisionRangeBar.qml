import QtQuick

Item {
    id: root
    implicitHeight: 22

    property real value: 20.0
    property real minOpt: 15.0
    property real maxOpt: 28.0
    property real scaleMin: 0.0
    property real scaleMax: 35.0
    property string unit: "°C"
    property bool sensorLost: false
    property string status: "ok" // "ok", "warn", "crit"

    readonly property real normVal: Math.max(0.0, Math.min(1.0, (value - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property real normOptStart: Math.max(0.0, Math.min(1.0, (minOpt - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property real normOptEnd: Math.max(normOptStart, Math.min(1.0, (maxOpt - scaleMin) / Math.max(0.001, scaleMax - scaleMin)))
    readonly property color markerColor: sensorLost ? "#8A560F" : (status === "crit" ? "#B22A1E" : (status === "warn" ? "#8A560F" : "#2D523A"))

    Column {
        anchors.fill: parent
        spacing: 3

        Item {
            width: parent.width
            height: 10

            // Pista base neutra (o discontinua cuando el sensor está sin datos)
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 6
                radius: 3
                color: root.sensorLost ? "#F7E8CC" : "#E6E1D6"
                visible: !root.sensorLost
            }

            // Franja óptima verde suave (Dieter Rams precision range)
            Rectangle {
                visible: !root.sensorLost
                anchors.verticalCenter: parent.verticalCenter
                x: root.normOptStart * parent.width
                width: Math.max(6, (root.normOptEnd - root.normOptStart) * parent.width)
                height: 6
                radius: 3
                color: "#B9D4BE"
            }

            // Pista discontinua si sensorLost
            Canvas {
                anchors.fill: parent
                visible: root.sensorLost
                onVisibleChanged: if (visible) requestPaint()
                onWidthChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#C78E38"
                    ctx.lineWidth = 3
                    var y = height / 2
                    for (var x = 0; x < width; x += 10) {
                        ctx.beginPath()
                        ctx.moveTo(x, y)
                        ctx.lineTo(Math.min(width, x + 6), y)
                        ctx.stroke()
                    }
                }
            }

            // Aguja / marcador de precisión
            Rectangle {
                visible: !root.sensorLost
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width, root.normVal * parent.width - width / 2))
                width: 4
                height: 12
                radius: 2
                color: root.markerColor
            }
        }

        Row {
            width: parent.width
            Text {
                text: root.sensorLost ? "Sin señal" : ("Óptimo " + root.minOpt + "–" + root.maxOpt + root.unit)
                font.pixelSize: 10
                font.bold: root.sensorLost
                color: root.sensorLost ? "#8A560F" : "#787368"
            }
        }
    }
}
