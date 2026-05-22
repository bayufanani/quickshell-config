# Premium Glassmorphic Quickshell Configuration

Welcome! This is a complete, modular, and high-fidelity desktop status bar and widgets configuration built for the **Quickshell (QtQuick & QML)** shell construction framework. 

It is styled with a modern, glassmorphic dark-mode palette using deep indigo backdrops, sleek HSL-inspired colors, glowing gradients, and ultra-smooth animations.

---

## 󰏘 Visual & Functional Features

1. **Top Bar Panel (`TopBar.qml`):**
   - Docked at the top of the monitor with reserved screen space (`exclusionZone`).
   - Hosts the Workspace indicators, date & clock, network & volume states, system tray, and history drawer toggles.
2. **Hyprland Workspace Switcher:**
   - Active indicators that query Hyprland and dispatch workspace-switching mouse clicks.
3. **Application Launcher (`Launcher.qml`):**
   - Centered, keyboard-navigable (`Arrow Keys` + `Enter`/`Escape`) floating search box that triggers applications or raw terminal commands via a background subprocess.
4. **PipeWire Volume Overlay (`VolumePopup.qml`):**
   - Fully custom-designed sliding controller with a glowing track gradient. Integrates directly with modern `wpctl` WirePlumber CLI states.
5. **Wi-Fi Connection Manager (`WifiMenu.qml`):**
   - Scans surrounding SSID nodes in real-time using `nmcli`. Supports locked/unlocked networks and sliding WPA password connection panels.
6. **StatusNotifierItem System Tray (`SystemTrayWidget.qml`):**
   - Leverages D-Bus tray specifications to render active apps (like Discord, Steam). Automatically fetches themed system icons with smart letter-avatar fallbacks.
7. **D-Bus Notification Server & persistent drawer (`NotificationPopupList.qml` & `NotificationHistory.qml`):**
   - Listens to global incoming notifications (`org.freedesktop.Notifications`).
   - Renders beautiful spring-animated toast popups with a 5-second auto-dismiss.
   - Saves all received notifications into a sliding drawer history panel on the right side of the screen.

---

## 󰢹 Cross-Platform Simulation Mode

Because this is a Linux desktop shell but is designed in a Windows workspace environment, a robust **Offline Simulation Mode** has been integrated into the core architecture:
- In `Config.qml`, setting `property bool forceSimulation: true` will run the configuration with elegant simulated mocks.
- Clicking Wi-Fi will "scan" and connect to fake SSID endpoints, adjusting volume will slide a working mock controller, workspaces will update dummy states, and startup triggers a simulated welcome toast.
- Setting `forceSimulation: false` connects the QML files directly to PipeWire, NetworkManager, Hyprland, and D-Bus APIs on a live Linux setup.

---

## 󰉏 File Structure

```text
sibayshell/
├── shell.qml                # Main Shell Entry Point & global orchestrator
├── Config.qml               # Global Design Tokens (colors, geometry, animations)
├── README.md                # Configuration documentation
└── components/
    ├── TopBar.qml           # Status Bar Panel (PanelWindow)
    ├── SystemTrayWidget.qml # System Tray (SNI tray repeater)
    ├── Launcher.qml         # Centered Application Search & Launch popup
    ├── WifiMenu.qml         # Network scanning and connecting popup
    ├── VolumePopup.qml      # Slider popup (PipeWire volume slider)
    ├── NotificationPopupList.qml # Toast notifications popup list
    └── NotificationHistory.qml  # Sliding drawer of past notifications
```

---

## 󰒲 Linux Dependencies

To run this configuration natively on a Linux machine, ensure the following commands are available in your user's path:
* **Pipewire audio control:** `wpctl` (Standard in WirePlumber)
* **Wi-Fi connection:** `nmcli` (NetworkManager CLI)
* **Window Manager:** `hyprland` (Only for active workspace bindings)
* **System Tray:** `qt6dbus` (Installed by default with Qt6)
* **Notification conflicts:** Turn off any existing notification daemons (`killall dunst mako swaync`) so this Quickshell D-Bus receiver can bind to the desktop notification service.

---

## 󰄳 Execution & Deployment

### 1. Run in Simulation Mode (Windows or Linux Demo)
Simply call the `quickshell` binary pointing to this folder to test out all widgets with active mouse and keyboard interactions:
```bash
quickshell --path /path/to/sibayshell
```

### 2. Live Linux Deployment
Copy or link this repository to your Quickshell configuration folder:
```bash
mkdir -p ~/.config/quickshell
ln -s /path/to/sibayshell ~/.config/quickshell/sibayshell
```
Edit `~/.config/quickshell/sibayshell/Config.qml` and toggle `forceSimulation` to `false`:
```qml
property bool forceSimulation: false
```
Start the live desktop shell:
```bash
quickshell --target sibayshell
```
Enjoy your new premium, custom-coded desktop experience!
