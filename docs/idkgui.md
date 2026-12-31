# idkgui

One window API for IDEKA programs. `idkgui.idk` gives a program a window with a software framebuffer, polled keyboard and mouse input, text drawing, the system clipboard, and the text-editing model used by the IDE. The same source runs on Windows (Win32) and Linux (X11).

Sources: `src/stdlib/idkgui.idk` (the API), `src/stdlib/idkgui_font.idk` (the glyph atlas), backends `src/stdlib/windows.idk` and `src/stdlib/x11.idk`.

Programs that use it: `tests/idkgui_test.idk` (smallest), `tests/phys_demo_3d.idk` (3D wireframes in the framebuffer), `examples/plasma_pong.idk` (threads writing the framebuffer, optional OpenGL), and the IDE `src/ide/praetor.idk` (everything: menus, text widgets, the editor model).

## Contents

1. A first program
2. The frame loop
3. GuiWindow fields
4. Input
5. Drawing
6. Text and fonts
7. The window frame
8. OpenGL
9. Widgets and helpers
10. StrBuf
11. UTF-8 helpers
12. Doc, the editing model
13. DocFinder, search and replace
14. Patterns from the three programs
15. Things to watch for
16. Two complete examples

## 1. A first program

```
#import <standard.idk>, <idkgui.idk>;

using standard::system::idkgui,
      standard::io::console;

def main() -> int
{
    GuiWindow win;
    win.__init("Title\0", 800, 600);
    if (!win.running)
    {
        println("could not open a window\0");
        return 1;
    };

    while (win.running)
    {
        win.clear(0x00101010);
        win.fill_circle(win.mouse_x, win.mouse_y, 10, 0x00FFFFFF);
        win.present();
        win.running = win.process_messages();
    };

    win.__exit();
    return 0;
};
```

Compile it like any program: `idkc prog.idk`. On Linux the backend talks the X11 wire protocol itself (`$DISPLAY`, MIT-MAGIC-COOKIE from `$XAUTHORITY` or `~/.Xauthority`), so no X libraries are needed. `backend_name()` returns `"x11"` or `"win32"`.

## 2. The frame loop

Every program has the same loop:

1. `win.process_messages()` pumps the window system, reads the mouse and keyboard, and returns `false` once the window has been closed. Store the result in `win.running`.
2. Read input (section 4).
3. Draw into the framebuffer (sections 5 and 6).
4. `win.present()` puts the framebuffer on screen.

`process_messages` clears the per-frame state (`key_pressed`, `button_pressed`, `button_released`, `wheel`, typed text) and refills it, so the "pressed" queries are valid from one `process_messages` to the next. Query them once per frame.

The library does no timing. A program that should not run flat out sleeps itself: `phys_demo_3d` caps at 60 fps with `time_now()` and `sleep_ms`, the IDE sleeps 16 ms per iteration and only redraws when something changed (a `dirty` flag).

The window can be resized by the user. After `process_messages`, `win.resized` is true on the frame it happened, and `win.width`, `win.height` and `win.pixels` hold the new size and a new buffer. Read them every frame instead of keeping copies. `plasma_pong` does this, and the IDE redraws everything when `win.resized` is set.

`__exit()` closes the window and releases the framebuffer. If `__init` fails, `running` stays false.

## 3. GuiWindow fields

| Field | Meaning |
|---|---|
| `pixels` | The framebuffer, `u32*`, one `0x00RRGGBB` value per pixel, row 0 at the top. |
| `width`, `height` | Client area size in pixels. |
| `mouse_x`, `mouse_y` | Mouse position in client coordinates, y grows downward. |
| `mouse_buttons` | Held buttons as `IdkGuiButton` bits. |
| `wheel` | Wheel notches since the last `process_messages`, positive scrolls up. |
| `running` | False once the window was closed (or you set it false to quit). |
| `resized` | True on the frame the client size changed. |
| `key_down` | True while any key is down. |
| `last_key` | Code of the key that most recently went down. |
| `gl_mode` | True after `init_gl()` succeeded. |

