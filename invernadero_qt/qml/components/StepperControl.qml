import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    implicitWidth: 200
    implicitHeight: ctrlHeight + 24

    Theme { id: theme }

    property string label: "Humedad mínima"
    property string rangeHint: "20–80 %"
    property int value: 35
    property int step: 2
    property int minVal: 20
    property int maxVal: 80
    property string unit: "%"
    property int ctrlHeight: 50
    property int valueFontSize: 17
    property bool isDesktopMode: false

    signal valueChangedByUser(int nextVal)
    signal keypadRequested()

    Column {
        anchors.fill: parent
        spacing: 5

        RowLayout {
            width: parent.width
            Text {
                Layout.fillWidth: true
                text: root.label
                font.pixelSize: 13
                font.bold: true
                color: theme.textStrong
                elide: Text.ElideRight
            }
            Text {
                text: root.rangeHint
                font.pixelSize: 12
                color: theme.textMuted
            }
        }

        Rectangle {
            width: parent.width
            height: root.ctrlHeight
            radius: 11
            color: theme.bgCanvas
            clip: true

            RowLayout {
                anchors.fill: parent
                anchors.margins: 1
                spacing: 0

                // Botón - conectado al bloque
                Rectangle {
                    Layout.preferredWidth: root.ctrlHeight
                    Layout.fillHeight: true
                    radius: 10
                    color: minusMa.containsMouse ? theme.pineSoft : theme.cardBg

                    // Borde interior recto manteniendo esquinas izquierdas redondeadas
                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: 10
                        color: parent.color
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "−"
                        font.pixelSize: 20
                        font.bold: true
                        color: minusMa.containsMouse ? theme.pine : theme.textPrimary
                    }
                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: 1
                        color: theme.borderDefault
                    }
                    MouseArea {
                        id: minusMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var nv = Math.max(root.minVal, root.value - root.step)
                            if (nv !== root.value) root.valueChangedByUser(nv)
                        }
                    }
                }

                // Valor central (táctil abre keypad; escritorio editable inline)
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Text {
                        visible: !root.isDesktopMode
                        anchors.centerIn: parent
                        text: root.value + " " + root.unit
                        font.pixelSize: root.valueFontSize
                        font.bold: true
                        color: theme.textPrimary
                    }

                    TextField {
                        visible: root.isDesktopMode
                        anchors.fill: parent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: String(root.value)
                        font.pixelSize: root.valueFontSize
                        font.bold: true
                        color: theme.textPrimary
                        validator: IntValidator { bottom: root.minVal; top: root.maxVal }
                        background: Item {}
                        onEditingFinished: {
                            var n = parseInt(text, 10)
                            if (!isNaN(n)) {
                                var clamped = Math.max(root.minVal, Math.min(root.maxVal, n))
                                if (clamped !== root.value) root.valueChangedByUser(clamped)
                                else text = String(root.value)
                            } else {
                                text = String(root.value)
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !root.isDesktopMode
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.keypadRequested()
                    }
                }

                // Botón + conectado al bloque
                Rectangle {
                    Layout.preferredWidth: root.ctrlHeight
                    Layout.fillHeight: true
                    radius: 10
                    color: plusMa.containsMouse ? theme.pineSoft : theme.cardBg

                    // Borde interior recto manteniendo esquinas derechas redondeadas
                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: 10
                        color: parent.color
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: 1
                        color: theme.borderDefault
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        font.pixelSize: 20
                        font.bold: true
                        color: plusMa.containsMouse ? theme.pine : theme.textPrimary
                    }
                    MouseArea {
                        id: plusMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var nv = Math.min(root.maxVal, root.value + root.step)
                            if (nv !== root.value) root.valueChangedByUser(nv)
                        }
                    }
                }
            }

            // Borde neutro continuo por encima conectando −, valor y + (exacto HTML)
            Rectangle {
                anchors.fill: parent
                z: 5
                color: "transparent"
                radius: 11
                border.color: theme.borderStrong
                border.width: 1
            }
        }
    }
}
