// What the design system has, read from its sources: components from src/Ds*.qml, tokens from
// src/Theme.qml, icons from icon-tags.json. The comments in the QML files are the documentation;
// see "Writing a component" in CLAUDE.md.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

export const root = join(dirname(fileURLToPath(import.meta.url)), "..");

// Git may have checked the files out with the line ends of Windows.
export const read = (...path) => readFileSync(join(root, ...path), "utf8").replaceAll("\r\n", "\n");

// What the components have from their base types and is used often. The rest is in Qt's documentation.
const inherited = {
    "T.AbstractButton": "text, enabled, hovered, down, onClicked",
    "T.Button": "text, enabled, hovered, down, checkable, checked, onClicked",
    "T.CheckBox": "text, checked, checkState, tristate, enabled, onToggled",
    "T.ComboBox": "model, textRole, valueRole, currentIndex, currentValue, currentText, indexOfValue(), enabled, onActivated(index)",
    "T.Dialog": "title, open(), close(), accept(), reject(), opened, closePolicy, onAccepted, onRejected, onOpened, onAboutToShow",
    "T.ItemDelegate": "text (the title), enabled, hovered, onClicked",
    "T.Menu": "open(), popup(), close(), opened, x, y",
    "T.MenuItem": "text, enabled, checkable, checked, onTriggered",
    "T.MenuSeparator": "visible",
    "T.Pane": "padding, availableWidth",
    "T.ProgressBar": "value, from, to, indeterminate",
    "T.RadioButton": "text, checked, enabled, onToggled",
    "T.ScrollBar": "policy",
    "T.Slider": "value, from, to, stepSize, orientation, pressed, onMoved",
    "T.Switch": "text, checked, enabled, onToggled",
    "T.TabBar": "currentIndex, count, enabled",
    "T.TextArea": "text, placeholderText, readOnly, enabled, onEditingFinished",
    "T.TextField": "text, placeholderText, readOnly, validator, acceptableInput, echoMode, enabled, onTextEdited, onEditingFinished, onAccepted",
    "T.ToolTip": "text, visible, delay",
    "DsIcon": "name, size, color",
    "NumberAnimation": "property, from, to, duration",
    "Text": "text, color, wrapMode, elide, horizontalAlignment, font.weight",
};

// Components that make no sense alone are in the example of another one.
const exampleOf = { DsMenuItem: "DsMenu", DsMenuSeparator: "DsMenu" };

// Lines of a file with the comment above each: { line, depth, comment }.
function annotatedLines(source) {
    const result = [];
    let depth = 0;
    let comment = [];
    for (const raw of source.split("\n")) {
        const line = raw.trim();
        if (line.startsWith("//")) {
            comment.push(line.replace(/^\/\/ ?/, ""));
            continue;
        }
        result.push({ line, depth, comment: comment.join("\n") });
        comment = [];
        const code = line.replace(/"(\\.|[^"\\])*"/g, "").replace(/\/\/.*/, "");
        depth += (code.match(/\{/g) ?? []).length - (code.match(/\}/g) ?? []).length;
    }
    return result;
}

const flow = (text) => text.replace(/\n(?!\n)/g, " ").replace(/ {2,}/g, " ").trim();

// "One of: ..." at the end of a comment lists the values a property can have.
function splitValues(comment) {
    const match = comment.match(/One of:\s*([^]*?)\.\s*$/);
    if (!match)
        return { description: flow(comment), values: undefined };
    return {
        description: flow(comment.slice(0, match.index)),
        values: match[1].split(",").map((value) => value.trim().replace(/^"|"$/g, "")),
    };
}

export function componentNames() {
    return readdirSync(join(root, "src")).filter((file) => /^Ds\w+\.qml$/.test(file)).map((file) => file.slice(0, -4)).sort();
}

