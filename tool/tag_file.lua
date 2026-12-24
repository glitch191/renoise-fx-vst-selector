--[[
  tag_file.lua

  Reads and writes the tags file (see core/tag_data.lua). Uses only io and
  os, so it can be tested outside of Renoise.

  The file has its own folder next to the data folder of the tool:
    <Renoise configuration folder>/com.glitch191.PluginTags/tags.json

  Something else may change the file at any time. So nothing is written from
  an old copy: update() always reads the file again, makes one change, and
  writes the result. The folder and the file are created by the first change.
]]

local json = require("core.json")
local tag_data = require("core.tag_data")
local storage = require("storage")

local M = {}

M.FOLDER = "com.glitch191.PluginTags"
M.FILE_NAME = "tags.json"

local function read_file(path)
  local file = io.open(path, "rb")
  if not file then
    return nil
  end
  local text = file:read("*a")
  file:close()
  return text
end

-- Choose where the file lives. fallback_dir is used when the tool is not
-- installed in the usual place.
function M.init(bundle_path, fallback_dir)
  M.dir = storage.data_dir_from_bundle(bundle_path, M.FOLDER) or fallback_dir
  M.path = M.dir .. M.FILE_NAME
end

--[[
  Read the file. Never raises, never writes. Returns the data; a missing
  file gives empty data. A file that cannot be used gives nil and a message,
  so that it is never overwritten.
]]
function M.load()
  local text = read_file(M.path)
  if not text then
    return tag_data.new()
  end
  local decoded, err = json.decode(text)
  if decoded == nil then
    return nil, err or "the file is empty"
  end
  return tag_data.sanitize(decoded)
end

--[[
  Read the file again, call change(data) and write the result. Returns the
  new data, or nil and a message when nothing was saved.
]]
function M.update(change)
  local data, err = M.load()
  if not data then
    return nil, err
  end
  change(data)
  local ok, text = pcall(json.encode, data)
  if not ok then
    return nil, tostring(text)
  end
  if os.mkdir then
    pcall(os.mkdir, M.dir)
  end
  local file, open_err = io.open(M.path, "wb")
  if not file then
    return nil, tostring(open_err)
  end
  local written, write_err = file:write(text)
  file:close()
  if not written then
    return nil, tostring(write_err)
  end
  return data
end

return M