`GuiWindow` also has `__expr()`, which returns `running`.

## 4. Input

### Mouse

```
IdkGuiButton.GUI_BUTTON_LEFT   = 1
IdkGuiButton.GUI_BUTTON_RIGHT  = 2
IdkGuiButton.GUI_BUTTON_MIDDLE = 4
```

| Call | True when |
|---|---|
| `button_held(mask)` | a button in `mask` is down |
| `button_pressed(mask)` | a button in `mask` went down this frame |
| `button_released(mask)` | a button in `mask` went up this frame |

The mask is a `u32`: `win.button_pressed((u32)IdkGuiButton.GUI_BUTTON_LEFT)`.

### Keys

Key codes are the Win32 virtual key scheme on both backends: ASCII upper case for letters and digits (`'A'` is 65, `'0'` is 48), plus these:

| Name | Code | Name | Code |
|---|---|---|---|
| `GUI_KEY_BACKSPACE` | 8 | `GUI_KEY_PAGEUP` | 33 |
| `GUI_KEY_TAB` | 9 | `GUI_KEY_PAGEDOWN` | 34 |
| `GUI_KEY_ENTER` | 13 | `GUI_KEY_END` | 35 |
| `GUI_KEY_SHIFT` | 16 | `GUI_KEY_HOME` | 36 |
| `GUI_KEY_CONTROL` | 17 | `GUI_KEY_LEFT` | 37 |
| `GUI_KEY_ALT` | 18 | `GUI_KEY_UP` | 38 |
| `GUI_KEY_ESCAPE` | 27 | `GUI_KEY_RIGHT` | 39 |
| `GUI_KEY_SPACE` | 32 | `GUI_KEY_DOWN` | 40 |
| `GUI_KEY_INSERT` | 45 | `GUI_KEY_DELETE` | 46 |
| `GUI_KEY_F1` | 112 | F2 to F12 | 113 to 123 |

Punctuation keys use 186 to 192 (semicolon, equals, comma, minus, period, slash, backtick) and 219 to 222 (left bracket, backslash, right bracket, quote). F5, F6 and F7, the IDE's Build commands, are 116, 117 and 118.

| Call | Meaning |
|---|---|
| `key_held(code)` | the key is down |
| `key_pressed(code)` | the key went down this frame |
| `key_repeat(code, now, delay, rate)` | true on the frame the key goes down, then again every `rate` after a first `delay` while it stays down |
| `key_arm(code, until)` | holds the repeat of `code` back until `until`, for a key whose press you handled elsewhere |

`now`, `delay`, `rate` and `until` share one unit you choose (milliseconds, frames). `now` must never go backward. The IDE wraps it as `key_repeat(k, now_ms(), 400, 40)`.

`key_pressed` is a physical key query. Use it for Enter, Tab, Backspace, arrows, F keys and shortcuts. Do not build text from it.

### Typed text

`text_next()` returns the next character typed since the last `process_messages` as a Unicode code point, or 0 when there is none. The characters come from the layout the system has set (Shift, AltGr, dead keys, Caps Lock, keypad), so any keyboard types what its keys say. Control characters never appear. Each character is returned once. Up to 64 characters are buffered per frame.

```
ch = win.text_next();
while (ch !== 0)
{
    buf.put_cp(ch);            // StrBuf appends it as UTF-8
    ch = win.text_next();
};
```

The older `gui_char_for(key, shift)` maps a polled key code to a character for a US layout. Prefer `text_next`.

### Clipboard

| Call | Meaning |
|---|---|
| `clipboard_set(text, n)` | puts `n` bytes of UTF-8 text on the system clipboard, returns success |
| `clipboard_get(@len)` | the clipboard text in a heap block ending in a zero byte, length in `len`, null when there is no text. The caller frees it with `ffree`. |

