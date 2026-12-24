# FX VST Selector

A Renoise tool that helps you pick the right effect plugin when you add one to a
DSP chain. Renoise's own "Add Favorites" menu only lists plugin names. This tool
adds a **Load VST...** submenu that sorts your effect plugins by category and by
vendor, and a **browser window** where you can search them, filter them by what
you need (warmth, width, punch, space...) and read a short description of what
each one does.

![The browser window: search field and filters at the top, a list of plugins with vendor, category and description, and a detail panel on the right with category, main tag, own tags, description and note](docs/screenshots/browser-window.png)

*The browser window: search, filters, result list, and the detail panel used to edit a plugin.*

![The Load VST... submenu in the DSP chain context menu, listing the categories and the VST SELECTOR submenu, with Mastering open](docs/screenshots/context-menu.png)

*The Load VST... submenu, next to Renoise's own DSP chain menu entries.*

## Features

- **Load VST... context menu** in the DSP chain and DSP device right-click
  menus: eight category groups (Creative and Sound Design, Delay and Reverb,
  Dynamics and Drive, EQ and Stereo, Filter and Lo-fi, Mix Bus and Mastering,
  Modulation, Utility and Metering), plus By Vendor. It sits next to the native "Add Favorites" menu, which the
  Renoise API does not allow to replace.
- **Menu options**: vendor names, short descriptions, favorites only, hidden
  "Uncategorized", editor opened after insertion, insertion at the end of the
  chain.
- **Browser window** with a search that filters while you type (names,
  vendors, descriptions, notes and tags), and filters by category, tag,
  vendor, rating, Renoise favorites and "Needs review".
- **Catalog** of short, factual descriptions for about 580 common effect
  plugins.
- **Category guessed from the name** for plugins the catalog does not know:
  "Dusty Tape Echo" goes to Delay and Reverb, "Opto Leveler" to Dynamics and
  Drive.
  Guesses are marked "Needs review"; plugins with an opaque name stay in
  "Uncategorized".
- **Your own tags**, with colors, and a search that combines tags: type
  "freeware compressor" to list the plugins that have both tags.
- **Default tags**: about 3400 plugin names from 200 vendors already have a
  precise tag, from a list of 150: "fet compressor", "tape delay", "spring
  reverb", "resonance suppressor"... You can replace it on any plugin.
- **Columns** of the list that you can resize with the mouse and hide; the
  layout is remembered.
- **Editor**: change the category, vendor and description of any
  plugin, add your own note and a rating from 1 to 5 stars. Your edits always
  win over the catalog, and "Reset to catalog" brings the original back.
- **Insertion** right after the selected device (or always at the end of the
  chain, as an option), on any track type. Ctrl + Z undoes it.
- **Usage counter** per plugin, shown in the browser.
- **Export and import** of your data (edits, notes, ratings, counters).
- VST and VST3 builds of the same plugin are merged into one entry. VST3 is
  preferred by default; the format can be changed in the browser.

## Requirements

- Renoise 3.5 (scripting API 6.2). Tested on Windows only. The tool contains
  no platform-specific code, but has not been tried on macOS or Linux.
- Effect plugins in VST or VST3 format, scanned by Renoise.

## Download

1. Open the [Releases](../../releases) page of this repository.
2. Download `renoise-fx-vst-selector-<version>.xrnx` from the latest release.
3. Optional: check the file against the `.sha256` file published next to it.
   In PowerShell:

   ```powershell
   Get-FileHash .\renoise-fx-vst-selector-v1.0.0.xrnx -Algorithm SHA256
   ```

   The printed hash must match the one in the `.sha256` file (letter case
   does not matter).

## Installation

