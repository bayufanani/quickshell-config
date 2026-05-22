import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications

PopupWindow {
    id: popupWindow

    // Align directly below the top bar, floating at the right side
    anchor {
        window: barWindow
        rect: Qt.rect(barWindow.width - 370, 60, 360, 0)
    }

    width: 360
    height: 600 // Allows multiple notifications to stack vertically
    visible: true
    color: "transparent"

    // Click-through except for buttons
    active: false

    // Real Mode D-Bus Notification Server
    NotificationServer {
        id: dbusServer
        
        // Advertise capabilities to external apps
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        
        // Connect incoming notifications to history model and logs
        onTrackedNotificationsChanged: {
            if (config.forceSimulation) return;
            
            // Loop through active notifications and check if they are in history
            for (var i = 0; i < trackedNotifications.length; i++) {
                var notif = trackedNotifications[i];
                var found = false;
                
                for (var j = 0; j < historyModel.count; j++) {
                    if (historyModel.get(j).notifId === notif.id) {
                        found = true;
                        break;
                    }
                }
                
                if (!found) {
                    // Append to global history
                    historyModel.insert(0, {
                        notifId: notif.id,
                        appName: notif.appName !== "" ? notif.appName : "System",
                        summary: notif.summary,
                        body: notif.body,
                        timestamp: Qt.formatDateTime(new Date(), "hh:mm AP"),
                        icon: "󰂚"
                    });
                }
            }
        }
    }

    // Main Container
    Item {
        anchors.fill: parent

        // Stacked Toast list
        ListView {
            id: toastListView
            anchors.fill: parent
            spacing: 8
            clip: true
            interactive: false // Don't scroll list, just show top items
            
            // Bind to simulated model on Windows, or real D-Bus server on Linux
            model: config.forceSimulation ? simToastsModel : dbusServer.trackedNotifications

            delegate: Rectangle {
                id: toastCard
                width: 350
                height: Math.max(80, notifContent.implicitHeight + 24)
                radius: config.radiusMedium
                color: config.bgGlass
                border.color: config.accent
                border.width: 1
                clip: true

                // Slide-in and fade animations on add/remove
                Behavior on height { NumberAnimation { duration: config.animDurationFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    // Custom Notification Icon
                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: Qt.rgba(config.accentPink.r, config.accentPink.g, config.accentPink.b, 0.15)
                        Layout.alignment: Qt.AlignTop

                        Text {
                            anchors.centerIn: parent
                            text: config.forceSimulation ? model.icon : "󰂚"
                            font.pixelSize: 16
                            color: config.accentPink
                        }
                    }

                    // Content Box
                    ColumnLayout {
                        id: notifContent
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            
                            // App Name
                            Text {
                                text: config.forceSimulation ? model.appName : (modelData.appName !== "" ? modelData.appName : "System")
                                font.family: config.fontFamily
                                font.pixelSize: config.fontSizeTiny
                                font.bold: true
                                color: config.accent
                            }

                            Item { Layout.fillWidth: true }

                            // Timer/Stamp
                            Text {
                                text: config.forceSimulation ? model.timestamp : "Just Now"
                                font.family: config.fontFamily
                                font.pixelSize: config.fontSizeTiny
                                color: config.textMuted
                            }
                        }

                        // Summary (Title)
                        Text {
                            Layout.fillWidth: true
                            text: config.forceSimulation ? model.summary : modelData.summary
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeNormal
                            font.bold: true
                            color: config.textMain
                            elide: Text.ElideRight
                        }

                        // Body Details
                        Text {
                            Layout.fillWidth: true
                            text: config.forceSimulation ? model.body : modelData.body
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeSmall
                            color: config.textDim
                            wrapMode: Text.Wrap
                            textFormat: Text.RichText // Supports HTML bold, links etc.
                        }
                    }

                    // Close Button
                    Rectangle {
                        width: 20
                        height: 20
                        radius: 10
                        color: closeHover.containsMouse ? config.bgGlassHover : "transparent"
                        Layout.alignment: Qt.AlignTop

                        Text {
                            anchors.centerIn: parent
                            text: ""
                            font.pixelSize: 10
                            color: config.textMuted
                        }

                        MouseArea {
                            id: closeHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: dismissToast(index)
                        }
                    }
                }

                // Auto-dismiss after 5 seconds
                Timer {
                    interval: 5000
                    running: true
                    repeat: false
                    onTriggered: dismissToast(index)
                }
            }

            // Rich visual enter and exit animations for list items!
            add: Transition {
                NumberAnimation { property: "x"; from: 400; to: 0; duration: config.animDurationNormal; easing.type: Easing.OutBack }
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: config.animDurationNormal }
            }
            remove: Transition {
                NumberAnimation { property: "x"; to: 400; duration: config.animDurationFast }
                NumberAnimation { property: "opacity"; to: 0; duration: config.animDurationFast }
            }
            displaced: Transition {
                NumberAnimation { properties: "y"; duration: config.animDurationNormal; easing.type: Easing.OutQuad }
            }
        }
    }

    // ListModel storing active toasts in simulation mode
    ListModel {
        id: simToastsModel
    }

    // Global Javascript helper to trigger a notification toast (simulation and real helper)
    function showNotification(appName, summary, body, icon) {
        var stamp = Qt.formatDateTime(new Date(), "hh:mm AP");
        var activeIcon = icon ? icon : "󰂚";
        
        // Append to active on-screen popups model
        simToastsModel.append({
            appName: appName,
            summary: summary,
            body: body,
            timestamp: stamp,
            icon: activeIcon
        });

        // Log to persistent global history drawer
        historyModel.insert(0, {
            notifId: Math.floor(Math.random() * 10000), // Random simulated ID
            appName: appName,
            summary: summary,
            body: body,
            timestamp: stamp,
            icon: activeIcon
        });
    }

    // Dismiss a toast by index
    function dismissToast(index) {
        if (config.forceSimulation) {
            if (index >= 0 && index < simToastsModel.count) {
                simToastsModel.remove(index);
            }
        } else {
            // In real mode, model represents dbusServer.trackedNotifications
            // Retrieve item and call dismiss
            if (index >= 0 && index < dbusServer.trackedNotifications.length) {
                dbusServer.trackedNotifications[index].dismiss();
            }
        }
    }
}
