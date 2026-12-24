--[[
  FX VST Selector

  Helps to find the right effect plugin when adding one to a DSP chain:
  a "Load VST..." submenu in the DSP chain context menu (by category and
  by vendor) and a browser window with search, filters (category, tag,
  vendor, favorites, rating), descriptions and an editor.

  This file wires the pure logic (core/), the shipped data (data/), the
  user data (storage.lua), the tags file (tag_file.lua) and the Renoise API together.
]]

local grouping = require("core.grouping")
local merge = require("core.merge")
local menu_layout = require("core.menu_layout")
local library = require("core.library")
local json = require("core.json")
local tag_data = require("core.tag_data")
local tag_transfer = require("core.tag_transfer")
local storage = require("storage")
local tag_file = require("tag_file")
local tag_migration = require("tag_migration")
local tags_lib = require("core.tags")
local devices = require("devices")
local taxonomy = require("data.taxonomy")
local catalog = require("data.catalog")
local keywords = require("data.keywords")
local tag_library = library.build(require("data.tag_list"), require("data.tag_plugins"))

local TOOL_NAME = "FX VST Selector"
local TOOL_ID = "com.glitch191.RenoiseFxVstSelecta"
local MENU_LABEL = "Load VST..."
local MENU_ROOTS = { "DSP Chain:" .. MENU_LABEL, "DSP Device:" .. MENU_LABEL }
local MAIN_MENU = "Main Menu:Tools:" .. TOOL_NAME

local tool = renoise.tool()

-- Shared state and actions, used by this file and by the browser window.
local app = {
  name = TOOL_NAME,
  version = "",
  taxonomy = taxonomy,
  default_tags = tag_library.names,
  records = {},
  user = merge.new_user_data(),
  -- The user's tags (see core/tag_data.lua).
  tag_data = tag_data.new(),
  listeners = {},
}

local catalog_index = merge.index_catalog(catalog)
local last_infos = {}
local added_entries = {}
local rebuild_pending = false
local browser = nil

local function status(message)
  renoise.app():show_status(TOOL_NAME .. ": " .. message)
end

local function read_version()
  local file = io.open(tool.bundle_path .. "manifest.xml", "r")
  if not file then
    return ""
  end
  local text = file:read("*a")
  file:close()
  return text:match("<Version>%s*(.-)%s*</Version>") or ""
end

local function save_user()
  local ok, err = storage.save(app.user)
  if not ok then
    status("could not save your data (" .. tostring(err) .. ").")
  end
end

local function tags_status(action, err)
  status(("could not %s the tags in %s (%s)."):format(action, tag_file.path, tostring(err)))
end

-- Read the tags file again. When it cannot be used, the tags already read
-- are kept and the file is left alone. Tags still in the user data are moved
-- to the file first; until that works they are only shown. Returns whether
-- the tags changed, and whether the file could be used.
local function load_tags()
  local before = json.encode(app.tag_data)
  local moved, result = tag_migration.run(app.user)
  local data, err = tag_file.load()
  if data then
    app.tag_data = data
  end
  if not moved then
    tag_transfer.merge(app.tag_data, tag_transfer.extract(app.user))
    tags_status("move", result)
  elseif not data then
    tags_status("read", err)
  elseif result > 0 then
    renoise.app():show_warning(("%s\n\n%d of your tags did not fit in the tags file: a plugin can have %d tags.\n\n"
      .. "Your previous data is kept in:\n%s"):format(TOOL_NAME, result, tags_lib.MAX_TAGS,
      storage.dir .. tag_migration.BACKUP_NAME))
  end
  return json.encode(app.tag_data) ~= before, moved and data ~= nil
end

local function notify()
  for _, listener in ipairs(app.listeners) do
    listener()
  end
end

--------------------------------------------------------------------------------
-- Context menu

local function remove_menu_entries()
  for _, name in ipairs(added_entries) do
    if tool:has_menu_entry(name) then
      tool:remove_menu_entry(name)
    end
  end
  added_entries = {}
end

