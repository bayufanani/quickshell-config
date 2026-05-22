import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

PanelWindow {
    id: barWindow
    
    // Position at top and span the screen
    anchors {
        top: true
        left: true
        right: true
    }
    
    height: config.barHeight
    color: "transparent" // Rendered by our glass container below
    
    // Exclusive zone reserves space so other windows don't overlap the bar
    exclusionZone: config.barHeight

    // Background container with glassmorphic styling
    Rectangle {
        anchors.fill: parent
        color: config.bgGlass
        border.color: config.borderGlass
        border.width: 1
        
        // Micro glow at the bottom edge
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Qt.rgba(config.accent.r, config.accent.g, config.accent.b, 0.15)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: config.paddingLarge
            anchors.rightMargin: config.paddingLarge
            spacing: 0

            // ================= LEFT: LAUNCHER & WORKSPACES =================
            RowLayout {
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                spacing: config.spacingMedium

                // Launcher Trigger
                Rectangle {
                    width: 34
                    height: 34
                    radius: config.radiusSmall
                    color: launcherHover.containsMouse ? config.bgGlassHover : "transparent"
                    border.color: launcherHover.containsMouse ? config.borderGlass : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    // Logo Icon or Text
                    Text {
                        anchors.centerIn: parent
                        text: "󱗼" // Icon representing launcher/terminal
                        font.pixelSize: 18
                        font.family: config.fontFamily
                        color: config.accent
                    }

                    MouseArea {
                        id: launcherHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            launcherVisible = !launcherVisible;
                            // Close other popups
                            wifiMenuVisible = false;
                            volumePopupVisible = false;
                        }
                    }
                }

                // Separator
                Rectangle {
                    width: 1
                    height: 20
                    color: config.borderGlass
                }

                // Workspaces (Hyprland / Simulation switcher)
                Row {
                    spacing: 6

                    // In real mode, bind to Hyprland workspaces, otherwise run in simulation mode
                    Repeater {
                        model: 5 // Render 5 standard workspaces
                        
                        delegate: Rectangle {
                            id: wsButton
                            width: 26
                            height: 26
                            radius: config.radiusSmall
                            
                            // Color changes depending on active workspace
                            property bool isCurrent: config.forceSimulation ? 
                                (simActiveWorkspace === index + 1) : 
                                (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === index + 1)

                            color: isCurrent ? config.accent : (wsHover.containsMouse ? config.bgGlassHover : "transparent")
                            border.color: isCurrent ? "transparent" : (wsHover.containsMouse ? config.borderGlass : "transparent")
                            border.width: 1

                            Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                            Text {
                                anchors.centerIn: parent
                                text: (index + 1).toString()
                                font.family: config.fontFamily
                                font.pixelSize: config.fontSizeSmall
                                font.bold: true
                                color: parent.isCurrent ? config.bgSolid : config.textMain
                            }

                            MouseArea {
                                id: wsHover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    if (config.forceSimulation) {
                                        simActiveWorkspace = index + 1;
                                    } else {
                                        Hyprland.dispatch("workspace " + (index + 1));
                                    }
                                }
                            }
                        }
                    }
                }

                // Active Window Title
                Text {
                    id: activeWindowTitle
                    Layout.leftMargin: 12
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeSmall
                    color: config.textDim
                    text: {
                        if (config.forceSimulation) {
                            switch (simActiveWorkspace) {
                                case 1: return "firefox - Web Browser";
                                case 2: return "kitty - Terminal Emulator";
                                case 3: return "code - Visual Studio Code";
                                case 4: return "spotify - Music Player";
                                default: return "discord - Chat";
                            }
                        } else {
                            return Hyprland.activeWindow ? Hyprland.activeWindow.title : "Desktop Shell";
                        }
                    }
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            // ================= CENTER: DATE & CLOCK =================
            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                Layout.alignment: Qt.AlignCenter
                height: 34
                width: clockText.implicitWidth + 30
                color: "transparent"
                radius: config.radiusSmall
                border.color: clockHover.containsMouse ? config.borderGlass : "transparent"
                border.width: 1

                Behavior on border.color { ColorAnimation { duration: config.animDurationFast } }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    
                    Text {
                        text: "" // Clock icon
                        font.pixelSize: 13
                        color: config.accentPink
                    }

                    Text {
                        id: clockText
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeSmall
                        font.bold: true
                        color: config.textMain
                    }
                }

                // Update clock every second
                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: {
                        clockText.text = Qt.formatDateTime(new Date(), "ddd MMM dd   hh:mm AP")
                    }
                }

                MouseArea {
                    id: clockHover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        notificationHistoryVisible = !notificationHistoryVisible;
                        launcherVisible = false;
                        wifiMenuVisible = false;
                        volumePopupVisible = false;
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }

            // ================= RIGHT: WIDGETS & TRAY =================
            RowLayout {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                spacing: config.spacingMedium

                // System Tray Widget
                SystemTrayWidget {
                    id: trayWidget
                }

                // Separator (only if tray has items)
                Rectangle {
                    width: 1
                    height: 20
                    color: config.borderGlass
                    visible: trayWidget.hasItems
                }

                // Wi-Fi Button
                Rectangle {
                    id: wifiButton
                    width: 36
                    height: 34
                    radius: config.radiusSmall
                    color: wifiMenuVisible ? config.accentDark : (wifiHover.containsMouse ? config.bgGlassHover : "transparent")
                    border.color: wifiMenuVisible ? "transparent" : (wifiHover.containsMouse ? config.borderGlass : "transparent")
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    Text {
                        anchors.centerIn: parent
                        text: wifiMenuVisible ? "󰖩" : (simWifiConnected ? "󰖩" : "󰖪")
                        font.pixelSize: 15
                        color: wifiMenuVisible ? config.textMain : (simWifiConnected ? config.accent : config.textDim)
                    }

                    MouseArea {
                        id: wifiHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            wifiMenuVisible = !wifiMenuVisible;
                            // Close other menus
                            launcherVisible = false;
                            volumePopupVisible = false;
                            notificationHistoryVisible = false;
                        }
                    }
                }

                // Volume Button
                Rectangle {
                    id: volumeButton
                    width: 36
                    height: 34
                    radius: config.radiusSmall
                    color: volumePopupVisible ? config.accentDark : (volumeHover.containsMouse ? config.bgGlassHover : "transparent")
                    border.color: volumePopupVisible ? "transparent" : (volumeHover.containsMouse ? config.borderGlass : "transparent")
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    Text {
                        anchors.centerIn: parent
                        text: simVolumeMuted ? "󰝟" : (simVolumeLevel > 60 ? "󰕾" : (simVolumeLevel > 15 ? "󰖀" : "󰕿"))
                        font.pixelSize: 15
                        color: volumePopupVisible ? config.textMain : (simVolumeMuted ? config.danger : config.accent)
                    }

                    MouseArea {
                        id: volumeHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            volumePopupVisible = !volumePopupVisible;
                            // Close other menus
                            launcherVisible = false;
                            wifiMenuVisible = false;
                            notificationHistoryVisible = false;
                        }
                    }
                }

                // Notifications Toggle Button
                Rectangle {
                    id: notifButton
                    width: 36
                    height: 34
                    radius: config.radiusSmall
                    color: notificationHistoryVisible ? config.accentDark : (notifHover.containsMouse ? config.bgGlassHover : "transparent")
                    border.color: notificationHistoryVisible ? "transparent" : (notifHover.containsMouse ? config.borderGlass : "transparent")
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰂚" // Bell icon
                        font.pixelSize: 15
                        color: notificationHistoryVisible ? config.textMain : config.accentPink
                    }

                    // Notification Count Badge
                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 2
                        anchors.rightMargin: 2
                        width: 15
                        height: 15
                        radius: 7.5
                        color: config.danger
                        visible: historyModel.count > 0

                        Text {
                            anchors.centerIn: parent
                            text: historyModel.count.toString()
                            font.family: config.fontFamily
                            font.pixelSize: 9
                            font.bold: true
                            color: config.textMain
                        }
                    }

                    MouseArea {
                        id: notifHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            notificationHistoryVisible = !notificationHistoryVisible;
                            // Close other menus
                            launcherVisible = false;
                            wifiMenuVisible = false;
                            volumePopupVisible = false;
                        }
                    }
                }
            }
        }
    }
}
