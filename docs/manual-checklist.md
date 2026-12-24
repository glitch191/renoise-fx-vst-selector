# Manual checklist (in Renoise)

The automated tests cannot drive Renoise. After `scripts/install-dev.ps1` and
"Tools > Reload All Tools", check the following. If something fails, open the
scripting terminal (start Renoise with the `--scripting-dev` argument, then
"Tools > Scripting Terminal & Editor") and copy the error message.

1. Loading: no error appears when Renoise starts or when the tools are reloaded.
2. Menu: right-click an empty area of a track's DSP chain. "Load VST..."
   appears next to "Add Favorites", with the categories, By Vendor and, last,
   VST SELECTOR (Open Browser..., Rescan Plugins and the options).
3. Insert from each section: a category group (for example Dynamics and Drive)
   and By Vendor. The plugin lands after the selected device,
   or at the end of the chain when no device is selected, and is selected.
4. Undo: Ctrl + Z removes the inserted device.
5. In the browser, the detail panel shows how many times a plugin was used.
6. Options in VST SELECTOR: each option shows a check mark when on and is kept after
   a restart. Show Vendor Names gives "Vendor - Plugin"; Show Short
   Descriptions adds a hint in parentheses (check that long labels stay
   readable); Favorites Only lists only favorites; Hide Uncategorized removes
   that submenu; Open Editor After Insert opens the plugin window; Insert at
   End of Chain ignores the selected device.
7. Browser: "Open Browser..." opens the window. Type "tape": the list filters
   while typing. Choose "warmth" in "Filter by tag...": a pill appears. Up and Down change the selection,
   Enter inserts, Esc clears the search and then closes the window.
8. Search field: click the field, type a word, press Enter. The list filters.
9. Editing: select a plugin, change its category, type a
   description and a note, set a rating. The list and the context menu follow.
   "Reset to catalog" restores the catalog fields and keeps note and rating.
10. Restart Renoise: the edits, the note and the rating are still there.
11. Export data, change a note, then Import data: the exported state is back.
12. Master track and a send track: insertion works on both.
13. Key binding: in Renoise's preferences, Keys, search "Selector", assign a key
    to "Open FX VST Selector Browser" and use it.
14. Scaling: in Renoise's preferences, GUI, try 125 % and 150 %. The window
    stays fully visible, without clipped or overlapping text.
15. Every effect plugin appears once (VST and VST3 builds merged), with no
    instrument and no native Renoise device.
16. Typos: in the browser, type "balckhole" and "tapedelay". The closest plugin
    comes first, the line above the list says "No exact match", and Enter
    inserts the first result.
17. Own tags: type "freeware" in New tag and press Enter, then "vocals": two
    pills appear in the detail panel, with readable text, and the field is
    empty again. On another plugin, pick "freeware" in Existing tag. Click a
    pill of the detail panel: only that tag goes away. Change a color. Search
    for "freeware compressor", then try the same with "Filter by tag...": two
    pills appear next to the plugin count, only
    plugins with both tags are listed. Click a pill to remove it. The list and
    the detail panel keep the same height, and the window fits the screen.
18. Main tag: select a known plugin: "Main tag" shows its default, for example
    "fet compressor" for a 1176. Choose another tag: the search finds the
    plugin under the new tag only. Choose the first one again, or click
    "Reset to catalog": the default is back.
19. Tags file: after the first start, your tags, main tags and colors are still
    there. `%APPDATA%\Renoise\com.glitch191.PluginTags\tags.json` holds them,
    and `userdata.before-tags-file.json` is next to `userdata.json`.
20. Tags changed elsewhere: with the window open, edit a tag in `tags.json` with
    a text editor, then use "Open Browser..." again: the list and the detail
    panel show the change.
21. Damaged tags file: copy `tags.json`, delete its last character, then open the
    browser: a message appears in the status bar, notes and ratings still work,
    and the file is not changed. Put the copy back.
22. Column widths: drag the "|" at the right of Name, Vendor, Category and
    Rating. The column follows the mouse, the rows stay aligned with the column
    names and the window keeps its size. A double click on "|" restores the
    default width. Try it at 100 % and 125 % scaling.
23. Hidden columns: uncheck each box next to "Columns" at the bottom, then try a
    right click on the column names: the boxes follow. Use "Reset columns". The
    bottom row fits in the window.
24. Close the window, open it again, then restart Renoise: widths and hidden
    columns are the same.
25. Description in the list: double-click one, type, press Enter: the list and
    the detail panel show the new text. Esc cancels. Clicking elsewhere saves.
    Empty the text and press Enter: the default description is back.
