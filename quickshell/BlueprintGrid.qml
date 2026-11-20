import QtQuick

Canvas {
    id: grid
    property color lineColor: "#ffffff"
    property real minorAlpha: 0.05
    property real majorAlpha: 0.11
    property int step: 24
    property int majorEvery: 5

    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.lineWidth = 1

        ctx.strokeStyle = Qt.rgba(lineColor.r, lineColor.g, lineColor.b, minorAlpha)
        ctx.beginPath()
        for (let x = 0.5, i = 0; x < width; x += step, i++) {
            if (i % majorEvery === 0) continue
            ctx.moveTo(x, 0); ctx.lineTo(x, height)
        }
        for (let y = 0.5, j = 0; y < height; y += step, j++) {
            if (j % majorEvery === 0) continue
            ctx.moveTo(0, y); ctx.lineTo(width, y)
        }
        ctx.stroke()

        ctx.strokeStyle = Qt.rgba(lineColor.r, lineColor.g, lineColor.b, majorAlpha)
        ctx.beginPath()
        for (let x = 0.5, i = 0; x < width; x += step, i++) {
            if (i % majorEvery !== 0) continue
            ctx.moveTo(x, 0); ctx.lineTo(x, height)
        }
        for (let y = 0.5, j = 0; y < height; y += step, j++) {
            if (j % majorEvery !== 0) continue
            ctx.moveTo(0, y); ctx.lineTo(width, y)
        }
        ctx.stroke()
    }
}