Line ends are `\n` on both platforms: `clipboard_get` turns `\r\n` and lone `\r` into `\n`.

### Platform notes

- On Windows the mouse buttons and keys are read from the global key state, and only count while the window has the focus.
- On Windows AltGr arrives as left Control plus right Alt. The library reports the right Alt key (165) alone, so a character typed with AltGr is not also a Ctrl+Alt shortcut.

## 5. Drawing

All drawing goes into `win.pixels`, is clipped to the window, and never writes outside it. Colors are `u32` as `0x00RRGGBB`. The origin is the top left corner.

| Method | What it draws |
|---|---|
| `clear(color)` | fills the whole framebuffer |
| `pixel(x, y, color)` | one pixel |
| `blend(x, y, color, a)` | one pixel mixed in by alpha `a` (0 to 255), source over |
| `add(x, y, color, a)` | adds `color` scaled by `a` to the pixel, clamped at 255 (glow, plasma) |
| `line(x1, y1, x2, y2, color)` | Bresenham line, both ends included |
| `rect(x1, y1, x2, y2, color)` | one pixel outline, `x2` and `y2` exclusive |
| `fill_rect(x1, y1, x2, y2, color)` | filled rectangle, `x2` and `y2` exclusive, corners may be given in any order |
| `circle(cx, cy, r, color)` | midpoint circle outline |
| `fill_circle(cx, cy, r, color)` | filled circle |
| `fillr(x, y, w, h, color)` | filled rectangle by position and size |
| `frame_rect(x, y, w, h, color)` | one pixel outline by position and size |

`fillr` and `frame_rect` (position and size) are what the IDE uses for all its interface drawing.

`blend` with `a >= 255` writes the color, with `a <= 0` it does nothing.

### Raw buffers

Every method above is a thin wrapper over a free function that takes the buffer: `gui_clear`, `gui_pixel`, `gui_blend`, `gui_add`, `gui_fill_rect`, `gui_line`, `gui_rect`, `gui_circle`, `gui_fill_circle`, `gui_draw_glyph`, `gui_draw_text_n`. They take `(u32* px, int w, int h, ...)` first, so they work on any `u32` buffer: an offscreen buffer, or the framebuffer from several threads, as `plasma_pong` does when its worker threads shade and upscale rows of `win.pixels`.

## 6. Text and fonts

```
win.text(x, y, "Hello\0", color, 8, 16, 8);     // null terminated
win.text_n(x, y, buf, n, color, 8, 16, 8);      // at most n bytes
win.glyph(x, y, 'A', color, 8, 16);             // one character
```

The last three arguments of `text` are the cell width `w`, the cell height `h` and the advance `adv` (pixels from one character to the next). With `w = 8, h = 16, adv = 8` the text is monospaced 8 pixels per character, which is what the IDE and all widgets use.

- Text is UTF-8. One code point is one cell. An invalid byte is one cell showing the replacement glyph.
- Characters 32 to 126 and U+00A0 to U+017F have glyphs. Every other code point draws the replacement glyph. Characters below 32 draw nothing.
- The glyphs are antialiased (DejaVu Sans Mono). Cell sizes with a hand-hinted atlas are `w` of 6, 7, 8, 9, 10, 12, 14 with `h = 2 * w`. Any other cell size is sampled down from a 32 by 64 master, so it works but looks softer.
- `gui_text_width(s, adv)` is the width in pixels of a UTF-8 string.

String literals in IDEKA are local to the function that makes them. A string you keep in a global or a table must come from a `global` or a heap copy (the library keeps `GUI_BACKEND_NAME` in a `global` for this reason).

## 7. The window frame

| Call | Meaning |
|---|---|
| `set_title(title)` | changes the title |
| `set_frameless()` | removes the system frame. The client area is then the whole window. |
| `drag_begin()` | call when the mouse goes down on your own title bar |
| `drag_update()` | call every frame while the drag lasts, the window follows the mouse |
| `minimize()` | iconifies the window |

