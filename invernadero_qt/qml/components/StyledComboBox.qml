import QtQuick
import QtQuick.Controls

ComboBox {
    id: control

    Theme { id: theme }

    implicitHeight: 40
    implicitWidth: 130
    font.pixelSize: 13
    font.bold: true

    background: Rectangle {
        radius: 10
        color: theme.cardBg
        border.color: control.pressed || control.popup.visible ? theme.pine : theme.borderStrong
        border.width: control.popup.visible ? 1.5 : 1
    }

    indicator: SvgIcon {
        x: control.width - width - 8
        y: (control.height - height) / 2
        width: 13
        height: 13
        iconName: "chevron"
        color: theme.textMedium
    }

    contentItem: Text {
        leftPadding: 11
        rightPadding: 24
        text: control.displayText
        font.pixelSize: control.font.pixelSize
        font.bold: control.font.bold
        color: theme.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    delegate: ItemDelegate {
        required property int index
        required property var modelData
        width: ListView.view.width
        height: 36
        highlighted: control.highlightedIndex === index

        background: Rectangle {
            color: parent.highlighted ? theme.pineSoft : "transparent"
            radius: 6
        }

        contentItem: Text {
            text: control.textRole !== "" && typeof modelData === "object" ? modelData[control.textRole] : String(modelData)
            font.pixelSize: control.font.pixelSize
            font.bold: index === control.currentIndex
            color: index === control.currentIndex ? theme.pine : theme.textPrimary
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            leftPadding: 10
        }
    }

    popup: Popup {
        y: control.height + 4
        width: control.width
        implicitHeight: Math.min(260, contentItem.implicitHeight + 8)
        padding: 4

        background: Rectangle {
            color: theme.cardBg
            border.color: theme.borderStrong
            border.width: 1
            radius: 10
        }

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            spacing: 2
        }
    }
}
