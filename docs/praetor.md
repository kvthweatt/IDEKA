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

<img width="1919" height="1149" alt="image" src="https://github.com/user-attachments/assets/013d04f1-630b-421e-8a47-77fe53b3a568" />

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

<img width="1919" height="207" alt="image" src="https://github.com/user-attachments/assets/7ad32e0d-05ae-4ff8-b51a-fff9860c3bf6" />
<img width="1919" height="282" alt="image" src="https://github.com/user-attachments/assets/75020863-4efa-44c3-9e57-e119707883a1" />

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

<img width="1919" height="269" alt="image" src="https://github.com/user-attachments/assets/18b5293f-72d7-45b6-9090-0e825eec4492" />

### Build

| Item | Key |
|---|---|
| Build | F5 |
| Run | F6 |
| Build and Run | F7 |
| Stop | Shift+F5 |
| Open REPL | |
| Packages | submenu: Install Packages, Install Package..., Remove Package..., Update Packages, Lock Packages, Installed Packages, Publish Package... |
| Options | submenu: `--borrowcheck`, `--borrowcheck-warn` |

<img width="1918" height="182" alt="image" src="https://github.com/user-attachments/assets/1467fde1-e43b-47e4-8a02-fc62ba328afe" />

### Graphs

| Item | Key |
|---|---|
| Execution Graph | Ctrl+Tab+3 |
| Effect Graph | Ctrl+Tab+4 |
| Build Graph | Ctrl+Tab+2 |
| Leave Graph Mode | Ctrl+Esc |

<img width="1917" height="136" alt="image" src="https://github.com/user-attachments/assets/c4a486de-126a-411a-9a83-631a0c523317" />
<img width="1893" height="840" alt="image" src="https://github.com/user-attachments/assets/13417b59-3f7b-441c-b7d3-9d6c432d3f56" />

### Help

| Item | Key |
|---|---|
| Index | Ctrl+H |
| About | |

<img width="1919" height="93" alt="image" src="https://github.com/user-attachments/assets/35eb163a-a51f-4965-a85d-664f630be49b" />
<img width="513" height="254" alt="image" src="https://github.com/user-attachments/assets/7a8bf99e-c66d-4e7f-aed5-1d47f1af48f8" />

---

## The editor

- Syntax highlighting, line numbers and a current-line highlight.
- Undo and redo with Ctrl+Z / Ctrl+Shift+Z
- Ctrl+PageUp and Ctrl+PageDown go to the previous and next tab.
- Ctrl+Backspace deletes a word. Ctrl+D deletes the character under the caret.
- The mouse wheel scrolls the editor and the bottom pane.
- Tabs can be dragged between panes.
- Tab characters inside a file are drawn as one blank cell.

Keys are polled and translated with a US layout. On Linux, idkgui reports Delete, Insert and Right as the codes of `.`, `-` and `'`; those three keys type punctuation, so use Ctrl+D to delete.

<img width="1919" height="1150" alt="image" src="https://github.com/user-attachments/assets/dabf6a14-bb0d-4ddc-9626-98c1cc45ce87" />

---

## Find, Replace and Go to Line

**Find (Ctrl+F)** opens the find window. **Find & Replace (Ctrl+R)** opens the same window with a replacement field. Options:

- Case sensitive matching.
- Replace All, which reports how many occurrences it changed.
- **Advanced Options**: wildcard names. A wildcard stands for any text in the pattern, and what it matched can be used in the replacement.

**Go to Line (Ctrl+G)** asks for a line number.

<img width="457" height="324" alt="image" src="https://github.com/user-attachments/assets/2caaad23-9da3-44a9-ae02-2d020e4bdd9f" />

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

<img width="1919" height="886" alt="image" src="https://github.com/user-attachments/assets/3a0d1d92-fe32-4191-8461-aeb6b5ffbede" />
<img width="238" height="169" alt="image" src="https://github.com/user-attachments/assets/45a28792-5852-4e2e-8104-1d191a5d64d5" />
<img width="1919" height="754" alt="image" src="https://github.com/user-attachments/assets/737b12d2-c4dd-4bae-828a-081a1a32dd5a" />

---

## Snippets

**Ctrl+Tab** on a keyword expands it. Each stop of a snippet is an underscore until it is typed over. Tab moves to the next stop and Shift+Tab goes back. Snippets are specific to Ideka and cannot be customized.

`def` is the first snippet. Its stops are the name, the parameters, the return type, an optional contract, the body, the returned value and a tag. From inside a function body, Ctrl+Tab moves to the end of the function.

<img width="583" height="158" alt="image" src="https://github.com/user-attachments/assets/40a281a8-8c7e-4d3a-9996-0c309133ff9c" />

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

<img width="1919" height="1145" alt="image" src="https://github.com/user-attachments/assets/833cb907-8eb7-4ce5-b549-6ca59c3e4c7f" />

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

<img width="343" height="86" alt="image" src="https://github.com/user-attachments/assets/ec7d663e-70fd-4b34-9638-19bb2dc42be8" />

---

## Building and running

| Key | Action |
|---|---|
| F5 | Build the current file |
| F6 | Run the last build |
| F7 | Build, then run |
| Shift+F5 | Stop the running program |

The Options submenu of the Build menu toggles the compiler flags `--borrowcheck` and `--borrowcheck-warn`. A flag and its `-warn` form exclude each other. With the submenu open, the letters B and W toggle them.

