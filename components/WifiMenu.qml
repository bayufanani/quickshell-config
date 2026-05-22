import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: wifiMenuWindow

    // Align under the top bar, floating at the right side
    anchor {
        window: barWindow
        rect: Qt.rect(barWindow.width - 330 - 10, config.barHeight, 330, 0)
    }

    width: 330
    height: 420
    visible: wifiMenuVisible
    color: "transparent"

    // Focusable for typing the password
    active: wifiMenuVisible

    // Background processes
    Process {
        id: wifiScanProc
        command: ["nmcli", "-t", "-f", "SSID,SIGNAL,SECURITY,ACTIVE", "device", "wifi", "list"]
        running: false
        
        stdout: StdioCollector {
            onStreamFinished: data => {
                parseNmcliOutput(data.toString());
                isScanning = false;
            }
        }
    }

    Process {
        id: wifiConnectProc
        running: false
        
        onFinished: {
            running = false;
            isConnecting = false;
            passwordMode = false;
            passwordInput.text = "";
            scanWifi(); // Re-scan to update active status
        }
    }

    // Local States
    property bool isScanning: false
    property bool isConnecting: false
    property bool passwordMode: false
    property string selectedSSID: ""
    property string selectedSecurity: ""

    // Styled Container
    Rectangle {
        anchors.fill: parent
        color: config.bgGlass
        radius: config.radiusLarge
        border.color: config.borderGlass
        border.width: 1
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: config.paddingMedium
            spacing: 8

            // Header Row
            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    text: "󰖩  Wi-Fi Networks"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeNormal
                    font.bold: true
                    color: config.textMain
                }

                Item { Layout.fillWidth: true }

                // Scan Button with spinning icon when scanning
                Rectangle {
                    width: 28
                    height: 28
                    radius: config.radiusSmall
                    color: scanHover.containsMouse ? config.bgGlassHover : "transparent"
                    border.color: scanHover.containsMouse ? config.borderGlass : "transparent"
                    border.width: 1

                    Text {
                        id: scanIcon
                        anchors.centerIn: parent
                        text: "󰑐"
                        font.pixelSize: 14
                        color: isScanning ? config.accentPink : config.accent

                        RotationAnimator {
                            target: scanIcon
                            from: 0
                            to: 360
                            duration: 1000
                            running: isScanning
                            loops: Animation.Infinite
                        }
                    }

                    MouseArea {
                        id: scanHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: scanWifi()
                    }
                }
            }

            // Separator
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: config.borderGlass
            }

            // Normal Scanning/Listing View
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !passwordMode && !isConnecting

                ListView {
                    id: wifiListView
                    anchors.fill: parent
                    spacing: 4
                    clip: true
                    model: wifiListModel
                    
                    delegate: Rectangle {
                        width: wifiListView.width
                        height: 44
                        radius: config.radiusSmall
                        color: model.isActive ? Qt.rgba(config.accent.r, config.accent.g, config.accent.b, 0.15) : 
                               (itemHover.containsMouse ? config.bgGlassHover : "transparent")
                        border.color: model.isActive ? config.accent : (itemHover.containsMouse ? config.borderGlass : "transparent")
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 12

                            // Signal Strength Icon
                            Text {
                                text: getSignalIcon(model.signal)
                                font.pixelSize: 16
                                color: model.isActive ? config.accent : config.textMain
                            }

                            // SSID & Connected details
                            ColumnLayout {
                                spacing: 2
                                
                                Text {
                                    text: model.ssid === "" ? "[Hidden Network]" : model.ssid
                                    font.family: config.fontFamily
                                    font.pixelSize: config.fontSizeNormal
                                    font.bold: model.isActive
                                    color: config.textMain
                                    elide: Text.ElideRight
                                }
                                
                                Text {
                                    text: model.isActive ? "Connected" : (model.security === "" ? "Open" : model.security)
                                    font.family: config.fontFamily
                                    font.pixelSize: config.fontSizeTiny
                                    color: model.isActive ? config.accent : config.textDim
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Lock Icon for secured wifi
                            Text {
                                text: "󰌾"
                                font.pixelSize: 12
                                color: config.textMuted
                                visible: model.security !== ""
                            }
                        }

                        MouseArea {
                            id: itemHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: selectNetwork(model.ssid, model.security, model.isActive)
                        }
                    }
                }

                // Empty / Loading Placeholder
                Text {
                    anchors.centerIn: parent
                    text: isScanning ? "Scanning for networks..." : "No networks found"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeSmall
                    color: config.textDim
                    visible: wifiListModel.count === 0
                }
            }

            // Connection Progress / Loading Page
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: isConnecting
                spacing: 16
                
                Item { Layout.fillHeight: true }
                
                Text {
                    id: connectingSpinner
                    Layout.alignment: Qt.AlignCenter
                    text: "󰑐"
                    font.pixelSize: 32
                    color: config.accent
                    
                    RotationAnimator {
                        target: connectingSpinner
                        from: 0
                        to: 360
                        duration: 1000
                        running: isConnecting
                        loops: Animation.Infinite
                    }
                }
                
                Text {
                    Layout.alignment: Qt.AlignCenter
                    text: "Connecting to " + selectedSSID + "..."
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeNormal
                    color: config.textMain
                }
                
                Item { Layout.fillHeight: true }
            }

            // Password Prompt View
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: passwordMode && !isConnecting
                spacing: 12

                Text {
                    text: "WPA Password Required"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeNormal
                    font.bold: true
                    color: config.accent
                }

                Text {
                    text: "Please enter the security password for network:\n<b>" + selectedSSID + "</b>"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeSmall
                    color: config.textMain
                    wrapMode: Text.WordWrap
                }

                // Password Text Box
                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    color: "#151422"
                    radius: config.radiusSmall
                    border.color: passwordInput.activeFocus ? config.accentPink : config.borderGlass
                    border.width: 1

                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeNormal
                        color: config.textMain
                        echoMode: TextInput.Password
                        focus: passwordMode

                        // Placeholder
                        Text {
                            text: "Enter password..."
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeNormal
                            color: config.textMuted
                            visible: parent.text.length === 0
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Keys.onReturnPressed: connectWithPassword()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    
                    Rectangle {
                        Layout.fillWidth: true
                        height: 36
                        radius: config.radiusSmall
                        color: "transparent"
                        border.color: config.borderGlass
                        border.width: 1
                        
                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeSmall
                            color: config.textMain
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: passwordMode = false
                        }
                    }
                    
                    Rectangle {
                        Layout.fillWidth: true
                        height: 36
                        radius: config.radiusSmall
                        color: config.accent
                        
                        Text {
                            anchors.centerIn: parent
                            text: "Connect"
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeSmall
                            font.bold: true
                            color: config.bgSolid
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: connectWithPassword()
                        }
                    }
                }
                
                Item { Layout.fillHeight: true }
            }
        }
    }

    // ListModel holding wifi items
    ListModel {
        id: wifiListModel
    }

    // Scan for wifi networks on show
    onVisibleChanged: {
        if (visible) {
            passwordMode = false;
            isConnecting = false;
            scanWifi();
        }
    }

    function scanWifi() {
        isScanning = true;
        
        if (config.forceSimulation) {
            // Trigger simulated scan with 800ms lag
            simScanTimer.start();
        } else {
            wifiScanProc.running = true;
        }
    }

    // Simulated Scanning Timer
    Timer {
        id: simScanTimer
        interval: 800
        repeat: false
        onTriggered: {
            wifiListModel.clear();
            wifiListModel.append({ ssid: "HomeWiFi_5G", signal: 94, security: "WPA2 WPA3", isActive: simWifiConnected });
            wifiListModel.append({ ssid: "Cafe_Guest_Wifi", signal: 58, security: "", isActive: false });
            wifiListModel.append({ ssid: "Office_Secure_Ap", signal: 76, security: "WPA2", isActive: false });
            wifiListModel.append({ ssid: "Neighbors_Wifi", signal: 34, security: "WPA2", isActive: false });
            isScanning = false;
        }
    }

    // Parse nmcli output in real mode
    function parseNmcliOutput(output) {
        var lines = output.split("\n");
        wifiListModel.clear();
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (line === "") continue;
            var parts = line.split(":");
            if (parts.length < 4) continue;
            var ssid = parts[0].replace("\\:", ":");
            var signal = parseInt(parts[1]) || 0;
            var security = parts[2];
            var active = parts[3] === "yes";
            
            // Avoid duplicate SSID listings for cleaner view
            var exists = false;
            for (var j = 0; j < wifiListModel.count; j++) {
                if (wifiListModel.get(j).ssid === ssid) {
                    exists = true;
                    // Keep the one with stronger signal
                    if (signal > wifiListModel.get(j).signal) {
                        wifiListModel.setProperty(j, "signal", signal);
                        wifiListModel.setProperty(j, "isActive", active);
                    }
                    break;
                }
            }
            
            if (!exists && ssid !== "") {
                wifiListModel.append({
                    ssid: ssid,
                    signal: signal,
                    security: security,
                    isActive: active
                });
            }
        }
    }

    // Wi-Fi signal icon helper
    function getSignalIcon(signal) {
        if (signal > 80) return "󰖩"; // 4 bars
        if (signal > 55) return "󰖨"; // 3 bars
        if (signal > 30) return "󰖧"; // 2 bars
        return "󰖦";                 // 1 bar
    }

    // User clicks a network
    function selectNetwork(ssid, security, isActive) {
        if (isActive) {
            // Already connected! Toggle disconnect
            if (config.forceSimulation) {
                simWifiConnected = false;
                scanWifi();
            } else {
                // Run connection clear
                wifiConnectProc.command = ["nmcli", "device", "disconnect", "wlan0"];
                wifiConnectProc.running = true;
            }
            return;
        }

        selectedSSID = ssid;
        selectedSecurity = security;

        if (security === "") {
            // Open network, connect immediately
            connectDirectly();
        } else {
            // Secured, ask for password
            passwordMode = true;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
        }
    }

    // Connect to open network
    function connectDirectly() {
        isConnecting = true;
        if (config.forceSimulation) {
            simConnectTimer.start();
        } else {
            wifiConnectProc.command = ["nmcli", "device", "wifi", "connect", selectedSSID];
            wifiConnectProc.running = true;
        }
    }

    // Connect to secured network with password
    function connectWithPassword() {
        var pwd = passwordInput.text;
        if (pwd.length === 0) return;
        
        isConnecting = true;
        if (config.forceSimulation) {
            simConnectTimer.start();
        } else {
            wifiConnectProc.command = ["nmcli", "device", "wifi", "connect", selectedSSID, "password", pwd];
            wifiConnectProc.running = true;
        }
    }

    // Simulated Connection Timer
    Timer {
        id: simConnectTimer
        interval: 1500
        repeat: false
        onTriggered: {
            simWifiConnected = true;
            isConnecting = false;
            passwordMode = false;
            passwordInput.text = "";
            
            // Spawn a success notification
            triggerMockNotification("Wi-Fi Manager", "Successfully connected to network: " + selectedSSID);
            
            // Re-scan/update active state
            scanWifi();
        }
    }
}
