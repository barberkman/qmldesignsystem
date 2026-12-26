import QtQuick
import QtTest
import QmlDesignSystem

TestCase {
    name: "Theme"

    function cleanup() {
        Theme.mode = "system"
    }

    function luminance(c) {
        const linear = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
    }

    function contrast(a, b) {
        const [low, high] = [luminance(a), luminance(b)].sort((x, y) => x - y)
        return (high + 0.05) / (low + 0.05)
    }

    // WCAG 2.2 AA: 4.5 for text, 3 for the edges and shapes of controls.
    function test_contrast_data() {
        const pairs = [
            ["text", ["canvas", "surface", "raised", "sunken", "fill", "fillHover", "fillPressed"], 4.5],
            ["textMuted", ["canvas", "surface", "raised", "sunken", "fill"], 4.5],
            ["textOnAccent", ["accent", "accentHover", "accentPressed"], 4.5],
            ["textOnDanger", ["danger", "dangerHover", "dangerPressed"], 4.5],
            ["accentText", ["canvas", "surface", "raised", "accentSoft", "accentSoftHover", "accentSoftPressed"], 4.5],
            ["successText", ["canvas", "surface", "raised", "successSoft"], 4.5],
            ["warningText", ["canvas", "surface", "raised", "warningSoft"], 4.5],
            ["dangerText", ["canvas", "surface", "raised", "dangerSoft"], 4.5],
            ["textFaint", ["surface"], 3],
            ["borderStrong", ["canvas", "surface", "raised"], 3],
            ["accent", ["canvas", "surface", "raised"], 3],
            ["success", ["raised"], 3],
            ["warning", ["raised"], 3],
            ["danger", ["surface", "raised"], 3]
        ]
        const rows = []
        for (const mode of ["light", "dark"]) {
            for (const [front, backs, least] of pairs) {
                for (const back of backs)
                    rows.push({ tag: mode + ": " + front + " on " + back, mode, front, back, least })
            }
        }
        return rows
    }

    function test_contrast(data) {
        Theme.mode = data.mode
        const ratio = contrast(Theme.color[data.front], Theme.color[data.back])
        verify(ratio >= data.least, "contrast is " + ratio.toFixed(2))
    }

    function test_mode() {
        Theme.mode = "dark"
        verify(Theme.dark)
        const dark = String(Theme.color.canvas)
        Theme.mode = "light"
        verify(!Theme.dark)
        verify(String(Theme.color.canvas) !== dark)
    }

    function test_unknownIconWarns() {
        ignoreWarning('QmlDesignSystem: there is no icon "no-such-icon"')
        compare(Icons.glyph("no-such-icon"), "")
        compare(Icons.glyph("folder").length, 1)
    }
}
