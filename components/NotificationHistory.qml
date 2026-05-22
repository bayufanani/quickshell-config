import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: historyDrawerWindow

    // Anchor to the right edge and stretch downwards
    anchor {
        window: barWindow
        rect: Qt.rect(barWindow.width - 360, config.barHeight, 360, 
                      barWindow.screen ? barWindow.screen.height - config.barHeight : 900)
    }

    width: 360
    height: barWindow.screen ? barWindow.screen.height - config.barHeight : 900
    visible: notificationHistoryVisible
    color: "transparent"

    // Focusable to capture clicks and close
    active: notificationHistoryVisible

    // Outer container with entry slide animation!
    Rectangle {
        id: mainContainer
        anchors.fill: parent
        color: "transparent"
        
        // Slide position animation
        property real slideX: visible ? 0 : 360
        x: slideX
        
        Behavior on slideX { NumberAnimation { duration: config.animDurationNormal; easing.type: Easing.OutQuad } }

        // The glass drawer card
        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 10 // Gives spacing from screen edge
            color: config.bgGlass
            radius: 0 // Flush to right edge, rounded on the left
            border.color: config.borderGlass
            border.width: 1
            
            // Left-only rounded edge (drawn by overlaying a rect or setting individual radii)
            // For simplicity and premium look, standard radius large looks great as a floating drawer panel!
            radius: config.radiusLarge

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: config.paddingLarge
                spacing: 12

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    
                    Text {
                        text: "󰂚  Notification Center"
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeTitle
                        font.bold: true
                        color: config.textMain
                    }

                    Item { Layout.fillWidth: true }

                    // Clear All Button
                    Rectangle {
                        width: 70
                        height: 28
                        radius: config.radiusSmall
                        color: clearHover.containsMouse ? config.bgGlassHover : "transparent"
                        border.color: config.borderGlass
                        border.width: 1
                        visible: historyModel.count > 0

                        Text {
                            anchors.centerIn: parent
                            text: "Clear All"
                            font.family: config.fontFamily
                            font.pixelSize: config.fontSizeSmall
                            color: config.danger
                        }

                        MouseArea {
                            id: clearHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: historyModel.clear()
                        }
                    }

                    // Close Drawer Button
                    Rectangle {
                        width: 28
                        height: 28
                        radius: config.radiusSmall
                        color: closeHover.containsMouse ? config.bgGlassHover : "transparent"
                        border.color: config.borderGlass
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰅖"
                            font.pixelSize: 14
                            color: config.textMuted
                        }

                        MouseArea {
                            id: closeHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: notificationHistoryVisible = false
                        }
                    }
                }

                // Divider
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: config.borderGlass
                }

                // Scrollable List of History
                ListView {
                    id: historyListView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8
                    clip: true
                    model: historyModel
                    
                    delegate: Rectangle {
                        width: historyListView.width
                        height: Math.max(76, cardContent.implicitHeight + 20)
                        radius: config.radiusMedium
                        color: itemHover.containsMouse ? config.bgGlassHover : "transparent"
                        border.color: config.borderGlass
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 12

                            // Circular icon
                            Rectangle {
                                width: 28
                                height: 28
                                radius: 14
                                color: Qt.rgba(config.accent.r, config.accent.g, config.accent.b, 0.1)
                                Layout.alignment: Qt.AlignTop

                                Text {
                                    anchors.centerIn: parent
                                    text: model.icon
                                    font.pixelSize: 13
                                    color: config.accent
                                }
                            }

                            // Texts
                            ColumnLayout {
                                id: cardContent
                                Layout.fillWidth: true
                                spacing: 2

                                RowLayout {
                                    Layout.fillWidth: true
                                    
                                    Text {
                                        text: model.appName
                                        font.family: config.fontFamily
                                        font.pixelSize: config.fontSizeTiny
                                        font.bold: true
                                        color: config.textMuted
                                    }

                                    Item { Layout.fillWidth: true }

                                    Text {
                                        text: model.timestamp
                                        font.family: config.fontFamily
                                        font.pixelSize: config.fontSizeTiny
                                        color: config.textMuted
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: model.summary
                                    font.family: config.fontFamily
                                    font.pixelSize: config.fontSizeSmall
                                    font.bold: true
                                    color: config.textMain
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: model.body
                                    font.family: config.fontFamily
                                    font.pixelSize: config.fontSizeSmall
                                    color: config.textDim
                                    wrapMode: Text.Wrap
                                    textFormat: Text.RichText
                                }
                            }

                            // Delete individual button
                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: trashHover.containsMouse ? config.bgGlassHover : "transparent"
                                Layout.alignment: Qt.AlignTop

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰆴" // Trash icon
                                    font.pixelSize: 12
                                    color: trashHover.containsMouse ? config.danger : config.textMuted
                                }

                                MouseArea {
                                    id: trashHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: historyModel.remove(index)
                                }
                            }
                        }

                        MouseArea {
                            id: itemHover
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }

                // Empty State View
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: historyModel.count === 0
                    spacing: 12
                    
                    Item { Layout.fillHeight: true }

                    Text {
                        Layout.alignment: Qt.AlignCenter
                        text: "󰂛"
                        font.pixelSize: 42
                        color: config.textMuted
                    }

                    Text {
                        Layout.alignment: Qt.AlignCenter
                        text: "No Notifications"
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeNormal
                        font.bold: true
                        color: config.textMain
                    }

                    Text {
                        Layout.alignment: Qt.AlignCenter
                        text: "Your notification center is clear."
                        font.family: config.fontFamily
                        font.pixelSize: config.fontSizeSmall
                        color: config.textMuted
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }
}
