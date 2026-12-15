import QtQuick

QtObject {
    id: root

    // Paleta Sinóptico Botánico + Dieter Rams (ISA-101 / IEC 60073)
    readonly property color bgOuter: "#1C1B19"
    readonly property color bgBar: "#151412"
    readonly property color bgCanvas: "#F5F2EB"
    readonly property color bgCard: "#FAF8F4"
    readonly property color bgCardSoft: "#F1EDE3"
    readonly property color bgTrack: "#E6E1D6"
    readonly property color borderDefault: "#E2DDD2"
    readonly property color borderStrong: "#CFC8B8"

    readonly property color textPrimary: "#2A2925"
    readonly property color textSecondary: "#787368"
    readonly property color textMuted: "#9A9486"

    // Verde pino (Normal / Óptimo / Temporada traslúcido)
    readonly property color pine: "#2D523A"
    readonly property color pineSoft: "#ECEFE6"
    readonly property color pineBand: "#CFE0D2"
    readonly property color pineBorder: "#B9CDBB"
    readonly property color pineTranslucent: "#242D523A"

    // Rojo (Alarma crítica únicamente)
    readonly property color critText: "#B22A1E"
    readonly property color critBg: "#FBEAE8"
    readonly property color critBorder: "#E8B7B2"

    // Ámbar (Aviso previo / Precaución / Sin datos)
    readonly property color warnText: "#8A560F"
    readonly property color warnBg: "#F7E8CC"
    readonly property color warnBorder: "#DEC08A"

    // Púrpura pizarra (Modo Manual únicamente)
    readonly property color manualText: "#5B4B8A"
    readonly property color manualBg: "#EFEBF7"
    readonly property color manualBorder: "#D5CCE9"

    // Azul agua / suelo en gráficas
    readonly property color soilLineA: "#3A7898"
    readonly property color soilLineB: "#8BB5CA"
    readonly property color tempLineA: "#2D523A"
    readonly property color tempLineB: "#B57E4A"

    readonly property string fontSans: "Helvetica Neue"
    readonly property string fontSerif: "Georgia"

    readonly property int touchMin: 48
    readonly property int cardRadius: 14
    readonly property int pillRadius: 10
}
