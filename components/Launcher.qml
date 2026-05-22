import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: launcherWindow
    
    // Positioned in the center of the screen relative to the top bar
    anchor {
        window: barWindow
        rect: Qt.rect((barWindow.width - 500) / 2, 60, 500, 0)
    }

    width: 500
    height: 380
    visible: launcherVisible
    
    // Enable window transculency and flags
    color: "transparent"

    // Focus handling: gain focus when opened
    active: launcherVisible

    // Subprocess execution engine
    Process {
        id: cmdProcess
        running: false
        onFinished: {
            running = false;
        }
    }

    // Capture global keyboard events (like Escape to close)
    Item {
        focus: launcherVisible
        anchors.fill: parent
        
        Keys.onEscapePressed: {
            launcherVisible = false;
        }
        
        Keys.onUpPressed: {
            if (launcherList.currentIndex > 0) {
                launcherList.currentIndex--;
            } else {
                launcherList.currentIndex = launcherList.count - 1; // Wrap to bottom
            }
        }
        
        Keys.onDownPressed: {
            if (launcherList.currentIndex < launcherList.count - 1) {
                launcherList.currentIndex++;
            } else {
                launcherList.currentIndex = 0; // Wrap to top
            }
        }
        
        Keys.onReturnPressed: {
            launchSelected();
        }
    }

    // Styled Outer Box
    Rectangle {
        anchors.fill: parent
        color: config.bgGlass
        radius: config.radiusLarge
        border.color: config.borderGlass
        border.width: 1
        clip: true

        // Inner Layout
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: config.paddingLarge
            spacing: 12

            // Search Bar Input
            Rectangle {
                Layout.fillWidth: true
                height: 44
                color: "#151422"
                radius: config.radiusMedium
                border.color: searchInput.activeFocus ? config.accent : config.borderGlass
                border.width: 1

                Behavior on border.color { ColorAnimation { duration: config.animDurationFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    Text {
                        text: "" // Search icon
                        font.pixelSize: 14
                        color: config.textMuted
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeNormal
                        color: config.textMain
                        focus: launcherVisible
                        
                        // Placeholder
                        Text {
                            text: "Search apps or run command..."
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeNormal
                            color: config.textMuted
                            visible: parent.text.length === 0
                        }

                        onTextChanged: {
                            launcherList.currentIndex = 0; // Reset index on filter
                            filterModel();
                        }
                    }

                    // Clear button
                    Text {
                        text: ""
                        font.pixelSize: 12
                        color: config.textMuted
                        visible: searchInput.text.length > 0
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                searchInput.text = "";
                                searchInput.forceActiveFocus();
                            }
                        }
                    }
                }
            }

            // Results List
            ListView {
                id: launcherList
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4
                clip: true
                
                model: filteredModel
                
                delegate: Rectangle {
                    width: launcherList.width
                    height: 40
                    radius: config.radiusSmall
                    
                    // Highlight selected item
                    property bool isSelected: launcherList.currentIndex === index
                    color: isSelected ? config.bgGlassHover : "transparent"
                    border.color: isSelected ? config.accent : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        Text {
                            text: model.icon
                            font.pixelSize: 16
                            color: parent.isSelected ? config.accentPink : config.accent
                        }

                        ColumnLayout {
                            spacing: 2
                            
                            Text {
                                text: model.name
                                font.family: config.fontFamily
                                font.pixelSize: config.fontSizeNormal
                                font.bold: true
                                color: config.textMain
                            }
                            
                            Text {
                                text: model.cmd
                                font.family: config.fontFamily
                                font.pixelSize: config.fontSizeTiny
                                color: config.textDim
                                visible: model.cmd !== ""
                            }
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        // Enter Shortcut Helper Label
                        Text {
                            text: "󰘳 Enter"
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeTiny
                            color: config.textMuted
                            visible: parent.parent.isSelected
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: launcherList.currentIndex = index
                        onClicked: launchSelected()
                    }
                }
            }
        }
    }

    // Model storing all standard apps
    ListModel {
        id: allAppsModel
        ListElement { name: "Firefox"; cmd: "firefox"; icon: "󰈹" }
        ListElement { name: "Terminal (Kitty)"; cmd: "kitty"; icon: "󰞷" }
        ListElement { name: "VS Code"; cmd: "code"; icon: "󰨞" }
        ListElement { name: "Spotify"; cmd: "spotify"; icon: "󰓇" }
        ListElement { name: "Discord"; cmd: "discord"; icon: "󰙯" }
        ListElement { name: "File Manager"; cmd: "nautilus"; icon: "󰉋" }
        ListElement { name: "System Settings"; cmd: "gnome-control-center"; icon: "󰒓" }
        ListElement { name: "System Monitor (htop)"; cmd: "kitty -e htop"; icon: "󰍛" }
    }

    // ListModel populated dynamically based on search
    ListModel {
        id: filteredModel
    }

    // Populate filtered model on open
    onVisibleChanged: {
        if (visible) {
            searchInput.text = "";
            filterModel();
            // Force focus
            searchInput.forceActiveFocus();
        }
    }

    // JS helper to filter search results
    function filterModel() {
        filteredModel.clear();
        var query = searchInput.text.toLowerCase().trim();
        
        // Loop through all static apps
        for (var i = 0; i < allAppsModel.count; i++) {
            var item = allAppsModel.get(i);
            if (query === "" || 
                item.name.toLowerCase().indexOf(query) !== -1 || 
                item.cmd.toLowerCase().indexOf(query) !== -1) {
                filteredModel.append({
                    name: item.name,
                    cmd: item.cmd,
                    icon: item.icon
                });
            }
        }
        
        // Add dynamic command execution item if no exact match
        if (query !== "") {
            var exactMatch = false;
            for (var j = 0; j < filteredModel.count; j++) {
                if (filteredModel.get(j).cmd === query) {
                    exactMatch = true;
                    break;
                }
            }
            if (!exactMatch) {
                // Prepend or append the custom run command
                filteredModel.append({
                    name: "Run '" + query + "'",
                    cmd: query,
                    icon: "󰆍"
                });
            }
        }
    }

    // Run the selected application and hide launcher
    function launchSelected() {
        if (launcherList.currentIndex < 0 || launcherList.currentIndex >= filteredModel.count) return;
        var selectedItem = filteredModel.get(launcherList.currentIndex);
        var runCommand = selectedItem.cmd;
        
        if (config.forceSimulation) {
            // Trigger a simulated notification
            triggerMockNotification("Application Launcher", "Simulating launch: " + selectedItem.name + " (" + runCommand + ")");
        } else {
            // Run the Linux command as a subprocess
            cmdProcess.command = ["sh", "-c", "exec " + runCommand];
            cmdProcess.running = true;
        }
        
        // Hide launcher
        launcherVisible = false;
    }
}
