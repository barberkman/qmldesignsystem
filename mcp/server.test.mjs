// node --test mcp/server.test.mjs
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createInterface } from "node:readline";
import { after, before, test } from "node:test";
import { componentNames, components, preview, root, searchIcons, tokens } from "./catalog.mjs";
import { check } from "./check.mjs";

test("every component is documented, has an example and pictures, and is in the build", () => {
    const cmake = readFileSync(join(root, "src/CMakeLists.txt"), "utf8");
    for (const item of components()) {
        assert.ok(item.summary, `${item.name} has no summary`);
        assert.ok(item.category, `${item.name} has no category`);
        assert.deepEqual(item.undocumented, [], `${item.name} has properties without a comment`);
        assert.ok(item.example?.includes(item.name), `${item.name} has no example`);
        assert.ok(cmake.includes(`${item.name}.qml`), `${item.name} is not in src/CMakeLists.txt`);
        for (const mode of ["light", "dark"])
            assert.ok(preview(item.name, mode), `${item.name} has no ${mode} picture`);
    }
});

test("properties are read with their type, default and values", () => {
    const button = components().find(({ name }) => name === "DsButton");
    const variant = button.properties.find(({ name }) => name === "variant");
    assert.equal(variant.type, "string");
    assert.equal(variant.default, '"primary"');
    assert.deepEqual(variant.values, ["primary", "secondary", "neutral", "ghost", "danger"]);
});

test("every token has a value and a description", () => {
    const all = tokens();
    assert.deepEqual(Object.keys(all).sort(), ["color", "font", "motion", "radius", "size", "space"]);
    for (const [group, list] of Object.entries(all)) {
        assert.ok(list.length > 0, group);
        for (const token of list) {
            assert.ok(token.value ?? (token.light && token.dark), `${group}.${token.name} has no value`);
            assert.ok(token.description, `${group}.${token.name} has no description`);
        }
    }
});

test("icons are found by name and by meaning", () => {
    assert.equal(searchIcons("folder", 5)[0], "folder");
    assert.ok(searchIcons("remove bin", 10).some((name) => name.startsWith("trash")));
    assert.deepEqual(searchIcons("zzzz", 5), []);
});

test("the examples pass the check", () => {
    for (const { name, example } of components())
        assert.deepEqual(check(example), [], name);
});

const messages = (code) => check(code).map(({ line, message }) => `${line}: ${message}`);

test("the check finds what bypasses the design system", () => {
    const found = messages(`import QtQuick
import QtQuick.Controls

Item {
    Text { text: "Hi"; font.pixelSize: 13 }
    Rectangle { color: "#ff0000" }
    Rectangle { color: "red" }
    Button { text: "Go" }
}`);
    assert.equal(found.length, 6);
    for (const [index, part] of ["2: Imports QtQuick.Controls", "5: ", "5: ", "6: The colour \"#ff0000\"", "7: The colour \"red\"", "8: Button: use DsButton"].entries())
        assert.ok(found[index].startsWith(part), found[index]);
});

test("the check finds names and values that do not exist", () => {
    const found = messages(`Item {
    DsButon {}
    DsButton { variant: "tertiary"; text: "A" }
    DsBadge {
        tone: ok ? "success"
                 : "error"
    }
    DsNavItem { iconName: "no-such-icon"; text: "B" }
    DsText { color: Theme.color.txt }
    DsButton { iconName: "x" }
}`);
    assert.equal(found.length, 6);
    assert.match(found[0], /^2: There is no DsButon/);
    assert.match(found[1], /^3: DsButton.variant cannot be "tertiary"/);
    assert.match(found[2], /^4: DsBadge.tone cannot be "error"/);
    assert.match(found[3], /^8: There is no icon "no-such-icon"/);
    assert.match(found[4], /^9: There is no token Theme.color.txt/);
    assert.match(found[5], /^10: This DsButton has only an icon/);
});

test("the check leaves correct code alone", () => {
    assert.deepEqual(messages(`import QtQuick
import QtQuick.Templates as T
import QmlDesignSystem

T.ApplicationWindow {
    // Button { color: "#fff" }
    color: Theme.color.canvas

    DsButton {
        id: more
        iconName: "ellipsis"
        Accessible.name: qsTr("More")
        variant: state === "error" ? "danger" : "ghost"
        onClicked: { if (true) menu.open() }

        DsMenu {
            id: menu
            DsMenuItem { text: "Text { }"; iconName: "pencil" }
        }
    }
    DsText { text: "x"; wrapMode: Text.WordWrap; color: Theme.color.textOnSoft("danger") }
    ListView { T.ScrollBar.vertical: DsScrollBar {} }
    Rectangle { color: "transparent" }
}`), []);
});

let server;
let answers;
let folder;
let nextId = 1;

async function request(method, params) {
    const id = nextId++;
    server.stdin.write(`${JSON.stringify({ jsonrpc: "2.0", id, method, params })}\n`);
    const answer = JSON.parse((await answers.next()).value);
    assert.equal(answer.id, id);
    return answer;
}

before(() => {
    folder = mkdtempSync(join(tmpdir(), "qmldesignsystem-"));
    server = spawn(process.execPath, [join(root, "mcp/server.mjs")], { cwd: folder, env: { ...process.env, CLAUDE_PROJECT_DIR: folder } });
    answers = createInterface({ input: server.stdout })[Symbol.asyncIterator]();
});

after(async () => {
    server.kill();
    await once(server, "exit"); // Windows does not remove the folder a process runs in
    rmSync(folder, { recursive: true });
});

test("the server answers the protocol", async () => {
    const hello = await request("initialize", { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "test", version: "1" } });
    assert.equal(hello.result.protocolVersion, "2025-06-18");
    assert.equal(hello.result.serverInfo.name, "qmldesignsystem");
    server.stdin.write(`${JSON.stringify({ jsonrpc: "2.0", method: "notifications/initialized" })}\n`);
    assert.deepEqual((await request("ping")).result, {});
    assert.equal((await request("no/such/method")).error.code, -32601);
    assert.equal((await request("tools/list")).result.tools.length, 6);
});

test("the tools answer", async () => {
    const call = async (name, args) => (await request("tools/call", { name, arguments: args })).result;

    const list = (await call("list_components")).content[0].text;
    for (const name of componentNames())
        assert.ok(list.includes(`- ${name}: `), name);

    const button = await call("get_component", { names: ["Button"], preview: "dark" });
    assert.match(button.content[0].text, /^# DsButton/);
    assert.equal(button.content[1].mimeType, "image/png");
    const unknown = await call("get_component", { names: ["DsNope"] });
    assert.ok(unknown.isError);
    assert.match(unknown.content[0].text, /There is no component DsNope/);
    assert.ok((await call("get_component", {})).isError);

    assert.match((await call("get_tokens", { group: "color" })).content[0].text, /accent \(light #\w+, dark #\w+\)/);
    assert.match((await call("search_icons", { query: "folder" })).content[0].text, /^folder\n/);
    assert.match((await call("get_setup")).content[0].text, /Q_IMPORT_QML_PLUGIN/);

    writeFileSync(join(folder, "Main.qml"), 'Item {\n    Rectangle { color: "red" }\n}\n');
    assert.match((await call("check_qml", { path: "." })).content[0].text, /^Main\.qml:2: The colour "red"/);
    assert.ok((await call("check_qml", { path: "missing" })).isError);
});
