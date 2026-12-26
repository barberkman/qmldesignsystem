#!/usr/bin/env node
// The design system as an MCP server for Claude Code, over stdin and stdout.
// It needs Node 18 or later and nothing else.  Setup: README.md
import { readdirSync, readFileSync, statSync } from "node:fs";
import { extname, join, relative, resolve } from "node:path";
import { createInterface } from "node:readline";
import { check } from "./check.mjs";
import { component, componentNames, components, preview, root, searchIcons, tokens } from "./catalog.mjs";

const version = readFileSync(join(root, "CMakeLists.txt"), "utf8").match(/VERSION (\d+\.\d+\.\d+)/)[1];

const instructions = `QmlDesignSystem is a design system for Qt Quick: a theme with light and dark mode, and components whose names start with Ds. \
When you write or change QML in a project that imports QmlDesignSystem, build it from these components and tokens. \
Call list_components to see what there is, get_component before you use a component for the first time, search_icons for icon names, \
and check_qml on the files when you are done. \
What is missing is better added to the design system, in ${root}, than built once in an app; its CLAUDE.md says how.`;

const text = (value) => ({ type: "text", text: value });

function componentText(item) {
    const lines = [`# ${item.name}`, "", item.summary, ...item.guidance.flatMap((part) => ["", part])];
    if (item.properties.length > 0) {
        lines.push("", "## Properties");
        for (const { name, type, readonly, default: value, description, values } of item.properties) {
            const facts = [type, readonly && "read only", value !== undefined && `default ${value}`].filter(Boolean).join(", ");
            lines.push(`- \`${name}\` (${facts}): ${[description, values && `One of: ${values.join(", ")}.`].filter(Boolean).join(" ")}`);
        }
    }
    if (item.signals.length > 0)
        lines.push("", "## Signals", ...item.signals.map(({ name, parameters, description }) => `- \`${name}(${parameters})\`: ${description}`));
    if (item.functions.length > 0)
        lines.push("", "## Functions", ...item.functions.map(({ name, parameters, description }) => `- \`${name}(${parameters})\`: ${description}`));
    if (item.inherited)
        lines.push("", `Also has everything of ${item.base.replace(/^T\./, "")}, such as ${item.inherited}.`);
    if (item.example)
        lines.push("", "## Example", "```qml", item.example, "```");
    return lines.join("\n");
}

// The .qml files in a folder and its subfolders, without build output.
function qmlFiles(path) {
    if (statSync(path).isFile())
        return [path];
    return readdirSync(path, { withFileTypes: true }).flatMap((entry) => {
        const file = join(path, entry.name);
        if (entry.isDirectory())
            return /^(build.*|node_modules|\..*)$/.test(entry.name) ? [] : qmlFiles(file);
        return extname(entry.name) === ".qml" ? [file] : [];
    });
}

