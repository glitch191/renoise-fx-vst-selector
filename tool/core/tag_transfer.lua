--[[
  tag_transfer.lua

  Pure Lua (no Renoise API calls): moves the user's tags between the tags
  file (see tag_data.lua) and the layout of an exported file.

  An exported file, and a data file written before the tags file existed,
  hold the tags inside the user data (see merge.lua):
    plugins[id].custom_tags, plugins[id].overrides.tag, tag_colors
]]

local names = require("core.names")
local merge = require("core.merge")
local tag_data = require("core.tag_data")

local M = {}

M.KIND = "Effect"

function M.key(plugin_id)
  return tag_data.key(M.KIND, plugin_id)
end

-- The tags held by user data, in the layout of tag_data.lua, or nil when
-- there are none.
function M.extract(user)
  local data, any = tag_data.new(), false
  for id, entry in pairs(user.plugins) do
    if entry.custom_tags then
      tag_data.add_tags(data, M.key(id), entry.custom_tags)
      any = true
    end
    if entry.overrides.tag then
      tag_data.set_main_tag(data, M.key(id), entry.overrides.tag)
      any = true
    end
  end
  for tag, color in pairs(user.tag_colors or {}) do
    tag_data.set_color(data, tag, color)
    any = true
  end
  return any and data or nil
end

-- Remove the tags from user data.
function M.strip(user)
  user.tag_colors = nil
  for id, entry in pairs(user.plugins) do
    entry.custom_tags = nil
    entry.overrides.tag = nil
    merge.prune(user, id)
  end
end

-- A copy of the user data that also holds the tags, for an export.
function M.embed(user, data)
  local copy = merge.sanitize_user(user)
  M.strip(copy)
  local prefix = M.key("")
  for key, entry in pairs(data.plugins) do
    if key:sub(1, #prefix) == prefix then
      local id = key:sub(#prefix + 1)
      local item = copy.plugins[id] or { overrides = {} }
      item.custom_tags = entry.custom_tags
      item.overrides.tag = entry.tag
      copy.plugins[id] = item
    end
  end
  copy.tag_colors = data.tag_colors
  return copy
end

-- Add older tags to data. What data already holds wins. Returns the number
-- of tags left out because their plugin has the largest number of tags.
function M.merge(data, old)
  local left_out = 0
  for key, entry in pairs(old.plugins) do
    if entry.custom_tags then
      tag_data.add_tags(data, key, entry.custom_tags)
      local kept = {}
      for _, tag in ipairs(data.plugins[key].custom_tags) do
        kept[names.fold(tag)] = true
      end
      for _, tag in ipairs(entry.custom_tags) do
        if not kept[names.fold(tag)] then
          left_out = left_out + 1
        end
      end
    end
    local current = data.plugins[key]
    if entry.tag and not (current and current.tag) then
      tag_data.set_main_tag(data, key, entry.tag)
    end
  end
  for tag, color in pairs(old.tag_colors) do
    data.tag_colors[tag] = data.tag_colors[tag] or color
  end
  return left_out
end

-- Replace the tags of the effects and the colors. Other entries are kept.
function M.replace(data, new)
  local prefix = M.key("")
  for key in pairs(data.plugins) do
    if key:sub(1, #prefix) == prefix then
      data.plugins[key] = nil
    end
  end
  for key, entry in pairs(new.plugins) do
    data.plugins[key] = entry
  end
  data.tag_colors = new.tag_colors
end

return M
