import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

RowLayout {
    required property string screenName
    property var workspaces: ScriptModel {}

    spacing: 0
    Layout.fillHeight: true

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(workspace =>
                workspace.monitor &&
                workspace.monitor.name === screenName &&
                workspace.id !== -1
            )
        }

        delegate: Rectangle {
            required property var modelData

            width: 38
            Layout.fillHeight: true
            color: workspaceMouse.containsMouse
                   ? "#303030"
                   : "#00000000"

            property bool isActive:
                Hyprland.focusedWorkspace &&
                Hyprland.focusedWorkspace.id === modelData.id

            Text {
                anchors.centerIn: parent
                text: modelData.id
                color: parent.isActive
                       ? "#FFFFFF"
                       : "#9A9A9A"
                font.pixelSize: 13
                font.bold: parent.isActive
            }

            Rectangle {
                visible: parent.isActive
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: 28
                height: 3
                color: "#55AAFF"
            }

            MouseArea {
                id: workspaceMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked:
                    Hyprland.dispatch(
                        "hl.dsp.focus({workspace = " +
                        modelData.id +
                        "})"
                    )
            }
        }
    }
}