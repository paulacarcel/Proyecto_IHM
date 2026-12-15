import QtQuick
import QtQuick.Controls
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
    function close() {
        opened = false
    }

    Rectangle { anchors.fill: parent; color: "#88151412" }
    MouseArea { anchors.fill: parent }

    Rectangle {
        width: 430
        height: cfCol.implicitHeight + 40
        anchors.centerIn: parent
        radius: 16
        color: theme.bgCard
        border.color: theme.borderStrong
        border.width: 1.5

        ColumnLayout {
            id: cfCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Text {
                Layout.fillWidth: true
                text: root.titleText
                font.family: theme.fontSerif
                font.pixelSize: 18
                font.bold: true
                color: theme.textPrimary
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: root.bodyText
                font.pixelSize: 14
                color: theme.textPrimary
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: "Cancelar"
                    background: Rectangle { radius: 10; color: theme.bgCardSoft; border.color: theme.borderStrong }
                    contentItem: Text { text: parent.text; font.pixelSize: 13; font.bold: true; color: theme.textPrimary; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: root.close()
                }

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    text: root.confirmLabel
                    background: Rectangle { radius: 10; color: theme.pine }
                    contentItem: Text { text: parent.text; font.pixelSize: 13; font.bold: true; color: "#FFFFFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: {
                        var t = root.actionTag
                        root.close()
                        root.accepted(t)
                    }
                }
            }
        }
    }
}
