--[[
  search.lua

  Pure Lua filtering of plugin records (no Renoise API calls).
]]

local names = require("core.names")
local fuzzy = require("core.fuzzy")
local tags = require("core.tags")

local M = {}

local function split_words(text, list)
  for word in names.fold(text):gmatch("[^%s%p]+") do
    list[#list + 1] = word
  end
  return list
end

-- Words a typo is compared with: the plugin name first (also as one joined
-- word, so that "tapedelay" finds "Tape Delay"), then the vendor,
-- categories and needs. Descriptions and notes are left out: their many
-- words would bring unrelated plugins.
local function fuzzy_words(record)
  local name = split_words(record.name, {})
  name[#name + 1] = table.concat(name)
  local other = split_words(table.concat({
    record.vendor, record.category, record.sub, record.secondary,
    table.concat(record.tags, " "),
    table.concat(record.types or {}, " "),
    table.concat(record.custom_tags or {}, " "),
  }, " "), {})
  return { name = name, other = other }
end

-- How far a record is from a misspelled word: its edit distance, plus a
-- half when only the vendor, category or needs match. Nil when too far.
local function fuzzy_cost(words, token)
  local in_name = fuzzy.closest(token, words.name)
  local elsewhere = fuzzy.closest(token, words.other)
  if elsewhere then
    elsewhere = elsewhere + 0.5
  end
  if in_name and elsewhere then
    return math.min(in_name, elsewhere)
  end
  return in_name or elsewhere
end

--[[
  Returns the records that match every criterion, whether some query word
  was matched approximately, and the parts of the query (see tags.parse).

  Every part of the query must match. A part that is a tag of some plugin
  keeps the plugins that carry it, or whose name has a word starting with
  it. The other parts are free text.

  A free text word found as typed in at least one plugin is matched exactly.
  Only a word found nowhere is taken for a typo and matched by edit distance
  (see core/fuzzy.lua). Records keep their original order, except that
  with a typo the closest ones come first.

  criteria (all optional):
    query          tags, and words to be found in the name, vendor,
                   description, note, tags and categories, ignoring case
                   and accents
    category       category name; matches the primary or secondary category
    sub            sub-category name (used together with category)
    tag            any tag (need, type or the user's own)
    vendor         exact vendor name
    favorites_only boolean
    min_rating     1 to 5
    needs_review   boolean
]]
function M.filter(records, criteria)
  criteria = criteria or {}
  local parts = {}
  if (criteria.query or ""):find("%S") then
    parts = tags.parse(criteria.query, tags.known(records))
  end
  local tokens, query_tags = {}, {}
  for _, part in ipairs(parts) do
    if part.tag then
      query_tags[#query_tags + 1] = part.tag
    else
      tokens[#tokens + 1] = part.word
    end
  end
  local category = criteria.category
  local sub = criteria.sub
  local tag = criteria.tag
  local vendor = criteria.vendor
  local min_rating = criteria.min_rating or 0

  -- Words that appear in no plugin at all, whatever the other filters.
  local misspelled, any_misspelled = {}, false
  for _, token in ipairs(tokens) do
    local found = false
    for _, record in ipairs(records) do
      if record.haystack:find(token, 1, true) then
        found = true
        break
      end
    end
    if not found then
      misspelled[token] = true
      any_misspelled = true
    end
  end

  local result, costs, positions = {}, {}, {}
  for position, record in ipairs(records) do
    local keep = true
    local cost = 0

    if category and category ~= "" then
      if sub and sub ~= "" then
        keep = record.category == category and record.sub == sub
      else
        keep = record.category == category or record.secondary == category
      end
    end
    if keep and vendor and vendor ~= "" then
      keep = record.vendor == vendor
    end
    if keep and criteria.favorites_only then
      keep = record.is_favorite
    end
    if keep and min_rating > 0 then
      keep = record.rating >= min_rating
    end
    if keep and criteria.needs_review then
      keep = record.needs_review
    end
    if keep and tag and tag ~= "" then
      keep = tags.has(record, tag)
    end
    if keep then
      for _, query_tag in ipairs(query_tags) do
        if not tags.matches(record, query_tag) then
          keep = false
          break
        end
      end
    end
    if keep then
      local words = any_misspelled and fuzzy_words(record) or nil
      for _, token in ipairs(tokens) do
        if misspelled[token] then
          local token_cost = fuzzy_cost(words, token)
          if not token_cost then
            keep = false
            break
          end
          cost = cost + token_cost
        elseif not record.haystack:find(token, 1, true) then
          keep = false
          break
        end
      end
    end

    if keep then
      result[#result + 1] = record
      costs[record] = cost
      positions[record] = position
    end
  end

  if any_misspelled then
    table.sort(result, function(a, b)
      if costs[a] ~= costs[b] then
        return costs[a] < costs[b]
      end
      return positions[a] < positions[b]
    end)
  end
  return result, any_misspelled and #result > 0, parts
end

-- Sorted list of the distinct vendors of a record list.
function M.vendors(records)
  local seen, list = {}, {}
  for _, record in ipairs(records) do
    if not seen[record.vendor] then
      seen[record.vendor] = true
      list[#list + 1] = record.vendor
    end
  end
  table.sort(list, names.less)
  return list
end

return M