With `set_frameless` the program draws its own title bar and buttons. To close, set `win.running = false`. On Linux a window manager that ignores `_MOTIF_WM_HINTS` keeps its frame. None of the three programs use these calls yet.

## 8. OpenGL

`init_gl()` switches the window to OpenGL rendering and returns whether it worked. It exists on Windows only and returns false on Linux. After it succeeds, `present()` swaps the GL buffers and the software drawing methods no longer show. `plasma_pong` keeps the software path as the fallback:

```
#ifdef __WINDOWS__
if (win.init_gl()) { g_gl = true; gl_setup(); };
#endif;
```

and its `render_frame` calls the GL renderer when `g_gl` is set, otherwise the software one, then `win.present()` either way.

## 9. Widgets and helpers

Small immediate mode widgets. They draw, they do not keep state: you pass the state in and draw them every frame. Colors are always passed in. Cells are 8 by 16.

| Function | Meaning |
|---|---|
| `gui_checkbox(@win, x, y, label, on, dim, accent, fg)` | a 14 pixel box (filled with `accent` when on) and its label |
| `gui_text_field(@win, x, y, w, @strbuf, focus, caret, name, hint, bg, border, accent, dim, fg)` | one line labeled input box, 30 pixels tall, scrolls to keep the end visible, `caret` is the blink phase you supply |
| `gui_button(@win, x, y, w, h, label, fill, border, framed, fg)` | a filled box with a centered label |
| `gui_scroll_thumb(total, rows, top, track, @thy, @thh)` | position and height of a scroll bar thumb for `total` lines, `rows` visible, first visible line `top`, in a track `track` tall |
| `gui_in_rect(px, py, x, y, w, h)` | point in rectangle, for hit tests |
| `gui_hsv(h, s, v)` | h 0 to 359, s and v 0 to 255, returns `0x00RRGGBB` |
| `gui_rgb_to_hsv(rgb, @h, @s, @v)` | the reverse |
| `gui_hexch(n)`, `gui_unhex(c)` | hex digit to character and back (`-1` for a bad digit) |

Hit tests and input are your job: combine `button_pressed` with `gui_in_rect(win.mouse_x, win.mouse_y, x, y, w, h)`.

## 10. StrBuf

A growing byte string, always zero terminated.

| Member | Meaning |
|---|---|
| `buf`, `len`, `cap` | the bytes, their count, the capacity |
| `__init()`, `__exit()` | create and free |
| `put(s)`, `put_n(s, n)` | append a string or `n` bytes |
| `put_byte(c)` | append one byte |
| `put_cp(cp)` | append a Unicode code point as UTF-8 |
| `put_int(v)` | append a decimal number |
| `pop_cp()` | remove the last character (a whole UTF-8 sequence) |
| `clear()` | length to 0 |
| `reserve(extra)` | make room for `extra` more bytes |

## 11. UTF-8 helpers

| Function | Meaning |
|---|---|
| `gui_u8_dec(s, i, n, @len)` | code point at byte `i` of `s` (`n` bytes), its length in `len`. An invalid sequence is U+FFFD and one byte. |
| `gui_u8_enc(out, cp)` | writes `cp` as UTF-8 into `out` (4 bytes), returns the byte count |
| `gui_u8_prev(s, i, n)` | start of the character that ends at byte `i` |
| `gui_u8_cells(s, a, b, n)` | number of characters from byte `a` to byte `b` |
| `gui_u8_byte_of(s, n, col)` | byte where character number `col` starts |

## 12. Doc, the editing model

`Doc` is a text document with a cursor, selection, extra carets, undo and redo, and the editing commands a code editor needs. It does no drawing: you draw the lines you show with the text methods. The IDE's editor is built on it.

```
Doc doc;
doc.__init();
doc.set_text(bytes, n);          // load
...
StrBuf out; out.__init();
doc.get_text(@out);              // save
```

### State

