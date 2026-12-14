pragma Singleton
import QtQuick
import shell.services
import "../../"
import Ryoku.Ui.Singletons as Ui

Item {
    id: root

    // Serpantinum writes its glyphs into ordinary text, so the style's face must be a Nerd Font. The global
    // font is used when it is one; otherwise the bar falls back to JetBrainsMono Nerd Font, which
    // ryoku-desktop ships on every edition, rather than drawing other fonts' private-use glyphs.
    readonly property string shippedNerdFont: "JetBrainsMono Nerd Font"
    readonly property string globalFont: Config.globalFontFamily || ""
    property string fontFamily: /Nerd Font|\bNF[MP]?\b/.test(root.globalFont) ? root.globalFont : root.shippedNerdFont
    readonly property string iconFont: "JetBrainsMono Nerd Font Mono"
    readonly property bool iconFontReady: true

    property var overrides: Config.getSetting("theme", {})
    property int borderRadius: overrides.borderRadius !== undefined ? Number(overrides.borderRadius) : 8
    readonly property int clampedBorderRadius: {
        const r = borderRadius;
        return Math.floor(r <= 24 ? r : 24 + Math.pow(r - 24, 0.55));
    }

    readonly property real configuredOpacity: {
        const value = overrides.elementOpacity !== undefined ? Number(overrides.elementOpacity) : 100;
        return isNaN(value) ? 1.0 : Math.max(0.2, Math.min(1.0, value / 100.0));
    }
    readonly property bool blurBackground: overrides.blurBackground === true
    readonly property string blurStyle: overrides.blurStyle === "liquid" ? "liquid" : "blur"
    readonly property real liquidGlassOpacity: 0.1
    readonly property bool liquidGlass: blurBackground && blurStyle === "liquid"
    readonly property real elementOpacity: liquidGlass ? liquidGlassOpacity : configuredOpacity
    readonly property bool glassActive: blurBackground && elementOpacity < 0.999

    readonly property var palette: (overrides && overrides.colors && overrides.matugen !== true) ? overrides.colors : ({})
    readonly property string dockLauncherColorMode: {
        const mode = overrides.dockLauncherColorMode;
        return mode === "accent" || mode === "custom" ? mode : "bar";
    }
    readonly property string dockLauncherCustomColor: {
        const value = overrides.dockLauncherCustomColor;
        return typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)
            ? value : Ui.Tokens.paper.toString();
    }
    readonly property color dockLauncherBase: dockLauncherColorMode === "accent"
        ? Ui.Tokens.sun
        : (dockLauncherColorMode === "custom" ? dockLauncherCustomColor : Ui.Tokens.paper)
    readonly property color dockLauncherText: Theme.inkOn(dockLauncherBase, Ui.Tokens.ink, 4.5)
    readonly property color dockLauncherSubtext0: Theme.inkOn(dockLauncherBase, Ui.Tokens.inkDim, 4.5)
    readonly property color dockLauncherSurface0: dockLauncherColorMode === "bar"
        ? Ui.Tokens.paperLift : mix(dockLauncherBase, dockLauncherText, 0.10)
    readonly property color dockLauncherSurface1: mix(dockLauncherBase, dockLauncherText, 0.18)
    readonly property color dockLauncherSurface2: mix(dockLauncherBase, dockLauncherText, 0.28)
    readonly property color dockLauncherAccent: Theme.inkOn(dockLauncherBase, Ui.Tokens.sun, 3.0)
    readonly property color dockLauncherOnAccent: Theme.inkOn(dockLauncherAccent, dockLauncherText, 4.5)

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       a.a + (b.a - a.a) * t);
    }

    function slot(name, fallback) {
        const value = root.palette[name];
        return value !== undefined && value !== null && String(value).length > 0 ? value : fallback;
    }

    property color base: "#000000"
    property color mantle: "#050505"
    property color crust: "#000000"
    // Liquid glass is clear over the wallpaper, so text on it is always white.
    readonly property color text: "#ffffff"
    readonly property color subtext0: "#cfcfcf"
    readonly property color subtext1: "#e0e0e0"
    property color surface0: "#111111"
    property color surface1: "#1a1a1a"
    property color surface2: "#252525"
    property color overlay0: "#5a5a5a"
    property color overlay1: "#7a7a7a"
    property color overlay2: "#9a9a9a"
    property color blue: "#ffffff"
    property color sapphire: "#e8e8e8"
    property color peach: "#d8d8d8"
    property color green: "#e0e0e0"
    property color red: "#ff453a"
    property color mauve: "#ffffff"
    property color pink: "#d0d0d0"
    property color yellow: "#c8c8c8"
    property color maroon: "#9a9a9a"
    property color teal: "#bdbdbd"

    readonly property color primary: root.mauve
    readonly property color surfaceVariant: root.surface0
    readonly property color primaryContainer: Theme.primaryContainer
    readonly property color secondaryContainer: Theme.secondaryContainer
    readonly property color onSurface: root.text
    readonly property color onSecondaryContainer: Theme.onSecondaryContainer
    readonly property color lavender: mix(root.blue, root.mauve, 0.45)
    readonly property color flamingo: mix(root.peach, root.pink, 0.5)

    readonly property var matugenColors: ({
        "primary": root.mauve.toString(),
        "primary_container": root.surface0.toString(),
        "on_primary_container": root.text.toString(),
        "secondary": root.peach.toString(),
        "tertiary": root.teal.toString()
    })

    function faded(color) {
        return Qt.alpha(color, root.elementOpacity);
    }

    function reloadColors() {
        root.updateColors();
    }

    function updateColors() {
        root.overrides = Config.getSetting("theme", {});
    }

    Connections {
        target: Config
        function onSettingsLoaded() { root.updateColors(); }
        function onRawSettingsChanged() { root.updateColors(); }
    }

    Component.onCompleted: updateColors()
}
