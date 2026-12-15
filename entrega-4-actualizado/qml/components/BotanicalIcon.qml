import QtQuick

Item {
    id: root
    width: 24
    height: 24

    property string iconType: "leaf"
    property color strokeColor: "#2D523A"
    property int ventLevel: 0
    property int shadeLevel: 0
    property bool heatingOn: false
    property bool irrigating: false

    onIconTypeChanged: canvas.requestPaint()
    onStrokeColorChanged: canvas.requestPaint()
    onVentLevelChanged: canvas.requestPaint()
    onShadeLevelChanged: canvas.requestPaint()
    onHeatingOnChanged: canvas.requestPaint()
    onIrrigatingChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            var s = Math.min(w, h)
            var t = root.iconType

            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            if (t === "tomato" || t === "Tomate") {
                var r = s * 0.31
                var cx = w * 0.5
                var cy = h * 0.57
                // Cuerpo tomate
                ctx.fillStyle = "#D95D43"
                ctx.beginPath()
                ctx.arc(cx - r * 0.14, cy, r * 0.92, 0, Math.PI * 2)
                ctx.arc(cx + r * 0.14, cy, r * 0.92, 0, Math.PI * 2)
                ctx.fill()
                // Brillo sutil
                ctx.fillStyle = "#F08B73"
                ctx.beginPath()
                ctx.arc(cx - r * 0.34, cy - r * 0.25, r * 0.22, 0, Math.PI * 2)
                ctx.fill()
                // Tallo y sépalos
                ctx.strokeStyle = "#2D523A"
                ctx.lineWidth = Math.max(1.5, s * 0.065)
                ctx.beginPath()
                ctx.moveTo(cx, cy - r * 0.85)
                ctx.lineTo(cx, cy - r * 1.35)
                ctx.moveTo(cx - r * 0.45, cy - r * 0.72)
                ctx.lineTo(cx, cy - r * 0.88)
                ctx.lineTo(cx + r * 0.45, cy - r * 0.72)
                ctx.moveTo(cx - r * 0.25, cy - r * 1.05)
                ctx.lineTo(cx, cy - r * 0.88)
                ctx.lineTo(cx + r * 0.25, cy - r * 1.05)
                ctx.stroke()
            } else if (t === "lettuce" || t === "Lechuga") {
                var cx2 = w * 0.5
                var cy2 = h * 0.54
                var r2 = s * 0.34
                ctx.fillStyle = "#A9CBB0"
                ctx.beginPath()
                ctx.arc(cx2 - r2 * 0.32, cy2 + r2 * 0.08, r2 * 0.68, 0, Math.PI * 2)
                ctx.arc(cx2 + r2 * 0.32, cy2 + r2 * 0.08, r2 * 0.68, 0, Math.PI * 2)
                ctx.arc(cx2, cy2 - r2 * 0.16, r2 * 0.72, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = "#2D523A"
                ctx.lineWidth = Math.max(1.4, s * 0.055)
                ctx.beginPath()
                ctx.arc(cx2, cy2 + r2 * 0.1, r2 * 0.52, Math.PI * 0.15, Math.PI * 1.85)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(cx2, cy2 + r2 * 0.7)
                ctx.lineTo(cx2, cy2 - r2 * 0.25)
                ctx.moveTo(cx2, cy2 + r2 * 0.25)
                ctx.lineTo(cx2 - r2 * 0.3, cy2 - r2 * 0.05)
                ctx.moveTo(cx2, cy2 + r2 * 0.15)
                ctx.lineTo(cx2 + r2 * 0.3, cy2 - r2 * 0.12)
                ctx.stroke()
            } else if (t === "pepper" || t === "Pimiento") {
                var cx3 = w * 0.5
                var cy3 = h * 0.56
                var r3 = s * 0.3
                ctx.fillStyle = "#5B8F52"
                ctx.beginPath()
                ctx.arc(cx3 - r3 * 0.28, cy3 - r3 * 0.12, r3 * 0.64, 0, Math.PI * 2)
                ctx.arc(cx3 + r3 * 0.28, cy3 - r3 * 0.12, r3 * 0.64, 0, Math.PI * 2)
                ctx.arc(cx3, cy3 + r3 * 0.42, r3 * 0.68, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = "#2D523A"
                ctx.lineWidth = Math.max(1.5, s * 0.065)
                ctx.beginPath()
                ctx.moveTo(cx3, cy3 - r3 * 0.7)
                ctx.quadraticCurveTo(cx3 + r3 * 0.15, cy3 - r3 * 1.25, cx3 + r3 * 0.4, cy3 - r3 * 1.2)
                ctx.stroke()
            } else if (t === "greenhouse_roof") {
                // Esquemático compacto del invernadero: cubierta, ventana cenital %, malla, calor/riego
                var left = w * 0.08
                var right = w * 0.92
                var peakX = w * 0.5
                var baseY = h * 0.86
                var eaveY = h * 0.48
                var peakY = h * 0.14

                // Fondo interior sutil
                ctx.fillStyle = root.heatingOn ? "#FBEAE8" : "#F3EFE6"
                ctx.beginPath()
                ctx.moveTo(left, baseY)
                ctx.lineTo(left, eaveY)
                ctx.lineTo(peakX, peakY)
                ctx.lineTo(right, eaveY)
                ctx.lineTo(right, baseY)
                ctx.closePath()
                ctx.fill()

                // Malla de sombreo horizontal si > 0%
                if (root.shadeLevel > 0) {
                    ctx.fillStyle = root.shadeLevel >= 100 ? "rgba(91,75,138,0.28)" : "rgba(91,75,138,0.16)"
                    var shadeW = (right - left) * (root.shadeLevel / 100.0)
                    ctx.fillRect(left + 2, eaveY - 2, shadeW - 4, 6)
                }

                // Estructura
                ctx.strokeStyle = "#787368"
                ctx.lineWidth = 1.6
                ctx.beginPath()
                ctx.moveTo(left, baseY)
                ctx.lineTo(left, eaveY)
                ctx.lineTo(peakX, peakY)
                ctx.lineTo(right, eaveY)
                ctx.lineTo(right, baseY)
                ctx.moveTo(left - 4, baseY)
                ctx.lineTo(right + 4, baseY)
                ctx.stroke()

                // Aleta de ventana cenital animada según ventLevel
                var lift = (root.ventLevel / 100.0) * 12
                ctx.strokeStyle = root.ventLevel > 0 ? "#2D523A" : "#787368"
                ctx.lineWidth = 2.4
                ctx.beginPath()
                ctx.moveTo(peakX - 18, peakY + 12)
                ctx.lineTo(peakX, peakY - lift)
                ctx.lineTo(peakX + 18, peakY + 12)
                ctx.stroke()

                // Gotas si riego activo
                if (root.irrigating) {
                    ctx.fillStyle = "#3A7898"
                    for (var d = -1; d <= 1; d++) {
                        ctx.beginPath()
                        ctx.arc(peakX + d * 18, baseY - 12, 2.5, 0, Math.PI * 2)
                        ctx.fill()
                    }
                }
                // Ondas calor si calefacción encendida
                if (root.heatingOn) {
                    ctx.strokeStyle = "#B22A1E"
                    ctx.lineWidth = 1.6
                    for (var k = -1; k <= 1; k++) {
                        var hx = peakX + k * 14
                        ctx.beginPath()
                        ctx.moveTo(hx, baseY - 6)
                        ctx.quadraticCurveTo(hx - 4, baseY - 13, hx, baseY - 20)
                        ctx.stroke()
                    }
                }
            } else {
                // Iconos vectoriales limpios de UI y actuadores
                ctx.strokeStyle = root.strokeColor
                ctx.fillStyle = root.strokeColor
                ctx.lineWidth = Math.max(1.5, s * 0.085)
                var u = s / 24.0
                var ox = (w - s) * 0.5
                var oy = (h - s) * 0.5

                if (t === "leaf") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 5 * u, oy + 19 * u)
                    ctx.quadraticCurveTo(ox + 4 * u, oy + 6 * u, ox + 19 * u, oy + 5 * u)
                    ctx.quadraticCurveTo(ox + 18 * u, oy + 19 * u, ox + 5 * u, oy + 19 * u)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(ox + 5 * u, oy + 19 * u)
                    ctx.lineTo(ox + 15 * u, oy + 9 * u)
                    ctx.stroke()
                } else if (t === "supervision") {
                    ctx.strokeRect(ox + 3.5 * u, oy + 3.5 * u, 7 * u, 7 * u)
                    ctx.strokeRect(ox + 13.5 * u, oy + 3.5 * u, 7 * u, 7 * u)
                    ctx.strokeRect(ox + 3.5 * u, oy + 13.5 * u, 7 * u, 7 * u)
                    ctx.strokeRect(ox + 13.5 * u, oy + 13.5 * u, 7 * u, 7 * u)
                } else if (t === "alarm" || t === "warning") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 12 * u, oy + 3.5 * u)
                    ctx.lineTo(ox + 21 * u, oy + 19.5 * u)
                    ctx.lineTo(ox + 3 * u, oy + 19.5 * u)
                    ctx.closePath()
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(ox + 12 * u, oy + 9.5 * u)
                    ctx.lineTo(ox + 12 * u, oy + 14 * u)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 17 * u, 1.0 * u, 0, Math.PI * 2)
                    ctx.fill()
                } else if (t === "settings") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 7 * u)
                    ctx.lineTo(ox + 20 * u, oy + 7 * u)
                    ctx.moveTo(ox + 4 * u, oy + 12 * u)
                    ctx.lineTo(ox + 20 * u, oy + 12 * u)
                    ctx.moveTo(ox + 4 * u, oy + 17 * u)
                    ctx.lineTo(ox + 20 * u, oy + 17 * u)
                    ctx.stroke()
                    ctx.beginPath(); ctx.arc(ox + 9 * u, oy + 7 * u, 2 * u, 0, Math.PI * 2); ctx.fill()
                    ctx.beginPath(); ctx.arc(ox + 15 * u, oy + 12 * u, 2 * u, 0, Math.PI * 2); ctx.fill()
                    ctx.beginPath(); ctx.arc(ox + 10 * u, oy + 17 * u, 2 * u, 0, Math.PI * 2); ctx.fill()
                } else if (t === "history") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 17 * u)
                    ctx.lineTo(ox + 9 * u, oy + 11 * u)
                    ctx.lineTo(ox + 14 * u, oy + 14 * u)
                    ctx.lineTo(ox + 20 * u, oy + 6 * u)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 20 * u)
                    ctx.lineTo(ox + 20 * u, oy + 20 * u)
                    ctx.stroke()
                } else if (t === "help") {
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 12 * u, 9 * u, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 9.2 * u, 2.3 * u, Math.PI, Math.PI * 0.25)
                    ctx.lineTo(ox + 12 * u, oy + 13.5 * u)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 16.5 * u, 1.0 * u, 0, Math.PI * 2)
                    ctx.fill()
                } else if (t === "user") {
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 8 * u, 3.5 * u, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 20 * u, 6.5 * u, Math.PI * 1.12, Math.PI * 1.88)
                    ctx.stroke()
                } else if (t === "shield") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 12 * u, oy + 3 * u)
                    ctx.lineTo(ox + 19 * u, oy + 6 * u)
                    ctx.lineTo(ox + 19 * u, oy + 12 * u)
                    ctx.quadraticCurveTo(ox + 19 * u, oy + 18 * u, ox + 12 * u, oy + 21 * u)
                    ctx.quadraticCurveTo(ox + 5 * u, oy + 18 * u, ox + 5 * u, oy + 12 * u)
                    ctx.lineTo(ox + 5 * u, oy + 6 * u)
                    ctx.closePath()
                    ctx.stroke()
                } else if (t === "lock") {
                    ctx.strokeRect(ox + 6 * u, oy + 11 * u, 12 * u, 9 * u)
                    ctx.beginPath()
                    ctx.arc(ox + 12 * u, oy + 10.5 * u, 3.5 * u, Math.PI, 0)
                    ctx.stroke()
                } else if (t === "check") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 5 * u, oy + 12.5 * u)
                    ctx.lineTo(ox + 10 * u, oy + 17.5 * u)
                    ctx.lineTo(ox + 19 * u, oy + 7.5 * u)
                    ctx.stroke()
                } else if (t === "back") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 18 * u, oy + 12 * u)
                    ctx.lineTo(ox + 6 * u, oy + 12 * u)
                    ctx.moveTo(ox + 11 * u, oy + 7 * u)
                    ctx.lineTo(ox + 6 * u, oy + 12 * u)
                    ctx.lineTo(ox + 11 * u, oy + 17 * u)
                    ctx.stroke()
                } else if (t === "water") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 12 * u, oy + 4 * u)
                    ctx.quadraticCurveTo(ox + 18 * u, oy + 11.5 * u, ox + 17.5 * u, oy + 15 * u)
                    ctx.arc(ox + 12 * u, oy + 14.8 * u, 5.5 * u, 0, Math.PI)
                    ctx.quadraticCurveTo(ox + 6 * u, oy + 11.5 * u, ox + 12 * u, oy + 4 * u)
                    ctx.stroke()
                } else if (t === "valve") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 14 * u)
                    ctx.lineTo(ox + 20 * u, oy + 14 * u)
                    ctx.moveTo(ox + 12 * u, oy + 14 * u)
                    ctx.lineTo(ox + 12 * u, oy + 7 * u)
                    ctx.moveTo(ox + 7 * u, oy + 7 * u)
                    ctx.lineTo(ox + 17 * u, oy + 7 * u)
                    ctx.stroke()
                } else if (t === "vent") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 15 * u)
                    ctx.lineTo(ox + 12 * u, oy + 7 * u)
                    ctx.lineTo(ox + 20 * u, oy + 15 * u)
                    ctx.moveTo(ox + 7 * u, oy + 19 * u)
                    ctx.lineTo(ox + 17 * u, oy + 19 * u)
                    ctx.stroke()
                } else if (t === "shade") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 4 * u, oy + 7 * u)
                    ctx.lineTo(ox + 20 * u, oy + 7 * u)
                    ctx.moveTo(ox + 6 * u, oy + 12 * u)
                    ctx.lineTo(ox + 18 * u, oy + 12 * u)
                    ctx.moveTo(ox + 8 * u, oy + 17 * u)
                    ctx.lineTo(ox + 16 * u, oy + 17 * u)
                    ctx.stroke()
                } else if (t === "heat") {
                    ctx.beginPath()
                    ctx.moveTo(ox + 8 * u, oy + 19 * u)
                    ctx.quadraticCurveTo(ox + 5 * u, oy + 14 * u, ox + 8 * u, oy + 10 * u)
                    ctx.quadraticCurveTo(ox + 10 * u, oy + 7 * u, ox + 8 * u, oy + 4.5 * u)
                    ctx.moveTo(ox + 14 * u, oy + 19 * u)
                    ctx.quadraticCurveTo(ox + 11 * u, oy + 14 * u, ox + 14 * u, oy + 10 * u)
                    ctx.quadraticCurveTo(ox + 16 * u, oy + 7 * u, ox + 14 * u, oy + 4.5 * u)
                    ctx.stroke()
                }
            }
        }
    }
}
