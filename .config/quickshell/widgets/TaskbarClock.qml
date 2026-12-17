import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillHeight: true
    width: 92
    color: "#00000000"

    property string clockText: ""
    property string dateText: ""

    Component.onCompleted: updateClock()

    function updateClock() {
        const now = new Date();

        clockText = Qt.formatDateTime(now, "hh:mm");
        dateText = Qt.formatDateTime(now, "dd/MM/yyyy");
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: updateClock()
    }

    Column {
        anchors.centerIn: parent
        spacing: 1

        Text {
            width: 92
            horizontalAlignment: Text.AlignRight
            text: clockText
            color: "#FFFFFF"
            font.pixelSize: 12
        }

        Text {
            width: 92
            horizontalAlignment: Text.AlignRight
            text: dateText
            color: "#FFFFFF"
            font.pixelSize: 11
        }
    }
}