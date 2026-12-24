--[[
  columns.lua

  Pure Lua (no Renoise API calls): widths and visibility of the columns of
  the browser list.

  The list always has the same total width, so the window never changes size:
  the last visible column takes the room the others leave. The name column is
  always visible. The user's choices are kept in the settings:

    columns = { widths = { vendor = 90 }, hidden = { rating = true } }
]]

local M = {}

-- In order, with default and smallest widths in view units.
M.LIST = {
  { id = "name", label = "Name", width = 200, min = 80, fixed = true },
  { id = "vendor", label = "Vendor", width = 120, min = 50 },
  { id = "category", label = "Category", width = 150, min = 60 },
  { id = "rating", label = "Rating", width = 52, min = 44 },
  { id = "desc", label = "Description", width = 302, min = 80 },
}

-- Free space in front of each column.
M.SPACING = 2

M.TOTAL = 0
for _, column in ipairs(M.LIST) do
  M.TOTAL = M.TOTAL + column.width + M.SPACING
end

function M.new()
  return { widths = {}, hidden = {} }
end

-- A clean copy of saved choices. Never raises.
function M.sanitize(data)
  local clean = M.new()
  if type(data) == "table" then
    local widths = type(data.widths) == "table" and data.widths or {}
    local hidden = type(data.hidden) == "table" and data.hidden or {}
    for _, column in ipairs(M.LIST) do
      local width = widths[column.id]
      if type(width) == "number" and width >= column.min and width <= M.TOTAL then
        clean.widths[column.id] = math.floor(width)
      end
      if hidden[column.id] == true and not column.fixed then
        clean.hidden[column.id] = true
      end
    end
  end
  return clean
end

--[[
  The visible columns, in order: { id, label, min, width, left, last }.
  left is the distance from the left edge of the first column. Their widths
  and the spacing always add up to M.TOTAL.
]]
function M.layout(saved)
  local shown = {}
  for _, column in ipairs(M.LIST) do
    if not saved.hidden[column.id] then
      shown[#shown + 1] = {
        id = column.id, label = column.label, min = column.min,
        width = saved.widths[column.id] or column.width,
      }
    end
  end
  local last = shown[#shown]
  last.last = true
  local free = M.TOTAL - #shown * M.SPACING
  for i = 1, #shown - 1 do
    free = free - shown[i].width
  end
  -- Not enough room for the last column: the columns before it give some.
  for i = #shown - 1, 1, -1 do
    if free < last.min then
      local given = math.min(last.min - free, shown[i].width - shown[i].min)
      shown[i].width = shown[i].width - given
      free = free + given
    end
  end
  last.width = free
  local left = 0
  for _, column in ipairs(shown) do
    column.left = left
    left = left + column.width + M.SPACING
  end
  return shown
end

-- Change the width of a visible column, within the room there is. The last
-- one has no width of its own. Returns whether something changed.
function M.resize(saved, id, width)
  local shown = M.layout(saved)
  local target, room = nil, M.TOTAL - #shown * M.SPACING
  for _, column in ipairs(shown) do
    if column.last then
      room = room - column.min
    elseif column.id == id then
      target = column
    else
      room = room - column.width
    end
  end
  if not target then
    return false
  end
  width = math.floor(math.max(target.min, math.min(room, width)) + 0.5)
  if width == target.width then
    return false
  end
  target.width = width
  for _, column in ipairs(shown) do
    if not column.last then
      saved.widths[column.id] = column.width
    end
  end
  return true
end

-- Give a column its default width back.
function M.default_width(id)
  for _, column in ipairs(M.LIST) do
    if column.id == id then
      return column.width
    end
  end
end

-- Hide a column, or show it again.
function M.toggle(saved, id)
  for _, column in ipairs(M.LIST) do
    if column.id == id and not column.fixed then
      saved.hidden[id] = (not saved.hidden[id]) or nil
    end
  end
end

-- The column whose right edge is within reach of a position, or nil.
function M.edge_at(shown, x, reach)
  for _, column in ipairs(shown) do
    if not column.last and math.abs(x - (column.left + column.width)) <= reach then
      return column
    end
  end
  return nil
end

return M
