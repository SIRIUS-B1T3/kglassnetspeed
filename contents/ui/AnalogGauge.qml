import QtQuick

Item {
    id: gaugeRoot

    property real downloadRatio: 0.0
    property real uploadRatio: 0.0
    property real minVisibleRatio: 0.06
    property color downColor: "#0284c7"
    property color upColor: "#8b5cf6"
    property color trackColor: "#475569"

    property real animatedDownRatio: isFinite(downloadRatio) ? Math.max(0.0, Math.min(1.0, downloadRatio)) : 0.0
    property real animatedUpRatio: isFinite(uploadRatio) ? Math.max(0.0, Math.min(1.0, uploadRatio)) : 0.0

    Behavior on animatedDownRatio {
        NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
    }
    Behavior on animatedUpRatio {
        NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
    }

    onAnimatedDownRatioChanged: canvas.requestPaint()
    onAnimatedUpRatioChanged: canvas.requestPaint()
    onMinVisibleRatioChanged: canvas.requestPaint()
    onDownColorChanged: canvas.requestPaint()
    onUpColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    Component.onCompleted: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            const w = width
            const h = height
            if (w <= 12 || h <= 12) return

            const outerLineWidth = Math.max(3.5, Math.min(w, h) * 0.11)
            const innerLineWidth = Math.max(2.5, outerLineWidth * 0.72)

            // Yarım dairenin yatayda (w) ve dikeyde (h) ortalanmış yarıçapı
            const maxRadiusByWidth = (w * 0.5) - outerLineWidth - 2
            const maxRadiusByHeight = (h * 0.72) - outerLineWidth - 2
            const radius = Math.min(maxRadiusByWidth, maxRadiusByHeight)
            if (radius <= 5) return

            const innerRadius = radius - (outerLineWidth * 0.5) - (innerLineWidth * 0.5) - 2
            const totalArcHeight = radius + outerLineWidth
            const topPad = Math.max(2, (h - totalArcHeight) * 0.5)
            const cx = w * 0.5
            const cy = topPad + radius + (outerLineWidth * 0.5)

            const startAngle = Math.PI
            const endAngle = 2 * Math.PI

            // Dış İz (İndirme Arka Planı)
            ctx.beginPath()
            ctx.arc(cx, cy, radius, startAngle, endAngle, false)
            ctx.lineWidth = outerLineWidth
            ctx.lineCap = "round"
            ctx.strokeStyle = gaugeRoot.trackColor
            ctx.stroke()

            // Dış Dolgu (İndirme Hızı)
            const clampedDown = Math.max(gaugeRoot.minVisibleRatio, Math.min(1.0, gaugeRoot.animatedDownRatio))
            ctx.beginPath()
            ctx.arc(cx, cy, radius, startAngle, startAngle + (Math.PI * clampedDown), false)
            ctx.lineWidth = outerLineWidth
            ctx.lineCap = "round"
            ctx.strokeStyle = gaugeRoot.downColor
            ctx.stroke()

            // İç İz ve Dolgu (Yükleme Hızı)
            if (innerRadius > 4) {
                ctx.beginPath()
                ctx.arc(cx, cy, innerRadius, startAngle, endAngle, false)
                ctx.lineWidth = innerLineWidth
                ctx.lineCap = "round"
                ctx.strokeStyle = gaugeRoot.trackColor
                ctx.stroke()

                const clampedUp = Math.max(gaugeRoot.minVisibleRatio, Math.min(1.0, gaugeRoot.animatedUpRatio))
                ctx.beginPath()
                ctx.arc(cx, cy, innerRadius, startAngle, startAngle + (Math.PI * clampedUp), false)
                ctx.lineWidth = innerLineWidth
                ctx.lineCap = "round"
                ctx.strokeStyle = gaugeRoot.upColor
                ctx.stroke()
            }
        }
    }
}