Compiler output goes to the Compiler Output tab. The output of the running program goes to the Console Log tab.

<img width="1919" height="247" alt="image" src="https://github.com/user-attachments/assets/b6a066e0-34ed-49e5-8eb6-83eebd257196" />

---

## The bottom pane

| Tab | Content |
|---|---|
| Console Log | Output of the running program, and a command line |
| Compiler Output | The compiler command, its output and exit line |
| REPL | The Ideka REPL |

The Console Log command line understands `cd`, `clear` (or `cls`) and `exit`, which quits the IDE. Anything else is passed to the shell. Previous commands are kept in a history.

<img width="1919" height="237" alt="image" src="https://github.com/user-attachments/assets/8de8fd83-bd5a-4565-8521-dc222bd0abb1" />
<img width="1919" height="238" alt="image" src="https://github.com/user-attachments/assets/b068a051-7beb-4904-a3f5-c8b586979f18" />
<img width="1919" height="235" alt="image" src="https://github.com/user-attachments/assets/ee41ac5b-05d8-4155-bf6c-11d3354aab7d" />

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

<img width="1919" height="1085" alt="image" src="https://github.com/user-attachments/assets/c14770a4-d05c-4687-906f-21b37a8dffb2" />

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

<img width="625" height="525" alt="image" src="https://github.com/user-attachments/assets/79c18f2f-807d-4fab-a06d-0bd9e9d260c8" />
<img width="1894" height="1059" alt="image" src="https://github.com/user-attachments/assets/f734f975-3513-4a7d-990e-d6b06b860422" />
<img width="1895" height="1058" alt="image" src="https://github.com/user-attachments/assets/c70879e3-8003-48b2-84bf-8742a2c39252" />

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

<img width="1309" height="1058" alt="image" src="https://github.com/user-attachments/assets/fc84872a-c80b-4913-9844-ad8980ce80f9" />
<img width="1894" height="1055" alt="image" src="https://github.com/user-attachments/assets/b93d9fdc-b68c-4a39-8b83-44b88e2f9cb8" />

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

<img width="1392" height="1059" alt="image" src="https://github.com/user-attachments/assets/cb870433-a02d-462f-913e-ca5d3881aaed" />
<img width="1389" height="1059" alt="image" src="https://github.com/user-attachments/assets/c6086de3-82c0-4769-83d5-5552d5b30745" />

### Isolating lines with Ctrl+Alt+H

**Ctrl+Alt+H** toggles line isolation. With it on, only the lines of the selected node are drawn.

In the effect graph this is how to find where an effect comes from:

- Select a function node and press Ctrl+Alt+H to see exactly which effects it connects to.
- Select an effect row such as `Sync.Atomic` and press Ctrl+Alt+H to see every function that has it.
- Selecting a family box such as `Loop` shows the lines of every effect inside it.

In the execution graph, isolating a function shows what it calls and what calls it.

<img width="1892" height="1058" alt="Searching graphs" src="https://github.com/user-attachments/assets/e57aeecb-909b-44d8-a70d-6f261ee21430" />
<img width="1564" height="1059" alt="Every function with `Sync.Atomic`" src="https://github.com/user-attachments/assets/de190884-279c-4812-a6d1-f65ac523f4e9" />
<img width="988" height="649" alt="image" src="https://github.com/user-attachments/assets/08b6496d-9edf-4ee9-adcc-b1602b16a05f" />

### Build graph

The build graph is entered with Ctrl+Tab+2 or Graphs > Build Graph. It is a canvas only for now.

---

## Type geometry viewer

A template constraint is a relation between types written with the operators `~=`, `!~=`, `!@`, ``!`<``, ``!`<=``, ``!`>``, ``!`>=`` and `!-=`.

- Hovering a constraint in the editor shows a small graph of the types on a sphere, one node for each type and one edge for each relation. Inferred relations are drawn differently from written ones.
- The **Full view** button opens the viewer window. It holds the expression, which can be edited, a legend of the operators, and the relations of the selected type. The sphere turns on its own until it is dragged, and zooms with the wheel.

<img width="1909" height="802" alt="image" src="https://github.com/user-attachments/assets/910afdda-2017-40ca-a34a-24b8bb1745a0" />
<img width="1919" height="1149" alt="image" src="https://github.com/user-attachments/assets/0c598fd8-e663-4432-85ec-e3f38327c734" />

---

## Help

**Ctrl+H** or Help > Index opens the language guide in an overlay. Entries are alphabetical by keyword. Each has a description and its own example. About is in the same menu.

<img width="974" height="673" alt="image" src="https://github.com/user-attachments/assets/57857b02-f0f9-4ca8-97bf-3581dbb60a09" />
<img width="975" height="675" alt="image" src="https://github.com/user-attachments/assets/33ad483a-054d-4279-8d0e-b3bb96bfc973" />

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

<img width="758" height="515" alt="image" src="https://github.com/user-attachments/assets/1a7fce5f-6658-4f0a-8978-ff990976a584" />

The Effect color is the magenta of every effect graph line and the `has` text. Keyword effect is the cyan of the `gains` text.

<img width="1369" height="992" alt="image" src="https://github.com/user-attachments/assets/15bb9009-f3d4-47bf-a95a-c3923c53664a" />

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

- The build graph has no nodes yet.
- The project browser panel is reserved and empty.