export function component(name) {
    const lines = annotatedLines(read("src", `${name}.qml`));
    const rootLine = lines.find(({ line, depth }) => depth === 0 && /^[A-Z][\w.]*\s*\{$/.test(line));
    const base = rootLine.line.replace(/\s*\{$/, "");
    const header = rootLine.comment.split(/\n\s*\n/).map(flow);
    const category = header.find((part) => part.startsWith("Category: "))?.slice("Category: ".length);
    const [summary, ...guidance] = header.filter((part) => !part.startsWith("Category: "));

    const properties = [];
    const signals = [];
    const functions = [];
    const undocumented = [];
    for (const { line, depth, comment } of lines) {
        if (depth !== 1)
            continue;
        let match = line.match(/^(default )?(readonly )?(?:required )?property (?:(alias) |([\w<>.]+) )(\w+)(?:\s*:\s*(.*))?$/);
        if (match) {
            const [, isDefault, readonly, alias, type, propertyName, value] = match;
            if (comment.length > 0)
                properties.push({
                    name: propertyName, type: alias ? "list of items" : type, readonly: Boolean(readonly),
                    default: alias || readonly ? undefined : value, ...splitValues(comment),
                });
            else if (!isDefault && !readonly)
                undocumented.push(propertyName);
            continue;
        }
        match = line.match(/^(signal|function) (\w+)\(([^)]*)\)/);
        if (match && comment.length > 0)
            (match[1] === "signal" ? signals : functions).push({ name: match[2], parameters: match[3], description: flow(comment) });
    }

    const exampleFile = ["examples", `${(exampleOf[name] ?? name).slice(2)}Example.qml`];
    return {
        name, base, category, summary, guidance, properties, signals, functions, undocumented,
        inherited: inherited[base],
        example: existsSync(join(root, ...exampleFile)) ? read(...exampleFile).trim() : undefined,
    };
}

export const components = () => componentNames().map(component);

export function preview(name, mode) {
    const file = join(root, "previews", `${exampleOf[name] ?? name}-${mode}.png`);
    return existsSync(file) ? readFileSync(file) : undefined;
}

// Theme.<group>.<name>, as { group: [{ name, value, light, dark, description }] }.
export function tokens() {
    const source = read("src/Theme.qml");
    const groups = {};
    for (const [, type, group] of source.matchAll(/^ {4}readonly property (\w+) (\w+): \1 \{/gm))
        groups[type] = group;

    const result = {};
    let list;
    let description = "";
    for (const { line, depth, comment } of annotatedLines(source)) {
        const block = line.match(/^component (\w+): QtObject \{$/);
        if (block && depth === 1) {
            list = groups[block[1]] ? result[groups[block[1]]] = [] : undefined;
            continue;
        }
        const token = line.match(/^readonly property \w+ (\w+): (.*)$/);
        if (!list || depth !== 2 || !token)
            continue;
        // Tokens without a comment, such as fillHover, belong to the one above.
        description = comment.length > 0 ? flow(comment) : description;
        const colors = token[2].match(/^dark \? "(#\w+)" : "(#\w+)"$/);
        list.push({
            name: token[1], description,
            ...(colors ? { light: colors[2], dark: colors[1] } : { value: token[2].replace(/^TextStyle \{ (.*) \}$/, "$1") }),
        });
    }
    return result;
}

let iconTags;
export const icons = () => iconTags ??= JSON.parse(read("mcp/icon-tags.json"));

// Icons for a few words, the best match first: names count more than search words.
export function searchIcons(query, limit) {
    const words = query.toLowerCase().split(/[\s,-]+/).filter(Boolean);
    const scored = [];
    for (const [name, tags] of Object.entries(icons())) {
        const parts = name.split("-");
        const tagWords = tags.split(" ");
        let score = 0;
        for (const word of words) {
            if (name === word) score += 12;
            else if (parts.includes(word)) score += 6;
            else if (tagWords.includes(word)) score += 3;
            else if (name.includes(word)) score += 2;
            else if (tags.includes(word)) score += 1;
        }
        if (score > 0)
            scored.push({ name, score: score - parts.length * 0.1 });
    }
    return scored.sort((a, b) => b.score - a.score || a.name.localeCompare(b.name)).slice(0, limit).map(({ name }) => name);
}
