--[[
  tags.lua

  Pure Lua (no Renoise API calls): the tags of a plugin and how they are
  used in a search.

  A plugin has three kinds of tags:
    custom_tags  the user's own tags, any text ("freeware", "live set")
    types        what it is: its main tag ("fet compressor"), which has a
                 default (see data/tag_list.lua), then the tags of its
                 finer category ("compressor", see taxonomy.types)
    tags         needs ("warmth", "punch"), from the catalog

  In a search, each word or group of words that is a tag of some plugin
  becomes a tag condition (shown as a pill), the others stay free text.
  "freeware compressor" becomes (freeware) (compressor), "melda compressor"
  becomes melda (compressor).
]]

local names = require("core.names")
local palette = require("data.tag_colors")

local M = {}

M.MAX_LENGTH = 24
M.MAX_TAGS = 9
-- Built-in search tag: plugins that are Renoise favorites.
M.FAVORITES = "favorites"

--------------------------------------------------------------------------------
-- The user's own tags

-- Clean list of tags from a list, or from text separated by commas.
function M.clean(value)
  local parts = value
  if type(value) == "string" then
    parts = {}
    for part in value:gmatch("[^,;\r\n]+") do
      parts[#parts + 1] = part
    end
  end
  local result, seen = {}, {}
  if type(parts) == "table" then
    for _, part in ipairs(parts) do
      if type(part) == "string" and #result < M.MAX_TAGS then
        local tag = names.trim(part:gsub("[%c,;]", " "):gsub("%s+", " "):lower())
        -- Cut long tags without splitting a UTF-8 character.
        if #tag > M.MAX_LENGTH then
          tag = names.trim((tag:sub(1, M.MAX_LENGTH + 1):gsub("[%z\1-\127\194-\244][\128-\191]*$", "")))
        end
        local key = names.fold(tag)
        if tag ~= "" and not seen[key] then
          seen[key] = true
          result[#result + 1] = tag
        end
      end
    end
  end
  return result
end

-- Sorted list of the distinct tags the user gave to a list of records.
function M.custom_list(records)
  local seen, list = {}, {}
  for _, record in ipairs(records) do
    for _, tag in ipairs(record.custom_tags or {}) do
      local key = names.fold(tag)
      if not seen[key] then
        seen[key] = true
        list[#list + 1] = tag
      end
    end
  end
  table.sort(list, names.less)
  return list
end

--------------------------------------------------------------------------------
-- Colors

M.COLOR_NAMES = {}
local color_by_name = {}
for i, entry in ipairs(palette) do
  M.COLOR_NAMES[i] = entry[1]
  color_by_name[entry[1]] = { entry[2], entry[3], entry[4] }
end

function M.is_color(name)
  return color_by_name[name] ~= nil
end

-- { red, green, blue } of a tag: the color the user chose (chosen maps
-- folded tag to color name), or one derived from the tag's name.
function M.color(tag, chosen)
  local key = names.fold(tag)
  local rgb = color_by_name[(chosen or {})[key]]
  if not rgb then
    local sum = 0
    for i = 1, #key do
      sum = (sum * 31 + key:byte(i)) % 65521
    end
    rgb = color_by_name[M.COLOR_NAMES[sum % #M.COLOR_NAMES + 1]]
  end
  return rgb
end

--------------------------------------------------------------------------------
-- Tags in a search

local KINDS = { "custom_tags", "types", "tags" }

-- Every tag in use: folded tag -> { tag = <as shown>, custom = <boolean> }.
function M.known(records)
  local known = {}
  for _, record in ipairs(records) do
    for _, kind in ipairs(KINDS) do
      for _, tag in ipairs(record[kind] or {}) do
        local key = names.fold(tag)
        if not known[key] or kind == "custom_tags" then
          known[key] = { tag = tag, custom = kind == "custom_tags" }
        end
      end
    end
  end
  for _, word in ipairs({ "favorite", M.FAVORITES }) do
    known[word] = known[word] or { tag = M.FAVORITES, custom = false }
  end
  return known
end

--[[
  Split a query into its parts, in order:
    { text = <as typed>, word = <folded>, tag = <tag or nil>, custom = <boolean> }
  The longest tag wins: "clean up" is one tag, not two words.
]]
function M.parse(query, known)
  local typed, folded = {}, {}
  for word in tostring(query or ""):gmatch("%S+") do
    typed[#typed + 1] = word
    folded[#folded + 1] = names.fold(word)
  end
  local parts = {}
  local i = 1
  while i <= #typed do
    local size, match = 1, nil
    for n = #typed - i + 1, 1, -1 do
      match = known[table.concat(folded, " ", i, i + n - 1)]
      if match then
        size = n
        break
      end
    end
    parts[#parts + 1] = {
      text = table.concat(typed, " ", i, i + size - 1),
      word = table.concat(folded, " ", i, i + size - 1),
      tag = match and match.tag or nil,
      custom = match ~= nil and match.custom,
    }
    i = i + size
  end
  return parts
end

-- The query without one of its parts.
function M.without(parts, index)
  local kept = {}
  for i, part in ipairs(parts) do
    if i ~= index then
      kept[#kept + 1] = part.text
    end
  end
  return table.concat(kept, " ")
end

-- Whether a record carries a tag (any kind, ignoring case and accents).
function M.has(record, tag)
  local key = names.fold(tag)
  for _, kind in ipairs(KINDS) do
    for _, other in ipairs(record[kind] or {}) do
      if names.fold(other) == key then
        return true
      end
    end
  end
  return key == M.FAVORITES and record.is_favorite == true
end

-- Whether a record meets a tag condition of a search: it carries the tag,
-- or a word of its name starts with it, so that a plugin called "Color Box"
-- is never hidden from someone typing its name. A tag of several words also
-- matches a description that contains it: "tape delay".
function M.matches(record, tag)
  if M.has(record, tag) then
    return true
  end
  local folded = names.fold(tag)
  if folded:find(" ", 1, true) and (record.haystack or ""):find(folded, 1, true) then
    return true
  end
  local name = " " .. names.fold(record.name):gsub("[^%w\128-\255%-]+", " ")
  return name:find(" " .. names.fold(tag), 1, true) ~= nil
end

return M
