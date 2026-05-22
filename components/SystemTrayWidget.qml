import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray

Row {
    id: trayRoot
    spacing: 6
    
    // Export whether we have items
    property bool hasItems: config.forceSimulation ? true : (SystemTray.items.length > 0)
    
    // ================= SIMULATION MODE =================
    // If simulation is enabled, render mock system tray icons
    Repeater {
        model: config.forceSimulation ? mockTrayModel : null
        
        delegate: Rectangle {
            width: 26
            height: 26
            radius: config.radiusSmall
            color: trayMockHover.containsMouse ? config.bgGlassHover : "transparent"
            border.color: trayMockHover.containsMouse ? config.borderGlass : "transparent"
            border.width: 1

            Behavior on color { ColorAnimation { duration: config.animDurationFast } }

            Text {
                anchors.centerIn: parent
                text: model.icon
                font.pixelSize: 14
                color: model.color
            }

            MouseArea {
                id: trayMockHover
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    // Show a notification showing the tray item was clicked
                    triggerMockNotification("System Tray", "Clicked simulated tray item: " + model.name);
                }
            }
        }
    }

    ListModel {
        id: mockTrayModel
        ListElement { name: "Discord"; icon: "󰙯"; color: "#5865F2" }
        ListElement { name: "Steam"; icon: "󰓓"; color: "#171a21" }
        ListElement { name: "Telegram"; icon: "󰔗"; color: "#229ED9" }
        ListElement { name: "Bluetooth"; icon: "󰂯"; color: "#a78bfa" }
    }

    // ================= REAL LIVE MODE =================
    Repeater {
        model: config.forceSimulation ? null : SystemTray.items
        
        delegate: Rectangle {
            width: 26
            height: 26
            radius: config.radiusSmall
            color: trayHover.containsMouse ? config.bgGlassHover : "transparent"
            border.color: trayHover.containsMouse ? config.borderGlass : "transparent"
            border.width: 1

            Behavior on color { ColorAnimation { duration: config.animDurationFast } }

            // Icon Image Loader
            Image {
                anchors.fill: parent
                anchors.margins: 4
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                
                // Resolve icon source path using Quickshell's resolver
                source: {
                    if (!modelData.icon) return "";
                    if (modelData.icon.startsWith("/") || modelData.icon.startsWith("file:")) return modelData.icon;
                    var path = Quickshell.iconPath(modelData.icon);
                    return path ? "file://" + path : "";
                }
                
                // Visible only if the image was successfully resolved and loaded
                visible: status === Image.Ready
            }

            // Fallback Text Icon if image is missing/failed to load
            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                radius: 4
                color: config.accentDark
                visible: parent.children[0].status !== Image.Ready // Show when image fails
                
                Text {
                    anchors.centerIn: parent
                    text: modelData.title ? modelData.title.substring(0, 1).toUpperCase() : "?"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeSmall
                    font.bold: true
                    color: config.textMain
                }
            }

            MouseArea {
                id: trayHover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                
                onClicked: {
                    if (mouse.button === Qt.LeftButton) {
                        modelData.activate();
                    } else if (mouse.button === Qt.RightButton) {
                        if (modelData.hasMenu) {
                            // Show DBus contextual menu at the click position
                            modelData.display(barWindow, mouse.x, mouse.y);
                        }
                    }
                }
            }
        }
    }
}
