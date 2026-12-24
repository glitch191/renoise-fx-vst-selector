--[[
  Smoke test of main.lua and browser.lua against a minimal fake of the
  Renoise API. It cannot prove that the tool works in Renoise, but it runs
  every code path once and catches Lua errors: startup, scan, menu build,
  insertion, browser window, search, editing, export and import.

    luajit tests/smoke.lua

  The plugin list is made up for the test.
]]

package.path = "tool/?.lua;" .. package.path

local separator = package.config:sub(1, 1)
local temp = (os.getenv("TEMP") or os.getenv("TMPDIR") or ".") .. separator
local failures = 0

local function check(condition, label)
  if not condition then
    failures = failures + 1
    print("FAIL: " .. label)
  end
end

--------------------------------------------------------------------------------
-- Fake Renoise API

local function observable()
  local notifiers = {}
  return {
    add_notifier = function(_, fn) notifiers[#notifiers + 1] = fn end,
    remove_notifier = function(_, fn)
      for i, other in ipairs(notifiers) do
        if other == fn then
          table.remove(notifiers, i)
          return
        end
      end
    end,
    has_notifier = function(_, fn)
      for _, other in ipairs(notifiers) do
        if other == fn then
          return true
        end
      end
      return false
    end,
    fire = function()
      for _, fn in ipairs({ unpack(notifiers) }) do
        fn()
      end
    end,
    count = function() return #notifiers end,
  }
end

local infos = {}
local function add_info(path, name, favorite)
  infos[#infos + 1] = {
    path = path, name = name, short_name = name, favorite_name = name,
    is_favorite = favorite == true, is_bridged = false,
  }
end
add_info("Audio/Effects/Native/Delay", "Delay")
add_info("Audio/Effects/VST3/A1", "Eventide: Blackhole", true)
add_info("Audio/Effects/VST3/A2", "UVI: Tape Delay")
add_info("Audio/Effects/VST3/A3", "UVI: Tape Color")
add_info("Audio/Effects/VST/Kotelnikov", "Tokyo Dawn Labs: TDR Kotelnikov")
add_info("Audio/Effects/VST3/A4", "Tokyo Dawn Labs: TDR Kotelnikov")
add_info("Audio/Effects/VST3/A5", "Nobody: Mystery Box")
for i = 1, 30 do
  add_info("Audio/Effects/VST3/B" .. i, ("Filler Co: Filler %d"):format(i))
end

local track = { devices = { "mixer" }, available_device_infos = infos, available_devices = {} }
for _, item in ipairs(infos) do
  track.available_devices[#track.available_devices + 1] = item.path
end
local last_device = nil
function track:insert_device_at(path, index)
  assert(index >= 2 and index <= #self.devices + 1, "invalid device index " .. tostring(index))
  table.insert(self.devices, index, path)
  last_device = { path = path, external_editor_visible = false }
  return last_device
end

local song = { selected_track = track, selected_track_device_index = 0 }
function song:describe_undo() end

local menu_entries, keybindings, statuses, messages = {}, {}, {}, {}
local tool = {
  bundle_path = temp .. "selecta-smoke" .. separator,
  app_idle_observable = observable(),
  app_new_document_observable = observable(),
  tool_finished_loading_observable = observable(),
}
function tool:add_menu_entry(entry)
  assert(not menu_entries[entry.name], "duplicate menu entry " .. entry.name)
  menu_entries[entry.name] = entry.invoke
end
function tool:has_menu_entry(name) return menu_entries[name] ~= nil end
function tool:remove_menu_entry(name)
  assert(menu_entries[name], "removing a missing menu entry " .. name)
  menu_entries[name] = nil
end
function tool:add_keybinding(binding) keybindings[binding.name] = binding.invoke end

-- Views are plain tables; a notifier is kept so the test can call it.
local view_meta = {}
view_meta.__index = view_meta
function view_meta:add_child(child) self.children[#self.children + 1] = child end

-- Known view constructors. Like in Renoise, an instance only offers these:
-- anything else (such as the DEFAULT_* constants, which live on the
-- renoise.ViewBuilder class) raises an error.
local VIEW_KINDS = {
  column = true, row = true, horizontal_aligner = true, vertical_aligner = true,
  stack = true, space = true, text = true, multiline_text = true, textfield = true,
  multiline_textfield = true, button = true, checkbox = true, switch = true,
  popup = true, chooser = true, valuebox = true, scrollbar = true, slider = true,
  minislider = true, bitmap = true,
}

local vb_meta = {
  __index = function(_, key)
    if not VIEW_KINDS[key] then
      error(("unknown property or function '%s' for an object of type 'ViewBuilder'"):format(key), 2)
    end
    return function(_, properties)
      local view = setmetatable({ kind = key, children = {} }, view_meta)
      for name, value in pairs(properties or {}) do
        if type(name) == "number" then
          view.children[#view.children + 1] = value
        else
          view[name] = value
        end
      end
      return view
    end
  end,
}

local dialog, menu = nil, nil
local prompt_answer, prompt_text = "Replace", nil
local write_path, read_path

renoise = {
  API_VERSION = 6.2,
  tool = function() return tool end,
  song = function() return song end,
  ViewBuilder = setmetatable({
    DEFAULT_CONTROL_MARGIN = 4, DEFAULT_CONTROL_SPACING = 2, DEFAULT_CONTROL_HEIGHT = 18,
    DEFAULT_MINI_CONTROL_HEIGHT = 14, DEFAULT_DIALOG_MARGIN = 8, DEFAULT_DIALOG_SPACING = 8,
    DEFAULT_DIALOG_BUTTON_HEIGHT = 22,
  }, {
    __call = function() return setmetatable({}, vb_meta) end,
  }),
  app = function()
    return {
      show_status = function(_, message) statuses[#statuses + 1] = message end,
      show_warning = function(_, message) messages[#messages + 1] = message end,
      show_menu = function(_, owner, entries)
        assert(owner == dialog and dialog.visible, "menu of a closed window")
        menu = { entries = entries }
      end,
      show_error = function(_, message) messages[#messages + 1] = message end,
      show_prompt = function(_, _, message) prompt_text = message return prompt_answer end,
      prompt_for_filename_to_write = function() return write_path end,
      prompt_for_filename_to_read = function() return read_path end,
      show_custom_dialog = function(_, title, content, key_handler)
        dialog = { visible = true, title = title, content = content, key_handler = key_handler }
        function dialog:show() end
        function dialog:close() self.visible = false end
        return dialog
      end,
    }
  end,
}

--------------------------------------------------------------------------------
-- Run

-- Start from a clean data file. The bundle path is not in the usual place,
-- so the data file and the tags file fall back to the bundle folder.
os.execute((separator == "\\" and 'mkdir "%s" 2>nul' or 'mkdir -p "%s"'):format(tool.bundle_path))
local user_path = tool.bundle_path .. "userdata.json"
local tags_path = tool.bundle_path .. "tags.json"
local backup_path = tool.bundle_path .. "userdata.before-tags-file.json"
os.remove(tags_path)
os.remove(backup_path)
local function read_text(path)
  local file = io.open(path, "rb")
  local text = file and file:read("*a")
  if file then file:close() end
  return text
end
local function write_text(path, text)
  local file = io.open(path, "wb")
  file:write(text)
  file:close()
end
-- Data of an earlier version, with a tag to move to the tags file.
write_text(user_path, '{"version":1,"plugins":{"nobody|mystery box":{"overrides":{},"custom_tags":["moved tag"]}}}')
do
  local manifest = io.open("tool/manifest.xml", "rb"):read("*a")
  local copy = io.open(tool.bundle_path .. "manifest.xml", "wb")
  copy:write(manifest)
  copy:close()
end

dofile("tool/main.lua")
check((read_text(tags_path) or ""):find("moved tag", 1, true), "old tags are moved to the tags file")
check(not read_text(user_path):find("moved tag", 1, true), "old tags left the user data")
check((read_text(backup_path) or ""):find("moved tag", 1, true), "the user data was backed up")

local function count_entries(prefix)
  local n = 0
  for name in pairs(menu_entries) do
    if name:find(prefix, 1, true) then
      n = n + 1
    end
  end
  return n
end

check(menu_entries["Main Menu:Tools:FX VST Selector:Open Browser..."], "main menu entry")
check(keybindings["Global:Tools:Open FX VST Selector Browser"], "global key binding")

tool.tool_finished_loading_observable.fire()
check(tool.app_idle_observable.count() == 1, "menu rebuild is scheduled")
tool.app_idle_observable.fire()
check(tool.app_idle_observable.count() == 0, "no idle notifier remains after the rebuild")

local root = "DSP Chain:Load VST..."
check(menu_entries[root .. ":Delay and Reverb:Blackhole"], "category menu entry")
check(menu_entries[root .. ":Dynamics and Drive:TDR Kotelnikov"], "dynamics menu entry")
check(menu_entries[root .. ":By Vendor:UVI:Tape Delay"], "by vendor menu entry")
check(menu_entries[root .. ":Uncategorized:Mystery Box"], "uncategorized menu entry")
check(menu_entries[root .. ":VST SELECTOR:Open Browser..."], "open browser menu entry")
check(menu_entries["DSP Device:Load VST...:VST SELECTOR:Rescan Plugins"], "DSP Device menu")
check(count_entries(":By Need:") + count_entries(":Favorites:") == 0, "no need or favorites submenu")

-- Insert from the menu: end of chain when nothing is selected.
menu_entries[root .. ":Delay and Reverb:Blackhole"]()
check(track.devices[2] == "Audio/Effects/VST3/A1", "inserted at the end of the chain")
check(song.selected_track_device_index == 2, "inserted device is selected")
menu_entries[root .. ":By Vendor:UVI:Tape Delay"]()
check(track.devices[3] == "Audio/Effects/VST3/A2", "inserted after the selected device")
song.selected_track_device_index = 2
menu_entries[root .. ":Dynamics and Drive:TDR Kotelnikov"]()
check(track.devices[3] == "Audio/Effects/VST3/A4", "inserted in the middle, preferred VST3 build")
tool.app_idle_observable.fire()
check(count_entries(":Recent:") + count_entries(":Most Used:") == 0, "no recent or most used submenu")
local before = count_entries("")
tool.app_new_document_observable.fire()
tool.app_idle_observable.fire()
check(count_entries("") == before, "rebuild leaves no duplicate or orphan entry")

-- Options.
local function toggle(label)
  local name = root .. ":VST SELECTOR:" .. label
  -- An option preceded by a separator has "--- " in front of its name.
  local invoke = menu_entries[name] or menu_entries["--- " .. name]
  invoke()
  tool.app_idle_observable.fire()
end
toggle("Show Vendor Names")
check(menu_entries[root .. ":Delay and Reverb:Eventide - Blackhole"], "vendor names shown")
check(not menu_entries[root .. ":Delay and Reverb:Blackhole"], "plain names removed")
toggle("Show Vendor Names")
check(menu_entries[root .. ":Delay and Reverb:Blackhole"], "vendor names hidden again")

toggle("Show Short Descriptions")
local hinted = 0
for name in pairs(menu_entries) do
  if name:find("^" .. root:gsub("%p", "%%%0") .. ":Delay and Reverb:Blackhole  %(") then
    hinted = hinted + 1
  end
end
check(hinted == 1, "short description shown")
toggle("Show Short Descriptions")

toggle("Favorites Only")
check(menu_entries[root .. ":Delay and Reverb:Blackhole"], "a favorite stays")
check(not menu_entries[root .. ":Delay and Reverb:Tape Delay"], "a non favorite is hidden")
toggle("Favorites Only")
check(menu_entries[root .. ":Delay and Reverb:Tape Delay"], "non favorites are back")

toggle("Hide Uncategorized")
check(not menu_entries[root .. ":Uncategorized:Mystery Box"], "uncategorized hidden")
toggle("Hide Uncategorized")
check(menu_entries[root .. ":Uncategorized:Mystery Box"], "uncategorized shown again")

toggle("Insert at End of Chain")
toggle("Open Editor After Insert")
song.selected_track_device_index = 2
menu_entries[root .. ":Delay and Reverb:Tape Delay"]()
check(track.devices[#track.devices] == "Audio/Effects/VST3/A2", "inserted at the end of the chain")
check(last_device.external_editor_visible == true, "editor opened after insertion")
toggle("Insert at End of Chain")
toggle("Open Editor After Insert")
song.selected_track_device_index = 2
menu_entries[root .. ":Delay and Reverb:Tape Delay"]()
check(track.devices[3] == "Audio/Effects/VST3/A2", "inserted after the selection again")
check(last_device.external_editor_visible == false, "editor not opened when the option is off")

-- Unavailable plugin: a clear status, no error.
local saved = track.available_devices
track.available_devices = {}
menu_entries[root .. ":Delay and Reverb:Blackhole"]()
check(statuses[#statuses]:find("no longer available", 1, true), "unavailable plugin message")
track.available_devices = saved

-- Browser window.
menu_entries["Main Menu:Tools:FX VST Selector:Open Browser..."]()
check(dialog and dialog.visible, "browser opens")
check(dialog.title:find("FX VST Selector 0.", 1, true), "title shows the version")

local function find_views(view, kind, found)
  found = found or {}
  if type(view) == "table" then
    if view.kind == kind then
      found[#found + 1] = view
    end
    for _, child in ipairs(view.children or {}) do
      find_views(child, kind, found)
    end
  end
  return found
end

local function type_text(text)
  for char in text:gmatch(".") do
    dialog.key_handler(dialog, { name = char, character = char, modifier_flags = {} })
  end
end
local function press(name)
  return dialog.key_handler(dialog, { name = name, modifier_flags = {} })
end

local buttons = find_views(dialog.content, "button")

-- No text may be wider than its view: Renoise would grow the view.
do
  local textfit = require("core.textfit")
  local too_wide = 0
  for _, kind in ipairs({ "button", "text" }) do
    for _, view in ipairs(find_views(dialog.content, kind)) do
      if type(view.width) == "number" and type(view.text) == "string"
        and textfit.width(view.text, view.font) > view.width then
        too_wide = too_wide + 1
        print("  too wide: " .. view.text)
      end
    end
  end
  check(too_wide == 0, "every text fits its view")
end
local texts = find_views(dialog.content, "text")
local function text_starting(prefix)
  for _, view in ipairs(texts) do
    if type(view.text) == "string" and view.text:sub(1, #prefix) == prefix then
      return view
    end
  end
end
local function button(text)
  for _, view in ipairs(buttons) do
    if view.text == text then
      return view
    end
  end
end

check(text_starting("35 of 35 plugins"), "all plugins listed")
do
  local listed = false
  for _, popup in ipairs(find_views(dialog.content, "popup")) do
    if popup.items[1] == "All categories" then
      for _, item in ipairs(popup.items) do
        listed = listed or item == "Uncategorized"
      end
    end
  end
  check(listed, "the category filter lists Uncategorized while a plugin has no category")
end
type_text("tape")
check(text_starting("2 of 35 plugins"), "typing filters the list")
local popups = find_views(dialog.content, "popup")
local tag_popup
for _, popup in ipairs(popups) do
  if popup.items[1] == "Filter by tag..." then
    tag_popup = popup
  end
end
local function pick(popup, text)
  for i, item in ipairs(popup.items) do
    if item == text then
      popup.notifier(i)
      return true
    end
  end
  return false
end
check(pick(tag_popup, "warmth"), "the tag filter lists the built-in tags in use")
check(text_starting("2 of 35 plugins"), "tape plugins tagged warmth")
check(tag_popup.value == 1, "the tag filter is ready for another tag")
check(button("warmth  x") ~= nil, "the chosen tag is a pill of the search")
press("down")
press("return")
check(track.devices[#track.devices] == "Audio/Effects/VST3/A2"
  or track.devices[song.selected_track_device_index] == "Audio/Effects/VST3/A2", "Enter inserts the selection")
button("Clear filters").notifier()
type_text("balckhole")
check(text_starting("No exact match: 1 of 35 plugins"), "a typo finds the closest plugin")
local inserted = #track.devices
press("return")
check(#track.devices == inserted + 1
  and track.devices[song.selected_track_device_index] == "Audio/Effects/VST3/A1", "Enter inserts the closest plugin")
type_text("zzz")
check(text_starting("No plugin matches these filters"), "empty state message")
press("back")
press("esc")
check(dialog.visible, "Esc clears the search first")
button("Clear filters").notifier()
check(text_starting("35 of 35 plugins"), "filters cleared")

-- Scroll, select and edit.
find_views(dialog.content, "scrollbar")[1].notifier(10)
for _, view in ipairs(buttons) do
  if view.align == "left" and view.text ~= "" then
    view.notifier()
    break
  end
end
do
  local selected, bold = 0, 0
  for _, view in ipairs(find_views(dialog.content, "button")) do
    if view.align == "left" then
      if view.color == "selected_button_back" then
        selected = selected + 1
      end
      if view.font == "bold" then
        bold = bold + 1
      end
    end
  end
  check(selected == 1, "exactly one row shows the selection color")
  check(bold == 0, "no row name uses a bold font, which would widen it")
end
local fields = find_views(dialog.content, "multiline_textfield")
fields[1].notifier("A new\ndescription")
fields[2].notifier("my note")
for _, popup in ipairs(popups) do
  if popup.items[1] == "No rating" then
    popup.notifier(5)
  elseif popup.items[1] == "Uncategorized" then
    popup.notifier(3)
  end
end
for _, view in ipairs(find_views(dialog.content, "text")) do
  check(view.text ~= "Needs", "no needs section")
end
check(button("Reset to catalog").active, "edited entry can be reset")
button("Reset to catalog").notifier()

-- The user's own tags, pills and colors.
do
  local function view_with_tooltip(kind, text)
    for _, view in ipairs(find_views(dialog.content, kind)) do
      if (view.tooltip or ""):find(text, 1, true) then
        return view
      end
    end
  end
  local function visible_pills(tag)
    local n, last = 0, nil
    for _, view in ipairs(find_views(dialog.content, "button")) do
      if view.text == tag .. "  x" and view.visible ~= false then
        n, last = n + 1, view
      end
    end
    return n, last
  end
  local new_tag = view_with_tooltip("textfield", "Type a new tag")
  local choose = view_with_tooltip("popup", "already use come first")

  button("Clear filters").notifier()
  type_text("balckhole")
  check(#choose.items > 100, "the default tags can be chosen")
  new_tag.notifier("Freeware")
  check(new_tag.value == "", "the field is empty again after adding a tag")
  new_tag.notifier("big hall, freeware")
  check(visible_pills("freeware") == 1 and visible_pills("big hall") == 1, "tags add up, without duplicates")
  new_tag.value = "vocals"
  button("Add").notifier()
  check(visible_pills("vocals") == 1, "the Add button adds the typed tag")
  local _, vocals = visible_pills("vocals")
  vocals.notifier()
  check(visible_pills("vocals") == 0 and visible_pills("freeware") == 1, "clicking a tag removes only that one")
  check(not pick(choose, "freeware"), "tags the plugin already has are not offered")

  -- Reuse a tag on another plugin.
  button("Clear filters").notifier()
  type_text("tape")
  check(pick(choose, "freeware"), "an existing tag can be chosen")
  check(visible_pills("freeware") == 1, "the chosen tag is added")
  button("Clear filters").notifier()
  check(pick(tag_popup, "freeware"), "own tags are in the tag filter")
  check(text_starting("2 of 35 plugins"), "both plugins carry the tag")
  check(pick(tag_popup, "big hall"), "a second tag can be added")
  check(text_starting("1 of 35 plugins"), "two tags are combined")

  button("Clear filters").notifier()
  type_text("freeware reverb")
  check(text_starting("1 of 35 plugins"), "own tag and type tag together")
  check(visible_pills("freeware") == 2 and visible_pills("reverb") == 1, "pills in the search and in the detail")
  local _, pill = visible_pills("freeware")
  check(type(pill.color) == "table", "an own tag has a color")
  for _, popup in ipairs(find_views(dialog.content, "popup")) do
    if popup.items[1] == "Automatic" then
      popup.notifier(7)
    end
  end
  local blue = 0
  for _, view in ipairs(find_views(dialog.content, "button")) do
    if view.visible and type(view.color) == "table" and view.color[1] == 66 and view.color[3] == 180 then
      blue = blue + 1
    end
  end
  check(blue >= 1, "chosen color is used")
  local _, reverb = visible_pills("reverb")
  reverb.notifier()
  check(visible_pills("reverb") == 0, "clicking a pill removes it from the search")

  -- Replace the main tag, then go back to the default.
  button("Clear filters").notifier()
  type_text("balckhole")
  local main_tag = view_with_tooltip("popup", "Known plugins have one by default")
  check(main_tag.items[main_tag.value] == "ambient reverb", "default main tag")
  pick(main_tag, "shimmer reverb")
  check(main_tag.items[main_tag.value] == "shimmer reverb" and button("Reset to catalog").active, "main tag replaced")
  pick(main_tag, "ambient reverb")
  check(main_tag.items[main_tag.value] == "ambient reverb" and not button("Reset to catalog").active, "default main tag is back")

  -- A plugin with the largest number of tags shows them all.
  button("Clear filters").notifier()
  type_text("balckhole")
  new_tag.notifier("a1,a2,a3,a4,a5,a6,a7,b1,b2,b3")
  check(visible_pills("b1") == 0 and visible_pills("a7") == 1, "nine tags at most, all shown")
  check(new_tag.active == false, "no more tag can be added")
  button("Clear filters").notifier()
end

-- The tags file changes elsewhere while the window is open.
do
  local json = require("core.json")
  local open = menu_entries["Main Menu:Tools:FX VST Selector:Open Browser..."]
  local function pill(text)
    for _, view in ipairs(find_views(dialog.content, "button")) do
      if view.text == text .. "  x" and view.visible ~= false then return view end
    end
  end
  type_text("mystery")
  check(pill("moved tag"), "the moved tag is shown")
  local key = "Effect|nobody|mystery box"
  local data = json.decode(read_text(tags_path))
  data.plugins[key].custom_tags = { "elsewhere" }
  data.plugins[key].tag = "fuzz"
  data.plugins["Instrument|a|b"] = { custom_tags = { "lead" } }
  write_text(tags_path, json.encode(data))
  check(not pill("elsewhere"), "nothing changes until the window is opened again")
  open()
  check(pill("elsewhere") and not pill("moved tag"), "opening again shows the change")
  check(button("Reset to catalog").active, "a main tag alone can be reset")
  data.plugins[key].custom_tags = { "elsewhere", "later" }
  write_text(tags_path, json.encode(data))
  pill("elsewhere").notifier()
  check(pill("later") and not pill("elsewhere"), "removing a tag keeps one added elsewhere")
  button("Reset to catalog").notifier()
  data = json.decode(read_text(tags_path))
  check(data.plugins[key].tag == nil and data.plugins[key].custom_tags[1] == "later",
    "reset drops the main tag and keeps own tags")
  check(not button("Reset to catalog").active, "nothing left to reset")
  check(data.plugins["Instrument|a|b"], "instrument entries are kept")

  -- A file that cannot be used: a message, and the tool still works.
  local good = read_text(tags_path)
  for _, text in ipairs({ "{ damaged", '{"version":2}' }) do
    write_text(tags_path, text)
    open()
    check(statuses[#statuses]:find("could not read the tags", 1, true), "a message in the status bar")
    check(pill("later"), "the tags already read are still shown")
    pill("later").notifier()
    check(statuses[#statuses]:find("could not save the tags", 1, true), "a refused change is reported")
    find_views(dialog.content, "multiline_textfield")[2].notifier("note " .. #text)
    check(read_text(user_path):find("note " .. #text, 1, true), "notes are still saved")
    local shown = #messages
    write_path = temp .. "selecta-smoke-export.json"
    read_path = write_path
    button("Export data").notifier()
    button("Import data").notifier()
    check(#messages == shown + 1 and messages[#messages]:find("Nothing was changed", 1, true), "the import is refused")
    check(read_text(tags_path) == text, "the file is left alone")
  end
  write_text(tags_path, good)
  open()
  button("Clear filters").notifier()
end

-- Columns: resize with the mouse, hide, and keep the choices.
do
  local json = require("core.json")
  local open = menu_entries["Main Menu:Tools:FX VST Selector:Open Browser..."]
  local function rack(event)
    for _, kind in ipairs({ "row", "column" }) do
      for _, view in ipairs(find_views(dialog.content, kind)) do
        for _, name in ipairs(view.mouse_events or {}) do
          if name == event then return view end
        end
      end
    end
  end
  local function mouse(view, type, x, y, button)
    return view.mouse_handler({ type = type, button = button or "left", position = { x = x, y = y or 5 } })
  end
  local function widths()
    local out = {}
    for _, child in ipairs(find_views(rack("drag"), "row")) do
      if child.visible ~= false and child ~= rack("drag") then
        out[#out + 1] = child.children[1].text .. " "
          .. child.children[1].width + (child.children[2].visible ~= false and child.children[2].width or 0)
      end
    end
    return table.concat(out, ", ")
  end
  local function saved() return json.decode(read_text(user_path)).settings.columns end
  local function choose_column(name)
    for _, entry in ipairs(menu.entries) do
      if entry.name == name then entry.invoke() end
    end
  end
  local header = rack("drag")
  check(widths() == "Name 200, Vendor 120, Category 150, Rating 52, Description 302", "default columns: " .. widths())
  -- The right edge of Vendor: 48 + 2 + 200 + 2 + 120.
  check(mouse(header, "down", 370) == nil, "the edge is grabbed")
  mouse(header, "drag", 340)
  check(widths() == "Name 200, Vendor 90, Category 150, Rating 52, Description 332", "dragging resizes: " .. widths())
  check(saved().widths.vendor == nil, "nothing is saved while dragging")
  mouse(header, "up", 340)
  check(saved().widths.vendor == 90, "the width is saved")
  check(mouse(header, "down", 300) ~= nil and mouse(header, "drag", 280) ~= nil, "elsewhere nothing is grabbed")
  mouse(header, "up", 280)
  mouse(header, "down", 100, 5, "right")
  check(menu and menu.entries[1].name == "Vendor" and menu.entries[1].selected, "a right click shows the menu")
  choose_column("Category")
  local function box(name)
    for _, view in ipairs(find_views(dialog.content, "checkbox")) do
      if view.tooltip == "Show the " .. name .. " column in the list" then return view end
    end
  end
  -- Like in Renoise, a click changes the value and then calls the notifier.
  local function click(name)
    local view = box(name)
    view.value = not view.value
    view.notifier(view.value)
  end
  check(box("Category").value == false and box("Vendor").value == true, "the boxes follow the menu")
  click("Category")
  check(widths() == "Name 200, Vendor 90, Category 150, Rating 52, Description 332", "a box shows a column")
  click("Category")
  check(widths() == "Name 200, Vendor 90, Rating 52, Description 484", "a column is hidden: " .. widths())
  check(saved().hidden.category == true, "the hidden column is saved")
  dialog:close()
  open()
  header = rack("drag")
  check(widths() == "Name 200, Vendor 90, Rating 52, Description 484", "the columns are remembered: " .. widths())
  check(box("Category").value == false and box("Rating").value == true, "the boxes are remembered")
  mouse(header, "double", 340)
  check(widths() == "Name 200, Vendor 120, Rating 52, Description 454", "a double click restores a width")

  -- Edit a description in the list.
  type_text("mystery")
  local body = rack("double")
  for _, view in ipairs(find_views(dialog.content, "column")) do
    if view.mouse_events then body = view end
  end
  local idle = tool.app_idle_observable
  idle.fire()
  local function editor()
    for _, view in ipairs(find_views(body, "textfield")) do
      if view.visible then return view end
    end
  end
  local function description()
    return json.decode(read_text(user_path)).plugins["nobody|mystery box"].overrides.description
  end
  check(mouse(body, "double", 100) ~= nil and not editor(), "a double click on a name edits nothing")
  check(mouse(body, "double", 600, 30) ~= nil and not editor(), "nor does an empty row")
  check(mouse(body, "double", 600) == nil and editor(), "a double click on a description edits it")
  idle.fire()
  local field = editor()
  check(field.edit_mode == true, "the field has the focus")
  field.value = "My own text"
  field.notifier("My own text")
  check(description() == "My own text" and not editor(), "the description is saved")
  idle.fire()
  check(idle.count() == 0, "no idle notifier after editing")
  mouse(body, "double", 600)
  idle.fire()
  check(editor().value == "My own text", "the current text is edited")
  editor().edit_mode = false
  idle.fire()
  check(not editor() and description() == "My own text", "Esc changes nothing")
  mouse(body, "double", 600)
  idle.fire()
  editor().value = "Typed"
  mouse(header, "down", 150)
  check(description() == "Typed", "the text is saved when something else is clicked")
  mouse(body, "double", 600)
  editor().notifier("")
  check(description() == nil, "an empty text brings the default back")
  mouse(body, "double", 600)
  dialog:close()
  idle.fire()
  open()
  idle.fire()
  check(idle.count() == 0 and not editor(), "closing the window ends the editing")

  click("Description")
  check(mouse(rack("drag"), "down", 370) == nil, "edges work without the description")
  mouse(rack("drag"), "up", 370)
  button("Reset columns").notifier()
  check(box("Category").value and box("Description").value, "every box is checked again")
  check(widths() == "Name 200, Vendor 120, Category 150, Rating 52, Description 302", "columns are reset")
  button("Clear filters").notifier()
end

-- Export, then import into the running tool.
write_path = temp .. "selecta-smoke-export.json"
read_path = write_path
button("Export data").notifier()
check(io.open(write_path, "rb") ~= nil, "export writes a file")
check(read_text(write_path):find("later", 1, true), "the export holds the tags")
do
  local json = require("core.json")
  local data = json.decode(read_text(tags_path))
  data.plugins["Effect|nobody|mystery box"] = nil
  data.plugins["Effect|someone|new"] = { custom_tags = { "added" } }
  write_text(tags_path, json.encode(data))
  button("Import data").notifier()
  data = json.decode(read_text(tags_path))
  check(prompt_text:find("tags", 1, true), "the question mentions the tags")
  check(data.plugins["Effect|nobody|mystery box"].custom_tags[1] == "later", "the import restores the tags")
  check(data.plugins["Effect|someone|new"] == nil, "the import replaces the tags")
  check(data.plugins["Instrument|a|b"], "the import keeps instrument entries")
  check(not read_text(user_path):find("custom_tags", 1, true), "imported tags do not go to the user data")
end
button("Rescan plugins").notifier()
read_path = "tool/manifest.xml"
button("Import data").notifier()
check(messages[#messages] and messages[#messages]:find("Could not import", 1, true), "bad import is refused")
os.remove(write_path)

press("esc")
check(not dialog.visible, "Esc closes the window")
check(tool.app_idle_observable.count() <= 1, "at most one pending idle notifier")
tool.app_idle_observable.fire()
check(tool.app_idle_observable.count() == 0, "no idle notifier while idle")

os.remove(user_path)
os.remove(tags_path)
os.remove(backup_path)
os.remove(tool.bundle_path .. "manifest.xml")

print(failures == 0 and "smoke test passed" or (failures .. " smoke checks failed"))
os.exit(failures == 0 and 0 or 1)