| Field | Meaning |
|---|---|
| `lines[y]`, `lens[y]`, `nlines` | line `y` is `lens[y]` bytes at `lines[y]` (also zero terminated) |
| `cy`, `cx` | cursor line and cursor column |
| `ay`, `ax`, `has_sel` | selection anchor and whether a selection is active |
| `want_x` | the cell column the cursor tries to return to on up and down |
| `top`, `left` | first visible line and column, for the program's view code |
| `path`, `modified`, `untitled_no`, `pane` | bookkeeping for a file based editor, not used by the library itself |
| `nmc`, `mcy[]`, `mcx[]` | extra carets (up to 512), they hold no selection |

**Columns in `cx`, `ax` and `mcx` are byte offsets**, and they always sit between two characters. To place a caret on screen, convert to a cell column with `col_of(y, x)`. To turn a mouse column into a byte, use `byte_of(y, col)` (the end of the line when the line is shorter), or `set_cursor_col`. The example below draws the caret this way.

### Editing commands

The commands take the undo snapshot themselves. Consecutive typing is one undo step.

| Call | Meaning |
|---|---|
| `type_cp(cp)` / `type_char(c)` | type one character at the cursor (replaces the selection) |
| `insert_text(s, n)` | paste: newlines split lines, carriage returns are dropped |
| `newline()` | split the line, copy its indentation, one level deeper after a `{` |
| `backspace()`, `backspace_word()`, `delete_fwd()` | delete |
| `kill_selection()` | delete the selection, no undo bookkeeping |
| `selected_text(@strbuf)` | copy the selection out |
| `undo_step()`, `redo_step()` | return false when there is nothing to undo or redo (up to 200 steps) |

`type_char` knows IDEKA: a `}` typed on a line that holds only indentation steps back one level and writes `};` leaving the cursor between the `}` and the `;`, and typing `;` right before a `;` that follows a `}` steps over it.

If you change `lines` yourself, call `begin_edit(2)` first so the change is undoable and `modified` is set.

### Several carets

Every edit command can run at all carets as one undo step. Use the `mc_` forms for editing so extra carets work:

| Call | Meaning |
|---|---|
| `mc_type_cp(cp)`, `mc_type(c)` | type |
| `mc_insert(s, n)` | paste |
| `mc_run(op)` | run an edit command: 1 type, 2 newline, 3 backspace, 4 backspace_word, 5 delete_fwd, 6 insert |
| `mc_move(kind)` | move every caret: 1 left, 2 right, 3 up, 4 down, 5 word left, 6 word right |
| `mc_add(y, x)` | add a caret, or take the one there off |
| `mc_add_vert(d)` | caret on the line above (`d = -1`) or below (`d = 1`) |

With no extra carets the `mc_` forms do exactly what the single caret commands do, so the IDE uses them all the time. The plain movement commands below drop the extra carets.

### Movement and selection

`move_left(extend)`, `move_right(extend)`, `move_vert(d, extend)`, `move_home`, `move_end`, `move_doc_start`, `move_doc_end`, `move_word_left`, `move_word_right`, `set_cursor(y, x, extend)`, `set_cursor_col(y, col, extend)`. `extend` true keeps or starts a selection (hold Shift). `select_all()`, `has_selection()`, `sel_range(@y1, @x1, @y2, @x2)` (ordered).

### Drawing a Doc

```
for (y = 0; y < doc.nlines; y++)
{
    win.text_n(8, 8 + y * 16, doc.lines[y], doc.lens[y], 0x00DDDDDD, 8, 16, 8);
};
col = doc.col_of(doc.cy, doc.cx);
win.fillr(8 + col * 8, 8 + doc.cy * 16, 2, 16, 0x00FFFFFF);      // the caret
```

A scrolling view draws lines `top` to `top + rows` and subtracts `left` columns. The library has no highlighter: `hl_ml`, `hl_cap` and `hl_valid` hold the block comment state per line for the program's own highlighter, and the library lowers `hl_valid` when a line changes.

