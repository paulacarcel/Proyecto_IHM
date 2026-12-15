import QtQuick

QtObject {
    id: root

    // Paleta exacta de prototipo_invernadero.html
    readonly property color bgOuter: "#1C1B19"
    readonly property color bgBar: "#151412"
    readonly property color bgCanvas: "#F5F2EB"
    readonly property color railBg: "#FAF8F4"
    readonly property color cardBg: "#FCFBF8"
    readonly property color cardSoft: "#F4F1EA"
    readonly property color secondaryBg: "#F1EEE6"
    readonly property color segGroupBg: "#EAE6DC"
    readonly property color trackBg: "#E9E5DC"
    readonly property color borderCard: "#DDD7CA"
    readonly property color borderDefault: "#E2DDD2"
    readonly property color borderStrong: "#D5CFC2"

    readonly property color textPrimary: "#2A2925"
    readonly property color textStrong: "#3E3C36"
    readonly property color textMedium: "#5C584F"
    readonly property color textMuted: "#787368"
    readonly property color textScale: "#8A8478"

    // Verde pino (Normal / Primario / Temporada traslúcida)
    readonly property color pine: "#2D523A"
    readonly property color pineDark: "#22402C"
    readonly property color pineSoft: "#ECEFE6"
    readonly property color pineBorder: "#CBD6C1"
    readonly property color badgeOkBg: "#E7EFE8"
    readonly property color badgeOkText: "#2F5D3D"
    readonly property color badgeOkBorder: "#C2D5C5"
    readonly property color safeZone: "#C2D9C6"
    readonly property color pineTranslucent: "#242D523A"

    // Rojo (Alarma crítica)
    readonly property color critRed: "#B83328"
    readonly property color critText: "#B22A1E"
    readonly property color critBg: "#F9DCD9"
    readonly property color critBorder: "#E5A9A2"
    readonly property color critCardBg: "#FDF7F6"
    readonly property color critRoofBg: "#F9EAE8"
    readonly property color critBannerBg: "#F9E5E3"
    readonly property color critBannerBorder: "#D97E75"
    readonly property color dangerZone: "#F2CAC6"

    // Ámbar (Aviso previo / Precaución / Sin datos)
    readonly property color warnAmber: "#C88A2E"
    readonly property color warnText: "#9A5F0F"
    readonly property color warnBg: "#F7E8CC"
    readonly property color warnBorder: "#DFC08A"
    readonly property color warnCardBg: "#FDFBF5"
    readonly property color warnRoofBg: "#F9F2E3"
    readonly property color warnStripBg: "#F8EFE0"

    // Púrpura pizarra (Modo Manual)
    readonly property color manualText: "#5B4B8A"
    readonly property color manualBg: "#EFEBF7"
    readonly property color manualBorder: "#C9BFE3"
    readonly property color manualTileBg: "#F7F5FC"
    readonly property color manualTileBorder: "#9E8CC9"

    // Azul agua / Riego
    readonly property color blueText: "#2C5E7A"
    readonly property color blueBg: "#E9F2F7"
    readonly property color blueBorder: "#CEE0EB"
    readonly property color soilLineA: "#2C6D8E"
    readonly property color soilLineB: "#8BB5CA"

    readonly property string fontSans: "Helvetica Neue"
    readonly property string fontSerif: "Georgia"
}
