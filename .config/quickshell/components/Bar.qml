import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar

        required property var modelData
        property var currentTime: new Date()
        property var lastCpuTotal: 0
        property var lastCpuIdle: 0
        property var cpuUsage: 0
        property var memUsage: 0
        readonly property var sink: Pipewire.defaultAudioSink
        readonly property bool ready: !!(sink && sink.ready && sink.audio)
        readonly property bool muted: ready ? sink.audio.muted : false
        readonly property int volumePercent: ready ? Math.round(sink.audio.volume * 100) : 0
        // Waybar-inspired palette
        readonly property color bg: "#a6191919"
        readonly property color hoverBg: "#4dcccccc"
        readonly property color activeBg: "#80646464"
        readonly property color foreground: "#ffffff"
        readonly property color inactive: "#40ffffff"
        readonly property color accent: "#25c2a0"
        readonly property color borderColor: "#33ffffff"
        readonly property var workspaceIcons: ["󰎤", "󰎧", "󰎪", "󰎭", "󰎱", "󰎳", "󰎶", "󰎹", "󰎼", "󰽽"]

        screen: modelData
        implicitHeight: 45
        color: "transparent"
        aboveWindows: false
        exclusiveZone: height
        exclusionMode: ExclusionMode.Normal

        anchors {
            left: true
            right: true
            bottom: true
        }

        Rectangle {
            anchors.fill: parent
            color: bar.bg
            border.width: 0

            Rectangle {
                height: 1
                color: bar.borderColor

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

            }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // LEFT SIDE
                RowLayout {
                    // TASKBAR placeholder
                    // Add ToplevelManager integration here if desired.

                    spacing: 0
                    Layout.fillHeight: true

                    // OS / launcher button
                    Rectangle {
                        Layout.fillHeight: true
                        implicitWidth: 58
                        color: launcherMouse.containsMouse ? bar.hoverBg : "transparent"

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 32
                            source: Quickshell.iconPath("/usr/share/icons/cachyos.svg")
                        }

                        MouseArea {
                            id: launcherMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Quickshell.execDetached(["wofi", "--show", "drun"])
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 250
                            }

                        }

                    }

                    // HYPRLAND WORKSPACES
                    Row {
                        Layout.fillHeight: true
                        spacing: 1.5

                        Repeater {
                            model: Hyprland.workspaces.values.filter((w) => {
                                return w.monitor && w.monitor.name === bar.screen.name && w.id > 0;
                            }).sort((a, b) => {
                                return a.id - b.id;
                            })

                            delegate: Rectangle {
                                required property var modelData
                                readonly property var ws: modelData
                                readonly property bool isFocused: ws.focused

                                width: 48
                                height: 45
                                color: workspaceMouse.containsMouse ? bar.hoverBg : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: bar.workspaceIcons[(ws.id - 1) % bar.workspaceIcons.length]
                                    color: parent.isFocused ? bar.foreground : bar.inactive
                                    font.family: "FantasqueSansM Nerd Font Propo"
                                    font.pixelSize: 24
                                }

                                Rectangle {
                                    visible: parent.isFocused
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width
                                    height: 3
                                    color: bar.foreground
                                }

                                MouseArea {
                                    id: workspaceMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: ws.activate()
                                    onWheel: (wheel) => {
                                        Hyprland.dispatch(wheel.angleDelta.y > 0 ? "workspace r+1" : "workspace r-1");
                                    }
                                }

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 250
                                    }

                                }

                            }

                        }

                    }

                    Row {
                        Layout.fillHeight: true
                        spacing: 1.5

                        Repeater {
                            model: Hyprland.toplevels.values.filter((w) => {
                                return w.monitor && w.monitor.name === bar.screen.name && (w.workspace.id > 0 || w.activated);
                            }).sort((a, b) => {
                                return a.workspace.id - b.workspace.id;
                            })

                            delegate: Rectangle {
                                required property var modelData
                                readonly property var ws: modelData
                                readonly property bool isFocused: ws.activated
                                // readonly property string appId: modelData.wayland?.appId ?? modelData.lastIpcObject?.class ?? ""
                                readonly property string appId: modelData.wayland && modelData.wayland.appId ? modelData.wayland.appId : modelData.lastIpcObject && modelData.lastIpcObject.class ? modelData.lastIpcObject.class : ""
                                readonly property var desktopEntry: appId !== "" ? DesktopEntries.heuristicLookup(appId) : null

                                width: 48
                                height: 45
                                color: workspaceMouse.containsMouse ? bar.hoverBg : "transparent"

                                IconImage {
                                    source: Quickshell.iconPath(desktopEntry && desktopEntry.icon ? desktopEntry.icon : appId, "application-x-executable")
                                    anchors.centerIn: parent
                                    implicitSize: 32
                                }

                                Rectangle {
                                    visible: parent.isFocused
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width
                                    height: 3
                                    color: bar.foreground
                                }

                                MouseArea {
                                    id: workspaceMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: modelData.workspace.activate()
                                }

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 250
                                    }

                                }

                            }

                        }

                    }

                }

                Item {
                    Layout.fillWidth: true
                }

                RowLayout {
                    spacing: 6

                    Repeater {
                        model: SystemTray.items

                        delegate: Image {
                            required property var modelData

                            source: modelData.icon
                            sourceSize: Qt.size(16, 16)
                            fillMode: Image.PreserveAspectFit
                            visible: modelData.status !== SystemTrayStatus.Passive
                        }

                    }

                }

                // RIGHT SIDE
                RowLayout {
                    Layout.fillHeight: true
                    spacing: {
                        console.log(SystemTray.items.values);
                        return 0;
                    }

                    // SYSTEM TRAY placeholder
                    StatusItem {
                        icon: "󰂚"
                        value: ""
                        tooltipText: "System tray"
                    }

                    // CPU
                    StatusItem {
                        icon: ""
                        value: bar.cpuUsage + "%"
                        tooltipText: "CPU usage"
                    }

                    // MEMORY
                    StatusItem {
                        icon: ""
                        value: bar.memUsage + "%"
                        tooltipText: "Memory usage"
                    }

                    // AUDIO
                    StatusItem {
                        icon: bar.muted ? "" : (bar.volumePercent >= 75) ? "" : (bar.volumePercent >= 50) ? "" : (bar.volumePercent >= 25) ? "" : ""
                        value: bar.volumePercent + "%"
                        tooltipText: "Volume"
                        onClicked: Quickshell.execDetached(["pwvucontrol"])
                    }

                    // CLOCK
                    Rectangle {
                        Layout.fillHeight: true
                        implicitWidth: 85
                        color: clockMouse.containsMouse ? bar.hoverBg : "transparent"

                        Column {
                            anchors.centerIn: parent
                            spacing: 0

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Qt.formatTime(bar.currentTime, "HH:mm")
                                color: bar.foreground
                                font.family: "Segoe UI"
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Qt.formatDate(bar.currentTime, "dd/MM/yyyy")
                                color: bar.foreground
                                font.family: "Segoe UI"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                        }

                        MouseArea {
                            id: clockMouse

                            anchors.fill: parent
                            hoverEnabled: true
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 250
                            }

                        }

                    }

                }

            }

        }

        Timer {
            interval: 1000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: {
                bar.currentTime = new Date();
            }
        }

        Timer {
            interval: 2000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: {
                cpuProc.running = true;
                memProc.running = true;
            }
        }

        Process {
            id: cpuProc

            command: ["sh", "-c", "head -1 /proc/stat"]
            Component.onCompleted: running = true

            stdout: SplitParser {
                onRead: (data) => {
                    if (!data)
                        return ;

                    var p = data.trim().split(/\s+/);
                    var idle = parseInt(p[4]) + parseInt(p[5]);
                    var total = p.slice(1, 8).reduce((a, b) => {
                        return a + parseInt(b);
                    }, 0);
                    if (bar.lastCpuTotal > 0)
                        bar.cpuUsage = Math.round(100 * (1 - (idle - bar.lastCpuIdle) / (total - bar.lastCpuTotal)));

                    bar.lastCpuTotal = total;
                    bar.lastCpuIdle = idle;
                }
            }

        }

        Process {
            id: memProc

            command: ["sh", "-c", "free | grep Mem"]
            Component.onCompleted: running = true

            stdout: SplitParser {
                onRead: (data) => {
                    if (!data)
                        return ;

                    var parts = data.trim().split(/\s+/);
                    var total = parseInt(parts[1]) || 1;
                    var used = parseInt(parts[2]) || 0;
                    bar.memUsage = Math.round(100 * used / total);
                }
            }

        }

        PwObjectTracker {
            objects: bar.sink ? [bar.sink] : []
        }

    }

}
