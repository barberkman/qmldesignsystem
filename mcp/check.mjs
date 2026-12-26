// Finds places in QML code that do not go through the design system, or name something it does not
// have. It knows nothing about types and scopes; qmllint does that.
import { componentNames, component, icons, tokens } from "./catalog.mjs";

// What to use instead of the plain types, with and without a "T." or another prefix.
const replacements = {
    Text: "DsText", Label: "DsText", Button: "DsButton", RoundButton: "DsButton", ToolButton: "DsButton",
    TextField: "DsTextField", TextInput: "DsTextField", TextArea: "DsTextArea", TextEdit: "DsTextArea",
    ComboBox: "DsComboBox", Switch: "DsSwitch", CheckBox: "DsCheckBox", RadioButton: "DsRadioButton",
    Slider: "DsSlider", ProgressBar: "DsProgressBar", BusyIndicator: "DsSpinner", TabBar: "DsSegmentedControl",
    Menu: "DsMenu", MenuItem: "DsMenuItem", MenuSeparator: "DsMenuSeparator", ToolTip: "DsToolTip",
    Dialog: "DsDialog", ScrollBar: "DsScrollBar", ItemDelegate: "DsListItem", Frame: "DsCard", GroupBox: "DsSection",
    NumberAnimation: "DsNumberAnimation",
};

// Blanks comments, so that positions stay the same.
function withoutComments(code) {
    return code.replace(/"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`|\/\/[^\n]*|\/\*[^]*?\*\//g,
        (match) => /^\/[/*]/.test(match) ? match.replace(/[^\n]/g, " ") : match);
}

// The objects in the code: { type, start, own }, where own is their text without that of the objects in them.
function objects(code) {
    const plain = code.replace(/"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`/g, (match) => match.replace(/[{}]/g, " "));
    const found = [];
    const stack = [];
    for (const { index, 0: brace } of plain.matchAll(/[{}]/g)) {
        if (brace === "{") {
            const type = plain.slice(Math.max(0, index - 120), index).match(/((?:[A-Za-z_]\w*\.)*[A-Z]\w*)(?:\s+on\s+[\w.]+)?\s*$/)?.[1];
            stack.push({ type, start: type ? plain.lastIndexOf(type, index) : index, open: index, inner: [] });
        } else {
            const object = stack.pop();
            if (!object)
                break;
            object.end = index;
            // A block of code belongs to the object around it.
            if (object.type)
                found.push(object);
            const parent = stack.at(-1);
            if (parent)
                parent.inner.push(...(object.type ? [object] : object.inner));
        }
    }
    for (const object of found) {
        let own = code.slice(object.open + 1, object.end);
        for (const inner of object.inner) {
            const from = inner.start - object.open - 1;
            const to = inner.end - object.open;
            own = own.slice(0, from) + own.slice(from, to).replace(/[^\n]/g, " ") + own.slice(to);
        }
        object.own = own;
    }
    return found.sort((a, b) => a.start - b.start);
}

// The strings a binding can give: a string alone, or the ends of "? :".
function* bindings(own, name) {
    for (const match of own.matchAll(new RegExp(`(?:^|[\\n;{])[ \\t]*${name}[ \\t]*:([^\\n;]*(?:\\n[ \\t]*[?:][^\\n;]*)*)`, "g"))) {
        const at = match.index + match[0].length - match[1].length;
        const alone = match[1].match(/^\s*"([^"]*)"\s*$/);
        if (alone) {
            yield { value: alone[1], at };
            continue;
        }
        for (const end of match[1].matchAll(/[?:]\s*"([^"]*)"(?=\s*(?::|$|\n))/g))
            yield { value: end[1], at: at + end.index };
    }
}

export function check(code) {
    const text = withoutComments(code.replaceAll("\r\n", "\n"));
    const problems = [];
    const lineAt = (index) => text.slice(0, index).split("\n").length;
    const report = (index, message) => problems.push({ line: lineAt(index), message });

    const names = new Set(componentNames());
    const tokenNames = Object.fromEntries(Object.entries(tokens()).map(([group, list]) => [group, new Set(list.map((token) => token.name))]));

    for (const match of text.matchAll(/^\s*import\s+QtQuick\.Controls\b.*$/gm))
        report(match.index + match[0].search(/\S/), "Imports QtQuick.Controls. Use the Ds components; for ApplicationWindow and attached types import QtQuick.Templates as T.");
    for (const match of text.matchAll(/\bTheme\.(\w+)\.(\w+)/g)) {
        const group = tokenNames[match[1]];
        if (group && !group.has(match[2]) && !["solid", "soft", "textOnSoft"].includes(match[2]))
            report(match.index, `There is no token Theme.${match[1]}.${match[2]}. See get_tokens.`);
        else if (!group && !["mode", "dark"].includes(match[1]))
            report(match.index, `There is no group of tokens Theme.${match[1]}. See get_tokens.`);
    }
    for (const match of text.matchAll(/"#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})"/g))
        report(match.index, `The colour ${match[0]} is fixed and ignores dark mode. Use one of Theme.color.`);
    for (const match of text.matchAll(/\bcolor\s*:\s*"(?!transparent")([a-z]+)"/g))
        report(match.index, `The colour "${match[1]}" is fixed and ignores dark mode. Use one of Theme.color.`);
    for (const match of text.matchAll(/\bfont\.(?:pixelSize|pointSize)\s*:\s*[\d.]+/g))
        report(match.index, "The font size is fixed. Use DsText with a variant, or one of Theme.font.");

    for (const { type, start, own } of objects(text)) {
        const name = type.split(".").at(-1);
        const replacement = replacements[name];
        if (replacement) {
            report(start, `${type}: use ${replacement}.`);
            continue;
        }
        if (!/^Ds[A-Z]/.test(name))
            continue;
        if (!names.has(name)) {
            report(start, `There is no ${name}. See list_components.`);
            continue;
        }
        const { properties } = component(name);
        for (const property of properties) {
            // Qt.Horizontal and the like are no strings.
            if (!property.values || property.type !== "string")
                continue;
            for (const { value } of bindings(own, property.name)) {
                if (!property.values.includes(value))
                    report(start, `${name}.${property.name} cannot be "${value}". It is one of: ${property.values.join(", ")}.`);
            }
        }
        for (const property of name === "DsIcon" ? ["name"] : ["iconName"]) {
            for (const { value } of bindings(own, property)) {
                if (value.length > 0 && !(value in icons())) {
                    report(start, `There is no icon "${value}". See search_icons.`);
                }
            }
        }
        const has = (property) => new RegExp(`(?:^|[\\n;{])\\s*${property.replace(".", "\\.")}\\s*:`).test(own);
        if (name === "DsButton" && has("iconName") && !has("text") && !has("Accessible.name"))
            report(start, "This DsButton has only an icon. Set Accessible.name to what it does.");
    }
    return problems.sort((a, b) => a.line - b.line);
}
