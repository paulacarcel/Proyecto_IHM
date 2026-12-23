import QtQuick

Item {
    id: root
    width: 20
    height: 20

    property string iconName: "check"
    property color color: "#2A2925"

    readonly property string svgDataUri: buildUri(iconName, color)

    function colorHex(c) {
        return Qt.color(c).toString()
    }

    function rawSvg(name, col) {
        if (name === "Tomate") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M32 18C32 12 36 8 41 7" stroke="#3B5E42" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M32 20C27 14 20 14 16 18C22 18.5 27 20 32 21C37 20 42 18.5 48 18C44 14 37 14 32 20Z" fill="#B8D4B8" stroke="#3B5E42" stroke-width="1.6" stroke-linejoin="round"/>'
                + '<circle cx="32" cy="37" r="16.5" fill="#F2ACA0" stroke="#A63F35" stroke-width="1.7"/>'
                + '<path d="M24 29C22 32 22 36 24 39" stroke="#FAD9D3" stroke-width="2.2" stroke-linecap="round"/>'
                + '</svg>'
        }
        if (name === "Lechuga") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M16 41C13 31 18 20 32 18C46 20 51 31 48 41C45 48 39 51 32 51C25 51 19 48 16 41Z" fill="#C7DEC6" stroke="#3A6343" stroke-width="1.7"/>'
                + '<path d="M22 44C20 34 25 26 32 25C39 26 44 34 42 44" fill="#DCEBD9" stroke="#3A6343" stroke-width="1.4"/>'
                + '<path d="M27 47C27 39 29 33 32 32C35 33 37 39 37 47" stroke="#2D4F34" stroke-width="1.4" stroke-linecap="round"/>'
                + '<path d="M25 51H39" stroke="#3A6343" stroke-width="2" stroke-linecap="round"/>'
                + '</svg>'
        }
        if (name === "Pimiento") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M32 19C32 13 34 9 38 7" stroke="#3B5E42" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M23 20C17 20 14 26 15.5 36C17 45 21 51 27 51C29.5 51 31 50 32 49C33 50 34.5 51 37 51C43 51 47 45 48.5 36C50 26 47 20 41 20C37.5 20 34.5 21.5 32 21.5C29.5 21.5 26.5 20 23 20Z" fill="#F4C98E" stroke="#9C5E18" stroke-width="1.7"/>'
                + '<path d="M32 22V48" stroke="#C97D28" stroke-width="1.3" opacity="0.6"/>'
                + '<path d="M24 20.5C27 17.5 37 17.5 40 20.5" stroke="#3B5E42" stroke-width="1.7" stroke-linecap="round"/>'
                + '</svg>'
        }
        if (name === "Berenjena") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M37 14C39 9 43 7 47 7" stroke="#3B5E42" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M33 17C26 23 16 33 17 43C18 50 25 54 33 51C43 47 49 34 45 22C43 17 37 15 33 17Z" fill="#C4B0DA" stroke="#5A3F7A" stroke-width="1.7" stroke-linejoin="round"/>'
                + '<path d="M24 38C23 42 25 45 29 45" stroke="#E8DEF4" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M31 18C33 14 40 13 44 17C46 19 46 23 45 26C42 22 39 21 37 24C35 20 33 19 31 18Z" fill="#B8D4B8" stroke="#3B5E42" stroke-width="1.6" stroke-linejoin="round"/>'
                + '</svg>'
        }
        if (name === "Calabacín") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M44 17C47 14 50 13 52 14" stroke="#3B5E42" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M41 18C35 23 23 35 16 44C13 48 16 53 21 51C30 47 41 35 47 26C49 22 45 16 41 18Z" fill="#A9CFA6" stroke="#355F3A" stroke-width="1.7" stroke-linejoin="round"/>'
                + '<path d="M21 44L39 26" stroke="#D7EBD4" stroke-width="2" stroke-linecap="round"/>'
                + '<path d="M40 17L46 23" stroke="#3B5E42" stroke-width="3" stroke-linecap="round"/>'
                + '</svg>'
        }
        if (name === "Fresa") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M32 16C32 11 35 8 39 7" stroke="#3B5E42" stroke-width="2.2" stroke-linecap="round"/>'
                + '<path d="M20 24C16 32 22 49 32 52C42 49 48 32 44 24C40 18 24 18 20 24Z" fill="#F09DA3" stroke="#9C313B" stroke-width="1.7" stroke-linejoin="round"/>'
                + '<path d="M19 22C24 17 28 19 32 16C36 19 40 17 45 22C40 22 36 24 32 21C28 24 24 22 19 22Z" fill="#B8D4B8" stroke="#3B5E42" stroke-width="1.6" stroke-linejoin="round"/>'
                + '<circle cx="27" cy="31" r="1.2" fill="#FCE2E4"/><circle cx="37" cy="31" r="1.2" fill="#FCE2E4"/>'
                + '<circle cx="32" cy="36" r="1.2" fill="#FCE2E4"/><circle cx="26" cy="40" r="1.2" fill="#FCE2E4"/>'
                + '<circle cx="38" cy="40" r="1.2" fill="#FCE2E4"/><circle cx="32" cy="45" r="1.2" fill="#FCE2E4"/>'
                + '</svg>'
        }
        if (name === "Pepino") {
            return '<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">'
                + '<path d="M14 43C18 49 28 50 38 43C48 36 53 26 50 19C47 13 38 14 29 21C19 28 11 37 14 43Z" fill="#9BC99B" stroke="#2F5D37" stroke-width="1.7" stroke-linejoin="round"/>'
                + '<path d="M21 38C28 32 37 25 43 21" stroke="#D2ECD1" stroke-width="2" stroke-linecap="round"/>'
                + '<circle cx="24" cy="41" r="1.1" fill="#2F5D37" opacity="0.55"/><circle cx="33" cy="37" r="1.1" fill="#2F5D37" opacity="0.55"/>'
                + '<circle cx="41" cy="29" r="1.1" fill="#2F5D37" opacity="0.55"/>'
                + '</svg>'
        }

        var map = {
            "supervision": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="3" y="4" width="7" height="16" rx="1.5" stroke="' + col + '" stroke-width="1.8"/><rect x="14" y="4" width="7" height="16" rx="1.5" stroke="' + col + '" stroke-width="1.8"/></svg>',
            "alarm": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M12 3L2.5 19.5h19L12 3z" stroke="' + col + '" stroke-width="1.8" stroke-linejoin="round"/><path d="M12 10v4M12 17h.01" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/></svg>',
            "settings": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="3" stroke="' + col + '" stroke-width="1.8"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09a1.65 1.65 0 0 0 1.51-1 1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33h.08a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82v.08a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" stroke="' + col + '" stroke-width="1.65" stroke-linejoin="round"/></svg>',
            "lock": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="5" y="11" width="14" height="10" rx="2" stroke="' + col + '" stroke-width="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4" stroke="' + col + '" stroke-width="2"/></svg>',
            "history": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M3 3v18h18" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/><path d="M7 15l4-4 3 3 5-6" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "help": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="9" stroke="' + col + '" stroke-width="1.8"/><path d="M9.5 9.5a2.5 2.5 0 0 1 4.8.8c0 1.6-2.3 2-2.3 3.4M12 17h.01" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/></svg>',
            "check": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M5 13l4 4L19 7" stroke="' + col + '" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "warn": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M12 4L3 20h18L12 4z" stroke="' + col + '" stroke-width="2" stroke-linejoin="round"/><path d="M12 10v4M12 17h.01" stroke="' + col + '" stroke-width="2" stroke-linecap="round"/></svg>',
            "crit": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="9" stroke="' + col + '" stroke-width="2"/><path d="M12 7v6M12 16.5h.01" stroke="' + col + '" stroke-width="2.2" stroke-linecap="round"/></svg>',
            "water": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M12 3.5C12 3.5 6.5 10 6.5 14a5.5 5.5 0 0 0 11 0c0-4-5.5-10.5-5.5-10.5z" stroke="' + col + '" stroke-width="1.9" stroke-linejoin="round"/></svg>',
            "valve": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M4 14h16M8 14v-3h8v3M12 11V7M8 7h8" stroke="' + col + '" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "vent": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M4 17l8-9 8 9M14 10l5-3" stroke="' + col + '" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "shade": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M4 7h16M4 12h16M4 17h16" stroke="' + col + '" stroke-width="1.9" stroke-linecap="round"/><path d="M7 7v10M17 7v10" stroke="' + col + '" stroke-width="1.5" stroke-dasharray="2 2"/></svg>',
            "heat": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M12 3c2.5 3 4.5 5.5 4.5 8.5a4.5 4.5 0 1 1-9 0c0-2 1-3.5 2-5 .5 1.5 1.5 2 2.5 2C11.5 6.5 11.5 4.5 12 3z" stroke="' + col + '" stroke-width="1.9" stroke-linejoin="round"/></svg>',
            "frost": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M12 3v18M4.5 7.5l15 9M19.5 7.5l-15 9" stroke="' + col + '" stroke-width="1.9" stroke-linecap="round"/></svg>',
            "sun": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="4.5" stroke="' + col + '" stroke-width="1.9"/><path d="M12 2v2.5M12 19.5V22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M2 12h2.5M19.5 12H22" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/></svg>',
            "user": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="8" r="4" stroke="' + col + '" stroke-width="1.8"/><path d="M5 20c0-3.5 3.1-6 7-6s7 2.5 7 6" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/></svg>',
            "key": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="8" cy="14" r="4" stroke="' + col + '" stroke-width="1.8"/><path d="M11 11l8-8M16 6l3 3M13.5 8.5l2.5 2.5" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round"/></svg>',
            "hand": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M8 13V6a1.5 1.5 0 0 1 3 0v5m0-4.5a1.5 1.5 0 0 1 3 0V11m0-3.5a1.5 1.5 0 0 1 3 0V14c0 4-2.5 7-6 7s-5-2.5-5-6v-3a1.5 1.5 0 0 1 2-1.4" stroke="' + col + '" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "auto": '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M21 12a9 9 0 1 1-3-6.7M21 4v5h-5" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "boxOn": '<svg viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="2.5" y="2.5" width="15" height="15" rx="4" fill="#2D523A"/><path d="M6.5 10.5l2.5 2.5 4.5-5" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
            "boxOff": '<svg viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="2.5" y="2.5" width="15" height="15" rx="4" stroke="#9A9488" stroke-width="1.8"/></svg>',
            "chevron": '<svg viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M5 7.5l5 5 5-5" stroke="' + col + '" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>'
        }
        return map[name] || map["check"]
    }

    function buildUri(name, col) {
        return "data:image/svg+xml;utf8," + encodeURIComponent(rawSvg(name, colorHex(col)))
    }

    Image {
        anchors.fill: parent
        source: root.svgDataUri
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(Math.max(24, Math.round(root.width * 2)), Math.max(24, Math.round(root.height * 2)))
        smooth: true
    }
}
