# Pragtical Widgets

A widgets library that can be used by plugin writers to more easily implement
interactive UI elements. The plugin leverages Pragtical __View__ system and
provides ready to use components to reduce code duplication for stuff that
most of the time is the same and simplify the process of writing your own
GUI controls.

## Some Features

* dragging
* floating view
* on hover event
* basic onclick event
* tooltip by using status view
* detection of widgets that don't need update or drawing which lowers cpu usage
* child widget coordinates calculations relative to the parent widget

Components currently provided by this plugin are:

* [Base Widget](init.lua)
* [Button](button.lua)
* [CheckBox](checkbox.lua)
* [ColorPicker](colorpicker.lua)
* [ColorPickerDialog](colorpickerdialog.lua)
* [Container](container.lua)
* [Dialog](dialog.lua)
* [FilePicker](filepicker.lua)
* [FoldingBook](foldingbook.lua)
* [FontDialog](fontdialog.lua)
* [FontsList](fontslist.lua)
* [InputDialog](inputdialog.lua)
* [ItemsList](itemslist.lua)
* [KeybindDialog](keybinddialog.lua)
* [Label](label.lua)
* [Line](line.lua)
* [ListBox](listbox.lua)
* [MessageBox](messagebox.lua)
* [NoteBook](notebook.lua)
* [NumberBox](numberbox.lua)
* [ProgressBar](progressbar.lua)
* [SearchReplaceList](searchreplacelist.lua)
* [SelectBox](selectbox.lua)
* [TextBox](textbox.lua)
* [Toggle](toggle.lua)
* [ToggleButton](togglebutton.lua)
* [TreeList](treelist.lua)
* [WidgetList](widgetlist.lua)

You can also write your own re-usable components and share them back for
everyone to benefit by opening a Pull Request!

## Installation

The library is a meson subproject of the Pragtical editor so no additional steps
are necessary to install.

## Usage

Until some form of documentation is written check the [examples](examples/)
directory which contains code samples to help you understand how to use the
plugin. A good starting point can be the [search mockup](examples/search.lua).

TextBox can optionally display a clear icon inside its right edge:

```lua
local TextBox = require "widget.textbox"
local search = TextBox(parent, "", "Search...", { clearable = true })
search:set_clearable(false) -- Disable it later, if needed.
search:set_clearable(true)
```

The icon is hidden while the input is empty. Clicking it clears the text,
keeps keyboard focus, and calls the usual `on_change` callback. Clearing can
be undone separately from typing. The option is disabled by default and can
be combined with `{ password = true, clearable = true }`.

## Keyboard navigation

Interactive controls participate in keyboard navigation automatically. Tab and
Shift+Tab move through the current form or dialog, wrapping at the ends.
Hidden controls and collapsed or filtered contents are skipped. Offscreen
WidgetList controls scroll into view when focused. Focus is independent of
hover and remains within an open dialog. Focus cues appear during keyboard
navigation and disappear on mouse clicks, scrolling, or pointer movement.
Custom controls can use `is_focus_visible()` to apply the same rule.

| Control | Keys |
| --- | --- |
| Button | Enter or Space activates |
| CheckBox, Toggle, ToggleButton | Space toggles |
| TextBox | Normal editing; Tab moves to the next control |
| NumberBox | Up/Down changes the value by its configured step |
| FilePicker | Enter/Space browses; editable mode has path and browse-button stops |
| ListBox, TreeList, SearchReplaceList | Up/Down, Home/End, PageUp/PageDown navigate; Enter activates |
| TreeList, SearchReplaceList | Left/Right collapses/expands; Space toggles result checkboxes |
| SelectBox | Up/Down changes the value; Enter/Space opens the list |
| Open SelectBox list | Arrows browse; Enter confirms; Escape cancels; Tab confirms and moves on |
| NoteBook tab | Left/Right switches panes; Tab enters the active pane |
| FoldingBook header | Left/Right collapses/expands; Enter/Space toggles |
| ColorPicker bars | Up/Down selects HSV/alpha; Left/Right changes it by one percentage point |
| ItemsList, FontsList | Enter on the list opens the selected item's edit dialog |
| KeybindDialog | Enter starts recording the selected shortcut; one complete shortcut ends recording |

Commands use the `widget:` namespace. Focus commands are `widget:focus-next`
and `widget:focus-prev`; individual modules register their own actions, such
as `widget:button-press`, `widget:checkbox-toggle`, and `widget:list-select`.
They use the editor's ordinary command predicates and keymap priorities, so
forms can retain their own shortcuts or rebind these actions normally.

`Widget.get_focused()` returns the actual focused control (including the
TextBox owning an embedded editor). Normal mouse and Tab focus on non-text
controls keeps the containing view active, preserving its commands and context
menus. Call `control:set_focus()` to focus and
reveal it. Set `control.focusable = false` to omit a control from Tab traversal;
base containers and decorations are already omitted. Containers can override
`get_focus_children()` to return their eligible children in logical order.
The default order follows insertion, independently of drawing z-order.
Override `ListBox:on_row_activate(idx, data)` for the action shared by Enter
and double-click. Single clicks select a row and call `on_row_click`; keep that
callback empty for lists that should act only on activation. By default,
`on_row_activate` calls `on_row_click`, preserving single-click lists. Call
`activate_selected()` to trigger the same activation programmatically.

## Showcase Videos

Floating non blocking message boxes:

https://user-images.githubusercontent.com/1702572/160674291-cd13192d-d256-4a19-a641-166d4585be68.mp4

Floating parent widget with a ListBox inside:

https://user-images.githubusercontent.com/1702572/160674347-60d6d497-5612-4f5b-9d0d-65d417586c64.mp4

Non floating mockup of a search side bar:

https://user-images.githubusercontent.com/1702572/160674403-d0fcea4f-6b94-496c-b150-1c7372c93f29.mp4

A bottom NoteBook with tabs and various widgets inside.

https://user-images.githubusercontent.com/1702572/160674477-e89d4aa1-ce21-4e50-b1c7-b30ab58cbcde.mp4

ListBox with formatted text used in LSP plugin:

https://user-images.githubusercontent.com/1702572/160675168-c86dbcad-5b20-4f7c-9b07-7d092683ebb0.mp4
