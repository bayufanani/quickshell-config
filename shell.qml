import QtQuick
import Quickshell
import "components"

ShellRoot {
    id: root

    // Instantiate central design system and styling configurations
    Config { 
        id: config 
    }

    // ================= GLOBAL POPUP TRIGGERS =================
    // Shared states used to toggle visibility of floating components
    property bool launcherVisible: false
    property bool wifiMenuVisible: false
    property bool volumePopupVisible: false
    property bool notificationHistoryVisible: false

    // ================= SIMULATION & MOCK DATA STATES =================
    // Used on Windows (or when forceSimulation is enabled) to make all
    // widgets completely interactive without needing live system CLI tools.
    property int simActiveWorkspace: 1
    property bool simWifiConnected: true
    property int simVolumeLevel: 65
    property bool simVolumeMuted: false

    // Global session persistent model capturing notification histories
    ListModel {
        id: historyModel
    }

    // ================= COMPONENT INSTANTIATIONS =================
    
    // 1. Top status bar docked to screen edge
    TopBar { 
        id: barWindow 
    }

    // 2. Center application launcher
    Launcher {
        id: launcherPopup
    }

    // 3. Dropdown Wi-Fi access point menu
    WifiMenu {
        id: wifiPopup
    }

    // 4. Dropdown Volume slider overlay
    VolumePopup {
        id: volumePopup
    }

    // 5. On-screen floating slide-in notifications
    NotificationPopupList { 
        id: notifPopup 
    }

    // 6. Slide-out session history drawer
    NotificationHistory {
        id: historyDrawer
    }

    // ================= GLOBAL SCRIPT INTERACTION HELPERS =================

    // Allows any widget to trigger an on-screen toast notification easily
    function triggerMockNotification(appName, summary, body, icon) {
        notifPopup.showNotification(appName, summary, body, icon);
    }

    // Startup initialization log and welcome messages
    Component.onCompleted: {
        console.log("==================================================");
        console.log("   Quickshell Desktop Environment Loaded Successfully");
        console.log("==================================================");
        
        if (config.forceSimulation) {
            console.log("[STATUS] Running in premium offline Simulation Mode.");
            console.log("[STATUS] System services are mocked; click widgets to interact.");
            
            // Trigger a beautiful, welcome banner after a brief slide delay
            welcomeTimer.start();
        } else {
            console.log("[STATUS] Connected to live Linux Services (Pipewire/NetworkManager/Hyprland/DBus)");
        }
    }

    // Welcome Banner Timer
    Timer {
        id: welcomeTimer
        interval: 1200
        repeat: false
        onTriggered: {
            triggerMockNotification(
                "System Shell", 
                "Quickshell is Active!", 
                "Welcome! Your premium glassmorphic desktop status bar and widgets are ready to use.", 
                "󰂚"
            );
        }
    }
}
