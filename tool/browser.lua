--[[
  browser.lua

  The browser window: search, filters, result list, and a detail panel
  that also edits the selected plugin.

  ViewBuilder has no list view, so the list is a fixed number of rows built
  once; scrolling and filtering only change the content of those rows.

  Search: a Renoise text field reports its text only when editing ends, so
  typing is also caught by the window's key handler, which filters on every
  key press while no text field is being edited.

  Columns: dragging the right edge of a column in the header changes its
  width, a double click on the edge gives the default width back. The check
  boxes below the list, or a right click on the header, hide and show columns. A double
  click on a description edits it in the list.
]]

local search = require("core.search")
local merge = require("core.merge")
local textfit = require("core.textfit")
local names = require("core.names")
local tags_lib = require("core.tags")
local columns = require("core.columns")

local M = {}

-- Sizes in Renoise view units (scaled by Renoise's own GUI scaling).
-- The window stays under about 1250 x 600 units so that it fits a
-- 1920 x 1080 screen with Renoise's scaling at 150 %. The list shows as
-- many rows as the detail panel is tall.
local ROWS = 22
local W_INSERT = 48
-- Mark at the right edge of a column in the header, distance at which the
-- mouse grabs it, and smallest change of width while dragging.
local W_EDGE, EDGE_REACH, DRAG_STEP = 8, 8, 2
local W_DETAIL = 310
local W_LABEL = 84
local W_ADD = 40
-- Width available for a line of text in the detail panel.
local W_DETAIL_TEXT = W_DETAIL - 16
local SCROLLBAR_WIDTH = 16

-- Tags are shown as pills: buttons of a fixed number and width, because
-- Renoise buttons grow with their text and never shrink back.
local QUERY_PILLS = 5
-- The detail panel has room for every tag a plugin can have.
local PILL_COLUMNS = 3
local PILL_ROWS = math.ceil(tags_lib.MAX_TAGS / PILL_COLUMNS)
-- Shown after a tag that a click removes.
local REMOVE_MARK = "  x"
local W_PILL = 98

-- Room taken by a button's own border and padding around its text.
local BUTTON_PADDING = 22
-- Small margin kept free at the end of a text view.
local TEXT_PADDING = 4

local app
local vb, dialog
local views = {}
local rows = {}
local updating = false
-- The visible columns (see columns.layout) and their widths by id.
local layout, widths = {}, {}
-- The column being resized: { id, x, width }, or nil.
local drag = nil
-- The description being edited in the list: { record, row, text, focused }.
local editing = nil
local commit_edit

local state = {
  query = "",
  category_index = 1,
  parts = {},
  vendor = "",
  rating_index = 1,
  favorites_only = false,
  needs_review = false,
  results = {},
  fuzzy = false,
  offset = 0,
  selected_key = nil,
}

-- Filled in M.init from the taxonomy.
local category_filter_items, category_filter_map = {}, {}
local category_items, secondary_items = {}, {}
local vendor_items = { "All vendors" }
-- First item of the two tag lists, which act as "pick one to add it".
local FILTER_TAG, CHOOSE_TAG = "Filter by tag...", "Choose a tag..."
local NO_TAG = "None"
local tag_items, own_tag_items, main_tag_items = { FILTER_TAG }, { CHOOSE_TAG }, { NO_TAG }

local RATING_FILTER_ITEMS = { "Any rating", "1 star or more", "2 stars or more", "3 stars or more",
  "4 stars or more", "5 stars" }
local RATING_ITEMS = { "No rating", "*", "**", "***", "****", "*****" }

--------------------------------------------------------------------------------
-- Helpers

-- Show a text in a view without letting the view grow: Renoise views grow to
-- fit their text and never shrink back, which breaks the column alignment.
-- The text is shortened to the given width, with the full text as tooltip.
local function set_fitted(view, text, width, font, tooltip)
  local shown, shortened = textfit.fit(text, width, font)
  view.text = shown
  if tooltip ~= nil then
    view.tooltip = tooltip
  else
    view.tooltip = shortened and text or ""
  end
end

local function single_line(text)
  return (tostring(text or ""):gsub("%s+", " "))
end

local function is_open()
  return dialog ~= nil and dialog.visible
end

local function stars(rating)
  return rating > 0 and ("*"):rep(rating) or ""
end

local function category_label(record)
  if record.sub ~= "" then
    return record.category .. " / " .. record.sub
  end
  return record.category
end

local function index_of(list, value, default)
  for i, item in ipairs(list) do
    if item == value then
      return i
    end
  end
  return default
end

local function sub_items(category)
  local items = { "None" }
  for _, entry in ipairs(app.taxonomy.categories) do
    if entry.name == category then
      for _, sub in ipairs(entry.subs or {}) do
        items[#items + 1] = sub
      end
    end
  end
  return items
end

local function selected_record()
  if not state.selected_key then
    return nil
  end
  for _, record in ipairs(app.records) do
    if record.key == state.selected_key then
      return record
    end
  end
  return nil
end

local function selected_result_index()
  for i, record in ipairs(state.results) do
    if record.key == state.selected_key then
      return i
    end
  end
  return nil
end

-- Run a function that sets view values without triggering the notifiers.
local function quietly(fn)
  local was = updating
  updating = true
  local ok, err = pcall(fn)
  updating = was
  if not ok then
    error(err, 0)
  end
end

--------------------------------------------------------------------------------
-- Filtering and display

local function criteria()
  local filter = category_filter_map[state.category_index] or {}
  return {
    query = state.query,
    category = filter.category,
    sub = filter.sub,
    vendor = state.vendor,
    favorites_only = state.favorites_only,
    min_rating = state.rating_index - 1,
    needs_review = state.needs_review,
  }
end

local function clamp_offset()
  local max_offset = math.max(0, #state.results - ROWS)
  if state.offset > max_offset then
    state.offset = max_offset
  end
  if state.offset < 0 then
    state.offset = 0
  end
end

local function update_rows()
  commit_edit()
  for i = 1, ROWS do
    local row = rows[i]
    local record = state.results[state.offset + i]
    if record then
      local is_selected = record.key == state.selected_key
      row.insert.active = true
      row.name.active = true
      -- The selection is shown with the theme's selected button color, not
      -- with a bold font: a bold text is wider and would make Renoise grow
      -- the button for good, shifting the row.
      row.name.color = is_selected and "selected_button_back" or "button_back"
      set_fitted(row.name, record.name, widths.name - BUTTON_PADDING, nil,
        record.name .. (record.is_favorite and " (Renoise favorite)" or ""))
      set_fitted(row.vendor, record.vendor, (widths.vendor or 0) - TEXT_PADDING)
      set_fitted(row.category, category_label(record), (widths.category or 0) - TEXT_PADDING)
      row.rating.text = stars(record.rating)
      if record.description ~= "" then
        set_fitted(row.desc, record.description, (widths.desc or 0) - TEXT_PADDING, nil, record.description)
        row.desc.style = "normal"
      else
        set_fitted(row.desc, "No description yet", (widths.desc or 0) - TEXT_PADDING)
        row.desc.style = "disabled"
      end
    else
      row.insert.active = false
      row.name.active = false
      row.name.text = ""
      row.name.color = "button_back"
      row.name.tooltip = ""
      row.vendor.text = ""
      row.vendor.tooltip = ""
      row.category.text = ""
      row.category.tooltip = ""
      row.rating.text = ""
      row.desc.text = ""
      row.desc.tooltip = ""
    end
  end
end

local function update_scrollbar()
  quietly(function()
    local bar = views.scrollbar
    bar.value = 0
    bar.max = math.max(#state.results, ROWS)
    bar.pagestep = ROWS
    bar.value = state.offset
    bar.active = #state.results > ROWS
  end)
end

local function update_count()
  local total = #app.records
  local shown = #state.results
  if total == 0 then
    views.count.text = "No effect plugin found. Load a song, then use Rescan plugins."
  elseif shown == 0 then
    views.count.text = "No plugin matches these filters. Clear filters to see all."
  elseif state.fuzzy then
    views.count.text = ("No exact match: %d of %d plugins with a similar spelling, closest first")
      :format(shown, total)
  else
    views.count.text = ("%d of %d plugins"):format(shown, total)
  end
end

-- Show a tag in a pill button that removes it. The user's own tags have a
-- color, built-in tags keep the color of the Renoise theme.
local function set_pill(pill, tag, custom, tooltip)
  pill.visible = tag ~= nil
  if tag then
    local room = W_PILL - BUTTON_PADDING - textfit.width(REMOVE_MARK)
    pill.text = textfit.fit(tag, room) .. REMOVE_MARK
    pill.tooltip = tag .. ". " .. tooltip
    pill.color = custom and tags_lib.color(tag, app.tag_data.tag_colors) or "button_back"
  end
end

-- The tags found in the search. All of them count, even when there are more
-- than the pills can show.
local function update_query_pills()
  local shown = 0
  state.pill_parts = {}
  for index, part in ipairs(state.parts) do
    if part.tag and shown < QUERY_PILLS then
      shown = shown + 1
      state.pill_parts[shown] = index
      set_pill(views.query_pills[shown], part.tag, part.custom, "Click to remove it from the search.")
    end
  end
  for i = shown + 1, QUERY_PILLS do
    set_pill(views.query_pills[i], nil)
  end
end

local function has_own_tag(record, tag)
  for _, other in ipairs(record.custom_tags) do
    if names.fold(other) == names.fold(tag) then
      return true
    end
  end
  return false
end

local function update_detail()
  local record = selected_record()
  quietly(function()
    local has = record ~= nil
    views.d_insert.active = has
    views.d_reset.active = has and record.edited
    views.d_vendor.active = has
    views.d_category.active = has
    views.d_sub.active = has
    views.d_secondary.active = has
    views.d_main_tag.active = has
    views.d_rating.active = has
    views.d_description.active = has
    views.d_note.active = has
    local custom = has and record.custom_tags or {}
    for i, pill in ipairs(views.d_pills) do
      set_pill(pill, custom[i], true, "Click to remove it from this plugin.")
    end
    -- Adding a tag: a new one, or one already given to another plugin.
    local has_room = has and #custom < tags_lib.MAX_TAGS
    views.d_new_tag.value = ""
    views.d_new_tag.active = has_room
    views.d_add_tag.active = has_room
    own_tag_items = { CHOOSE_TAG }
    -- The user's own tags first, then the default ones.
    local offered = {}
    for _, list in ipairs({ tags_lib.custom_list(app.records), app.default_tags }) do
      for _, tag in ipairs(list) do
        local key = names.fold(tag)
        if not offered[key] and not (has and (record.tag == tag or has_own_tag(record, tag))) then
          offered[key] = true
          own_tag_items[#own_tag_items + 1] = tag
        end
      end
    end
    views.d_choose_tag.items = own_tag_items
    views.d_choose_tag.value = 1
    views.d_choose_tag.active = has_room and #own_tag_items > 1
    -- One color choice for each tag of the plugin.
    if index_of(custom, state.color_tag) == nil then
      state.color_tag = custom[1]
    end
    views.d_color_tag.items = (#custom > 0) and custom or { "No tag" }
    views.d_color_tag.value = index_of(custom, state.color_tag, 1)
    views.d_color_tag.active = #custom > 0
    views.d_color.active = #custom > 0
    views.d_color.value = 1
    if state.color_tag then
      local chosen = app.tag_data.tag_colors[names.fold(state.color_tag)]
      views.d_color.value = index_of(tags_lib.COLOR_NAMES, chosen, 0) + 1
    end

    if not has then
      views.d_name.text = "No plugin selected"
      set_fitted(views.d_info, "Select a plugin in the list to edit it.", W_DETAIL_TEXT)
      views.d_path.text = ""
      views.d_path.tooltip = ""
      views.d_vendor.value = ""
      views.d_main_tag.value = 1
      views.d_description.text = ""
      views.d_note.text = ""
      return
    end

    set_fitted(views.d_name, record.name, W_DETAIL_TEXT, "big")
    local formats = record.format
    for format in pairs(record.paths) do
      if format ~= record.format then
        formats = formats .. ", also " .. format
      end
    end
    local origin
    if record.guessed then
      origin = "Category guessed from name"
    elseif record.needs_review then
      origin = "Needs review"
    elseif record.edited then
      origin = "Edited by you"
    elseif record.in_catalog then
      origin = "From catalog"
    else
      origin = "Not in catalog"
    end
    local info = ("%s. %s.%s Used %d times."):format(
      formats, origin, record.is_favorite and " Favorite." or "", record.use_count)
    set_fitted(views.d_info, info, W_DETAIL_TEXT)
    set_fitted(views.d_path, record.path, W_DETAIL_TEXT, nil, record.path)

    views.d_vendor.value = record.vendor
    views.d_category.value = index_of(category_items, record.category, 1)
    local subs = sub_items(record.category)
    views.d_sub.items = subs
    views.d_sub.value = index_of(subs, record.sub, 1)
    views.d_secondary.value = index_of(secondary_items, record.secondary, 1)
    views.d_main_tag.value = index_of(main_tag_items, record.tag, 1)
    views.d_rating.value = record.rating + 1

    views.d_description.text = record.description
    views.d_note.text = record.note
  end)
end

-- The category filter lists "Uncategorized" only while some plugin has no
-- category, like the context menu. The current choice is kept when it
-- still exists.
local function update_category_filter()
  local current = category_filter_map[state.category_index] or {}
  category_filter_items = { "All categories" }
  category_filter_map = { {} }
  for _, category in ipairs(app.taxonomy.categories) do
    category_filter_items[#category_filter_items + 1] = category.name
    category_filter_map[#category_filter_map + 1] = { category = category.name }
    for _, sub in ipairs(category.subs or {}) do
      category_filter_items[#category_filter_items + 1] = category.name .. " / " .. sub
      category_filter_map[#category_filter_map + 1] = { category = category.name, sub = sub }
    end
  end
  for _, record in ipairs(app.records) do
    if record.category == app.taxonomy.uncategorized then
      category_filter_items[#category_filter_items + 1] = app.taxonomy.uncategorized
      category_filter_map[#category_filter_map + 1] = { category = app.taxonomy.uncategorized }
      break
    end
  end

  state.category_index = 1
  for i, entry in ipairs(category_filter_map) do
    if entry.category == current.category and entry.sub == current.sub then
      state.category_index = i
    end
  end
  if views.f_category then
    quietly(function()
      views.f_category.items = category_filter_items
      views.f_category.value = state.category_index
    end)
  end
end

local function update_vendor_filter()
  quietly(function()
    vendor_items = { "All vendors" }
    for _, vendor in ipairs(search.vendors(app.records)) do
      vendor_items[#vendor_items + 1] = vendor
    end
    local index = index_of(vendor_items, state.vendor, 1)
    if index == 1 then
      state.vendor = ""
    end
    views.f_vendor.items = vendor_items
    views.f_vendor.value = index
  end)
end

-- The tag list next to the filters: the user's own tags, then the built-in
-- ones that some plugin carries.
local function update_tag_filter()
  tag_items = { FILTER_TAG }
  for _, tag in ipairs(tags_lib.custom_list(app.records)) do
    tag_items[#tag_items + 1] = tag
  end
  local built_in = {}
  for _, entry in pairs(tags_lib.known(app.records)) do
    if not entry.custom and entry.tag ~= tags_lib.FAVORITES then
      built_in[#built_in + 1] = entry.tag
    end
  end
  table.sort(built_in, names.less)
  for _, tag in ipairs(built_in) do
    tag_items[#tag_items + 1] = tag
  end

  -- Choices for the main tag of a plugin: every known tag.
  main_tag_items = {}
  local seen = {}
  for _, list in ipairs({ app.default_tags, tag_items }) do
    for _, tag in ipairs(list) do
      if tag ~= FILTER_TAG and not seen[tag] then
        seen[tag] = true
        main_tag_items[#main_tag_items + 1] = tag
      end
    end
  end
  table.sort(main_tag_items, names.less)
  table.insert(main_tag_items, 1, NO_TAG)

  quietly(function()
    views.f_tag.items = tag_items
    views.f_tag.value = 1
    views.d_main_tag.items = main_tag_items
  end)
end

-- Filter again and redraw everything. keep_position keeps the scroll offset.
local function update_all(keep_position)
  state.results, state.fuzzy, state.parts = search.filter(app.records, criteria())
  if not keep_position then
    state.offset = 0
    if state.fuzzy then
      -- Results are sorted by closeness: Enter should insert the closest.
      state.selected_key = nil
    end
  end
  clamp_offset()
  if not selected_result_index() then
    local first = state.results[1]
    state.selected_key = first and first.key or nil
  end
  update_rows()
  update_scrollbar()
  update_count()
  update_query_pills()
  update_detail()
end

local function ensure_selected_visible()
  local index = selected_result_index()
  if not index then
    return
  end
  if index <= state.offset then
    state.offset = index - 1
  elseif index > state.offset + ROWS then
    state.offset = index - ROWS
  end
  clamp_offset()
end

local function select_index(index)
  if #state.results == 0 then
    return
  end
  index = math.max(1, math.min(#state.results, index))
  state.selected_key = state.results[index].key
  ensure_selected_visible()
  update_rows()
  update_scrollbar()
  update_detail()
end

local function set_query(text)
  state.query = text
  quietly(function()
    views.search.value = text
  end)
  update_all(false)
end

local function clear_filters()
  state.query = ""
  state.category_index = 1
  state.vendor = ""
  state.rating_index = 1
  state.favorites_only = false
  state.needs_review = false
  quietly(function()
    views.search.value = ""
    views.f_category.value = 1
    views.f_vendor.value = 1
    views.f_rating.value = 1
    views.f_favorites.value = false
    views.f_review.value = false
  end)
  update_all(false)
end

-- Add a tag to the search, unless it is already there.
local function search_tag(tag)
  for _, part in ipairs(state.parts) do
    if part.tag and names.fold(part.tag) == names.fold(tag) then
      return
    end
  end
  local query = names.trim(state.query)
  -- The final space lets the next typed letter start a new word.
  set_query((query == "" and tag or (query .. " " .. tag)) .. " ")
end

local function insert_selected()
  local record = selected_record()
  if record then
    app.insert(record)
  end
end

--------------------------------------------------------------------------------
-- Editing

local function edit(field, value)
  if updating then
    return
  end
  local record = selected_record()
  if record then
    app.set_field(record, field, value)
  end
end

-- Add one tag, or several separated by commas, to the selected plugin.
local function add_tags(text)
  local record = selected_record()
  local new = tags_lib.clean(text)
  if updating or not record or #new == 0 then
    return
  end
  -- The color choice below the tags follows the tag just added.
  state.color_tag = new[#new]
  app.add_tags(record, new)
end

local function remove_tag(index)
  local record = selected_record()
  if record and record.custom_tags[index] then
    app.remove_tag(record, record.custom_tags[index])
  end
end

--------------------------------------------------------------------------------
-- Columns

-- Give the header and the rows the widths of the current layout.
local function apply_columns()
  layout, widths = columns.layout(app.user.settings.columns), {}
  local last = {}
  for _, column in ipairs(layout) do
    widths[column.id] = column.width
    last[column.id] = column.last
  end
  -- Texts are removed first: a view cannot be narrower than its text.
  -- Columns that get narrower go first, so that the list never gets wider.
  for _, narrower in ipairs({ true, false }) do
    for _, column in ipairs(columns.LIST) do
      local id = column.id
      local width, cell = widths[id], views.header[id]
      if (not width or width <= cell.shown_width) == narrower then
        if width then
          local label_width = last[id] and width or width - W_EDGE
          cell.edge.visible = not last[id]
          cell.label.text = ""
          cell.label.width = label_width
          cell.label.text = textfit.fit(column.label, label_width - TEXT_PADDING, "bold")
        end
        cell.view.visible = width ~= nil
        for _, row in ipairs(rows) do
          row[id].text = ""
          if width then
            row[id].width = width
          end
          row[id].visible = width ~= nil
        end
        cell.shown_width = width or 0
      end
    end
  end
  quietly(function()
    for id, box in pairs(views.column_boxes) do
      box.value = widths[id] ~= nil
    end
  end)
end

local function change_columns()
  commit_edit()
  apply_columns()
  update_rows()
end

local function reset_columns()
  app.user.settings.columns = columns.new()
  change_columns()
  app.save_settings()
end

local function toggle_column(id)
  columns.toggle(app.user.settings.columns, id)
  change_columns()
  app.save_settings()
end

local function show_columns_menu()
  local entries = {}
  for _, column in ipairs(columns.LIST) do
    if not column.fixed then
      entries[#entries + 1] = {
        name = column.label,
        selected = not app.user.settings.columns.hidden[column.id],
        invoke = function() toggle_column(column.id) end,
      }
    end
  end
  entries[#entries + 1] = { name = "Reset columns", invoke = reset_columns }
  renoise.app():show_menu(dialog, entries)
end

-- Mouse events of the header. Positions are relative to the header, whose
-- left edge does not move while a column is resized.
local function on_header_mouse(event)
  local x = event.position.x - W_INSERT - columns.SPACING
  local saved = app.user.settings.columns
  if event.type == "down" and event.button == "right" then
    show_columns_menu()
    return nil
  elseif event.type == "down" and event.button == "left" then
    commit_edit()
    local column = columns.edge_at(layout, x, EDGE_REACH)
    drag = column and { id = column.id, x = x, width = column.width } or nil
    if drag then
      return nil
    end
  elseif event.type == "drag" and drag then
    local width = drag.width + x - drag.x
    if math.abs(width - widths[drag.id]) >= DRAG_STEP and columns.resize(saved, drag.id, width) then
      change_columns()
    end
    return nil
  elseif event.type == "up" and drag then
    drag = nil
    app.save_settings()
    return nil
  elseif event.type == "double" and event.button == "left" then
    drag = nil
    local column = columns.edge_at(layout, x, EDGE_REACH)
    if column then
      if columns.resize(saved, column.id, columns.default_width(column.id)) then
        change_columns()
      end
      app.save_settings()
      return nil
    end
  end
  return event
end

--------------------------------------------------------------------------------
-- Editing a description in the list

local check_edit

-- Leave the text field and save its text when it was changed.
local function finish_edit(text)
  if not editing then
    return
  end
  local done = editing
  editing = nil
  local idle = renoise.tool().app_idle_observable
  if idle:has_notifier(check_edit) then
    idle:remove_notifier(check_edit)
  end
  local row = rows[done.row]
  row.editor.visible = false
  row.desc.visible = widths.desc ~= nil
  text = single_line(text)
  if text ~= done.text then
    app.set_field(done.record, "description", text)
  end
end

-- Save what is being typed, before anything else changes the list. Leaving
-- the edit mode calls the notifier of the field when its text was changed.
commit_edit = function()
  if editing then
    local editor = rows[editing.row].editor
    editor.edit_mode = false
    finish_edit(editor.value)
  end
end

-- Runs on idle, only while a description is edited: gives the focus to the
-- field once the double click is over, then notices the end of the editing,
-- which has no notification when the text was not changed (Esc).
check_edit = function()
  if not editing then
    return
  end
  local editor = rows[editing.row].editor
  if not editing.focused then
    editing.focused = true
    editor.edit_mode = true
  elseif not editor.edit_mode or not is_open() then
    finish_edit(editor.value)
  end
end

local function start_edit(index)
  local record = state.results[state.offset + index]
  if not record then
    return
  end
  select_index(state.offset + index)
  local row = rows[index]
  editing = { record = record, row = index, text = record.description, focused = false }
  quietly(function()
    row.editor.value = record.description
  end)
  row.editor.width = widths.desc
  row.desc.visible = false
  row.editor.visible = true
  renoise.tool().app_idle_observable:add_notifier(check_edit)
end

-- The row whose description is at a position in the list, or nil.
local function description_row_at(position)
  local x = position.x - W_INSERT - columns.SPACING
  local index = math.floor(position.y / (renoise.ViewBuilder.DEFAULT_CONTROL_HEIGHT + 1)) + 1
  for _, column in ipairs(layout) do
    if column.id == "desc" and x >= column.left and x <= column.left + column.width
      and index >= 1 and index <= ROWS then
      return index
    end
  end
  return nil
end

--------------------------------------------------------------------------------
-- Keyboard

local function drop_last_char(text)
  -- Remove one UTF-8 character.
  return (text:gsub("[%z\1-\127\194-\244][\128-\191]*$", ""))
end

local function key_handler(dlg, key)
  local flags = key.modifier_flags or {}
  local plain = not (flags.control or flags.alt or flags.meta)

  if key.name == "esc" then
    if state.query ~= "" then
      set_query("")
    else
      dlg:close()
    end
    return nil
  elseif key.name == "return" then
    insert_selected()
    return nil
  elseif key.name == "up" then
    select_index((selected_result_index() or 1) - 1)
    return nil
  elseif key.name == "down" then
    select_index((selected_result_index() or 0) + 1)
    return nil
  elseif key.name == "prior" then
    select_index((selected_result_index() or 1) - ROWS)
    return nil
  elseif key.name == "next" then
    select_index((selected_result_index() or 0) + ROWS)
    return nil
  elseif key.name == "back" and plain then
    set_query(drop_last_char(state.query))
    return nil
  elseif plain and key.character and key.character ~= "" and not key.character:find("%c") then
    set_query(state.query .. key.character)
    return nil
  end
  -- Anything else goes back to Renoise (global shortcuts keep working).
  return key
end

--------------------------------------------------------------------------------
-- View construction

local function label(text, width)
  return vb:text { text = text, width = width or W_LABEL }
end

local function build_filters()
  views.search = vb:textfield {
    width = 240,
    tooltip = "Search in names, vendors, descriptions, notes and tags. All words must match. "
      .. "Words that are tags become pills: freeware compressor lists the plugins with both tags. "
      .. "Typos are tolerated.",
    notifier = function(value)
      if not updating then
        state.query = value
        update_all(false)
      end
    end,
  }
  views.f_category = vb:popup {
    width = 220, items = category_filter_items,
    notifier = function(index)
      if not updating then
        state.category_index = index
        update_all(false)
      end
    end,
  }
  views.f_tag = vb:popup {
    width = 130, items = tag_items,
    tooltip = "Adds a tag to the search. Pick several to combine them.",
    notifier = function(index)
      if not updating and index > 1 then
        local tag = tag_items[index]
        quietly(function()
          views.f_tag.value = 1
        end)
        search_tag(tag)
      end
    end,
  }
  views.f_vendor = vb:popup {
    width = 170, items = vendor_items,
    notifier = function(index)
      if not updating then
        state.vendor = (index > 1) and vendor_items[index] or ""
        update_all(false)
      end
    end,
  }
  views.f_rating = vb:popup {
    width = 120, items = RATING_FILTER_ITEMS,
    notifier = function(index)
      if not updating then
        state.rating_index = index
        update_all(false)
      end
    end,
  }
  views.f_favorites = vb:checkbox {
    notifier = function(value)
      if not updating then
        state.favorites_only = value
        update_all(false)
      end
    end,
  }
  views.f_review = vb:checkbox {
    notifier = function(value)
      if not updating then
        state.needs_review = value
        update_all(false)
      end
    end,
  }
  views.count = vb:text { text = "", width = 420 }
  views.query_pills = {}
  local count_row = vb:row { spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING, views.count }
  for i = 1, QUERY_PILLS do
    local pill = vb:button {
      text = "", width = W_PILL, visible = false,
      notifier = function()
        local index = (state.pill_parts or {})[i]
        if index then
          local rest = tags_lib.without(state.parts, index)
          set_query(rest ~= "" and (rest .. " ") or "")
        end
      end,
    }
    views.query_pills[i] = pill
    count_row:add_child(pill)
  end

  return vb:column {
    spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING,
    vb:row {
      spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING,
      vb:row {
        label("Search", 44),
        views.search,
        vb:button { text = "Clear", notifier = function() set_query("") end },
      },
      vb:text {
        style = "disabled",
        text = "Type to search, Up and Down to select, Enter to insert, Esc to clear or close.",
      },
    },
    vb:row {
      spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING,
      views.f_category,
      views.f_tag,
      views.f_vendor,
      views.f_rating,
      vb:row { views.f_favorites, vb:text { text = "Favorites only" } },
      vb:row { views.f_review, vb:text { text = "Needs review" } },
      vb:button { text = "Clear filters", notifier = clear_filters },
    },
    count_row,
  }
end

local function build_list()
  local list = vb:column { spacing = 1 }

  local header = vb:row {
    spacing = columns.SPACING,
    mouse_events = { "down", "drag", "up", "double" },
    mouse_handler = on_header_mouse,
    vb:space { width = W_INSERT },
  }
  views.header = {}
  for _, column in ipairs(columns.LIST) do
    local cell = {
      label = vb:text { text = "", font = "bold", width = column.width - W_EDGE },
      edge = vb:text {
        text = "|", style = "disabled", width = W_EDGE, cursor = "resize_horizontal",
        tooltip = "Drag to change the width of the column. Double-click for the default width.",
      },
      shown_width = column.width,
    }
    cell.view = vb:row { cell.label, cell.edge }
    views.header[column.id] = cell
    header:add_child(cell.view)
  end
  views.header.desc.label.tooltip = "Double-click a description to edit it. An empty text brings the default one back."
  list:add_child(header)

  local body = vb:column {
    spacing = 1,
    mouse_events = { "double" },
    mouse_handler = function(event)
      local index = event.type == "double" and event.button == "left" and description_row_at(event.position)
      if index and state.results[state.offset + index] then
        start_edit(index)
        return nil
      end
      return event
    end,
  }
  list:add_child(body)

  for i = 1, ROWS do
    local row = {}
    row.insert = vb:button {
      text = "Insert", width = W_INSERT,
      tooltip = "Insert this plugin after the selected device",
      notifier = function()
        local record = state.results[state.offset + i]
        if record then
          state.selected_key = record.key
          app.insert(record)
        end
      end,
    }
    row.name = vb:button {
      text = "", width = columns.default_width("name"), align = "left",
      notifier = function()
        if state.results[state.offset + i] then
          select_index(state.offset + i)
        end
      end,
    }
    for _, id in ipairs({ "vendor", "category", "rating", "desc" }) do
      row[id] = vb:text { text = "", width = columns.default_width(id) }
    end
    row.editor = vb:textfield {
      width = columns.default_width("desc"), visible = false,
      notifier = function(value)
        if not updating then
          finish_edit(value)
        end
      end,
    }
    rows[i] = row
    body:add_child(vb:row {
      spacing = columns.SPACING,
      row.insert, row.name, row.vendor, row.category, row.rating, row.desc, row.editor,
    })
  end

  views.scrollbar = vb:scrollbar {
    width = SCROLLBAR_WIDTH,
    height = (ROWS + 1) * (renoise.ViewBuilder.DEFAULT_CONTROL_HEIGHT + 1),
    min = 0, max = ROWS, pagestep = ROWS, step = 1, value = 0,
    notifier = function(value)
      if not updating then
        state.offset = value
        clamp_offset()
        update_rows()
      end
    end,
  }

  return vb:row {
    background = "group",
    margin = renoise.ViewBuilder.DEFAULT_CONTROL_MARGIN,
    spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING,
    list,
    views.scrollbar,
  }
end

local function build_detail()
  local field_width = W_DETAIL - W_LABEL - 2 * renoise.ViewBuilder.DEFAULT_CONTROL_MARGIN

  -- The sub-category row is only shown when the taxonomy uses sub-categories.
  local has_subs = false
  for _, category in ipairs(app.taxonomy.categories) do
    has_subs = has_subs or #(category.subs or {}) > 0
  end

  views.d_name = vb:text { text = "", font = "big", width = W_DETAIL - 8 }
  views.d_info = vb:text { text = "", width = W_DETAIL - 8 }
  views.d_path = vb:text { text = "", style = "disabled", width = W_DETAIL - 8 }

  views.d_vendor = vb:textfield {
    width = field_width,
    notifier = function(value) edit("vendor", value) end,
  }
  views.d_category = vb:popup {
    width = field_width, items = category_items,
    notifier = function(index)
      if updating then
        return
      end
      local record = selected_record()
      if record then
        -- A sub-category belongs to its category: clear it on change.
        merge.set_field(app.user, record.id, "sub", "")
        app.set_field(record, "category", category_items[index])
      end
    end,
  }
  views.d_sub = vb:popup {
    width = field_width, items = { "None" },
    notifier = function(index)
      edit("sub", (index > 1) and views.d_sub.items[index] or "")
    end,
  }
  views.d_secondary = vb:popup {
    width = field_width, items = secondary_items,
    notifier = function(index)
      edit("secondary", (index > 1) and secondary_items[index] or "")
    end,
  }
  views.d_main_tag = vb:popup {
    width = field_width, items = main_tag_items,
    tooltip = "What the plugin is. Known plugins have one by default: choose another one to replace it.",
    notifier = function(index)
      local record = selected_record()
      if updating or not record then
        return
      end
      app.set_main_tag(record, (index > 1) and main_tag_items[index] or "")
    end,
  }
  views.d_rating = vb:popup {
    width = field_width, items = RATING_ITEMS,
    notifier = function(index) edit("rating", index - 1) end,
  }

  -- The user's own tags: one pill per tag, a field to add a new one, a list
  -- to reuse one, and the choice of their colors.
  views.d_pills = {}
  local pill_grid = vb:column { spacing = 1 }
  for _ = 1, PILL_ROWS do
    -- The empty space keeps the height of a row without any tag, so that
    -- the fields below do not move from one plugin to the next.
    local pill_row = vb:row {
      spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING,
      vb:space { width = 1, height = renoise.ViewBuilder.DEFAULT_CONTROL_HEIGHT },
    }
    for _ = 1, PILL_COLUMNS do
      local i = #views.d_pills + 1
      local pill = vb:button {
        text = "", width = W_PILL, visible = false,
        notifier = function() remove_tag(i) end,
      }
      views.d_pills[i] = pill
      pill_row:add_child(pill)
    end
    pill_grid:add_child(pill_row)
  end
  views.d_new_tag = vb:textfield {
    width = field_width - W_ADD,
    tooltip = "Type a new tag, for example freeware, then press Enter",
    notifier = add_tags,
  }
  views.d_add_tag = vb:button {
    text = "Add", width = W_ADD,
    tooltip = "Add this tag to the plugin",
    -- Leaving the field already adds its text; this covers the other case.
    notifier = function() add_tags(views.d_new_tag.value) end,
  }
  views.d_choose_tag = vb:popup {
    width = field_width, items = { CHOOSE_TAG },
    tooltip = "Add a tag from the list: the ones you already use come first",
    notifier = function(index)
      if not updating and index > 1 then
        add_tags(own_tag_items[index])
      end
    end,
  }
  local color_items = { "Automatic" }
  for _, color in ipairs(tags_lib.COLOR_NAMES) do
    color_items[#color_items + 1] = color
  end
  views.d_color_tag = vb:popup {
    width = field_width / 2, items = { "No tag" },
    tooltip = "Tag to choose a color for",
    notifier = function(index)
      local record = selected_record()
      if not updating and record then
        state.color_tag = record.custom_tags[index]
        update_detail()
      end
    end,
  }
  views.d_color = vb:popup {
    width = field_width / 2, items = color_items,
    tooltip = "Color of this tag, for every plugin",
    notifier = function(index)
      if not updating and state.color_tag then
        app.set_tag_color(state.color_tag, tags_lib.COLOR_NAMES[index - 1])
      end
    end,
  }

  views.d_description = vb:multiline_textfield {
    width = W_DETAIL - 8, height = 40,
    tooltip = ("What the plugin does and when to use it (%d characters at most)"):format(merge.MAX_DESCRIPTION),
    notifier = function(value) edit("description", single_line(value)) end,
  }
  views.d_note = vb:multiline_textfield {
    width = W_DETAIL - 8, height = 40,
    tooltip = "Your own note, for example: perfect on vocals",
    notifier = function(value) edit("note", single_line(value)) end,
  }

  views.d_insert = vb:button {
    text = "Insert", width = 90, height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
    notifier = insert_selected,
  }
  views.d_reset = vb:button {
    text = "Reset to catalog", width = 120, height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
    tooltip = "Drop your edits of the catalog fields and of the main tag. Your note, rating and own tags are kept.",
    notifier = function()
      local record = selected_record()
      if record then
        app.reset(record)
      end
    end,
  }

  return vb:column {
    background = "group",
    margin = renoise.ViewBuilder.DEFAULT_CONTROL_MARGIN,
    spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING,
    width = W_DETAIL,
    views.d_name,
    views.d_info,
    views.d_path,
    vb:row { label("Vendor"), views.d_vendor },
    vb:row { label("Category"), views.d_category },
    vb:row { visible = has_subs, label("Sub-category"), views.d_sub },
    vb:row { label("Also in"), views.d_secondary },
    vb:row { label("Main tag"), views.d_main_tag },
    vb:row { label("Rating"), views.d_rating },
    vb:row {
      vb:text { text = "My tags", font = "bold", width = W_LABEL },
      vb:text { text = "Click a tag to remove it.", style = "disabled" },
    },
    pill_grid,
    vb:row { label("New tag"), views.d_new_tag, views.d_add_tag },
    vb:row { label("Existing tag"), views.d_choose_tag },
    vb:row { label("Tag color"), views.d_color_tag, views.d_color },
    vb:text { text = "Description", font = "bold" },
    views.d_description,
    vb:text { text = "My note", font = "bold" },
    views.d_note,
    vb:row { spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING, views.d_insert, views.d_reset },
  }
end

local function build_footer()
  views.format = vb:popup {
    width = 70, items = { "VST3", "VST" },
    value = (app.user.settings.preferred_format == "VST") and 2 or 1,
    tooltip = "Build to insert when a plugin is installed as both VST3 and VST",
    notifier = function(index)
      if not updating then
        app.set_preferred_format(index == 2 and "VST" or "VST3")
      end
    end,
  }
  views.show_vendor = vb:checkbox {
    value = app.user.settings.show_vendor == true,
    tooltip = "Show plugins as Vendor - Name in the Load VST... context menu",
    notifier = function(value)
      if not updating then
        app.set_show_vendor(value)
      end
    end,
  }
  -- One check box per column that can be hidden.
  views.column_boxes = {}
  local column_row = vb:row {
    spacing = renoise.ViewBuilder.DEFAULT_CONTROL_SPACING,
    vb:text { text = "Columns" },
  }
  for _, column in ipairs(columns.LIST) do
    if not column.fixed then
      local box = vb:checkbox {
        value = true,
        tooltip = ("Show the %s column in the list"):format(column.label),
        notifier = function()
          if not updating then
            toggle_column(column.id)
          end
        end,
      }
      views.column_boxes[column.id] = box
      column_row:add_child(box)
      column_row:add_child(vb:text { text = column.label })
    end
  end
  return vb:row {
    spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING,
    vb:button { text = "Rescan plugins", height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
      notifier = function() app.rescan() end },
    vb:button { text = "Export data", height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
      notifier = function() app.export_data() end },
    vb:button { text = "Import data", height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
      notifier = function() app.import_data() end },
    vb:row { vb:text { text = "Preferred format" }, views.format },
    vb:row { views.show_vendor, vb:text { text = "Vendor names in the context menu" } },
    column_row,
    vb:button { text = "Reset columns", height = renoise.ViewBuilder.DEFAULT_DIALOG_BUTTON_HEIGHT,
      tooltip = "Show all columns with their default widths",
      notifier = reset_columns },
  }
end

local function build_content()
  vb = renoise.ViewBuilder()
  views, rows = {}, {}
  return vb:column {
    margin = renoise.ViewBuilder.DEFAULT_DIALOG_MARGIN,
    spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING,
    build_filters(),
    vb:row {
      spacing = renoise.ViewBuilder.DEFAULT_DIALOG_SPACING,
      build_list(),
      build_detail(),
    },
    build_footer(),
  }
end

--------------------------------------------------------------------------------
-- Public

-- Called by the tool whenever the records change.
local function on_records_changed()
  if not is_open() then
    return
  end
  commit_edit()
  apply_columns()
  update_category_filter()
  update_vendor_filter()
  update_tag_filter()
  quietly(function()
    views.format.value = (app.user.settings.preferred_format == "VST") and 2 or 1
    views.show_vendor.value = app.user.settings.show_vendor == true
  end)
  update_all(true)
end

function M.init(application)
  app = application

  -- The editor keeps "Uncategorized" as its first choice: it is how a
  -- plugin is taken out of every group.
  category_items = { app.taxonomy.uncategorized }
  secondary_items = { "None" }
  for _, category in ipairs(app.taxonomy.categories) do
    category_items[#category_items + 1] = category.name
    secondary_items[#secondary_items + 1] = category.name
  end
  update_category_filter()

  table.insert(app.listeners, on_records_changed)
end

function M.show()
  if is_open() then
    dialog:show()
    return
  end

  commit_edit()
  drag = nil
  update_category_filter()
  local content = build_content()
  apply_columns()
  -- Restore the filters of the previous session of the window.
  quietly(function()
    views.search.value = state.query
    views.f_category.items = category_filter_items
    views.f_category.value = state.category_index
    views.f_rating.value = state.rating_index
    views.f_favorites.value = state.favorites_only
    views.f_review.value = state.needs_review
  end)
  update_vendor_filter()
  update_tag_filter()
  update_all(false)

  local title = app.name
  if app.version ~= "" then
    title = title .. " " .. app.version
  end
  dialog = renoise.app():show_custom_dialog(title, content, key_handler)
end

return M
