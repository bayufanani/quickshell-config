import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: volumePopupWindow

    // Align directly under the volume status icon
    anchor {
        window: barWindow
        rect: Qt.rect(barWindow.width - 250 - 52, config.barHeight, 250, 0)
    }

    width: 250
    height: 120
    visible: volumePopupVisible
    color: "transparent"

    // Focus not strictly needed, click-dismiss handles it
    active: false

    // Subprocess to read current volume/mute status
    Process {
        id: volReadProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: false
        
        stdout: StdioCollector {
            onStreamFinished: data => {
                parseWpctlOutput(data.toString());
            }
        }
    }

    // Subprocess to set volume
    Process {
        id: volWriteProc
        running: false
        onFinished: running = false
    }

    // Subprocess to toggle mute
    Process {
        id: muteToggleProc
        command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
        running: false
        onFinished: {
            running = false;
            readVolume(); // Refresh state
        }
    }

    // Background Container
    Rectangle {
        anchors.fill: parent
        color: config.bgGlass
        radius: config.radiusLarge
        border.color: config.borderGlass
        border.width: 1
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: config.paddingLarge
            spacing: 12

            // Title & Value Display
            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    text: simVolumeMuted ? "󰝟  Muted" : "󰕾  System Volume"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeNormal
                    font.bold: true
                    color: simVolumeMuted ? config.danger : config.textMain
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: simVolumeMuted ? "0%" : simVolumeLevel.toString() + "%"
                    font.family: config.fontFamily
                    font.pixelSize: config.fontSizeNormal
                    font.bold: true
                    color: simVolumeMuted ? config.textDim : config.accent
                }
            }

            // Custom High-Fidelity Slider Track
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Mute Button Left
                Rectangle {
                    width: 32
                    height: 32
                    radius: config.radiusSmall
                    color: simVolumeMuted ? config.danger : (muteHover.containsMouse ? config.bgGlassHover : "transparent")
                    border.color: simVolumeMuted ? "transparent" : config.borderGlass
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: config.animDurationFast } }

                    Text {
                        anchors.centerIn: parent
                        text: simVolumeMuted ? "󰝟" : "󰕾"
                        font.pixelSize: 14
                        color: simVolumeMuted ? config.bgSolid : config.textMain
                    }

                    MouseArea {
                        id: muteHover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: toggleMute()
                    }
                }

                // Slider Track
                Item {
                    id: sliderContainer
                    Layout.fillWidth: true
                    height: 24

                    // Gray Track Background
                    Rectangle {
                        id: trackBg
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 6
                        radius: 3
                        color: "#1e1e2d"
                        border.color: "#2e2e3e"
                        border.width: 1
                    }

                    // Progress Fill (Violet Gradient)
                    Rectangle {
                        id: trackFill
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        height: 6
                        radius: 3
                        
                        // Scale width to volume percentage (bound to 0 when muted)
                        width: Math.max(0, Math.min(parent.width, parent.width * (simVolumeMuted ? 0 : simVolumeLevel) / 100))
                        
                        // Beautiful gradient
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: config.accentDark }
                            GradientStop { position: 1.0; color: config.accentPink }
                        }
                    }

                    // Circular Drag Handle
                    Rectangle {
                        id: handle
                        width: handleHover.containsMouse || handleHover.pressed ? 16 : 12
                        height: handleHover.containsMouse || handleHover.pressed ? 16 : 12
                        radius: width / 2
                        color: config.textMain
                        border.color: config.accent
                        border.width: 2
                        
                        // Position centered on fill edge
                        anchors.horizontalCenter: trackFill.right
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on width { NumberAnimation { duration: config.animDurationFast } }
                        Behavior on height { NumberAnimation { duration: config.animDurationFast } }
                    }

                    // Mouse Interaction Area
                    MouseArea {
                        id: handleHover
                        anchors.fill: parent
                        hoverEnabled: true
                        
                        onPressed: updateVolumeFromMouse(mouse.x)
                        onPositionChanged: {
                            if (pressed) {
                                updateVolumeFromMouse(mouse.x);
                            }
                        }
                    }
                }
            }
        }
    }

    // JS helper to update volume based on mouse position
    function updateVolumeFromMouse(mouseX) {
        var percentage = Math.round(Math.max(0, Math.min(1, mouseX / sliderContainer.width)) * 100);
        
        // Update local status
        simVolumeLevel = percentage;
        if (percentage > 0) {
            simVolumeMuted = false;
        }

        if (!config.forceSimulation) {
            // Apply volume in background to default sink using wpctl
            volWriteProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", percentage.toString() + "%"];
            volWriteProc.running = true;
        }
    }

    // Toggle mute state
    function toggleMute() {
        if (config.forceSimulation) {
            simVolumeMuted = !simVolumeMuted;
        } else {
            muteToggleProc.running = true;
        }
    }

    // Read system volume on open
    onVisibleChanged: {
        if (visible) {
            readVolume();
        }
    }

    function readVolume() {
        if (!config.forceSimulation) {
            volReadProc.running = true;
        }
    }

    // Parse wpctl output
    function parseWpctlOutput(output) {
        // Output looks like: "Volume: 0.54" or "Volume: 0.54 [MUTED]"
        var clean = output.trim();
        if (clean.indexOf("Volume:") === -1) return;
        
        var isMuted = clean.indexOf("[MUTED]") !== -1;
        var parts = clean.split(" ");
        var valStr = parts[1]; // e.g. "0.54"
        var val = parseFloat(valStr) || 0.0;
        var volPercent = Math.round(val * 100);

        simVolumeLevel = volPercent;
        simVolumeMuted = isMuted;
    }
}