local function add_menu_entry(name, invoke, selected)
  if tool:has_menu_entry(name) then
    return
  end
  tool:add_menu_entry { name = name, invoke = invoke, selected = selected }
  added_entries[#added_entries + 1] = name
end

local function build_menus()
  remove_menu_entries()
  for _, root in ipairs(MENU_ROOTS) do
    for _, entry in ipairs(menu_layout.build(app.records, taxonomy, root, app.user.settings)) do
      local record = entry.record
      if entry.action == "insert" then
        add_menu_entry(entry.name, function() app.insert(record) end)
      elseif entry.action == "browser" then
        add_menu_entry(entry.name, function() app.open_browser() end)
      elseif entry.action == "rescan" then
        add_menu_entry(entry.name, function() app.rescan() end)
      elseif entry.action == "toggle" then
        local setting = entry.setting
        add_menu_entry(entry.name,
          function() app.set_setting(setting, not app.user.settings[setting]) end,
          function() return app.user.settings[setting] == true end)
      end
    end
  end
end

local function rebuild_menus_now()
  local ok, err = pcall(build_menus)
  if not ok then
    status("could not build the context menu (" .. tostring(err) .. ").")
  end
end

-- Menus are rebuilt on the next idle tick rather than immediately: a
-- rebuild may be requested from inside a menu entry of this same menu.
-- The idle notifier removes itself, so nothing runs while the tool is idle.
local function on_idle()
  if tool.app_idle_observable:has_notifier(on_idle) then
    tool.app_idle_observable:remove_notifier(on_idle)
  end
  rebuild_pending = false
  rebuild_menus_now()
end

local function schedule_menu_rebuild()
  if not rebuild_pending then
    rebuild_pending = true
    tool.app_idle_observable:add_notifier(on_idle)
  end
end

--------------------------------------------------------------------------------
-- Records

-- Recompute the records from the last scanned device list and user data.
local function update_records()
  local plugins = grouping.build(last_infos, app.user.settings.preferred_format)
  app.records = merge.resolve(plugins, catalog_index, app.user, taxonomy, keywords, tag_library,
    app.tag_data)
end

local function refresh()
  update_records()
  schedule_menu_rebuild()
  notify()
end

-- Read the device list again. Renoise gives no notification for a plugin
-- rescan, so this runs on every new song and from "Rescan Plugins".
function app.rescan(silent)
  local infos = devices.fetch_infos()
  if not infos then
    -- No song yet (early in startup): app_new_document will scan.
    return
  end
  last_infos = infos
  refresh()
  if not silent then
    status(("%d effect plugins found."):format(#app.records))
  end
end

--------------------------------------------------------------------------------
-- Actions

function app.insert(record)
  local settings = app.user.settings
  local ok, message = devices.insert(record, {
    at_end = settings.insert_at_end == true,
    open_editor = settings.open_editor == true,
  })
  if not ok then
    status(message)
    return false
  end
  merge.record_use(app.user, record.key, os.date("%Y-%m-%d %H:%M:%S"))
  save_user()
  refresh()
  status("inserted " .. record.name .. ".")
  return true
end

function app.set_field(record, field, value)
  merge.set_field(app.user, record.id, field, value)
  save_user()
  refresh()
end

-- Make one change to the tags file (see core/tag_data.lua).
local function change_tags(change)
  -- Tags that still have to move go first, so that they cannot undo the
  -- change later.
  if tag_migration.pending(app.user) then
    load_tags()
  end
  if not tag_migration.pending(app.user) then
    local data, err = tag_file.update(change)
    if data then
      app.tag_data = data
    else
      tags_status("save", err)
    end
  end
  refresh()
end

function app.add_tags(record, new)
  change_tags(function(data) tag_data.add_tags(data, tag_transfer.key(record.id), new) end)
end

function app.remove_tag(record, tag)
  change_tags(function(data) tag_data.remove_tag(data, tag_transfer.key(record.id), tag) end)
end

-- tag: "" for no main tag. Choosing the default again drops the replacement.
function app.set_main_tag(record, tag)
  if tag == record.default_tag then
    tag = nil
  end
  change_tags(function(data) tag_data.set_main_tag(data, tag_transfer.key(record.id), tag) end)
end

-- Choose the color of one of the user's own tags (nil: automatic).
function app.set_tag_color(tag, color)
  change_tags(function(data) tag_data.set_color(data, tag, color) end)
end

function app.reset(record)
  merge.reset(app.user, record.id)
  save_user()
  load_tags()
  local entry = app.tag_data.plugins[tag_transfer.key(record.id)]
  if entry and entry.tag then
    app.set_main_tag(record, record.default_tag)
  else
    refresh()
  end
end

function app.set_preferred_format(format)
  app.user.settings.preferred_format = (format == "VST") and "VST" or "VST3"
  save_user()
  refresh()
end

-- Turn one of the on/off options of the Options submenu on or off.
function app.set_setting(setting, enabled)
  app.user.settings[setting] = (enabled == true)
  save_user()
  refresh()
end

-- Save the settings changed by the browser window (its columns).
function app.save_settings()
  save_user()
end

-- Show plugins as "Vendor - Name" in the context menu.
function app.set_show_vendor(enabled)
  app.set_setting("show_vendor", enabled)
end

function app.export_data()
  local path = renoise.app():prompt_for_filename_to_write("json", "Export " .. TOOL_NAME .. " data")
  if not path or path == "" then
    return
  end
  -- The tags file may have changed since it was read.
  local changed, usable = load_tags()
  if changed then
    refresh()
  end
  local ok, err = storage.export(tag_transfer.embed(app.user, app.tag_data), path)
  if ok then
    status("data exported to " .. path .. (usable and ""
      or ". The tags file could not be used: check the tags in this export."))
  else
    renoise.app():show_error(("Could not export the data to:\n%s\n\n%s\n\nChoose a folder you can write to.")
      :format(path, tostring(err)))
  end
end

function app.import_data()
  local path = renoise.app():prompt_for_filename_to_read({ "*.json" }, "Import " .. TOOL_NAME .. " data")
  if not path or path == "" then
    return
  end
  local data, err = storage.import(path)
  if not data then
    renoise.app():show_error(("Could not import:\n%s\n\n%s\n\nChoose a file created with Export Data.")
      :format(path, tostring(err)))
    return
  end
  local choice = renoise.app():show_prompt("Import data",
    "Replace your current edits, notes, ratings and usage counters with the imported file?\n\n"
      .. "The tags of your effects and all tag colors are replaced too.",
    { "Replace", "Cancel" })
  if choice ~= "Replace" then
    return
  end
  -- The tags go first: when they cannot be written, nothing is imported.
  local new_tags = tag_transfer.extract(data) or tag_data.new()
  local saved, tags_err = tag_file.update(function(current) tag_transfer.replace(current, new_tags) end)
  if not saved then
    renoise.app():show_error(("Could not import:\n%s\n\nThe tags could not be saved in:\n%s\n\n%s\n\nNothing was changed.")
      :format(path, tag_file.path, tostring(tags_err)))
    return
  end
  tag_transfer.strip(data)
  app.tag_data = saved
  app.user = data
  save_user()
  refresh()
  status("data imported.")
end

function app.open_browser()
  if not browser then
    browser = require("browser")
    browser.init(app)
  end
  -- The tags file may have changed since the last time.
  local changed = load_tags()
  if #app.records == 0 then
    app.rescan(true)
  elseif changed then
    refresh()
  end
  browser.show()
end

--------------------------------------------------------------------------------
-- Startup

app.version = read_version()

storage.init(tool.bundle_path, TOOL_ID)
tag_file.init(tool.bundle_path, storage.dir)
do
  local data, warning = storage.load()
  app.user = data
  if warning then
    renoise.app():show_warning(TOOL_NAME .. "\n\n" .. warning)
  end
end
load_tags()

tool:add_menu_entry { name = MAIN_MENU .. ":Open Browser...", invoke = function() app.open_browser() end }
tool:add_menu_entry { name = MAIN_MENU .. ":Rescan Plugins", invoke = function() app.rescan() end }
tool:add_menu_entry { name = "--- " .. MAIN_MENU .. ":Export Data...", invoke = function() app.export_data() end }
tool:add_menu_entry { name = MAIN_MENU .. ":Import Data...", invoke = function() app.import_data() end }

-- Assignable in Renoise's preferences, Keys tab. The second binding only
-- fires while the DSP chain has the keyboard focus.
tool:add_keybinding {
  name = "Global:Tools:Open " .. TOOL_NAME .. " Browser",
  invoke = function() app.open_browser() end,
}
tool:add_keybinding {
  name = "DSPs Chain:Tools:Open " .. TOOL_NAME .. " Browser",
  invoke = function() app.open_browser() end,
}

local function on_song_available()
  app.rescan(true)
end

tool.tool_finished_loading_observable:add_notifier(on_song_available)
tool.app_new_document_observable:add_notifier(on_song_available)