Drag the `.xrnx` file onto the Renoise window, or double-click it. Renoise
installs the tool and asks no further question. To update, install the newer
`.xrnx` the same way: your data is kept (see [Your data](#your-data)).

## Usage

### Context menu

Right-click an empty area of a track's DSP chain (or a device in it) and open
**Load VST...**:

- a category, then a plugin, inserts it;
- **By Vendor** lists the plugins of each vendor;
- **VST SELECTOR**, the last submenu, written in capitals so that it stands
  out, holds the tool's own entries:
  - **Open Browser...** opens the browser window;
  - **Rescan Plugins** reads the plugin list again. Renoise does not tell
    tools when it rescans its plugins, so use this after a plugin rescan in
    Renoise's preferences. The list is also refreshed when a song is loaded;
  - on/off options, shown with a check mark when on and kept between
    sessions (all off by default):

| Option | Effect |
| ------ | ------ |
| Show Vendor Names | Labels read "Vendor - Plugin" (not inside By Vendor). |
| Show Short Descriptions | Adds the first sentence of the description (up to 70 characters), for example `Blackhole  (Huge, otherworldly reverb)`. |
| Favorites Only | The menu lists only your Renoise favorites. The browser still shows everything. |
| Hide Uncategorized | Removes the Uncategorized submenu. Those plugins stay in By Vendor. |
| Open Editor After Insert | Opens the plugin's window right after inserting it. |
| Insert at End of Chain | Always inserts at the end of the chain, whatever device is selected. |

A plugin rated in the browser shows its stars in the menu, for example
`Blackhole  ****`.

### Browser window

Open it from the context menu, from **Tools > FX VST Selector > Open
Browser...**, or with a key binding (see below).

- Type anywhere in the window to search. All words must match.
- Words that are tags become colored pills, and every one of them must
  match: "freeware compressor" becomes (freeware) (compressor), "melda
  compressor" becomes melda (compressor). Tags are your own tags, the main tag
  of each plugin (fet compressor, tape delay...), its type (compressor, eq,
  reverb, delay...), the needs (warmth, clean up...)
  and "favorites" for your Renoise favorites. A plugin whose name has a word
  starting with the tag matches too. Click a pill to remove it.
- Typos are tolerated: "balckhole" finds Blackhole, "tapedelay" finds Tape
  Delay. A word found nowhere as typed is compared with plugin names, vendors,
  categories and needs, by edit distance (missing, extra, wrong or swapped
  letters): 1 edit for 3 to 5 letters, 2 from 6 letters, none below. The
  closest plugins come first. Correctly typed words never bring approximate
  results.
- **Up** and **Down** move the selection, **Page Up** and **Page Down** move by
  a page, **Enter** inserts the selected plugin, **Esc** clears the search and
  then closes the window.
- The filters on the second line narrow the list by category, vendor,
  minimum rating, Renoise favorites, and entries marked "Needs review".
- **Filter by tag...** adds a tag to the search as a pill. Pick several to
  combine them.
- **Insert** on a row inserts that plugin; clicking its name selects it.
- Drag the right edge of a column name to resize the column; double-click the
  edge for its default width. The **Columns** check boxes at the bottom, or a
  right click on the column names, hide and show columns. **Reset columns**
  restores them all. The last visible
  column takes the room that is left, so the window keeps its size. The layout
  is saved with your settings.
- Double-click a description to edit it in the list: **Enter** saves it,
  **Esc** cancels.
- The bottom row rescans plugins, exports and imports your data, sets the
  preferred format (VST3 or VST) and turns vendor names in the context menu
  on or off.

### Editing a plugin

Select a plugin in the list. The panel on the right shows its details and
edits them:

- vendor, category, "Also in" (a second category), rating;
- **Main tag**: what the plugin is. Known plugins have one by default; choose
  another one in the list to replace it, or "None" to remove it. Choosing the
  default again, or **Reset to catalog**, brings it back;
- **My tags**: your own tags, up to 9 per plugin, shown as colored pills.
  Type a **New tag** and press Enter, or pick an **Existing tag** (the ones
  you already use come first, then the default ones); repeat for as many as you need. Click a pill to remove that
  tag. **Tag color** changes the color of a tag for every plugin;
- description (120 characters at most; empty it to bring the default one back)
  and your own note.

Changes are saved at once. **Reset to catalog** drops your edits of the
catalog fields; your note, rating and own tags are kept. Entries marked "Needs review"
are cautious guesses, either from the catalog or, when the panel says
"Category guessed from name", from the keyword rules: correct them, and they
stop being marked.

### Key binding

In Renoise's preferences, **Keys** tab, search for "Selector" and assign a key to
**Open FX VST Selector Browser**. Two bindings exist: one in the Global
section, one that only works while the DSP chain has the keyboard focus.

## Your data

Your data is stored in two files, outside the tool folder, so that updating the
tool or Renoise keeps them:

- `com.glitch191.RenoiseFxVstSelecta/userdata.json`: your edits, notes, ratings,
  usage counters and settings, including the layout of the columns;
- `com.glitch191.PluginTags/tags.json`, the tags file: your own tags, the main
  tags you chose and the tag colors.

Both folders are in Renoise's configuration folder:

| System  | Location |
| ------- | -------- |
| Windows | `%APPDATA%\Renoise\` |
| macOS   | `~/Library/Preferences/Renoise/` (not tested) |
| Linux   | `~/.config/Renoise/` (not tested) |

The tags file is created by the first tag you add, and read again each time the
browser is opened. If it is damaged or was written by a newer version, it is
left as it is: a message appears in the status bar and tags cannot be changed
until the file is repaired or removed.

Tags saved by an earlier version are moved to the tags file at the first start.
The previous data is kept next to `userdata.json`, as
`userdata.before-tags-file.json`.

If a folder cannot be created, its file is written inside the tool folder
instead. If `userdata.json` is damaged, the tool renames it to
`userdata.corrupt-<date>.json`, shows a warning and starts again from the
catalog.

To back up or move your data, use **Export Data...** and **Import Data...** in
the browser or in **Tools > FX VST Selector**. The exported file
also holds your tags and their colors. Importing replaces your current data,
including the tags of your effects and all tag colors, after a confirmation.

## Changing the catalog and the categories

- `tool/data/taxonomy.lua`: the category groups shown in the menu and the
  browser, the needs, and the aliases that map the finer categories of the
  catalog ("Compressor", "Chorus", "Reverb and Space"...) to their group.
  Names must not contain ":". To split a group again, add the finer category
  to the list and remove its alias. Categories chosen with an earlier version
  are converted the same way.
- `tool/data/catalog.lua` and `tool/data/catalog_vendors.lua`: one entry per
  plugin, with its names, vendor, category, optional second category, needs
  and description.
- `tool/data/tag_list.lua` and `tool/data/tag_plugins.lua`: the default tags,
  and the plugins that get each of them, by vendor. A plugin listed there but
  not in the catalog gets the category and the description of its tag. Only the
  Airwindows names were checked against an index of the vendor: corrections
  are welcome.
- `tool/data/keywords.lua`: the rules that guess a category from a plugin
  name when the plugin is not in the catalog. Rules are tried in order and
  the first match wins, so specific rules ("tape delay") come before general
  ones ("tape"). Each guessed plugin gets the default needs of its category.

Catalog names are matched after normalization: letter case, channel layout
("Stereo", "(Mono)"), format markers and a trailing version (one or two
digits, "v2" or "2.5") are ignored, so "Blue Cat's Chorus 4 (Stereo)" matches
the entry "Blue Cat's Chorus". A number of three digits or more is a model
number and is kept: "API 2500" and "API 560" stay distinct. Run the
tests after any change: they check that every category and need used by the
catalog exists, that no name is listed twice and that no description is longer
than 120 characters, and that every keyword rule is valid.

### Contributing descriptions

Descriptions say what a plugin does and when to reach for it, in plain words,
120 characters at most, without marketing language. If you are not sure about
a plugin, add `needs_review = true` to its entry. Pull requests that add or
correct entries are welcome.

## Development

### Project structure

```text
tool/                    The tool itself; its content is the .xrnx file
  manifest.xml           Tool id, version and API version
  main.lua               Menus, key bindings, notifications, actions
  browser.lua            Browser window and editor
  devices.lua            Device list and insertion (Renoise API)
  storage.lua            User data file, export and import
  tag_file.lua           Reads and changes the tags file
  tag_migration.lua      Moves the tags of earlier versions to the tags file
  core/                  Pure Lua logic, no Renoise API (tested)
    names.lua            Name normalization, vendor and format detection
    grouping.lua         Merges VST and VST3 builds into plugin entries
    merge.lua            Combines plugins, catalog and user data
    search.lua           Search and filters
    tags.lua             The user's own tags, colors and tag search
    tag_data.lua         Content of the tags file and changes to it
    tag_transfer.lua     Tags in exports, imports and older data
    columns.lua          Widths and visibility of the browser columns
    fuzzy.lua            Edit distance used to tolerate typos
    menu_layout.lua      Context menu entries
    library.lua          Default tag of a plugin
    guess.lua            Category guess from a name
    textfit.lua          Shortens texts to the width of their column
    json.lua             JSON encoder and decoder
  data/
    taxonomy.lua         Categories and needs
    catalog.lua          Plugin descriptions (first entries)
    catalog_vendors.lua  More plugin descriptions, grouped by vendor
    tag_list.lua         Default tags, with their category and description
    tag_plugins.lua      Default tag of each known plugin, by vendor
    tag_colors.lua       Colors offered for the user's own tags
    keywords.lua         Rules that guess a category from a name
tests/
  run.lua                Unit tests of the pure logic and of the catalog
  smoke.lua              Runs main.lua and browser.lua against a fake Renoise API
scripts/
  build-xrnx.ps1         Builds dist/<project>-<tag>.xrnx and its checksum
  install-dev.ps1        Copies tool/ into Renoise's tools folder
docs/
  manual-checklist.md    Checks to do by hand in Renoise
  screenshots/           Images used in this README
.github/workflows/
  release.yml            Builds and attaches the .xrnx to each release
```

### Running the tests

The tests need a standalone Lua 5.1 compatible interpreter, such as
[LuaJIT](https://luajit.org/) or Lua 5.1. From the repository root:

```bash
luajit tests/run.lua
```

```bash
luajit tests/smoke.lua
```

All plugin names used by the tests are made up, except in the checks of the
shipped catalog. The smoke test imitates the Renoise API: it catches Lua
errors but does not prove that the tool works in Renoise. The checks to do by
hand are listed in [docs/manual-checklist.md](docs/manual-checklist.md).

### Trying a change in Renoise

```powershell
./scripts/install-dev.ps1
```

Then use **Tools > Reload All Tools** in Renoise. The script writes only the
folder of this tool in Renoise's tools folder. Add `-RenoiseVersion V3.5.4` to
target a specific Renoise version folder.

### Building the .xrnx

```powershell
./scripts/build-xrnx.ps1 -Tag v1.0.0
```

This writes `dist/<folder>-v1.0.0.xrnx` and its `.sha256` file, where
`<folder>` is the name of the repository folder (`renoise-fx-vst-selector`
for a fresh clone).
The version from the tag is written into the packaged `manifest.xml` only; the
repository is not modified. Without `-Tag`, the file is named `...-dev.xrnx`.

### Releases

Publishing a release on GitHub runs `.github/workflows/release.yml` on
Windows: it runs the tests, builds the `.xrnx` with the release tag as its
version, and attaches the `.xrnx` and its `.sha256` file to the release. The
workflow can also be started by hand from the Actions tab ("Run workflow"); the
files are then available as a workflow artifact named `xrnx`.

## License

[MIT](LICENSE), copyright 2026 glitch191.

Plugin and vendor names belong to their respective owners and are used only to
identify the plugins. Catalog descriptions are indicative and may be
inaccurate; you can correct them in the browser.
