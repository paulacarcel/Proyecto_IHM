import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: root
    anchors.fill: parent
    visible: opened
    z: 100

    Theme { id: theme }

    property bool opened: false
    property string titleText: "Confirmar acción"
    property string bodyText: ""
    property string confirmLabel: "Confirmar"
    property string actionTag: ""

    signal accepted(string tag)

    function openWith(title, body, okText, tag) {
        titleText = title
        bodyText = body
        confirmLabel = okText || "Confirmar"
        actionTag = tag || ""
        opened = true
        forceActiveFocus()
    }
    function close() { opened = false }

    Rectangle { anchors.fill: parent; color: "#731C1B19" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 440
        height: cfCol.implicitHeight + 44
        anchors.centerIn: parent
        radius: 16
        color: theme.cardBg
        border.color: theme.borderStrong
        border.width: 1

        ColumnLayout {
            id: cfCol
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14

            Text {
                Layout.fillWidth: true
                text: root.titleText
                font.pixelSize: 18; font.bold: true; color: theme.textPrimary
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: root.bodyText
                textFormat: Text.RichText
                font.pixelSize: 14; color: "#4A4842"
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.secondaryBg; border.color: theme.borderStrong; border.width: 1
                    Text { anchors.centerIn: parent; text: "Cancelar"; font.pixelSize: 14; font.bold: true; color: theme.textPrimary }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 48; radius: 11
                    color: theme.pine
                    Text { anchors.centerIn: parent; text: root.confirmLabel; font.pixelSize: 14; font.bold: true; color: "#FFFFFF" }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { var t = root.actionTag; root.close(); root.accepted(t) }
                    }
                }
            }
        }
    }
}
