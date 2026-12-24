--[[
  tag_migration.lua

  Moves the tags once from the user data file to the tags file (see
  tag_file.lua). Uses only io and os, so it can be tested outside of Renoise.

  The tags leave the user data only after the tags file was written and read
  back. Until then nothing is lost, and the move is tried again later. Once
  they have left it, there is nothing to move: a tag removed afterwards
  cannot come back.
]]

local json = require("core.json")
local tag_transfer = require("core.tag_transfer")
local storage = require("storage")
local tag_file = require("tag_file")

local M = {}

M.BACKUP_NAME = "userdata.before-tags-file.json"

-- Whether the user data still holds tags.
function M.pending(user)
  return tag_transfer.extract(user) ~= nil
end

-- Move the tags. Returns true and the number of tags left out (see
-- tag_transfer.merge), or false and a message.
function M.run(user)
  local old = tag_transfer.extract(user)
  if not old then
    return true, 0
  end
  local current, load_err = tag_file.load()
  if not current then
    return false, load_err
  end
  local copied, copy_err = storage.backup(M.BACKUP_NAME)
  if not copied then
    return false, "no backup: " .. tostring(copy_err)
  end
  -- Moving the tags without being able to remove them here would bring them
  -- back at the next start, so first check that the data file is writable.
  local writable, save_err = storage.save(user)
  if not writable then
    return false, save_err
  end

  local left_out = 0
  local data, err = tag_file.update(function(fresh)
    left_out = tag_transfer.merge(fresh, old)
  end)
  if not data then
    return false, err
  end
  local written = tag_file.load()
  if not written or json.encode(written) ~= json.encode(data) then
    return false, "the tags file was not written completely"
  end

  tag_transfer.strip(user)
  storage.save(user)
  return true, left_out
end

return M
