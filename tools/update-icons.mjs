// Takes over the icons of a lucide-static package:  node tools/update-icons.mjs <unpacked package>
// Writes the font, its licence, src/Icons.qml and the search words in mcp/icon-tags.json.
import { copyFileSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const lucide = process.argv[2];
if (!lucide) {
    console.error("Usage: node tools/update-icons.mjs <unpacked lucide-static package>");
    process.exit(1);
}
const read = (path) => JSON.parse(readFileSync(join(lucide, path), "utf8"));

const { version } = read("package.json");
const icons = read("font/info.json");
const tags = read("tags.json");
const names = Object.keys(icons).sort();

copyFileSync(join(lucide, "font/lucide.ttf"), join(root, "src/icons/lucide.ttf"));
copyFileSync(join(lucide, "LICENSE"), join(root, "src/icons/LICENSE"));

const codes = names.map((name) => `        "${name}": 0x${icons[name].encodedCode.replace("\\", "")}`);
writeFileSync(join(root, "src/Icons.qml"), `pragma Singleton
import QtQuick

// The icon font, Lucide ${version}. Written by tools/update-icons.mjs; use DsIcon to show an icon.
QtObject {
    id: icons

    readonly property string family: loader.name
    readonly property FontLoader loader: FontLoader {
        source: "icons/lucide.ttf"
    }

    // The character of an icon, or nothing when there is no icon of that name.
    function glyph(name: string): string {
        if (name.length === 0)
            return ""
        const code = codes[name]
        if (code === undefined) {
            console.warn("QmlDesignSystem: there is no icon \\"" + name + "\\"")
            return ""
        }
        return String.fromCharCode(code)
    }

    readonly property var codes: ({
${codes.join(",\n")}
    })
}
`);

const lines = names.map((name) => `  ${JSON.stringify(name)}: ${JSON.stringify((tags[name] ?? []).join(" "))}`);
writeFileSync(join(root, "mcp/icon-tags.json"), `{\n${lines.join(",\n")}\n}\n`);
console.log(`${names.length} icons from Lucide ${version}`);
