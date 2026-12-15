import QtQuick

Item {
    id: root
    implicitWidth: 520
    implicitHeight: 230

    property string chartMode: "history" // "history" o "emergency"

    // Propiedades modo "history"
    property bool showTemp: true
    property bool showSoil: false
    property bool showEvents: true
    property var curTemp: []
    property var oldTemp: []
    property var curSoil: []
    property var oldSoil: []
    property var xLabels: []
    property var events: []
    property int selectedEventIdx: 0
    property string campALabel: "2025/26"
    property string campBLabel: "2024/25"

    // Propiedades modo "emergency"
    property var emergHistory: [3.4, 2.9, 2.4, 2.0, 1.8]
    property real safeThreshold: 5.0

    signal eventPointClicked(int rowIdx)

    onShowTempChanged: canvas.requestPaint()
    onShowSoilChanged: canvas.requestPaint()
    onShowEventsChanged: canvas.requestPaint()
    onCurTempChanged: canvas.requestPaint()
    onOldTempChanged: canvas.requestPaint()
    onCurSoilChanged: canvas.requestPaint()
    onOldSoilChanged: canvas.requestPaint()
    onSelectedEventIdxChanged: canvas.requestPaint()
    onEmergHistoryChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()

    function drawDashed(ctx, x1, y1, x2, y2, dashLen, gapLen) {
        var dx = x2 - x1
        var dy = y2 - y1
        var dist = Math.sqrt(dx * dx + dy * dy)
        if (dist <= 0.1) return
        var ux = dx / dist
        var uy = dy / dist
        var pos = 0
        while (pos < dist) {
            var end = Math.min(dist, pos + dashLen)
            ctx.beginPath()
            ctx.moveTo(x1 + ux * pos, y1 + uy * pos)
            ctx.lineTo(x1 + ux * end, y1 + uy * end)
            ctx.stroke()
            pos += dashLen + gapLen
        }
    }

    function drawPolyline(ctx, arr, toX, toY, dashed, color, lineW) {
        if (!arr || arr.length < 2) return
        ctx.strokeStyle = color
        ctx.lineWidth = lineW
        ctx.lineCap = "round"
        ctx.lineJoin = "round"
        if (!dashed) {
            ctx.beginPath()
            for (var i = 0; i < arr.length; i++) {
                var px = toX(i)
                var py = toY(arr[i])
                if (i === 0) ctx.moveTo(px, py)
                else ctx.lineTo(px, py)
            }
            ctx.stroke()
        } else {
            for (var j = 0; j < arr.length - 1; j++) {
                drawDashed(ctx, toX(j), toY(arr[j]), toX(j + 1), toY(arr[j + 1]), 6, 4)
            }
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w < 40 || h < 40) return

            ctx.font = "11px 'Helvetica Neue', sans-serif"

            if (root.chartMode === "emergency") {
                var pts = root.emergHistory && root.emergHistory.length > 1 ? root.emergHistory : [3.4, 2.9, 2.4, 2.0, 1.8]
                var padL = 42, padR = 16, padT = 20, padB = 26
                var cw = w - padL - padR
                var ch = h - padT - padB
                var minY = 0
                var maxY = 10
                for (var ei = 0; ei < pts.length; ei++) {
                    if (pts[ei] + 2 > maxY) maxY = Math.ceil(pts[ei] + 2)
                }
                var toEX = function(i) { return padL + (i / Math.max(1, pts.length - 1)) * cw }
                var toEY = function(v) { return padT + ch - ((v - minY) / (maxY - minY)) * ch }

                var ticks = [0, 2, 5, 8]
                if (maxY > 10) ticks.push(maxY)
                for (var ti = 0; ti < ticks.length; ti++) {
                    var ty = toEY(ticks[ti])
                    ctx.strokeStyle = "#E5E0D5"
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    ctx.moveTo(padL, ty)
                    ctx.lineTo(w - padR, ty)
                    ctx.stroke()
                    ctx.fillStyle = "#787368"
                    ctx.textAlign = "right"
                    ctx.fillText(ticks[ti] + "°", padL - 6, ty + 4)
                }

                // Línea umbral seguro 5 °C
                var safeY = toEY(root.safeThreshold)
                ctx.strokeStyle = "#2D523A"
                ctx.lineWidth = 1.6
                root.drawDashed(ctx, padL, safeY, w - padR, safeY, 6, 4)
                ctx.fillStyle = "#2D523A"
                ctx.textAlign = "left"
                ctx.fillText("Mínimo seguro 5,0 °C", padL + 6, safeY - 6)

                // Área y curva térmica
                var lastVal = pts[pts.length - 1]
                var lineCol = lastVal >= root.safeThreshold ? "#2D523A" : "#B22A1E"
                ctx.fillStyle = lastVal >= root.safeThreshold ? "rgba(45,82,58,0.12)" : "rgba(178,42,30,0.12)"
                ctx.beginPath()
                ctx.moveTo(toEX(0), padT + ch)
                for (var pi = 0; pi < pts.length; pi++) {
                    ctx.lineTo(toEX(pi), toEY(pts[pi]))
                }
                ctx.lineTo(toEX(pts.length - 1), padT + ch)
                ctx.closePath()
                ctx.fill()

                root.drawPolyline(ctx, pts, toEX, toEY, false, lineCol, 2.8)
                for (var di = 0; di < pts.length; di++) {
                    ctx.fillStyle = lineCol
                    ctx.beginPath()
                    ctx.arc(toEX(di), toEY(pts[di]), di === pts.length - 1 ? 4.5 : 3, 0, Math.PI * 2)
                    ctx.fill()
                }
                ctx.fillStyle = "#787368"
                ctx.textAlign = "right"
                ctx.fillText("evolución reciente →", w - padR, h - 6)
                return
            }

            // Modo "history"
            var nPts = root.curTemp.length > 0 ? root.curTemp.length : Math.max(2, root.curSoil.length)
            var showT = root.showTemp
            var showS = root.showSoil
            if (!showT && !showS) showT = true

            var pL = 40
            var pR = (showT && showS) ? 38 : 16
            var pT = 16
            var pB = 26
            var cW = w - pL - pR
            var cH = h - pT - pB
            var toHX = function(idx) { return pL + (idx / Math.max(1, nPts - 1)) * cW }
            var toHYT = function(v) { return pT + cH - ((v + 5) / 40.0) * cH }
            var toHYS = function(v) { return pT + cH - (v / 100.0) * cH }

            if (showT) {
                var tTicks = [-5, 5, 15, 25, 35]
                for (var k = 0; k < tTicks.length; k++) {
                    var yT = toHYT(tTicks[k])
                    ctx.strokeStyle = "#E5E0D5"
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    ctx.moveTo(pL, yT)
                    ctx.lineTo(w - pR, yT)
                    ctx.stroke()
                    ctx.fillStyle = "#787368"
                    ctx.textAlign = "right"
                    ctx.fillText(tTicks[k] + "°", pL - 6, yT + 4)
                }
                if (showS) {
                    var sTicks = [0, 25, 50, 75, 100]
                    for (var ks = 0; ks < sTicks.length; ks++) {
                        var yS = toHYS(sTicks[ks])
                        ctx.fillStyle = "#3A7898"
                        ctx.textAlign = "left"
                        ctx.fillText(sTicks[ks] + "%", w - pR + 5, yS + 4)
                    }
                }
            } else {
                var sOnlyTicks = [0, 25, 50, 75, 100]
                for (var kso = 0; kso < sOnlyTicks.length; kso++) {
                    var ySO = toHYS(sOnlyTicks[kso])
                    ctx.strokeStyle = "#E5E0D5"
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    ctx.moveTo(pL, ySO)
                    ctx.lineTo(w - pR, ySO)
                    ctx.stroke()
                    ctx.fillStyle = "#3A7898"
                    ctx.textAlign = "right"
                    ctx.fillText(sOnlyTicks[kso] + "%", pL - 6, ySO + 4)
                }
            }

            // Etiquetas eje X
            ctx.fillStyle = "#787368"
            ctx.textAlign = "center"
            for (var li = 0; li < root.xLabels.length; li++) {
                var lb = root.xLabels[li]
                ctx.fillText(lb.text, toHX(lb.idx), h - 6)
            }

            // Curvas suelo (campaña B discontinua, campaña A sólida)
            if (showS) {
                root.drawPolyline(ctx, root.oldSoil, toHX, toHYS, true, "#8BB5CA", 2.0)
                root.drawPolyline(ctx, root.curSoil, toHX, toHYS, false, "#3A7898", 2.4)
            }

            // Curvas temperatura (campaña B discontinua, campaña A sólida)
            if (showT) {
                root.drawPolyline(ctx, root.oldTemp, toHX, toHYT, true, "#B57E4A", 2.0)
                root.drawPolyline(ctx, root.curTemp, toHX, toHYT, false, "#2D523A", 2.8)
            }

            // Marcadores de averías / alarmas (triángulos rojos)
            if (root.showEvents && root.events) {
                for (var evi = 0; evi < root.events.length; evi++) {
                    var ev = root.events[evi]
                    var ex = toHX(ev.idx)
                    var refVal = showT && root.curTemp[ev.idx] !== undefined ? toHYT(root.curTemp[ev.idx]) : toHYS(root.curSoil[ev.idx] || 50)
                    var ey = Math.max(pT + 14, refVal - 10)
                    var selected = evi === root.selectedEventIdx
                    ctx.fillStyle = selected ? "#B22A1E" : "#D66056"
                    ctx.beginPath()
                    ctx.moveTo(ex, ey + 6)
                    ctx.lineTo(ex - (selected ? 7 : 5.5), ey - 6)
                    ctx.lineTo(ex + (selected ? 7 : 5.5), ey - 6)
                    ctx.closePath()
                    ctx.fill()
                    if (selected) {
                        ctx.strokeStyle = "#B22A1E"
                        ctx.lineWidth = 1.2
                        ctx.beginPath()
                        ctx.arc(ex, ey - 1, 10, 0, Math.PI * 2)
                        ctx.stroke()
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.chartMode === "history" && root.showEvents && root.events && root.events.length > 0
        onClicked: function(mouse) {
            var nPts = root.curTemp.length > 0 ? root.curTemp.length : Math.max(2, root.curSoil.length)
            var pL = 40
            var pR = (root.showTemp && root.showSoil) ? 38 : 16
            var cW = Math.max(1, root.width - pL - pR)
            var bestIdx = 0
            var bestDist = 99999
            for (var i = 0; i < root.events.length; i++) {
                var ex = pL + (root.events[i].idx / Math.max(1, nPts - 1)) * cW
                var d = Math.abs(mouse.x - ex)
                if (d < bestDist) {
                    bestDist = d
                    bestIdx = i
                }
            }
            if (bestDist < 36) {
                root.eventPointClicked(bestIdx)
            }
        }
    }
}
