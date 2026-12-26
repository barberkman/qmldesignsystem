pragma Singleton
import QtQuick

// The design tokens. Every colour, size, distance and duration in an app comes from here, so light
// and dark mode and later changes to the look need no work in the app.
QtObject {
    id: theme

    // Which colours to use. One of: "system", "light", "dark".
    property string mode: "system"

    // Whether the dark colours are in use.
    readonly property bool dark: mode === "dark"
                                 || (mode !== "light" && Application.styleHints.colorScheme === Qt.Dark)

    readonly property Colors color: Colors { dark: theme.dark }
    readonly property Spaces space: Spaces {}
    readonly property Radii radius: Radii {}
    readonly property Sizes size: Sizes {}
    readonly property Motions motion: Motions {}
    readonly property Fonts font: Fonts {}

    // The font of a DsText variant.
    function textStyle(variant: string): TextStyle {
        switch (variant) {
        case "display": return font.display
        case "title": return font.title
        case "heading": return font.heading
        case "strong": return font.strong
        case "small": return font.small
        case "caption": return font.caption
        default: return font.body
        }
    }

    component Colors: QtObject {
        id: colors

        required property bool dark

        // The window behind everything.
        readonly property color canvas: dark ? "#101216" : "#f4f5f8"
        // Cards, sidebars and bars on the canvas.
        readonly property color surface: dark ? "#181b20" : "#ffffff"
        // What floats above the rest: dialogs, menus, toasts.
        readonly property color raised: dark ? "#21252c" : "#ffffff"
        // Sunken areas: text fields and tracks.
        readonly property color sunken: dark ? "#0b0d10" : "#eceef3"
        // Dims the window behind a dialog.
        readonly property color scrim: dark ? "#a6000000" : "#59141821"

        // Text and icons.
        readonly property color text: dark ? "#eceef3" : "#171a21"
        // Descriptions and other text that comes second.
        readonly property color textMuted: dark ? "#a3aaba" : "#596072"
        // Placeholders. Too faint for anything that has to be read.
        readonly property color textFaint: dark ? "#717888" : "#8b92a3"
        // Text and icons on accent.
        readonly property color textOnAccent: dark ? "#0c1534" : "#ffffff"
        // Text and icons on danger.
        readonly property color textOnDanger: dark ? "#2c0707" : "#ffffff"

        // Edges of cards, and lines between rows.
        readonly property color border: dark ? "#2b3039" : "#dde0e8"
        // Edges of controls, which have to be seen to be used.
        readonly property color borderStrong: dark ? "#6d7486" : "#868d9f"

        // Neutral controls, and shapes without a meaning of their own.
        readonly property color fill: dark ? "#2a2f38" : "#e8ebf1"
        readonly property color fillHover: dark ? "#343a45" : "#dde1ea"
        readonly property color fillPressed: dark ? "#3f4653" : "#d0d5e1"

        // The one colour for what matters most: the primary action, the selection, the focus.
        readonly property color accent: dark ? "#86a2ff" : "#2f55d4"
        readonly property color accentHover: dark ? "#9bb3ff" : "#284aba"
        readonly property color accentPressed: dark ? "#7390f2" : "#203d9c"
        // A tint of the accent, for the background of something selected.
        readonly property color accentSoft: dark ? "#1e2a50" : "#e5ebfd"
        readonly property color accentSoftHover: dark ? "#273665" : "#d7e0fb"
        readonly property color accentSoftPressed: dark ? "#30427a" : "#c8d4f9"
        // Accent-coloured text and icons, on accentSoft or any background.
        readonly property color accentText: dark ? "#a9bdff" : "#2747b8"

        // It worked, it is connected.
        readonly property color success: dark ? "#41bd87" : "#1f8a59"
        readonly property color successSoft: dark ? "#143023" : "#dff3e9"
        readonly property color successText: dark ? "#72daab" : "#14653f"

        // It needs attention, but nothing is broken.
        readonly property color warning: dark ? "#e3a23c" : "#b86e07"
        readonly property color warningSoft: dark ? "#35280f" : "#fcf0d8"
        readonly property color warningText: dark ? "#f0c479" : "#805000"

        // It failed, or it cannot be undone.
        readonly property color danger: dark ? "#f2766f" : "#cc3636"
        readonly property color dangerHover: dark ? "#f58d87" : "#b72e2e"
        readonly property color dangerPressed: dark ? "#e5635c" : "#9f2626"
        readonly property color dangerSoft: dark ? "#3d1b1c" : "#fce7e6"
        readonly property color dangerText: dark ? "#ffa39d" : "#ab2828"

        // The colours of a tone, by name: solid(tone), soft(tone) and textOnSoft(tone).
        function solid(tone: string): color {
            switch (tone) {
            case "accent": return accent
            case "success": return success
            case "warning": return warning
            case "danger": return danger
            default: return textMuted
            }
        }
        function soft(tone: string): color {
            switch (tone) {
            case "accent": return accentSoft
            case "success": return successSoft
            case "warning": return warningSoft
            case "danger": return dangerSoft
            default: return fill
            }
        }
        function textOnSoft(tone: string): color {
            switch (tone) {
            case "accent": return accentText
            case "success": return successText
            case "warning": return warningText
            case "danger": return dangerText
            default: return text
            }
        }
    }

    component Spaces: QtObject {
        // Between a title and its subtitle.
        readonly property int xxs: 2
        // Between parts of one control.
        readonly property int xs: 4
        // Between controls in a row.
        readonly property int sm: 8
        // Between a control and its label.
        readonly property int md: 12
        // Between form fields, and inside cards.
        readonly property int lg: 16
        // Inside dialogs, and above a page.
        readonly property int xl: 24
        // Between sections, and beside a page.
        readonly property int xxl: 32
        // Below the end of a page.
        readonly property int xxxl: 48
    }

    component Radii: QtObject {
        // Check boxes, and shapes smaller than a control.
        readonly property int sm: 4
        // Controls.
        readonly property int md: 7
        // Cards, dialogs and menus.
        readonly property int lg: 12
        // Ends that are half circles.
        readonly property int full: 999
    }

    component Sizes: QtObject {
        // Height of a control of size "sm".
        readonly property int controlSm: 28
        // Height of a control of size "md".
        readonly property int controlMd: 36
        // An icon beside text.
        readonly property int iconSm: 16
        // An icon on its own.
        readonly property int iconMd: 20
        // Width of borders and dividers.
        readonly property int hairline: 1
        // Width of the ring around what has the keyboard focus.
        readonly property int focusRing: 2
    }

    component Motions: QtObject {
        // Milliseconds for a colour or a small part to change.
        readonly property int fast: 110
        // Milliseconds for something to move or appear.
        readonly property int normal: 190
    }

    component TextStyle: QtObject {
        required property int pixelSize
        property int weight: Font.Normal
        property real letterSpacing: 0
    }

    component Fonts: QtObject {
        // The font of the system.
        readonly property string family: Application.font.family

        // The name of a page. Once per page.
        readonly property TextStyle display: TextStyle { pixelSize: 28; weight: Font.DemiBold; letterSpacing: -0.4 }
        // The name of a dialog or of the app.
        readonly property TextStyle title: TextStyle { pixelSize: 19; weight: Font.DemiBold; letterSpacing: -0.2 }
        // The name of a section.
        readonly property TextStyle heading: TextStyle { pixelSize: 16; weight: Font.DemiBold; letterSpacing: -0.1 }
        // Everything without a reason to look different.
        readonly property TextStyle body: TextStyle { pixelSize: 14 }
        // What has to stand out from body text next to it.
        readonly property TextStyle strong: TextStyle { pixelSize: 14; weight: Font.DemiBold }
        // Descriptions, and text in small controls.
        readonly property TextStyle small: TextStyle { pixelSize: 13 }
        // Helper texts and badges. The smallest size there is.
        readonly property TextStyle caption: TextStyle { pixelSize: 12 }
    }
}
