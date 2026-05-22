import QtQuick

QtObject {
    // Colors (Deep dark indigo and violet theme with premium glassmorphism)
    readonly property color bgGlass: "#d807070d"       // Blur-ready glass backdrop
    readonly property color bgGlassHover: "#f0161525"  // Slightly brighter on hover
    readonly property color bgSolid: "#0b0b0f"         // Absolute dark background
    readonly property color borderGlass: "#1effffff"   // Micro white border for glass edge
    readonly property color accent: "#a78bfa"          // Elegant light violet
    readonly property color accentDark: "#7c3aed"      // Deep violet
    readonly property color accentPink: "#f472b6"      // Secondary pink accent
    readonly property color textMain: "#f9fafb"        // High contrast text
    readonly property color textDim: "#9ca3af"         // Medium contrast text
    readonly property color textMuted: "#6b7280"       // Low contrast placeholder
    readonly property color success: "#34d399"         // Soft green
    readonly property color danger: "#f87171"          // Soft red
    readonly property color warning: "#fbbf24"         // Soft amber

    // Shadows
    readonly property color shadowColor: "#40000000"

    // Geometry
    readonly property int barHeight: 48
    readonly property int radiusLarge: 14
    readonly property int radiusMedium: 10
    readonly property int radiusSmall: 6
    readonly property int paddingLarge: 16
    readonly property int paddingMedium: 10
    readonly property int paddingSmall: 6
    readonly property int spacingMedium: 8
    readonly property int spacingSmall: 4

    // Typography
    readonly property string fontFamily: "system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Ubuntu, 'Helvetica Neue', sans-serif"
    readonly property int fontSizeTitle: 16
    readonly property int fontSizeNormal: 13
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeTiny: 9

    // Animations
    readonly property int animDurationFast: 180
    readonly property int animDurationNormal: 280
    readonly property int animDurationSlow: 450

    // Simulation Control
    // When enabled, it provides beautiful mock implementations of Wi-Fi scans,
    // volume adjustments, workspaces, and system tray widgets.
    // Setting this to false will use live nmcli, wpctl, Hyprland, and DBus services.
    property bool forceSimulation: true
}
