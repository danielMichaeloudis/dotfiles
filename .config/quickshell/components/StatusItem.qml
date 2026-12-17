import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property string icon: ""
    property string value: ""
    property string tooltipText: ""

    signal clicked()

    implicitWidth: Math.max(42, content.implicitWidth + 16)
    Layout.fillHeight: true
    color: mouse.containsMouse ? "#4dcccccc" : "transparent"

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 5

        Text {
            text: root.icon
            color: "#ffffff"
            font.family: "FantasqueSansM Nerd Font Propo"
            font.pixelSize: 17
        }

        Text {
            visible: root.value !== ""
            text: root.value
            color: "#ffffff"
            font.family: "Segoe UI"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    ToolTip {
        visible: mouse.containsMouse && root.tooltipText !== ""
        text: root.tooltipText
        delay: 500
    }

    Behavior on color {
        ColorAnimation {
            duration: 250
        }

    }

}
