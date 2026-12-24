--[[
  tag_data.lua

  Pure Lua (no Renoise API calls): the tags chosen by the user, as they are
  stored in the tags file (see tag_file.lua).

    {
      version = 1,
      plugins = {
        ["Effect|vendor|name"] = {
          custom_tags = { "freeware", "live set" },
          tag = "tape delay",
        },
      },
      tag_colors = { freeware = "Blue" },
    }

  plugins      key: "Effect" or "Instrument", then names.plugin_id. Both
               fields are optional; an entry without any field is dropped.
    custom_tags  the user's own tags, clean (see tags.clean)
    tag          main tag that replaces the default one; "" for no main tag
  tag_colors   key: folded tag (names.fold); value: a name of
               data/tag_colors.lua. No entry means an automatic color.
]]

local names = require("core.names")
local tags = require("core.tags")

local M = {}

M.VERSION = 1

function M.new()
  return { version = M.VERSION, plugins = {}, tag_colors = {} }
end

function M.key(kind, plugin_id)
  return kind .. "|" .. plugin_id
end

-- A clean copy of decoded data, or nil and a message. Never raises.
function M.sanitize(data)
  if type(data) ~= "table" then
    return nil, "the data is not an object"
  end
  if type(data.version) ~= "number" then
    return nil, "the data version is missing"
  end
  if data.version > M.VERSION then
    return nil, "newer version"
  end
  local clean = M.new()
  if type(data.plugins) == "table" then
    for key, entry in pairs(data.plugins) do
      if type(key) == "string" and type(entry) == "table" then
        local item = {}
        local custom = type(entry.custom_tags) == "table" and tags.clean(entry.custom_tags) or {}
        if #custom > 0 then
          item.custom_tags = custom
        end
        if type(entry.tag) == "string" then
          item.tag = tags.clean(entry.tag)[1] or ""
        end
        if next(item) then
          clean.plugins[key] = item
        end
      end
    end
  end
  if type(data.tag_colors) == "table" then
    for tag, color in pairs(data.tag_colors) do
      if type(tag) == "string" and tags.is_color(color) then
        clean.tag_colors[tag] = color
      end
    end
  end
  return clean
end

-- Change the entry of a plugin, created or dropped as needed.
local function edit(data, key, change)
  local entry = data.plugins[key] or {}
  change(entry)
  data.plugins[key] = next(entry) and entry or nil
end

-- Add tags (a list, or text separated by commas) to a plugin.
function M.add_tags(data, key, new)
  edit(data, key, function(entry)
    local all = {}
    for _, list in ipairs({ entry.custom_tags or {}, tags.clean(new) }) do
      for _, tag in ipairs(list) do
        all[#all + 1] = tag
      end
    end
    all = tags.clean(all)
    entry.custom_tags = #all > 0 and all or nil
  end)
end

function M.remove_tag(data, key, tag)
  edit(data, key, function(entry)
    local rest = {}
    for _, other in ipairs(entry.custom_tags or {}) do
      if names.fold(other) ~= names.fold(tag) then
        rest[#rest + 1] = other
      end
    end
    entry.custom_tags = #rest > 0 and rest or nil
  end)
end

-- tag: the new main tag, "" for none, nil to go back to the default.
function M.set_main_tag(data, key, tag)
  edit(data, key, function(entry)
    entry.tag = tag
  end)
end

-- color: a color name, or nil for an automatic color.
function M.set_color(data, tag, color)
  data.tag_colors[names.fold(tag)] = color
end

return M
