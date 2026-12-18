# Praetor, the Ideka IDE

Praetor is the native Ideka IDE. It is written in Ideka (`src/ide/praetor.idk`) on top of `idkgui`, and it uses the language server library (`src/lsp`) in process, so there is no server to start.

Build and run, from the repository root:

```
./idkc src/ide/praetor.idk
build/praetor/praetor [file ...]
```

Files given on the command line are opened. With none, the IDE restores the files, panes and layout of the last session.

> Screenshot placeholders are written as `[SCREENSHOT: ...]`.

---

## Contents

1. [Window layout](#window-layout)
2. [Menus and keys](#menus-and-keys)
3. [The editor](#the-editor)
4. [Find, Replace and Go to Line](#find-replace-and-go-to-line)
5. [Language server features](#language-server-features)
6. [Snippets](#snippets)
7. [Split panes](#split-panes)
8. [Workspaces](#workspaces)
9. [Building and running](#building-and-running)
10. [The bottom pane](#the-bottom-pane)
11. [Graphs](#graphs)
    - [Entering and leaving](#entering-and-leaving-a-graph)
    - [Moving around](#moving-around-a-graph)
    - [The execution graph](#the-execution-graph)
    - [The effect graph](#the-effect-graph)
    - [Searching a graph](#searching-a-graph)
    - [Isolating lines with Ctrl+Alt+H](#isolating-lines-with-ctrlalth)
12. [Type geometry viewer](#type-geometry-viewer)
13. [Help](#help)
14. [Preferences and colors](#preferences-and-colors)
15. [Sessions and autosave](#sessions-and-autosave)
16. [Full key reference](#full-key-reference)
17. [Limits](#limits)

---

## Window layout

From top to bottom:

- **Menu bar.** File, Edit, Build, Graphs, Help. The workspace controls are at its right end.
- **Left panel.** Reserved for the project browser. Hidden by default, opened with the arrow on the left edge.
- **Tab bar and editor panes.** One to six panes, each with its own tabs.
- **Bottom pane.** Console Log, Compiler Output and REPL tabs. Opened and closed with the arrow at the bottom edge.
- **Status bar.** Caret position, the file path, and the problem count from the language server.

[SCREENSHOT: whole window with the editor, the bottom pane open and the menu bar]

The font is an unsmoothed bitmap font by default. Dialogs (Help, Preferences, the type geometry viewer) are overlays inside the IDE, not separate windows.

---

## Menus and keys

Alt plus the first letter opens a menu (Alt+F, Alt+E, Alt+B, Alt+G, Alt+H). With a menu open, the underlined letter of an item picks it, so Alt+F then S saves.

### File

| Item | Key |
|---|---|
| New | Ctrl+N |
| Open... | Ctrl+O |
| Open Recent | submenu |
| Save | Ctrl+S |
| Save As... | Ctrl+Shift+S |
| Close Tab | Ctrl+W |
| Exit | Ctrl+Q |

Open Recent lists recently opened files. Paths that no longer exist are dropped. Recent files are updated whenever a file is opened, saved as, or saved for the first time.

### Edit

| Item | Key |
|---|---|
| Undo | Ctrl+Z |
| Redo | Ctrl+Y |
| Cut | Ctrl+X |
| Copy | Ctrl+C |
| Paste | Ctrl+V |
| Select All | Ctrl+A |
| Find... | Ctrl+F |
| Find & Replace... | Ctrl+R |
| Go to Line... | Ctrl+G |
| Preferences | |

### Build

| Item | Key |
|---|---|
| Build | F5 |
| Run | F6 |
| Build and Run | F7 |
| Stop | Shift+F5 |
| Open REPL | |
| Options | submenu: `--borrowcheck`, `--borrowcheck-warn`, `--effects`, `--effects-warn` |

### Graphs

| Item | Key |
|---|---|
| Execution Graph | Ctrl+Tab+3 |
| Build Graph | Ctrl+Tab+2 |
| Leave Graph Mode | Ctrl+Esc |

The effect graph has no menu item. It is entered with Ctrl+Tab+4.

### Help

| Item | Key |
|---|---|
| Index | Ctrl+H |
| About | |

[SCREENSHOT: each of the five menus open, one image per menu]

---

## The editor

- Syntax highlighting, line numbers and a current-line highlight.
- Undo and redo. Cut, copy and paste use a clipboard internal to the IDE.
- Ctrl+PageUp and Ctrl+PageDown go to the previous and next tab.
- Ctrl+Backspace deletes a word. Ctrl+D deletes the character under the caret.
- The mouse wheel scrolls the editor and the bottom pane.
- Tabs can be dragged between panes.
- Tab characters inside a file are drawn as one blank cell.

Keys are polled and translated with a US layout. On Linux, idkgui reports Delete, Insert and Right as the codes of `.`, `-` and `'`; those three keys type punctuation, so use Ctrl+D to delete.

[SCREENSHOT: editor with highlighted Ideka code, tabs and the gutter]

---

## Find, Replace and Go to Line

**Find (Ctrl+F)** opens the find window. **Find & Replace (Ctrl+R)** opens the same window with a replacement field. Options:

- Case sensitive matching.
- Replace All, which reports how many occurrences it changed.
- **Advanced Options**: wildcard names. A wildcard stands for any text in the pattern, and what it matched can be used in the replacement.

**Go to Line (Ctrl+G)** asks for a line number.

[SCREENSHOT: Find & Replace window with Advanced Options open]

---

## Language server features

The language server runs inside the IDE. Diagnostics run a moment after the last edit. A query runs at once on the text as it is.

| Key | Action |
|---|---|
| Ctrl+Space | Completion |
| F12 or Ctrl+click | Go to definition |
| Shift+F12 | References |
| F2 | Rename the symbol under the caret |
| Ctrl+U | Add a `using` for the name |
| F8 | Next problem |
| Ctrl+T | Symbols |
| Ctrl+Shift+O | Outline of the file |
| Ctrl+Shift+I | Inlay hints on or off |

- Typing `.` or `::` opens completion.
- Typing `(` or `,` shows the signature of the call.
- Resting the pointer on a name shows its hover.
- Problems are underlined with squiggles, and the count is in the status bar.
- Semantic colors are applied over the syntax highlighting.
- Hovering a template constraint shows a small type geometry view. See [Type geometry viewer](#type-geometry-viewer).

[SCREENSHOT: completion popup]
[SCREENSHOT: hover tooltip and a signature tooltip]
[SCREENSHOT: squiggles under problems and the status bar count]
[SCREENSHOT: outline popup]

---

## Snippets

**Ctrl+Tab** on a keyword expands it. Each stop of a snippet is an underscore until it is typed over. Tab moves to the next stop and Shift+Tab goes back. Snippets are specific to Ideka and cannot be customized.

`def` is the first snippet. Its stops are the name, the parameters, the return type, an optional contract, the body, the returned value and a tag. From inside a function body, Ctrl+Tab moves to the end of the function.

[SCREENSHOT: a `def` snippet with its underscore stops]

---

## Split panes

**Ctrl+Alt+1 to Ctrl+Alt+6** choose the layout:

| Key | Layout |
|---|---|
| Ctrl+Alt+1 | One pane |
| Ctrl+Alt+2 | Two side by side |
| Ctrl+Alt+3 | Two over one |
| Ctrl+Alt+4 | Four quarters |
| Ctrl+Alt+5 | Two over three |
| Ctrl+Alt+6 | Three over three |

Each pane has its own tabs. A tab can be dragged to another pane.

[SCREENSHOT: the four quarters layout with different files in each pane]

---

## Workspaces

The controls at the right end of the menu bar manage workspaces. A workspace remembers its own open files, panes and layout.

| Control | Action |
|---|---|
| `--` | Remove this workspace |
| `<<` | Previous workspace |
| Name field | Click to rename |
| `>>` | Next workspace |
| `++` | Add a workspace |

[SCREENSHOT: workspace controls at the right of the menu bar]

---

## Building and running

| Key | Action |
|---|---|
| F5 | Build the current file |
| F6 | Run the last build |
| F7 | Build, then run |
| Shift+F5 | Stop the running program |

The Options submenu of the Build menu toggles the compiler flags `--borrowcheck`, `--borrowcheck-warn`, `--effects` and `--effects-warn`. A flag and its `-warn` form exclude each other. With the submenu open, the letters B, W, E and F toggle them.

Compiler output goes to the Compiler Output tab. The output of the running program goes to the Console Log tab.

[SCREENSHOT: Build menu with the Options submenu open]

---

## The bottom pane

| Tab | Content |
|---|---|
| Console Log | Output of the running program, and a command line |
| Compiler Output | The compiler command, its output and exit line |
| REPL | The Ideka REPL |

The Console Log command line understands `cd`, `clear` (or `cls`) and `exit`, which quits the IDE. Anything else is passed to the shell. Previous commands are kept in a history.

[SCREENSHOT: the three tabs of the bottom pane]

---

## Graphs

A graph takes over the editor pane it was opened from. The other panes keep their text. The menu bar stays visible.

Every graph is built from the language server's analysis of the document, so the graph always matches the code in the editor.

### Entering and leaving a graph

| Key | Graph |
|---|---|
| Ctrl+Tab+1 | Back to text |
| Ctrl+Tab+2 | Build graph |
| Ctrl+Tab+3 | Execution graph |
| Ctrl+Tab+4 | Effect graph |
| Ctrl+Esc or Esc twice | Leave the graph |

Hold Ctrl, press Tab, and then press the number. Each pane keeps its own graph and its own view, so one pane can show the execution graph while another shows the effect graph.

Inside a graph, Ctrl+Q quits the IDE and Ctrl+H opens the Help index.

While a graph is being built, a throbber and a message are shown.

### Moving around a graph

| Action | Result |
|---|---|
| Mouse wheel | Zoom about the pointer, from 5 percent to 1600 percent |
| Drag on empty canvas | Pan. Zoomed out, the view moves faster than the pointer |
| Drag a node header | Move the node |
| Click a node | Select it |
| Maximize button, top right of the pane | Hide the other panes, or restore them |

The grid spacing doubles or halves as the zoom changes. The heading, zoom level and the view position are drawn over the canvas.

[SCREENSHOT: an empty-ish graph showing the heading, grid, axis and zoom status]

### The execution graph

The execution graph starts at the program's entrypoint and shows everything reachable from it, standard library functions included. If the file has no entrypoint, every function is a root.

**Nodes.** Each function is a node holding its signature, contracts and tags, and one row for each call or branch. Plain expressions are not shown. Nodes can be moved.

**Pins and lines.**

| Color | Meaning |
|---|---|
| Green | A call made at the top level of the function |
| Orange | A call made inside control flow (a branch or a loop) |
| Purple | A return coming back |
| Red | An error return of a `^|` function, leaving from the same bottom left point |

Inputs are on the left edge of a node and outputs on the right.

**Layout.** Nodes are laid out left to right. The left side is toward the entrypoint and the right side is toward the leaves. Calls that close a cycle, such as recursion, cannot point right and are drawn back.

**Boxes.** A namespace is drawn as a box around its functions. A box inside a box is a nested namespace. The methods of an object are in a box named after the object.

**Double click** a node to go back to the text with the caret on that function's declaration. A function of another file is opened first.

[SCREENSHOT: execution graph with green and orange lines]
[SCREENSHOT: a node with a call row that has return and error pins]
[SCREENSHOT: namespace boxes around standard library functions]

### The effect graph

The effect graph shows which functions have or gain which effects. All of its lines are magenta.

**Function nodes** show:

| Row | Meaning |
|---|---|
| The function's name | Dim text |
| `has Effect` | Magenta. The function introduces this effect itself, with a line to the effect |
| `gains Effect` | The function gets this effect through what it calls. Cyan when a keyword or construct introduces it, such as `if`, `while`, `asm`, a global access, `inline`, `deprecated`, or a call to an async function |
| `calls name` | A call, with a line to the called function |

A function node has a pin in its top left only when a line goes into it.

**Effect families.** Every effect family, such as Control, Mem, State or Unsafe, is one node. The children are listed inside it. A child that is a parent of other effects is a box inside its parent. For example `Loop` is a box inside `Control`, holding `While` and `For`.

Lines go in on the left of the row they belong to. A family has a pin on its own header only when a line connects to the family itself.

All the effect family nodes are inside one **Effects** box.

[SCREENSHOT: the Effects box with Control, Loop, State and Unsafe]
[SCREENSHOT: a function node with has and gains rows, one gain in cyan]

**Selecting inside a family.** Click any row in a family node to select that effect. The outline follows the row. Clicking a family box selects the family and everything below it.

### Searching a graph

**Ctrl+F** in an execution or effect graph opens the search panel on the left of the pane. The search text is at the bottom of the panel, next to a magnifying glass.

- What is typed is matched anywhere in the entries, ignoring case. Entries that start with the text come first.
- In the execution graph the entries are function signatures with their namespaces and objects in front, and the namespace and object boxes. In the effect graph they are the function names and the effect family names.
- **Up and Down** select entries. The view glides to each one as the selection moves, ending with the node in the middle of the space the panel leaves.
- A click on an entry selects it the same way. The mouse wheel scrolls the list.
- **Tab** completes the search text with the selected entry (the first when none is selected).
- **Enter** glides to the entry, centers it in the whole pane and closes the panel.
- **Esc** closes the panel and leaves the view where it is.
- Moving the view with the wheel or the mouse stops a glide.

**Line filter.** While the panel is open, only the lines that start or end at a listed node are drawn. As the text gets more specific, lines disappear. Closing the panel brings them all back.

[SCREENSHOT: search panel with several matches and many lines]
[SCREENSHOT: the same search with a more specific text and few lines]

### Isolating lines with Ctrl+Alt+H

**Ctrl+Alt+H** toggles line isolation. With it on, only the lines of the selected node are drawn.

In the effect graph this is how to find where an effect comes from:

- Select a function node and press Ctrl+Alt+H to see exactly which effects it connects to.
- Select an effect row such as `Sync.Atomic` and press Ctrl+Alt+H to see every function that has it.
- Selecting a family box such as `Loop` shows the lines of every effect inside it.

In the execution graph, isolating a function shows what it calls and what calls it.

[SCREENSHOT: effect graph with a function selected and Ctrl+Alt+H on]
[SCREENSHOT: effect graph with `Atomic` selected and Ctrl+Alt+H on, showing every function that has it]

### Build graph

The build graph is entered with Ctrl+Tab+2 or Graphs > Build Graph. It is a canvas only for now.

---

## Type geometry viewer

A template constraint is a relation between types written with the operators `~=`, `!~=`, `!@`, ``!`<``, ``!`<=``, ``!`>``, ``!`>=`` and `!-=`.

- Hovering a constraint in the editor shows a small graph of the types on a sphere, one node for each type and one edge for each relation. Inferred relations are drawn differently from written ones.
- The **Full view** button opens the viewer window. It holds the expression, which can be edited, a legend of the operators, and the relations of the selected type. The sphere turns on its own until it is dragged, and zooms with the wheel.

[SCREENSHOT: hover tooltip with the type graph]
[SCREENSHOT: full type geometry window]

---

## Help

**Ctrl+H** or Help > Index opens the language guide in an overlay. Entries are alphabetical by keyword. Each has a description and its own example. About is in the same menu.

[SCREENSHOT: Help index with an entry open]

---

## Preferences and colors

Edit > Preferences opens the window. Its Appearance tab edits the colors in groups:

| Group | Contents |
|---|---|
| General | Background, panel, gutter, text, dim text, accent, error, comment text, border, selection, current line, menu, hover, scrollbar thumb, replace all buttons |
| Editor | Editor background, current line, selection and caret |
| Syntax | Text, comment, string, escape, interpolation, number, keyword, operator, storage, primitive type, generic, function, namespace, variable, punctuation and others |
| Language server | Warning and hint colors |
| Graph | Call, branch, return and error lines, node body, header and edge, box colors, canvas, grid, axis, **Effect** and **Keyword effect** |

Choosing a color previews it at once. A Reset all button restores the defaults.

The Effect color is the magenta of every effect graph line and the `has` text. Keyword effect is the cyan of the `gains` text.

[SCREENSHOT: Preferences window with the Graph group open]

---

## Sessions and autosave

- The IDE restores its last open files, their panes and the layout when it starts.
- A separate thread saves modified files every five minutes. The result is reported when the batch ends.
- When closing, the IDE asks about unsaved files, including those in other workspaces.

---

## Full key reference

| Key | Action |
|---|---|
| Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+Shift+S | New, open, save, save as |
| Ctrl+W | Close tab |
| Ctrl+Q | Exit |
| Ctrl+Z, Ctrl+Y | Undo, redo |
| Ctrl+X, Ctrl+C, Ctrl+V, Ctrl+A | Cut, copy, paste, select all |
| Ctrl+D | Delete character |
| Ctrl+F, Ctrl+R, Ctrl+G | Find, find and replace, go to line |
| Ctrl+PageUp, Ctrl+PageDown | Previous, next tab |
| Ctrl+Alt+1 to 6 | Pane layouts |
| F5, F6, F7, Shift+F5 | Build, run, build and run, stop |
| Ctrl+Space | Completion |
| F12, Ctrl+click | Definition |
| Shift+F12 | References |
| F2 | Rename |
| Ctrl+U | Add using |
| F8 | Next problem |
| Ctrl+T | Symbols |
| Ctrl+Shift+O | Outline |
| Ctrl+Shift+I | Inlay hints |
| Ctrl+Tab | Expand a snippet |
| Ctrl+Tab+1/2/3/4 | Text, build graph, execution graph, effect graph |
| Ctrl+Esc, Esc Esc | Leave a graph |
| Ctrl+F in a graph | Graph search panel |
| Ctrl+Alt+H in a graph | Isolate the lines of the selected node |
| Ctrl+H | Help index |

---

## Limits

- idkgui has no text input events and no clipboard, so keys are polled with a US layout and the clipboard is internal to the IDE.
- The build graph has no nodes yet.
- The effect graph does not model `!` patterns (such as `!Loop`) yet.
- The project browser panel is reserved and empty.