import QtQuick

Item {
    id: root
    implicitWidth: 520
    implicitHeight: 230

    property string chartMode: "history" // "history" o "emergency"

    // Modo "history"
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

    // Modo "emergency"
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

    Rectangle {
        anchors.fill: parent
        color: "#FCFBF8"
        border.color: "#E5E0D5"
        border.width: 1
        radius: 11

        Canvas {
            id: canvas
            anchors.fill: parent
            anchors.margins: 2

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var w = width
                var h = height
                if (w < 40 || h < 40) return

                ctx.font = "11px 'Helvetica Neue', sans-serif"

                if (root.chartMode === "emergency") {
                    var pts = root.emergHistory && root.emergHistory.length > 1 ? root.emergHistory : [3.4, 2.9, 2.4, 2.0, 1.8]
                    var pL = 34, pR = 14, pT = 14, pB = 20
                    var cw = w - pL - pR
                    var ch = h - pT - pB
                    var safeY = pT + ch - (5.0 / 10.0) * ch

                    // Zona segura verde arriba y zona helada rosada abajo (exacto HTML)
                    ctx.fillStyle = "#E7EFE8"
                    ctx.fillRect(pL, pT, cw, safeY - pT)
                    ctx.fillStyle = "#F9E5E3"
                    ctx.fillRect(pL, safeY, cw, (pT + ch) - safeY)

                    // Línea discontinua 5°
                    ctx.strokeStyle = "#2F5D3D"
                    ctx.lineWidth = 2
                    root.drawDashed(ctx, pL, safeY, w - pR, safeY, 6, 4)

                    ctx.font = "bold 11px 'Helvetica Neue', sans-serif"
                    ctx.fillStyle = "#2F5D3D"
                    ctx.textAlign = "right"
                    ctx.fillText("5°", pL - 6, safeY + 4)

                    ctx.font = "11px 'Helvetica Neue', sans-serif"
                    ctx.fillStyle = "#787368"
                    ctx.fillText("9°", pL - 6, pT + 12)
                    ctx.fillText("0°", pL - 6, pT + ch)

                    var lastVal = pts[pts.length - 1]
                    var lineCol = lastVal >= root.safeThreshold ? "#2F5D3D" : "#B83328"
                    var toEX = function(i) { return pL + (i / Math.max(1, pts.length - 1)) * cw }
                    var toEY = function(v) { return pT + ch - (Math.max(0, Math.min(10, v)) / 10.0) * ch }
                    root.drawPolyline(ctx, pts, toEX, toEY, false, lineCol, 3.0)
                    return
                }

                // Modo "history" exacto al SVG HTML
                var nPts = root.curTemp.length > 0 ? root.curTemp.length : Math.max(2, root.curSoil.length)
                var showT = root.showTemp
                var showS = root.showSoil
                if (!showT && !showS) showT = true

                var padL = 40
                var padR = (showT && showS) ? 44 : 18
                var padT = 16
                var padB = 26
                var chartW = w - padL - padR
                var chartH = h - padT - padB
                var toHX = function(idx) { return padL + (idx / Math.max(1, nPts - 1)) * chartW }
                var toHYT = function(v) { return padT + chartH - ((v + 5) / 40.0) * chartH }
                var toHYS = function(v) { return padT + chartH - (v / 100.0) * chartH }

                if (showT) {
                    var tTicks = [-5, 5, 15, 25, 35]
                    for (var k = 0; k < tTicks.length; k++) {
                        var yT = toHYT(tTicks[k])
                        ctx.strokeStyle = "#E5E0D5"
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        ctx.moveTo(padL, yT)
                        ctx.lineTo(w - padR, yT)
                        ctx.stroke()
                        ctx.fillStyle = "#787368"
                        ctx.textAlign = "right"
                        ctx.fillText(tTicks[k] + "°", padL - 6, yT + 4)
                    }
                    if (showS) {
                        var sTicks = [0, 25, 50, 75, 100]
                        for (var ks = 0; ks < sTicks.length; ks++) {
                            var yS = toHYS(sTicks[ks])
                            ctx.fillStyle = "#3A7898"
                            ctx.textAlign = "left"
                            ctx.fillText(sTicks[ks] + "%", w - padR + 5, yS + 4)
                        }
                    }
                } else {
                    var sOnlyTicks = [0, 25, 50, 75, 100]
                    for (var kso = 0; kso < sOnlyTicks.length; kso++) {
                        var ySO = toHYS(sOnlyTicks[kso])
                        ctx.strokeStyle = "#E5E0D5"
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        ctx.moveTo(padL, ySO)
                        ctx.lineTo(w - padR, ySO)
                        ctx.stroke()
                        ctx.fillStyle = "#3A7898"
                        ctx.textAlign = "right"
                        ctx.fillText(sOnlyTicks[kso] + "%", padL - 6, ySO + 4)
                    }
                }

                // Etiquetas X
                ctx.fillStyle = "#787368"
                ctx.textAlign = "center"
                for (var li = 0; li < root.xLabels.length; li++) {
                    var lb = root.xLabels[li]
                    ctx.fillText(lb.text, toHX(lb.idx), h - 6)
                }

                // Suelo (B discontinua #8BB5CA, A sólida #2C6D8E)
                if (showS) {
                    root.drawPolyline(ctx, root.oldSoil, toHX, toHYS, true, "#8BB5CA", 2.1)
                    root.drawPolyline(ctx, root.curSoil, toHX, toHYS, false, "#2C6D8E", 2.8)
                }

                // Temperatura (B discontinua #9A9488, A sólida #2D523A)
                if (showT) {
                    root.drawPolyline(ctx, root.oldTemp, toHX, toHYT, true, "#9A9488", 2.1)
                    root.drawPolyline(ctx, root.curTemp, toHX, toHYT, false, "#2D523A", 2.9)
                }

                // Triángulos rojos de averías
                if (root.showEvents && root.events) {
                    for (var evi = 0; evi < root.events.length; evi++) {
                        var ev = root.events[evi]
                        var ex = toHX(ev.idx)
                        var yAnchor = showT && root.curTemp[ev.idx] !== undefined ? toHYT(root.curTemp[ev.idx]) : toHYS(root.curSoil[ev.idx] || 50)
                        var ey = Math.max(padT + 14, yAnchor - 10)
                        var sel = evi === root.selectedEventIdx
                        ctx.fillStyle = sel ? "#98271D" : "#B83328"
                        ctx.strokeStyle = "#FCFBF8"
                        ctx.lineWidth = 1.5
                        ctx.beginPath()
                        ctx.moveTo(ex - 6.5, ey - 9)
                        ctx.lineTo(ex + 6.5, ey - 9)
                        ctx.lineTo(ex, ey)
                        ctx.closePath()
                        ctx.fill()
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
            var pR = (root.showTemp && root.showSoil) ? 38 : 18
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
            if (bestDist < 36) root.eventPointClicked(bestIdx)
        }
    }
}
