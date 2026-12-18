import QtQuick

Item {
    id: root
    implicitHeight: 62
    height: 62

    property string status: "ok" // "ok", "warn", "crit"
    property int ventLevel: 0
    property int shadeLevel: 0

    Theme { id: theme }

    readonly property color bgColor: status === "crit" ? theme.critRoofBg : (status === "warn" ? theme.warnRoofBg : theme.cardSoft)
    readonly property color borderColor: status === "crit" ? "#ECD0CD" : (status === "warn" ? "#EADAC0" : "#E5E0D5")
    readonly property string strokeCol: status === "crit" ? "#B83328" : (status === "warn" ? "#B47418" : "#7B8A77")

    readonly property string roofSvgUri: {
        var mallaSvg = shadeLevel === 100
            ? '<line x1="34" y1="53" x2="246" y2="53" stroke="#8C7355" stroke-width="3.2" stroke-dasharray="6 3"/>'
            : (shadeLevel === 50 ? '<line x1="34" y1="53" x2="140" y2="53" stroke="#8C7355" stroke-width="3" stroke-dasharray="6 3"/>' : '')
        var mallaText = shadeLevel > 0 ? (' · Malla ' + shadeLevel + '%') : ''
        var body = ''
        if (ventLevel > 0) {
            var leafD = ventLevel === 50 ? 'M198 30 L252 23' : 'M198 28 L256 14'
            body = '<path d="M18 55 L140 12 L195 32" stroke="' + strokeCol + '" stroke-width="2" fill="none" stroke-linecap="round"/>'
                 + '<path d="' + leafD + '" stroke="#2D523A" stroke-width="2.6" stroke-linecap="round"/>'
                 + '<path d="M204 36 L262 55" stroke="' + strokeCol + '" stroke-width="2" stroke-linecap="round"/>'
                 + '<path d="M214 21 Q228 9 242 16" stroke="#6E99AC" stroke-width="1.5" fill="none" stroke-dasharray="3 3"/>'
                 + mallaSvg
        } else {
            body = '<path d="M18 55 L140 12 L262 55" stroke="' + strokeCol + '" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
                 + '<line x1="140" y1="12" x2="140" y2="55" stroke="' + strokeCol + '" stroke-width="1" stroke-dasharray="3 4" opacity="0.45"/>'
                 + mallaSvg
        }
        var svg = '<svg width="280" height="62" viewBox="0 0 280 62" fill="none" xmlns="http://www.w3.org/2000/svg">' + body + '</svg>'
        return "data:image/svg+xml;utf8," + encodeURIComponent(svg)
    }

    readonly property string labelText: {
        var mallaText = shadeLevel > 0 ? (" · Malla " + shadeLevel + "%") : ""
        if (ventLevel > 0) return "Ventana " + ventLevel + "% abierta" + mallaText
        if (shadeLevel > 0) return "Techo cerrado" + mallaText
        return status === "crit" ? "Techo cerrado · Alerta térmica" : "Techo cerrado"
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor

        Image {
            anchors.fill: parent
            source: root.roofSvgUri
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(560, 124)
            smooth: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            text: root.labelText
            font.pixelSize: 11
            font.bold: true
            color: root.ventLevel > 0 ? theme.pine : theme.textScale
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: root.borderColor
        }
    }
}