const tools = [
    {
        name: "list_components",
        description: "Lists every component of the QML design system by category, with one line on what each is for. Start here before writing QML.",
        inputSchema: { type: "object", properties: {} },
        run() {
            const groups = new Map();
            for (const item of components())
                groups.set(item.category, [...(groups.get(item.category) ?? []), item]);
            const lines = ["import QmlDesignSystem", ""];
            for (const [category, items] of [...groups].sort(([a], [b]) => a.localeCompare(b)))
                lines.push(`## ${category}`, ...items.map(({ name, summary }) => `- ${name}: ${summary}`), "");
            lines.push("Colours, spaces, radii, sizes, fonts and durations come from the singleton Theme; see get_tokens.");
            return [text(lines.join("\n"))];
        },
    },
    {
        name: "get_component",
        description: "Returns how to use components of the QML design system: guidance, properties with their allowed values, signals, functions and a complete example. Set preview to also see a picture of the example.",
        inputSchema: {
            type: "object",
            properties: {
                names: { type: "array", items: { type: "string" }, minItems: 1, description: 'Component names, such as ["DsButton", "DsDialog"].' },
                preview: { type: "string", enum: ["light", "dark"], description: "Adds a picture of each example in this mode. Leave it out when the look does not matter." },
            },
            required: ["names"],
        },
        run({ names, preview: mode }) {
            const known = componentNames();
            return names.flatMap((given) => {
                const name = known.find((candidate) => [candidate, candidate.slice(2)].some((form) => form.toLowerCase() === given.toLowerCase()));
                if (!name)
                    throw new Error(`There is no component ${given}. There are: ${known.join(", ")}.`);
                const picture = mode && preview(name, mode);
                return [text(componentText(component(name))),
                    ...(picture ? [{ type: "image", data: picture.toString("base64"), mimeType: "image/png" }] : [])];
            });
        },
    },
    {
        name: "get_tokens",
        description: "Lists the design tokens of the QML design system: colours in light and dark mode, spaces, radii, sizes, fonts and durations, each with what it is for. In QML they are Theme.<group>.<name>.",
        inputSchema: {
            type: "object",
            properties: { group: { type: "string", enum: Object.keys(tokens()), description: "Only this group. All of them when left out." } },
        },
        run({ group }) {
            const all = tokens();
            const lines = [];
            for (const [name, list] of Object.entries(all).filter(([name]) => !group || name === group)) {
                lines.push(`## Theme.${name}`);
                let last = "";
                for (const token of list) {
                    const value = token.light ? `light ${token.light}, dark ${token.dark}` : token.value;
                    lines.push(`- ${token.name} (${value})${token.description !== last ? `: ${token.description}` : ""}`);
                    last = token.description;
                }
                if (name === "color")
                    lines.push("- solid(tone), soft(tone), textOnSoft(tone): the colours of a tone given as a string: neutral, accent, success, warning or danger.");
                lines.push("");
            }
            lines.push('Theme.mode is "system", "light" or "dark"; Theme.dark says which colours are in use.');
            return [text(lines.join("\n"))];
        },
    },
    {
        name: "search_icons",
        description: "Finds icon names for the iconName of a component or the name of a DsIcon, from the Lucide set. Search for what the icon shows or means, such as \"folder\" or \"delete\".",
        inputSchema: {
            type: "object",
            properties: {
                query: { type: "string", description: "One or a few words in English." },
                limit: { type: "integer", minimum: 1, maximum: 100, description: "How many names at most. 20 when left out." },
            },
            required: ["query"],
        },
        run({ query, limit = 20 }) {
            const names = searchIcons(query, limit);
            return [text(names.length > 0 ? names.join("\n") : `No icon matches "${query}". Try another word for it.`)];
        },
    },
    {
        name: "check_qml",
        description: "Checks QML files against the design system: unknown components, tokens, icons and property values, fixed colours and font sizes, plain Qt controls, and icon buttons without a name. Run it on what you wrote. It does not replace qmllint.",
        inputSchema: {
            type: "object",
            properties: { path: { type: "string", description: "A .qml file, or a folder to check with its subfolders. Absolute, or relative to the project." } },
            required: ["path"],
        },
        run({ path }) {
            const base = process.env.CLAUDE_PROJECT_DIR ?? process.cwd();
            const files = qmlFiles(resolve(base, path));
            if (files.length === 0)
                throw new Error(`There are no .qml files in ${path}.`);
            const lines = files.flatMap((file) => check(readFileSync(file, "utf8")).map(({ line, message }) => `${relative(base, file)}:${line}: ${message}`));
            const checked = files.length === 1 ? "1 file" : `${files.length} files`;
            return [text(lines.length > 0 ? `${lines.join("\n")}\n\n${lines.length} found in ${checked}.` : `Nothing found in ${checked}.`)];
        },
    },
    {
        name: "get_setup",
        description: "Explains how to add the QML design system to a Qt 6 project: CMake, the C++ line it needs, and the window an app starts from.",
        inputSchema: { type: "object", properties: {} },
        run: () => [text(readFileSync(join(root, "README.md"), "utf8").match(/## Use it in an app\n([^]*?)(?=\n## )/)[1].trim())],
    },
];

const protocolVersions = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"];

function handle({ method, params }) {
    switch (method) {
    case "initialize":
        return {
            protocolVersion: protocolVersions.includes(params?.protocolVersion) ? params.protocolVersion : protocolVersions[0],
            capabilities: { tools: {} },
            serverInfo: { name: "qmldesignsystem", version },
            instructions,
        };
    case "ping":
        return {};
    case "tools/list":
        return { tools: tools.map(({ run, ...tool }) => ({ ...tool, annotations: { readOnlyHint: true, openWorldHint: false } })) };
    case "tools/call": {
        const tool = tools.find(({ name }) => name === params?.name);
        if (!tool)
            throw Object.assign(new Error(`Unknown tool: ${params?.name}`), { code: -32602 });
        // What goes wrong in a tool is an answer Claude can read, not an error of the protocol.
        try {
            const missing = (tool.inputSchema.required ?? []).filter((name) => params.arguments?.[name] === undefined);
            if (missing.length > 0)
                throw new Error(`Missing: ${missing.join(", ")}.`);
            return { content: tool.run(params.arguments ?? {}) };
        } catch (error) {
            return { content: [text(error.message)], isError: true };
        }
    }
    default:
        throw Object.assign(new Error(`Method not found: ${method}`), { code: -32601 });
    }
}

const send = (message) => process.stdout.write(`${JSON.stringify({ jsonrpc: "2.0", ...message })}\n`);

createInterface({ input: process.stdin }).on("line", (line) => {
    if (line.trim().length === 0)
        return;
    let message;
    try {
        message = JSON.parse(line);
    } catch {
        send({ id: null, error: { code: -32700, message: "Parse error" } });
        return;
    }
    if (message.id === undefined || message.method === undefined)
        return; // a notification, or an answer to nothing we asked
    try {
        send({ id: message.id, result: handle(message) });
    } catch (error) {
        send({ id: message.id, error: { code: error.code ?? -32603, message: error.message } });
    }
});