## 13. DocFinder, search and replace

`DocFinder` searches and replaces in a `Doc`. It takes three `StrBuf`s that the caller owns: the query, the replacement and the wildcard names.

```
DocFinder f;
f.__init(@query, @repl, @wild);
f.match_case = false;
f.use_wild = false;
f.prepare();                                   // call before matching
if (f.locate(@doc, y, x, true, @ry, @rx, @rlen)) { ... }
```

| Call | Meaning |
|---|---|
| `prepare()` | reads the wildcard names and compiles the pattern |
| `locate(@doc, y, x, forward, @ry, @rx, @len)` | first match at or after `(y, x)` going down, or the last one before it going up, wrapping once |
| `replace_selected(@doc, @ry, @rx)` | when the selection is exactly one match, replaces it as an undo step |
| `replace_all(@doc, @ry, @rx)` | replaces every match, returns the count |
| `expand(@out)` | the replacement with wildcard names swapped for what they matched |

Matching ignores case unless `match_case` is set. With `use_wild`, a name from the wildcard list standing alone in the query (a whole identifier) matches the shortest run of one or more characters that lets the rest match, with no `;` and balanced `( )`, `{ }` and `[ ]`. A name used twice must match the same text each time, and a name written in the replacement is swapped for what it matched. This is how the IDE's find window does structural search.

## 14. Patterns from the three programs

**phys_demo_3d.idk** draws a physics world as wireframes. It projects 3D points with the matrices library, clips each segment against the near plane, and draws them with `win.line`. The loop is: step the simulation with a fixed timestep, `win.clear`, draw, `win.present()`, `process_messages`, quit on Escape (`IdkGuiKey.GUI_KEY_ESCAPE`), sleep out the rest of a 16 ms frame. Nothing needs more than the framebuffer.

**plasma_pong.idk** is the heavy one. A pool of threads computes a fluid simulation and shades and upscales rows of `win.pixels` directly with the raw buffer functions, so the library can be used from several threads at once as long as they write different pixels. It reads `win.width` and `win.height` every frame so the window can be resized, handles input with `button_pressed`, `button_released` and `key_pressed` on the frame they happen, switches to OpenGL with `init_gl()` on Windows and falls back to software drawing, and on Linux sleeps to hold 60 fps because nothing paces it.

**praetor.idk (the IDE)** shows the full set. All drawing is `fillr`, `frame_rect` and `text`. It only redraws when a `dirty` flag is set (input, resize, a blinking caret, a running build), and sleeps 16 ms per loop. Typed text goes through `text_next` into `Doc.mc_type_cp` or a `StrBuf`, while Enter, Tab, arrows and shortcuts use `key_repeat` through a small `key_fire` wrapper. Menus and dialogs are hand drawn rectangles with `gui_in_rect` hit tests, and keys that open a menu are consumed with `key_arm` so the same press does not also act on the next layer. The editor is a `Doc` per tab, and the find window is a `DocFinder` over three `StrBuf` fields drawn with `gui_text_field`.

## 15. Things to watch for
16. Two complete examples

- `win.pixels`, `width` and `height` can change at any `process_messages`. Do not cache them across frames.
- Check `win.running` after `__init`. There is no exception for a failed window.
- Set `win.running = win.process_messages();` each frame. Setting `running = false` yourself is how a program quits.
- The "pressed" and "released" queries and `text_next` hold only until the next `process_messages`.
- `key_pressed` codes are virtual key codes, not characters. Shifted punctuation comes through `text_next`, not through key codes.
- `Doc` columns are byte offsets, the screen wants cell columns. Convert with `col_of` and `byte_of`.
- After `init_gl()` succeeds the software drawing methods draw into a buffer that is never shown.
- Colors are `0x00RRGGBB`. The top byte is ignored.

## 16. Two complete examples

Both compile and run on Linux (X11).

### Keys, mouse, typed text and a text field

