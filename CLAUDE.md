# QML design system

The QML module `QmlDesignSystem` in `src/`, its examples, a gallery and an MCP server. README.md says how to build and use it.

## Checks

```
cmake --build build && ctest --test-dir build --output-on-failure   # components, contrast, examples
cmake --build build --target all_qmllint                            # no warnings
node --test mcp/server.test.mjs                                      # the MCP server, and that everything is documented
```

## Writing a component

- Base it on a type of `QtQuick.Templates` where there is one, for keyboard, focus and accessibility. Do not import `QtQuick.Controls`.
- Colours, sizes and durations come from `Theme`. A new colour needs a light and a dark value, a comment, and a row in the contrast test in `tests/tst_theme.qml`.
- Values the app binds, such as `currentIndex` and `checked`, have to keep their binding after a click. The C++ properties of the templates do; a QML property that the component assigns does not.
- Everything that takes the keyboard focus shows a `FocusRing`.

The MCP server takes the documentation from the comments, so they have a form:

- The comment above the root object: a paragraph with one sentence on what it is, then guidance on when and how to use it, then `Category: ...`.
- A comment above every property, signal and function for apps. One without a comment is internal. A string property with fixed values ends its comment with `One of: "a", "b".`

A new component also needs a line in `src/CMakeLists.txt`, an example `examples/<Name>Example.qml`, and its pictures: `gallery --render previews`.

Icons are not edited by hand; `tools/update-icons.mjs` takes over a new Lucide version.
