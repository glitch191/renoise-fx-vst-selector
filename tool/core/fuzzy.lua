--[[
  fuzzy.lua

  Pure Lua (no Renoise API calls): approximate matching of a typed word,
  based on an edit distance.

  The distance is the optimal string alignment (OSA) variant of the
  Levenshtein distance: inserting, deleting or replacing a character, and
  swapping two neighbors, each cost 1.

  Texts must already be folded (lower case, no accents, see names.fold).
]]

local M = {}

-- Number of edits tolerated for a word of the given length.
function M.max_distance(length)
  if length <= 2 then
    return 0
  elseif length <= 5 then
    return 1
  end
  return 2
end

--[[
  Edit distance between a word and a text, or nil when above limit.

  mode:
    "whole"      the word against the whole text (default)
    "prefix"     the word against the closest beginning of the text
    "substring"  the word against the closest part of the text
]]
function M.distance(word, text, limit, mode)
  mode = mode or "whole"
  local m, n = #word, #text
  if m - n > limit or (mode == "whole" and n - m > limit) then
    return nil
  end

  -- Rows are the characters of the word, columns those of the text.
  local before, previous, current = nil, {}, {}
  for j = 0, n do
    previous[j] = (mode == "substring") and 0 or j
  end
  for i = 1, m do
    current = { [0] = i }
    local a = word:byte(i)
    local lowest = i
    for j = 1, n do
      local b = text:byte(j)
      local value = math.min(
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + (a == b and 0 or 1))
      if i > 1 and j > 1 and a == text:byte(j - 1) and word:byte(i - 1) == b then
        value = math.min(value, before[j - 2] + 1)
      end
      current[j] = value
      lowest = math.min(lowest, value)
    end
    if lowest > limit then
      return nil
    end
    before, previous = previous, current
  end

  local best = previous[n]
  if mode ~= "whole" then
    for j = 0, n do
      best = math.min(best, previous[j])
    end
  end
  return best <= limit and best or nil
end

-- Distance of a typed word to its closest entry in a list of words, or nil
-- when none is close enough. Longer words may also match the beginning
-- (4 letters or more) or any part (6 or more) of an entry, so that results
-- appear while typing and inside joined names ("ValhallaVintageVerb").
function M.closest(word, list)
  local limit = M.max_distance(#word)
  if limit == 0 then
    return nil
  end
  local mode = "whole"
  if #word >= 6 then
    mode = "substring"
  elseif #word >= 4 then
    mode = "prefix"
  end
  local best = nil
  for _, text in ipairs(list) do
    local found = M.distance(word, text, limit, mode)
    if found and (not best or found < best) then
      best = found
    end
  end
  return best
end

return M
