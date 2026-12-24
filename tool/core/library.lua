--[[
  library.lua

  Pure Lua (no Renoise API calls): finds the default tag of a plugin in the
  tag library (data/tag_list.lua and data/tag_plugins.lua).
]]

local names = require("core.names")

local M = {}

-- Names shorter than this are too common to match without the vendor.
local MIN_NAME_ONLY = 8

-- Letters and digits only.
local function squash(s)
  return (names.fold(s):gsub("[^%w\128-\255]", ""))
end

--[[
  Key under which a plugin name is stored and looked up. Case, spaces,
  punctuation and versions are ignored, also in the middle of the name:
  "Ozone 12 Equalizer" and "Ozone 9 Equalizer" are the same plugin, and so
  are "UADx Studer A800" and "UAD Studer A800".
]]
function M.key(name)
  local s = names.normalize(name):gsub("^uadx? ", "")
  s = s:gsub("(%S) %d%d?%f[ ]", "%1")
  local key = squash(s)
  return (key ~= "") and key or names.fold(name)
end

local function same_vendor(a, b)
  a, b = squash(a), squash(b)
  return a ~= "" and b ~= "" and (a:find(b, 1, true) ~= nil or b:find(a, 1, true) ~= nil)
end

--[[
  Builds the lookup tables:
    tags     tag name -> { category, description }
    names    the tag names, in the order of the list
    plugins  key -> list of { vendor, tag, strict }
  Also returns the list of problems found (unknown tags, contradictions)
  and the number of plugin names.
]]
function M.build(tag_list, vendors)
  local index = { tags = {}, names = {}, plugins = {} }
  local problems, count = {}, 0
  for _, entry in ipairs(tag_list) do
    if index.tags[entry[1]] then
      problems[#problems + 1] = ("duplicate tag '%s'"):format(entry[1])
    end
    index.tags[entry[1]] = { category = entry[2], description = entry[3] }
    index.names[#index.names + 1] = entry[1]
  end
  for _, block in ipairs(vendors) do
    for line in block.list:gmatch("[^\r\n]+") do
      local tag, list = line:match("^%s*([^:]-):%s+(.*)$")
      if not tag or not index.tags[tag] then
        problems[#problems + 1] = ("%s: unknown tag in '%s'"):format(block.vendor, line)
      else
        for name in list:gmatch("[^;]+") do
          name = names.trim(name)
          local key = M.key(name)
          index.plugins[key] = index.plugins[key] or {}
          local known = nil
          for _, other in ipairs(index.plugins[key]) do
            if other.vendor == block.vendor then
              known = other
            end
          end
          if not known then
            count = count + 1
            table.insert(index.plugins[key], { vendor = block.vendor, tag = tag, strict = block.strict })
          elseif known.tag ~= tag then
            problems[#problems + 1] = ("%s: '%s' has two tags, %s and %s")
              :format(block.vendor, name, known.tag, tag)
          end
        end
      end
    end
  end
  return index, problems, count
end

--[[
  Finds a plugin. Returns { vendor, tag, strict } and whether the vendor is
  the right one, or nil.

  A plugin of another vendor only matches when its name is long enough, or
  when trust_name is true (the plugin is already known from the catalog).
]]
function M.find(index, name, vendor, trust_name)
  local key = M.key(name)
  local found = index.plugins[key]
  -- "Arturia Rev PLATE-140": the vendor may be part of the name.
  local prefix = squash(vendor)
  if not found and prefix ~= "" and #key > #prefix and key:sub(1, #prefix) == prefix then
    found = index.plugins[key:sub(#prefix + 1)]
  end
  if not found then
    return nil
  end
  for _, entry in ipairs(found) do
    if same_vendor(entry.vendor, vendor) then
      return entry, true
    end
  end
  for _, entry in ipairs(found) do
    if trust_name or (not entry.strict
      and (#key >= MIN_NAME_ONLY or vendor == "Unknown" or vendor == "")) then
      return entry, false
    end
  end
  return nil
end

M.same_vendor = same_vendor

return M