```
#import <standard.idk>, <idkgui.idk>;

using standard::system::idkgui,
      standard::io::console;

def main() -> int
{
    GuiWindow win;
    StrBuf name;
    int ch, px = 100, py = 100;
    bool caret = true;

    win.__init("Input\0", 640, 480);
    if (!win.running) { println("could not open a window\0"); return 1; };
    name.__init();

    while (win.running)
    {
        win.running = win.process_messages();

        // typed characters, as Unicode code points
        ch = win.text_next();
        while (ch !== 0)
        {
            name.put_cp(ch);
            ch = win.text_next();
        };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_BACKSPACE)) { name.pop_cp(); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_ESCAPE)) { win.running = false; };

        // held keys move the square, the mouse wheel changes nothing here
        if (win.key_held(IdkGuiKey.GUI_KEY_LEFT))  { px = px - 4; };
        if (win.key_held(IdkGuiKey.GUI_KEY_RIGHT)) { px = px + 4; };
        if (win.key_held(IdkGuiKey.GUI_KEY_UP))    { py = py - 4; };
        if (win.key_held(IdkGuiKey.GUI_KEY_DOWN))  { py = py + 4; };

        // a click puts the square under the mouse
        if (win.button_pressed((u32)IdkGuiButton.GUI_BUTTON_LEFT)) { px = win.mouse_x; py = win.mouse_y; };

        win.clear(0x00181818);
        win.fillr(px, py, 40, 40, 0x00CC4444);
        gui_text_field(@win, 20, 20, 300, @name, true, caret, "Name: \0", "type here\0",
                       0x00000000, 0x00555555, 0x003399FF, 0x00888888, 0x00FFFFFF);
        win.present();
    };

    name.__exit();
    win.__exit();
    return 0;
};
```

### A small editor on Doc

```
#import <standard.idk>, <idkgui.idk>;

using standard::system::idkgui,
      standard::io::console;

#def CW 8;
#def CH 16;

def main() -> int
{
    GuiWindow win;
    Doc doc;
    int ch, y, x, col;
    bool shift;

    win.__init("Editor\0", 800, 600);
    if (!win.running) { println("could not open a window\0"); return 1; };
    doc.__init();
    byte* src = "def main() -> int\n{\n    return 0;\n};\n\0";
    doc.insert_text(src, strlen(src));

    while (win.running)
    {
        win.running = win.process_messages();
        shift = win.key_held(IdkGuiKey.GUI_KEY_SHIFT);

        if (win.key_pressed(IdkGuiKey.GUI_KEY_LEFT))  { doc.move_left(shift); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_RIGHT)) { doc.move_right(shift); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_UP))    { doc.move_vert(-1, shift); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_DOWN))  { doc.move_vert(1, shift); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_ENTER)) { doc.mc_run(2); };
        if (win.key_pressed(IdkGuiKey.GUI_KEY_BACKSPACE)) { doc.mc_run(3); };
        if (win.key_held(IdkGuiKey.GUI_KEY_CONTROL) & win.key_pressed(90)) { doc.undo_step(); };
        if (win.key_held(IdkGuiKey.GUI_KEY_CONTROL) & win.key_pressed(89)) { doc.redo_step(); };

        ch = win.text_next();
        while (ch !== 0)
        {
            doc.mc_type_cp(ch);
            ch = win.text_next();
        };

        win.clear(0x001E1E1E);
        for (y = 0; y < doc.nlines; y++)
        {
            win.text_n(8, 8 + y * CH, doc.lines[y], doc.lens[y], 0x00DDDDDD, CW, CH, CW);
        };
        // the caret: cx is a byte offset, the screen wants a cell column
        col = doc.col_of(doc.cy, doc.cx);
        win.fillr(8 + col * CW, 8 + doc.cy * CH, 2, CH, 0x00FFFFFF);
        win.present();
    };

    doc.__exit();
    win.__exit();
    return 0;
};
```