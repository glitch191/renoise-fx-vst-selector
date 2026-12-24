--[[
  Tests for the pure logic modules. Run from the repository root with a
  standalone Lua 5.1 compatible interpreter:

    luajit tests/run.lua

  All plugin lists used here are made up for the tests.
]]

package.path = "tool/?.lua;" .. package.path

local names = require("core.names")
local grouping = require("core.grouping")
local json = require("core.json")
local merge = require("core.merge")
local search = require("core.search")
local menu_layout = require("core.menu_layout")
local storage = require("storage")
local textfit = require("core.textfit")
local shipped_taxonomy = require("data.taxonomy")
local catalog = require("data.catalog")

-- The logic tests use their own taxonomy, with sub-categories, so that
-- they do not depend on the shipped one.
local taxonomy = {
  categories = {
    { name = "EQ", subs = {} },
    { name = "Dynamics", subs = { "Compressor", "Limiter" } },
    { name = "Modulation", subs = { "Chorus" } },
    { name = "Lo-fi, Tape and Vintage", subs = {} },
    { name = "Mastering", subs = {} },
  },
  uncategorized = "Uncategorized",
  tags = { "warmth", "width", "punch", "glue", "space", "movement" },
}

local passed, failed = 0, 0

local function check(condition, label)
  if condition then
    passed = passed + 1
  else
    failed = failed + 1
    print("FAIL: " .. label)
  end
end

local function equal(actual, expected, label)
  check(actual == expected,
    ("%s (expected %s, got %s)"):format(label, tostring(expected), tostring(actual)))
end

local function info(path, name, favorite)
  return {
    path = path, name = name, short_name = name, favorite_name = name,
    is_favorite = favorite == true, is_bridged = false,
  }
end

--------------------------------------------------------------------------------
-- names

equal(names.normalize("Blue Cat's Chorus 4 (Stereo)"), "blue cat's chorus", "normalize channel and version")
equal(names.normalize("RC-20 Retro Color v2"), "rc-20 retro color", "normalize v2")
equal(names.normalize("Aphex Vintage Exciter Stereo"), "aphex vintage exciter", "normalize trailing Stereo")
equal(names.normalize("Abbey Road TG Mastering Live Mono"), "abbey road tg mastering live", "normalize Live Mono")
equal(names.normalize("UADx 1176 Rev A Compressor"), "uadx 1176 rev a compressor", "normalize keeps inner numbers")
equal(names.normalize("Native Bus Compressor 2"), "native bus compressor", "normalize trailing number")
equal(names.normalize("MF-109S Saturator"), "mf-109s saturator", "normalize keeps model")
equal(names.normalize("2"), "2", "normalize keeps a bare number")
equal(names.normalize("API 2500 Stereo"), "api 2500", "normalize keeps a model number")
equal(names.normalize("dbx 160"), "dbx 160", "normalize keeps a three digit number")
equal(names.normalize("Ozone 11"), "ozone", "normalize strips a two digit version")
equal(names.normalize("Trackspacer 2.5"), "trackspacer", "normalize strips a decimal version")
equal(names.normalize("Thing v12.3"), "thing", "normalize strips a v version")
equal(names.fold("Échó"), "echo", "fold accents")
equal(names.format_of("Audio/Effects/VST3/ABCD"), "VST3", "format VST3")
equal(names.format_of("Audio/Effects/VST/Thing"), "VST", "format VST")
equal(names.format_of("Audio/Effects/Native/Delay"), nil, "native has no format")
equal(names.format_of("Audio/Effects/Native/VST3"), nil, "id is not inspected")
do
  local vendor, plugin = names.split_vendor("Acme Audio: Wobbler: Deluxe")
  equal(vendor, "Acme Audio", "split vendor")
  equal(plugin, "Wobbler: Deluxe", "split plugin name")
  equal(names.sanitize_menu("--- A:B/C"), "A-B-C", "sanitize menu label")
  equal(names.plugin_id("Acme Audio", "Wobbler 2 (Mono)"), "acme audio|wobbler", "plugin id")
end

--------------------------------------------------------------------------------
-- grouping

local infos = {
  info("Audio/Effects/Native/Delay", "Delay"),
  info("Audio/Effects/VST/Wobbler", "Acme Audio: Wobbler", true),
  info("Audio/Effects/VST3/1111", "Acme Audio: Wobbler"),
  info("Audio/Effects/VST3/2222", "Acme Audio: Squash 2 (Stereo)"),
  info("Audio/Effects/VST3/3333", "Acme Audio: Squash 2 (Mono)"),
  info("Audio/Effects/VST/Old", "Old Thing"),
  info("Audio/Effects/VST3/4444", "Tape Co: Tape Warmer"),
  info("Audio/Effects/VST3/5555", "Nobody: Mystery Box"),
}

local plugins, skipped = grouping.build(infos)
equal(#plugins, 6, "VST and VST3 builds are merged, native is skipped")
equal(#skipped, 1, "one skipped device")

local function find(list, name)
  for _, item in ipairs(list) do
    if item.name == name then
      return item
    end
  end
end

do
  local wobbler = find(plugins, "Wobbler")
  equal(wobbler.format, "VST3", "VST3 preferred by default")
  equal(wobbler.path, "Audio/Effects/VST3/1111", "preferred path")
  equal(wobbler.paths.VST, "Audio/Effects/VST/Wobbler", "other path kept")
  check(wobbler.is_favorite, "favorite when any build is a favorite")
  equal(find(plugins, "Old Thing").vendor, "Unknown", "no vendor")
  equal(find(plugins, "Old Thing").format, "VST", "falls back to the available format")
  equal(find(plugins, "Squash 2 (Mono)").id, find(plugins, "Squash 2 (Stereo)").id, "variants share an id")
  check(find(plugins, "Squash 2 (Mono)").key ~= find(plugins, "Squash 2 (Stereo)").key, "variants have their own key")

  local vst_first = grouping.build(infos, "VST")
  equal(find(vst_first, "Wobbler").format, "VST", "preferred format can be VST")
end

--------------------------------------------------------------------------------
-- merge

local test_catalog = {
  { names = { "Wobbler" }, vendor = "Acme Audio", category = "Modulation", sub = "Chorus",
    tags = { "width", "movement", "not a tag" }, description = "Makes things wobble." },
  { names = { "Squash" }, category = "Dynamics", sub = "Compressor", secondary = "Mastering",
    tags = { "punch" }, description = "Squashes.", needs_review = true },
  { names = { "Tape Warmer" }, category = "Lo-fi, Tape and Vintage", sub = "",
    tags = { "warmth" }, description = "Tape saturation for warmth." },
  { names = { "Old Thing" }, vendor = "Old Co", category = "No Such Category", tags = {},
    description = "Old." },
}
local index, problems = merge.index_catalog(test_catalog)
equal(#problems, 0, "no duplicate in the test catalog")

do
  local _, dup = merge.index_catalog({ { names = { "A 2" } }, { names = { "a" } } })
  equal(#dup, 1, "duplicate names are reported")
end

local user = merge.new_user_data()
local records = merge.resolve(plugins, index, user, taxonomy)
equal(#records, 6, "one record per plugin")

do
  local wobbler = find(records, "Wobbler")
  equal(wobbler.category, "Modulation", "catalog category")
  equal(wobbler.sub, "Chorus", "catalog sub-category")
  equal(#wobbler.tags, 2, "unknown tags are dropped")
  check(wobbler.in_catalog and not wobbler.edited, "catalog entry flags")
  local squash = find(records, "Squash 2 (Stereo)")
  check(squash.needs_review, "needs review comes from the catalog")
  equal(squash.secondary, "Mastering", "secondary category")
  equal(find(records, "Mystery Box").category, taxonomy.uncategorized, "unknown plugin is uncategorized")
  equal(find(records, "Old Thing").category, taxonomy.uncategorized, "invalid category is uncategorized")
  equal(find(records, "Old Thing").vendor, "Old Co", "catalog vendor fills an unknown vendor")
end

do
  local id = find(records, "Squash 2 (Stereo)").id
  merge.set_field(user, id, "category", "EQ")
  merge.set_field(user, id, "description", ("x"):rep(200))
  merge.set_field(user, id, "tags", { "glue", "glue", "warmth" })
  merge.set_field(user, id, "note", "  great on vocals ")
  merge.set_field(user, id, "rating", 4)
  check(not merge.set_field(user, id, "nonsense", 1), "unknown field is rejected")

  local edited = merge.resolve(plugins, index, user, taxonomy)
  local squash = find(edited, "Squash 2 (Mono)")
  equal(squash.category, "EQ", "user category wins, shared by variants")
  equal(squash.sub, "", "sub-category of another category is dropped")
  equal(#squash.description, merge.MAX_DESCRIPTION, "description is capped")
  equal(#squash.tags, 2, "tags are deduplicated")
  equal(squash.note, "great on vocals", "note is trimmed")
  equal(squash.rating, 4, "rating")
  check(squash.edited and not squash.needs_review, "an edited entry counts as reviewed")

  merge.reset(user, id)
  local reset = find(merge.resolve(plugins, index, user, taxonomy), "Squash 2 (Mono)")
  equal(reset.category, "Dynamics", "reset restores the catalog")
  equal(reset.rating, 4, "reset keeps the rating")
  equal(reset.note, "great on vocals", "reset keeps the note")

  merge.set_field(user, id, "rating", 0)
  merge.set_field(user, id, "note", "")
  equal(user.plugins[id], nil, "empty entries are pruned")
end

do
  merge.record_use(user, find(records, "Wobbler").key, "2026-01-01 10:00:00")
  merge.record_use(user, find(records, "Tape Warmer").key, "2026-01-01 10:05:00")
  merge.record_use(user, find(records, "Mystery Box").key, "2026-01-01 10:10:00")
  merge.record_use(user, find(records, "Wobbler").key, "2026-01-01 09:00:00")
  local used = merge.resolve(plugins, index, user, taxonomy)
  local recent = merge.recent(used, 10)
  equal(#recent, 3, "three recent plugins")
  equal(recent[1].name, "Mystery Box", "most recent first")
  equal(recent[2].name, "Tape Warmer", "second most recent")
  equal(merge.most_used(used, 10)[1].name, "Wobbler", "most used first")
  equal(#merge.recent(used, 2), 2, "recent list is capped")
  records = used
end

--------------------------------------------------------------------------------
-- search

do
  local function count(criteria)
    return #search.filter(records, criteria)
  end
  equal(count({}), 6, "no criteria keeps everything")
  equal(count({ query = "TAPE warm" }), 1, "all words must match, ignoring case")
  equal(count({ query = "tape squash" }), 0, "words are combined with AND")
  equal(count({ query = "acme" }), 3, "vendor is searched")
  equal(count({ query = "wobble" }), 1, "description is searched")
  equal(count({ category = "Dynamics" }), 2, "category filter")
  equal(count({ category = "Mastering" }), 2, "secondary category matches")
  equal(count({ category = "Dynamics", sub = "Compressor" }), 2, "sub-category filter")
  equal(count({ category = "Dynamics", sub = "Limiter" }), 0, "other sub-category")
  equal(count({ query = "warmth" }), 1, "tag filter")
  equal(count({ query = "tape warmth" }), 1, "query and tag together")
  equal(count({ vendor = "Acme Audio" }), 3, "vendor filter")
  equal(count({ favorites_only = true }), 1, "favorites filter")
  equal(count({ needs_review = true }), 2, "needs review filter")
  equal(count({ min_rating = 1 }), 0, "rating filter")
  equal(#search.vendors(records), 4, "distinct vendors")
end

--------------------------------------------------------------------------------
-- menu layout

do
  local root = "DSP Chain:Test"
  local entries = menu_layout.build(records, taxonomy, root)
  local by_name, duplicates = {}, 0
  for _, entry in ipairs(entries) do
    local key = entry.name:lower()
    if by_name[key] then
      duplicates = duplicates + 1
    end
    by_name[key] = entry
  end
  equal(duplicates, 0, "menu entry names are unique")
  check(by_name[(root .. ":Modulation:Chorus:Wobbler"):lower()], "category, sub-category, plugin")
  check(by_name[(root .. ":Mastering:Squash 2 (Mono)"):lower()], "secondary category entry")
  check(not by_name[(root .. ":By Need:warmth:Tape Warmer"):lower()], "no by need entry")
  check(by_name[(root .. ":By Vendor:Acme Audio:Wobbler"):lower()], "by vendor entry")
  check(not by_name[(root .. ":Favorites:Wobbler"):lower()], "no favorites entry")
  check(not by_name[(root .. ":Recent:Mystery Box"):lower()], "no recent entry")
  check(not by_name[(root .. ":Most Used:Wobbler"):lower()], "no most used entry")
  check(by_name[(root .. ":Uncategorized:Mystery Box"):lower()], "uncategorized entry")
  check(by_name[(root .. ":VST SELECTOR:Open Browser..."):lower()], "open browser entry")
  check(not by_name[("--- " .. root .. ":Open Browser..."):lower()], "no open browser entry at the root")
  equal(entries[#entries].action, "toggle", "the options are last")
  -- Renoise sorts submenus alphabetically: the tool menu must sort after
  -- every category, By Vendor and Uncategorized.
  for _, category in ipairs(shipped_taxonomy.categories) do
    check(menu_layout.TOOL_MENU:lower() > category.name:lower(), "tool menu sorts after " .. category.name)
  end
  check(menu_layout.TOOL_MENU:lower() > "by vendor", "tool menu sorts after By Vendor")
  check(menu_layout.TOOL_MENU:lower() > shipped_taxonomy.uncategorized:lower(), "tool menu sorts after Uncategorized")
  equal(entries[#entries].name, root .. ":VST SELECTOR:Insert at End of Chain", "last option")
  local deepest = 0
  for _, entry in ipairs(entries) do
    local _, colons = entry.name:gsub(":", "")
    deepest = math.max(deepest, colons)
  end
  check(deepest <= 4, "a plugin is at most three levels under the tool menu")

  local rated = { rating = 3, name = "A:B" }
  equal(menu_layout.label(rated), "A-B  ***", "label with rating")
end

--------------------------------------------------------------------------------
-- json and storage

do
  local value = {
    version = 1, text = 'quote " backslash \\ newline \n accent é',
    list = { 1, 2.5, "three", true, false }, nested = { empty = {}, n = -12 },
  }
  local decoded = json.decode(json.encode(value))
  equal(decoded.text, value.text, "json string round trip")
  equal(decoded.list[2], 2.5, "json number round trip")
  equal(decoded.list[5], false, "json boolean round trip")
  equal(decoded.nested.n, -12, "json nested round trip")
  equal(json.decode('"\\u00e9"'), "é", "json unicode escape")
  check(json.decode("{") == nil, "truncated json is rejected")
  check(json.decode('{"a": 1} x') == nil, "trailing text is rejected")
  check(json.decode("os.exit()") == nil, "code is not executed")
end

do
  equal(storage.data_dir_from_bundle(
    "C:\\Users\\someone\\AppData\\Roaming\\Renoise\\V3.5.4\\Scripts\\Tools\\com.example.Tool.xrnx\\",
    "com.example.Tool"),
    "C:\\Users\\someone\\AppData\\Roaming\\Renoise\\com.example.Tool\\", "data folder on Windows")
  equal(storage.data_dir_from_bundle(
    "/home/someone/.config/Renoise/V3.5.4/Scripts/Tools/com.example.Tool.xrnx/", "com.example.Tool"),
    "/home/someone/.config/Renoise/com.example.Tool/", "data folder on Linux")
  equal(storage.data_dir_from_bundle("/somewhere/else/tool.xrnx/", "x"), nil, "unusual bundle location")

  -- Export, import and a corrupt file, in a temporary folder.
  local dir = os.getenv("TEMP") or os.getenv("TMPDIR") or "."
  local separator = package.config:sub(1, 1)
  storage.dir = dir .. separator
  storage.path = storage.dir .. "selecta-test-userdata.json"
  os.remove(storage.path)

  check(storage.save(user), "save")
  local loaded, warning = storage.load()
  equal(warning, nil, "load without warning")
  equal(json.encode(loaded), json.encode(merge.sanitize_user(user)), "save and load round trip")

  local export_path = storage.dir .. "selecta-test-export.json"
  local id = find(records, "Wobbler").id
  merge.set_field(user, id, "note", "exported note")
  merge.set_field(user, id, "rating", 5)
  merge.set_field(user, id, "tags", { "space" })
  equal(#shipped_taxonomy.categories, 8, "the shipped taxonomy has 8 groups")
  do
    local groups = merge.index_taxonomy(shipped_taxonomy).categories
    for alias, group in pairs(shipped_taxonomy.aliases) do
      check(groups[group] ~= nil, "alias " .. alias .. " points to a group")
      check(groups[alias] == nil, "alias " .. alias .. " is not also a group")
    end
  end
  check(storage.export(user, export_path), "export")
  local imported = storage.import(export_path)
  equal(json.encode(imported), json.encode(merge.sanitize_user(user)), "export and import restore everything")
  os.remove(export_path)

  local file = io.open(storage.path, "wb")
  file:write("{ this is not json")
  file:close()
  local fresh, corrupt_warning = storage.load()
  check(corrupt_warning ~= nil, "a corrupt file gives a warning")
  equal(next(fresh.plugins), nil, "a corrupt file gives fresh data")
  check(io.open(storage.path, "rb") == nil, "the corrupt file is set aside")
  local backup = corrupt_warning:match("set aside as (.-%.json)")
  check(backup ~= nil, "the warning names the backup file")
  if backup then
    os.remove(backup)
  end

  check(merge.sanitize_user({ version = 99 }) == nil, "newer data version is rejected")
  check(merge.sanitize_user("text") == nil, "non-object data is rejected")
  local odd = merge.sanitize_user({
    version = 1, plugins = { a = { rating = 9, note = 3, overrides = { tags = "x", category = "EQ" } }, b = 4 },
    usage = { k = { count = "many" } },
  })
  equal(odd.plugins.a.overrides.category, "EQ", "valid override is kept")
  equal(odd.plugins.a.rating, nil, "out of range rating is dropped")
  equal(odd.plugins.a.overrides.tags, nil, "wrong type override is dropped")
  equal(odd.plugins.b, nil, "wrong type entry is dropped")
  equal(next(odd.usage), nil, "wrong type usage is dropped")
end

--------------------------------------------------------------------------------
-- shipped catalog and taxonomy

do
  local taxonomy = shipped_taxonomy
  local tax = merge.index_taxonomy(taxonomy)
  local _, catalog_problems = merge.index_catalog(catalog)
  for _, problem in ipairs(catalog_problems) do
    check(false, problem)
  end
  check(#catalog_problems == 0, "no duplicate name in the catalog")

  for _, category in ipairs(taxonomy.categories) do
    check(not category.name:find(":", 1, true), "category name without colon: " .. category.name)
  end

  for position, entry in ipairs(catalog) do
    local label = ("catalog entry %d (%s)"):format(position, tostring(entry.names and entry.names[1]))
    check(type(entry.names) == "table" and #entry.names > 0, label .. " has names")
    local group = merge.canonical(taxonomy, entry.category)
    check(tax.categories[group] ~= nil, label .. " has a valid category")
    if tax.categories[group] then
      check(entry.sub == "" or tax.categories[group][entry.sub], label .. " has a valid sub-category")
    end
    check(entry.secondary == nil or tax.categories[merge.canonical(taxonomy, entry.secondary)] ~= nil,
      label .. " has a valid secondary category")
    check(type(entry.tags) == "table" and #entry.tags > 0, label .. " has at least one tag")
    for _, tag in ipairs(entry.tags or {}) do
      check(tax.tags[tag], label .. " uses the known tag " .. tostring(tag))
    end
    check(type(entry.description) == "string" and #entry.description > 0
      and #entry.description <= merge.MAX_DESCRIPTION, label .. " description length")
    check(not entry.description:find("[\226][\128][\147\148]"), label .. " has no long dash")
  end

  -- The favorites given as the starting list must all be described.
  local favorites = {
    "Abbey Road TG Mastering Stereo", "Aphex Vintage Exciter Stereo", "APU Loudness Meter", "BEAM",
    "Blackhole", "Blue Cat's Chorus 4 (Stereo)", "Blue Cat's Flanger 3 (Stereo)",
    "Blue Cat's FreqAnalyst 2 (Stereo)", "Blue Cat's Gain 3 (Stereo)", "Blue Cat's Phaser 3 (Stereo)",
    "Blue Cat's Triple EQ 4 (Stereo)", "Crystalline", "de-essr", "Filter Ark", "FilterShaper XL",
    "FIN-NEO", "granulr", "JUNO-60 CHORUS", "Lifeline Console", "MF-109S Saturator", "Motion Fractal",
    "MVibratoMB", "Native Bus Compressor 2", "Native Channel Strip 2", "Portal", "PsychoPan",
    "RC-20 Retro Color v2", "RESO", "Snapback", "Tape Chorus", "Tape Color", "Tape Delay",
    "Tape Flanger", "TDR Kotelnikov", "Tube Modulator", "UADx 1176AE Compressor",
    "UADx 1176LN Rev E Compressor", "UADx 1176 Rev A Compressor", "UADx Cooper Time Cube Delay",
    "UADx Empirical Labs Distressor", "UADx Empirical Labs FATSO Jr", "UADx Empirical Labs FATSO Sr",
    "UADx Galaxy Tape Echo",
  }
  local catalog_index = merge.index_catalog(catalog)
  for _, name in ipairs(favorites) do
    check(catalog_index[names.normalize(name)] ~= nil, "catalog covers " .. name)
  end
end

--------------------------------------------------------------------------------
-- performance: filtering 500 records

do
  local many = {}
  for i = 1, 500 do
    many[i] = info("Audio/Effects/VST3/" .. i, ("Vendor %d: Plugin Number %d"):format(i % 20, i))
  end
  local many_records = merge.resolve(grouping.build(many), {}, merge.new_user_data(), taxonomy)
  equal(#many_records, 500, "500 records")
  local started = os.clock()
  local runs = 20
  for _ = 1, runs do
    search.filter(many_records, { query = "plugin number 4", vendor = "Vendor 4" })
  end
  local per_run_ms = (os.clock() - started) * 1000 / runs
  check(per_run_ms < 50, ("filtering 500 records takes %.2f ms"):format(per_run_ms))
  started = os.clock()
  for _ = 1, runs do
    search.filter(many_records, { query = "plugni nubmer" })
  end
  local typo_ms = (os.clock() - started) * 1000 / runs
  check(typo_ms < 50, ("filtering 500 records with typos takes %.2f ms"):format(typo_ms))
  print(("Filtering 500 records: %.3f ms per run"):format(per_run_ms))
end

do
  local root = "DSP Chain:Test"
  local names_of = {}
  for _, entry in ipairs(menu_layout.build(records, taxonomy, root, { show_vendor = true })) do
    names_of[entry.name] = entry
  end
  check(names_of[root .. ":Modulation:Chorus:Acme Audio - Wobbler"], "vendor shown before the plugin name")
  check(names_of[root .. ":By Vendor:Acme Audio:Wobbler"], "no vendor prefix inside By Vendor")
  check(names_of["--- " .. root .. ":VST SELECTOR:Show Vendor Names"], "toggle entry")
  equal(names_of["--- " .. root .. ":VST SELECTOR:Show Vendor Names"].setting, "show_vendor", "toggle setting")
  equal(menu_layout.label({ name = "X", vendor = "Unknown", rating = 0 }, true), "X", "unknown vendor is not shown")
  check(merge.sanitize_user({ version = 1, settings = { show_vendor = true } }).settings.show_vendor,
    "show_vendor setting is kept")
  check(not merge.new_user_data().settings.show_vendor, "vendor names are off by default")

  -- Every option is off by default and kept when on.
  local all_on = { version = 1, settings = {} }
  for _, option in ipairs(menu_layout.OPTIONS) do
    check(merge.new_user_data().settings[option.setting] == false, option.setting .. " is off by default")
    all_on.settings[option.setting] = true
  end
  local kept = merge.sanitize_user(all_on).settings
  for _, option in ipairs(menu_layout.OPTIONS) do
    check(kept[option.setting] == true, option.setting .. " is kept")
  end
  check(merge.sanitize_user({ version = 1, settings = { show_hints = "yes" } }).settings.show_hints == false,
    "a non boolean option is dropped")

  -- Short descriptions.
  equal(menu_layout.hint("Huge, otherworldly reverb. Endless ambient tails."), "Huge, otherworldly reverb",
    "hint keeps the first sentence")
  equal(menu_layout.hint("Simple gain control."), "Simple gain control", "hint drops the final period")
  local long = menu_layout.hint("Transparent wideband compressor for buses, stems and mastering work, with a sidechain filter and detailed metering.")
  check(#long <= menu_layout.HINT_WIDTH, "hint is short")
  equal(long:sub(-3), "...", "a cut hint ends with three dots")
  check(not long:find(" %.%.%.$"), "a cut hint ends on a word")
  equal(menu_layout.hint(""), "", "no description, no hint")
  equal(menu_layout.label({ name = "Thing", vendor = "Acme", rating = 2, description = "Makes noise. Loud." },
    { show_hints = true }), "Thing  **  (Makes noise)", "label with rating and hint")
  equal(menu_layout.label({ name = "Thing", vendor = "Acme", rating = 0, description = "Ratio: 4 to 1." },
    { show_hints = true }), "Thing  (Ratio)", "a colon in a hint is safe")

  local function build(options)
    local by = {}
    for _, entry in ipairs(menu_layout.build(records, taxonomy, root, options)) do
      by[entry.name] = entry
    end
    return by
  end
  local hinted = build({ show_hints = true })
  check(hinted[root .. ":Modulation:Chorus:Wobbler  (Makes things wobble)"], "hint in a category entry")
  check(hinted[root .. ":By Vendor:Acme Audio:Wobbler  (Makes things wobble)"], "hint in a vendor entry")

  local favorites = build({ favorites_only = true })
  check(favorites[root .. ":Modulation:Chorus:Wobbler"], "favorites only keeps a favorite")
  check(not favorites[root .. ":Uncategorized:Mystery Box"], "favorites only drops the others")
  check(not favorites[root .. ":By Vendor:Nobody:Mystery Box"], "favorites only applies to By Vendor")

  -- Without uncategorized plugins, no Uncategorized submenu at all.
  local categorized = {}
  for _, record in ipairs(records) do
    if record.category ~= taxonomy.uncategorized then
      categorized[#categorized + 1] = record
    end
  end
  local none = 0
  for _, entry in ipairs(menu_layout.build(categorized, taxonomy, root)) do
    if entry.name:find(":Uncategorized:", 1, true) then
      none = none + 1
    end
  end
  equal(none, 0, "no Uncategorized submenu when every plugin has a category")

  local hidden = build({ hide_uncategorized = true })
  check(not hidden[root .. ":Uncategorized:Mystery Box"], "hide uncategorized")
  check(hidden[root .. ":By Vendor:Nobody:Mystery Box"], "an uncategorized plugin stays in By Vendor")
end

--------------------------------------------------------------------------------
-- textfit

do
  local short, cut = textfit.fit("Blackhole", 200)
  equal(short, "Blackhole", "a short text is kept")
  check(not cut, "a short text is not shortened")
  local long = "Synthesizer V Studio 2 Core ARA Plugin"
  local fitted, shortened = textfit.fit(long, 120)
  check(shortened, "a long text is shortened")
  equal(fitted:sub(-3), "...", "a shortened text ends with three dots")
  check(textfit.width(fitted) <= 120, "the shortened text fits")
  check(not fitted:find("[%s%p]%.%.%.$"), "no space or punctuation before the dots")
  check(textfit.width("abc", "bold") > textfit.width("abc"), "bold is wider")
  check(textfit.width("MMM") > textfit.width("iii"), "wide letters are wider")
  equal(textfit.fit("Équipe éèà", 1000), "Équipe éèà", "accents are kept")
  local tiny = textfit.fit("Abcdef", 5)
  equal(tiny, "...", "a very narrow column shows only the dots")
end

--------------------------------------------------------------------------------
-- guessing a category from the name

do
  local guess = require("core.guess")
  local keywords = require("data.keywords")
  local tax = merge.index_taxonomy(shipped_taxonomy)

  for _, rule in ipairs(keywords.rules) do
    check(tax.categories[merge.canonical(shipped_taxonomy, rule.category)] ~= nil,
      "keyword rule uses the known category " .. rule.category)
    for _, pattern in ipairs(rule.patterns) do
      check(pcall(string.find, "", pattern), "valid keyword pattern " .. pattern)
    end
  end
  for category, tags in pairs(keywords.tags) do
    check(tax.categories[merge.canonical(shipped_taxonomy, category)] ~= nil,
      "keyword tags use the known category " .. category)
    for _, tag in ipairs(tags) do
      check(tax.tags[tag], "keyword tags use the known tag " .. tag)
    end
  end

  -- Made-up names, and real names written differently from the catalog.
  local cases = {
    { "Acme Tape Delay (Stereo)", "Delay and Echo" },
    { "Space Echo Deluxe", "Delay and Echo" },
    { "Multi Tap Thing", "Delay and Echo" },
    { "Tapestry Pad", nil },
    { "Vintage Tape Machine", "Lo-fi, Tape and Vintage" },
    { "Bitcrusher X", "Lo-fi, Tape and Vintage" },
    { "Great Hall Reverb 2", "Reverb and Space" },
    { "ShimmerVerb Pro", "Reverb and Space" },
    { "Small Room", "Reverb and Space" },
    { "Mushroom Fuzz", "Saturation and Distortion" },
    { "Tube Compressor", "Compressor" },
    { "FET Comp 76", "Compressor" },
    { "Opto Leveler", "Compressor" },
    { "Bus Limiter", "Limiter" },
    { "Loudness Maximizer", "Limiter" },
    { "Loudness Meter", "Metering and Analysis" },
    { "True Peak Maximiser", "Limiter" },
    { "Channel EQ", "EQ" },
    { "SlickEQ Mono", "EQ" },
    { "Freq Shifter", "Modulation" },
    { "FreqAnalyzer", "Metering and Analysis" },
    { "Vocal De-Esser", "De-esser" },
    { "Noise Gate", "Gate and Expander" },
    { "Gatekeeper", nil },
    { "Extreme Thing", nil },
    { "Tremolo Panner", "Tremolo and Vibrato" },
    { "Auto Pan", "Stereo and Imaging" },
    { "Stereo Widener", "Stereo and Imaging" },
    { "Stereo Delay", "Delay and Echo" },
    { "Analog Chorus", "Chorus" },
    { "Jet Flanger", "Flanger" },
    { "Small Phaser", "Phaser" },
    { "Auto Filter", "Filter" },
    { "Granular Cloud", "Pitch, Granular and Glitch" },
    { "Auto-Tune Lite", "Pitch, Granular and Glitch" },
    { "Transient Designer", "Transient Shaper" },
    { "Mastering Suite", "Mastering" },
    { "Console Channel", "Channel Strip and Console" },
    { "Voice De-noise", "Utility" },
    { "Simple Gain", "Utility" },
    { "Spectrum Analyzer", "Metering and Analysis" },
    { "Blackhole", nil },
    { "Portal", nil },
  }
  for _, case in ipairs(cases) do
    local result = guess.from_name(case[1], keywords)
    equal(result and result.category or nil, case[2], "guess for " .. case[1])
  end
  equal(guess.from_name("Anything", nil), nil, "no keywords, no guess")

  -- In records: a guessed category is marked and needs review.
  local unknown = grouping.build({
    info("Audio/Effects/VST3/G1", "Nobody: Dusty Tape Echo"),
    info("Audio/Effects/VST3/G2", "Nobody: Mystery Box"),
  })
  local guessed_user = merge.new_user_data()
  local guessed = merge.resolve(unknown, {}, guessed_user, shipped_taxonomy, keywords)
  local echo, box = find(guessed, "Dusty Tape Echo"), find(guessed, "Mystery Box")
  equal(echo.category, "Delay and Reverb", "guessed category in the record, shown in its group")
  check(echo.guessed and echo.needs_review and not echo.in_catalog, "guessed record flags")
  equal(echo.tags[1], "space", "guessed record gets default tags")
  equal(box.category, shipped_taxonomy.uncategorized, "no keyword, uncategorized")
  check(not box.guessed, "no keyword, not guessed")
  merge.set_field(guessed_user, echo.id, "category", "Lo-fi, Tape and Vintage")
  local edited = find(merge.resolve(unknown, {}, guessed_user, shipped_taxonomy, keywords), "Dusty Tape Echo")
  equal(edited.category, "Filter and Lo-fi", "a user category wins over a guess, an old name maps to its group")
  check(not edited.guessed and not edited.needs_review, "an edited guess is no longer a guess")

  -- How well the rules do on the catalog itself (information only).
  local hits, tried, total = 0, 0, 0
  for _, entry in ipairs(catalog) do
    for _, name in ipairs(entry.names) do
      total = total + 1
      local result = guess.from_name(name, keywords)
      if result then
        tried = tried + 1
        if result.category == entry.category or result.category == entry.secondary then
          hits = hits + 1
        end
      end
    end
  end
  print(("Keyword guesses on catalog names: %d of %d names guessed, %d correct (%.0f %%)")
    :format(tried, total, hits, 100 * hits / math.max(tried, 1)))
end

--------------------------------------------------------------------------------
-- fuzzy search

do
  local fuzzy = require("core.fuzzy")
  equal(fuzzy.distance("kitten", "sitting", 3), 3, "classic distance")
  equal(fuzzy.distance("same", "same", 0), 0, "no edit")
  equal(fuzzy.distance("form", "from", 1), 1, "a swap of neighbors is one edit")
  equal(fuzzy.distance("abc", "abd", 0), nil, "above the limit")
  equal(fuzzy.distance("", "ab", 2), 2, "empty word")
  equal(fuzzy.distance("blakh", "blackhole", 1, "prefix"), 1, "prefix mode")
  equal(fuzzy.distance("vintagverb", "valhallavintageverb", 2, "substring"), 1, "substring mode")
  equal(fuzzy.max_distance(2), 0, "no typo in 2 letters")
  equal(fuzzy.max_distance(3), 1, "one typo from 3 letters")
  equal(fuzzy.max_distance(5), 1, "one typo up to 5 letters")
  equal(fuzzy.max_distance(6), 2, "two typos from 6 letters")

  local list = {}
  for i, name in ipairs({ "Eventide: Blackhole", "UVI: Tape Color", "UVI: Tape Delay", "BABY Audio: Crystalline",
    "Tokyo Dawn Labs: TDR Kotelnikov", "Blue Cat Audio: Blue Cat's Chorus 4", "Roland: JUNO-60 CHORUS" }) do
    list[i] = info("Audio/Effects/VST3/F" .. i, name)
  end
  local typo_records = merge.resolve(grouping.build(list), merge.index_catalog(catalog),
    merge.new_user_data(), shipped_taxonomy)
  local function find_first(query, extra)
    local criteria = extra or {}
    criteria.query = query
    local result, is_fuzzy = search.filter(typo_records, criteria)
    return result[1] and result[1].name, is_fuzzy, #result
  end
  equal(find_first("blackhle"), "Blackhole", "missing letter")
  equal(find_first("balckhole"), "Blackhole", "swapped letters")
  equal(find_first("BLACKHOOLE"), "Blackhole", "extra letter, any case")
  equal(find_first("crystaline"), "Crystalline", "missing double letter")
  equal(find_first("tapedelay"), "Tape Delay", "missing space")
  equal(find_first("tdr kotlnikov"), "TDR Kotelnikov", "one exact word and one typo")
  equal(select(2, find_first("blackhle")), true, "a typo is reported")
  equal(select(2, find_first("blackhole")), false, "an exact word is not a typo")
  equal(select(3, find_first("blackhole")), 1, "an exact word brings no similar plugin")
  equal(select(3, find_first("xqzw")), 0, "an unrelated word finds nothing")
  equal(select(3, find_first("bq")), 0, "a two letter word tolerates no typo")
  equal(find_first("blackhole", { vendor = "UVI" }), nil, "other filters do not turn an exact word into a typo")
  equal(find_first("tpae", { vendor = "UVI" }), "Tape Color", "a typo works with the other filters")
end

--------------------------------------------------------------------------------
-- the user's own tags and tag search

do
  local tags = require("core.tags")
  local function joined(list) return table.concat(list, "|") end

  equal(joined(tags.clean(" Freeware, live  set ,,FREEWARE; vocals")), "freeware|live set|vocals", "tags from text")
  equal(joined(tags.clean({ "a", 3, "a", "" })), "a", "tags from a list")
  equal(joined(tags.clean(nil)), "", "no tags")
  equal(#tags.clean(("x"):rep(60))[1], tags.MAX_LENGTH, "a long tag is cut")
  equal(tags.clean(("é"):rep(30))[1], ("é"):rep(tags.MAX_LENGTH / 2), "a cut keeps whole characters")

  check(tags.color("freeware") == tags.color("Freeware"), "a tag always gets the same color")
  check(tags.color("freeware", { freeware = "Blue" }) == tags.color("other", { other = "Blue" }), "chosen color")
  check(tags.is_color("Blue") and not tags.is_color("Nope"), "known colors")

  for alias in pairs(shipped_taxonomy.aliases) do
    check(shipped_taxonomy.types[alias] or alias == "Pitch, Granular and Glitch", "search tags for " .. alias)
  end

  local list = {}
  for i, name in ipairs({ "MeldaProduction: MCompressor", "MeldaProduction: MEqualizer",
    "Klanghelm: DC1A", "Waves: CLA-76", "Eventide: Blackhole", "Nobody: Compressor Deluxe", "Nobody: Color Box" }) do
    list[i] = info("Audio/Effects/VST3/T" .. i, name, name:find("Blackhole") ~= nil)
  end
  local tag_user = merge.new_user_data()
  local grouped = grouping.build(list)
  local function id_of(name) return find(grouped, name).id end
  local tag_data = require("core.tag_data")
  local user_tags = tag_data.new()
  local function key_of(name) return "Effect|" .. id_of(name) end
  tag_data.add_tags(user_tags, key_of("MCompressor"), "Freeware")
  tag_data.add_tags(user_tags, key_of("MEqualizer"), "freeware, vocals")
  tag_data.add_tags(user_tags, key_of("DC1A"), "freeware")
  local function resolved()
    return merge.resolve(grouped, merge.index_catalog(catalog), tag_user, shipped_taxonomy, nil, nil, user_tags)
  end
  local tagged = resolved()
  local function names_for(query, criteria)
    criteria = criteria or {}
    criteria.query = query
    local result, is_fuzzy, parts = search.filter(tagged, criteria)
    local out = {}
    for i, record in ipairs(result) do out[i] = record.name end
    local pills = {}
    for i, part in ipairs(parts) do pills[i] = part.tag and ("(" .. part.tag .. ")") or part.word end
    return joined(out), table.concat(pills, " "), is_fuzzy
  end
  local function expect(query, expected, expected_pills, label)
    local found, pills = names_for(query)
    equal(found, expected, label)
    equal(pills, expected_pills, label .. " (pills)")
  end
  expect("freeware compressor", "DC1A|MCompressor", "(freeware) (compressor)", "both tags are required")
  expect("melda compressor", "MCompressor", "melda (compressor)", "free text and a tag")
  expect("Compressor", "CLA-76|Compressor Deluxe|DC1A|MCompressor", "(compressor)", "a type tag, or a name starting with it")
  expect("clean up", "MEqualizer", "(clean up)", "a tag of two words")
  expect("color box", "Color Box", "(color) box", "a plugin named after a tag is not hidden")
  expect("favorites", "Blackhole", "(favorites)", "favorites as a tag")
  expect("freeware vocals", "MEqualizer", "(freeware) (vocals)", "two own tags")
  expect("freeware vocals reverb", "", "(freeware) (vocals) (reverb)", "no plugin has every tag")
  local found, _, is_fuzzy = names_for("freewre")
  equal(found, "DC1A|MCompressor|MEqualizer", "a typo in an own tag")
  check(is_fuzzy, "the typo is reported")
  equal(names_for("vocals"), "MEqualizer", "tag filter with an own tag")
  local parts = tags.parse("freeware melda compressor", tags.known(tagged))
  equal(tags.without(parts, 1), "melda compressor", "a pill is removed from the query")

  -- Storage.
  equal(joined(tags.custom_list(tagged)), "freeware|vocals", "own tags in use")
  tag_data.set_color(user_tags, "Freeware", "Teal")
  tag_data.set_color(user_tags, "vocals", "Nope")
  local copy = tag_data.sanitize(json.decode(json.encode(user_tags)))
  equal(joined(copy.plugins[key_of("MEqualizer")].custom_tags), "freeware|vocals", "own tags survive saving")
  equal(copy.tag_colors.freeware, "Teal", "chosen color is kept")
  equal(copy.tag_colors.vocals, nil, "unknown color is dropped")
  merge.set_field(tag_user, id_of("DC1A"), "category", "Modulation")
  merge.reset(tag_user, id_of("DC1A"))
  equal(joined(find(resolved(), "DC1A").custom_tags), "freeware", "reset keeps own tags")
  check(not find(resolved(), "DC1A").edited, "own tags do not count as an edit of the catalog")
  tag_data.remove_tag(user_tags, key_of("DC1A"), "FREEWARE")
  equal(user_tags.plugins[key_of("DC1A")], nil, "removing every tag prunes the entry")
  check(not merge.set_field(tag_user, id_of("DC1A"), "tag", "x"), "the user data takes no main tag")
  check(not merge.set_field(tag_user, id_of("DC1A"), "custom_tags", "x"), "the user data takes no own tag")
end

--------------------------------------------------------------------------------
-- default tags

do
  local library = require("core.library")
  local tags = require("core.tags")
  local tag_list = require("data.tag_list")
  local vendors = require("data.tag_plugins")
  local keywords = require("data.keywords")
  local started = os.clock()
  local index, problems, count = library.build(tag_list, vendors)
  local seconds = os.clock() - started
  for _, problem in ipairs(problems) do
    check(false, problem)
  end
  equal(#problems, 0, "the tag library has no contradiction")
  print(("Tag library: %d tags, %d plugin names, built in %.1f ms"):format(#index.names, count, seconds * 1000))

  local tax = merge.index_taxonomy(shipped_taxonomy)
  local used = {}
  for _, found in pairs(index.plugins) do
    for _, entry in ipairs(found) do used[entry.tag] = true end
  end
  for _, entry in ipairs(tag_list) do
    equal(tags.clean(entry[1])[1], entry[1], "tag is clean: " .. entry[1])
    check(tax.categories[merge.canonical(shipped_taxonomy, entry[2])] ~= nil, "category of tag " .. entry[1])
    check(#entry[3] > 0 and #entry[3] <= merge.MAX_DESCRIPTION, "description of tag " .. entry[1])
    check(used[entry[1]], "tag is used: " .. entry[1])
  end
  for category, list in pairs(keywords.finer) do
    check(shipped_taxonomy.types[category] ~= nil, "finer tags for a known category: " .. category)
    for _, finer in ipairs(list) do
      check(index.tags[finer[2]] ~= nil, "finer tag exists: " .. finer[2])
    end
  end
  for _, entry in ipairs(catalog) do
    for _, name in ipairs(entry.names) do
      check(library.find(index, name, entry.vendor or "", true) ~= nil, "default tag for " .. name)
    end
  end

  -- Matching.
  local function tag_of(name, vendor)
    local entry = library.find(index, name, vendor)
    return entry and entry.tag
  end
  equal(tag_of("Pro-Q 4", "FabFilter"), "dynamic eq", "a version is ignored")
  equal(tag_of("Ozone 12 Equalizer", "iZotope"), "parametric eq", "a version inside the name is ignored")
  equal(tag_of("UADx Studer A800 Tape Recorder", "Universal Audio (UADx)"), "tape machine", "UADx prefix")
  equal(tag_of("Valhalla VintageVerb", "Valhalla DSP, LLC"), "vintage digital reverb", "spaces are ignored")
  equal(tag_of("Rev PLATE-140", "Unknown"), "plate reverb", "no vendor needed")
  equal(tag_of("Density", "airwindows"), "saturation", "a common name with its vendor")
  equal(tag_of("Density", "Somebody"), nil, "a common name of another vendor")
  equal(tag_of("Monitoring", "Unknown"), nil, "a strict vendor is required")

  -- In records.
  local grouped = grouping.build({
    info("Audio/Effects/VST3/L1", "Universal Audio: UADx 1176AE Compressor"),
    info("Audio/Effects/VST3/L2", "Soundtoys: EchoBoy Jr."),
    info("Audio/Effects/VST/L3", "airwindows: Fracture"),
    info("Audio/Effects/VST3/L4", "Glitchmachines: Fracture"),
    info("Audio/Effects/VST3/L5", "Nobody: Dusty Tape Echo"),
    info("Audio/Effects/VST3/L6", "Nobody: Mystery Box"),
    info("Audio/Effects/VST3/L7", "Eventide: Spring"),
  })
  local tag_user = merge.new_user_data()
  local tag_data = require("core.tag_data")
  local user_tags = tag_data.new()
  local function resolved()
    return merge.resolve(grouped, merge.index_catalog(catalog), tag_user, shipped_taxonomy, keywords, index, user_tags)
  end
  local function by_path(id)
    for _, record in ipairs(resolved()) do
      if record.path:find(id, 1, true) then return record end
    end
  end
  equal(by_path("L1").tag, "fet compressor", "default tag of a catalog plugin")
  equal(by_path("L1").types[2], "compressor", "the general tag is kept")
  local spring = by_path("L7")
  equal(spring.category, "Delay and Reverb", "category from the tag")
  check(#spring.description > 0 and spring.in_catalog and not spring.needs_review, "a library plugin is a known plugin")
  equal(by_path("L3").tag, "waveshaper", "same name, first vendor")
  equal(by_path("L3").category, "Dynamics and Drive", "the catalog entry of the other vendor is not used")
  equal(by_path("L4").tag, "glitch", "same name, second vendor")
  equal(by_path("L5").tag, "tape delay", "tag guessed from the name")
  equal(by_path("L6").tag, "", "no tag for an unknown plugin")

  -- Replacing the default tag.
  local comp = by_path("L1")
  local comp_key = "Effect|" .. comp.id
  tag_data.set_main_tag(user_tags, comp_key, "my fet")
  equal(by_path("L1").tag, "my fet", "the user's main tag replaces the default")
  check(by_path("L1").edited, "a chosen main tag can be reset")
  equal(by_path("L1").default_tag, "fet compressor", "the default is still known")
  check(tags.has(by_path("L1"), "my fet") and not tags.has(by_path("L1"), "fet compressor"), "search uses the new tag")
  equal(json.encode(tag_data.sanitize(json.decode(json.encode(user_tags)))), json.encode(user_tags), "it survives saving")
  tag_data.set_main_tag(user_tags, comp_key, "")
  equal(by_path("L1").tag, "", "the main tag can be removed")
  tag_data.set_main_tag(user_tags, comp_key, nil)
  equal(by_path("L1").tag, "fet compressor", "back to the default")
  check(not by_path("L1").edited, "nothing left to reset")
  equal(user_tags.plugins[comp_key], nil, "nothing is stored for the default")
end

--------------------------------------------------------------------------------
-- tags file (in a temporary folder)

do
  local tag_data = require("core.tag_data")
  local tag_transfer = require("core.tag_transfer")
  local tag_file = require("tag_file")
  local tag_migration = require("tag_migration")
  local function joined(list) return table.concat(list, "|") end
  local separator = package.config:sub(1, 1)
  local dir = (os.getenv("TEMP") or os.getenv("TMPDIR") or ".") .. separator

  tag_file.init("C:\\Users\\someone\\AppData\\Roaming\\Renoise\\V3.5.4\\Scripts\\Tools\\com.example.Tool.xrnx\\", dir)
  equal(tag_file.path, "C:\\Users\\someone\\AppData\\Roaming\\Renoise\\com.glitch191.PluginTags\\tags.json",
    "place of the tags file")
  tag_file.init("", dir)
  equal(tag_file.path, dir .. "tags.json", "fallback folder")

  storage.dir = dir
  storage.path = dir .. "selecta-test-userdata.json"
  tag_file.path = dir .. "selecta-test-tags.json"
  local backup_path = dir .. tag_migration.BACKUP_NAME
  local function put(path, text)
    local file = io.open(path, "wb")
    file:write(text)
    file:close()
  end
  local function content(path)
    local file = io.open(path, "rb")
    local text = file and file:read("*a")
    if file then file:close() end
    return text
  end
  local function clear()
    os.remove(storage.path)
    os.remove(tag_file.path)
    os.remove(backup_path)
  end
  clear()

  -- Missing file.
  equal(json.encode(tag_file.load()), json.encode(tag_data.new()), "missing file: no tags, no error")
  equal(content(tag_file.path), nil, "reading does not create the file")

  -- Something else changes the file between two changes.
  tag_file.update(function(d) tag_data.add_tags(d, "Effect|a|b", "one") end)
  local other = json.decode(content(tag_file.path))
  other.plugins["Instrument|x|y"] = { custom_tags = { "lead" }, tag = "" }
  other.plugins["Effect|a|b"].custom_tags = { "one", "elsewhere" }
  other.tag_colors.lead = "Teal"
  put(tag_file.path, json.encode(other))
  local instrument = json.encode(other.plugins["Instrument|x|y"])
  local data = tag_file.update(function(d) tag_data.add_tags(d, "Effect|a|b", "two") end)
  equal(joined(data.plugins["Effect|a|b"].custom_tags), "one|elsewhere|two", "both changes are kept")
  data = tag_file.update(function(d) tag_data.remove_tag(d, "Effect|a|b", "one") end)
  equal(joined(data.plugins["Effect|a|b"].custom_tags), "elsewhere|two", "only one tag is removed")
  equal(json.encode(tag_file.load().plugins["Instrument|x|y"]), instrument, "instrument entries are kept")
  equal(tag_file.load().tag_colors.lead, "Teal", "other colors are kept")

  -- Files that cannot be used are left alone, also by the migration.
  local old_text = json.encode({
    version = 1, settings = { preferred_format = "VST" },
    plugins = {
      ["a|b"] = { overrides = { category = "EQ", tag = "tape delay" }, note = "kept", custom_tags = { "old", "Two" } },
      ["c|d"] = { overrides = { tag = "" }, custom_tags = { "old" } },
      ["e|f"] = { overrides = {}, custom_tags = { "old" } },
    },
    tag_colors = { old = "Blue", lead = "Red" },
    usage = {},
  })
  for label, text in pairs({ damaged = "{ not json", empty = "", newer = '{"version":2,"plugins":{}}' }) do
    clear()
    put(tag_file.path, text)
    put(storage.path, old_text)
    equal(tag_file.load(), nil, label .. " file is refused")
    equal(tag_file.update(function() end), nil, label .. " file cannot be changed")
    local moving = storage.load()
    equal(tag_migration.run(moving), false, label .. " file: nothing is moved")
    check(tag_migration.pending(moving), label .. " file: the tags stay in the user data")
    equal(content(tag_file.path), text, label .. " file is left alone")
    equal(content(storage.path), old_text, label .. " file: the user data is left alone")
  end

  -- Migration into an existing file: nothing is erased, the file wins.
  clear()
  put(storage.path, old_text)
  put(tag_file.path, json.encode({
    version = 1,
    plugins = {
      ["Effect|a|b"] = { custom_tags = { "two", "new" }, tag = "spring reverb" },
      ["Instrument|x|y"] = other.plugins["Instrument|x|y"],
    },
    tag_colors = { lead = "Teal" },
  }))
  local mine = storage.load()
  local moved, left_out = tag_migration.run(mine)
  check(moved and left_out == 0, "the tags are moved")
  data = tag_file.load()
  equal(joined(data.plugins["Effect|a|b"].custom_tags), "two|new|old", "tags are merged without duplicates")
  equal(data.plugins["Effect|a|b"].tag, "spring reverb", "the main tag of the file wins")
  equal(data.plugins["Effect|c|d"].tag, "", "no main tag is a choice too")
  equal(data.tag_colors.old, "Blue", "a color is moved")
  equal(data.tag_colors.lead, "Teal", "the color of the file wins")
  equal(json.encode(data.plugins["Instrument|x|y"]), instrument, "migration keeps instrument entries")
  equal(content(backup_path), old_text, "the previous user data is backed up")
  local saved_text = content(storage.path)
  check(not saved_text:find("custom_tags", 1, true) and not saved_text:find("tag_colors", 1, true)
    and not saved_text:find("tape delay", 1, true), "the tags left the user data")
  equal(mine.plugins["a|b"].overrides.category, "EQ", "other edits stay")
  equal(mine.plugins["a|b"].note, "kept", "notes stay")
  equal(mine.settings.preferred_format, "VST", "settings stay")
  equal(mine.plugins["e|f"], nil, "entries with only tags are dropped")

  -- Only once: a removed tag does not come back.
  tag_file.update(function(d) tag_data.remove_tag(d, "Effect|c|d", "old") end)
  local before = content(tag_file.path)
  equal(tag_migration.run(storage.load()), true, "nothing left to move")
  equal(content(tag_file.path), before, "a removed tag does not come back")

  -- The tags file cannot be written: nothing is lost, and the next try works.
  clear()
  put(storage.path, old_text)
  local good_path = tag_file.path
  tag_file.path = dir .. "selecta-no-such-folder" .. separator .. "tags.json"
  mine = storage.load()
  equal(tag_migration.run(mine), false, "a failed write is reported")
  check(tag_migration.pending(mine) and tag_migration.pending(storage.load()), "the tags are still in the user data")
  merge.set_field(mine, "a|b", "note", "changed")
  merge.reset(mine, "a|b")
  storage.save(mine)
  tag_file.path = good_path
  equal(tag_migration.run(storage.load()), true, "the next try works")
  equal(tag_file.load().plugins["Effect|a|b"].tag, "tape delay", "the main tag was not lost")
  equal(storage.load().plugins["a|b"].note, "changed", "later edits are kept")

  -- The user data cannot be written: the tags are not moved either.
  clear()
  put(storage.path, old_text)
  mine = storage.load()
  local real_save = storage.save
  storage.save = function() return false, "read only" end
  equal(tag_migration.run(mine), false, "read-only user data is reported")
  storage.save = real_save
  equal(content(tag_file.path), nil, "nothing was written")

  -- More tags than a plugin can have.
  local full = tag_data.new()
  tag_data.add_tags(full, "Effect|a|b", "1,2,3,4,5,6,7,8")
  local more = tag_data.new()
  tag_data.add_tags(more, "Effect|a|b", "8,9,10,11")
  equal(tag_transfer.merge(full, more), 2, "tags without room are counted")

  -- Export and import.
  local export_path = dir .. "selecta-test-export.json"
  storage.export(tag_transfer.embed(mine, data), export_path)
  local exported = storage.import(export_path)
  local tags = tag_transfer.extract(exported)
  equal(joined(tags.plugins["Effect|a|b"].custom_tags), "two|new|old", "an export holds the tags")
  equal(tags.plugins["Effect|a|b"].tag, "spring reverb", "an export holds the main tags")
  equal(tags.tag_colors.lead, "Teal", "an export holds the colors")
  equal(tags.plugins["Instrument|x|y"], nil, "an export holds effects only")
  equal(exported.plugins["a|b"].note, "kept", "an export holds the notes")
  put(export_path, old_text)
  tags = tag_transfer.extract(storage.import(export_path))
  equal(tags.plugins["Effect|a|b"].tag, "tape delay", "an older export is still readable")
  local target = tag_data.sanitize(other)
  tag_transfer.replace(target, tags)
  equal(joined(target.plugins["Effect|a|b"].custom_tags), "old|two", "an import replaces the tags")
  equal(target.tag_colors.lead, "Red", "an import replaces the colors")
  equal(json.encode(target.plugins["Instrument|x|y"]), instrument, "an import keeps instrument entries")
  equal(tag_transfer.extract(merge.new_user_data()), nil, "an export without tags")
  os.remove(export_path)
  clear()
end

--------------------------------------------------------------------------------
-- columns of the browser list

do
  local columns = require("core.columns")
  local function describe(saved)
    local out, total = {}, 0
    for i, column in ipairs(columns.layout(saved)) do
      out[i] = column.id .. " " .. column.width
      total = total + column.width + columns.SPACING
      check(column.width >= column.min, "smallest width of " .. column.id)
    end
    equal(total, columns.TOTAL, "the list keeps its width")
    return table.concat(out, ", ")
  end
  local saved = columns.new()
  equal(columns.TOTAL, 834, "total width")
  equal(describe(saved), "name 200, vendor 120, category 150, rating 52, desc 302", "default columns")
  check(columns.resize(saved, "vendor", 90.4), "a column gets narrower")
  equal(describe(saved), "name 200, vendor 90, category 150, rating 52, desc 332", "the last column takes the room")
  check(not columns.resize(saved, "vendor", 90), "same width")
  check(not columns.resize(saved, "desc", 90), "the last column has no width of its own")
  columns.resize(saved, "vendor", 5)
  equal(columns.layout(saved)[2].width, 50, "smallest width")
  columns.resize(saved, "name", 5000)
  equal(describe(saved), "name 492, vendor 50, category 150, rating 52, desc 80", "largest width")
  columns.toggle(saved, "name")
  equal(#columns.layout(saved), 5, "the name cannot be hidden")
  columns.toggle(saved, "desc")
  equal(describe(saved), "name 492, vendor 50, category 150, rating 134", "the new last column takes the room")
  for _, id in ipairs({ "vendor", "category", "rating" }) do columns.toggle(saved, id) end
  equal(describe(saved), "name 832", "only the name")
  columns.toggle(saved, "vendor")
  equal(describe(saved), "name 492, vendor 338", "a column is shown again")
  equal(columns.edge_at(columns.layout(saved), 495, 8).id, "name", "edge under the mouse")
  equal(columns.edge_at(columns.layout(saved), 470, 8), nil, "no edge there")
  equal(columns.edge_at(columns.layout(saved), 834, 8), nil, "the last column has no edge")
  local wide = columns.sanitize({ widths = { name = 700, vendor = 700, category = 700 } })
  equal(describe(wide), describe(wide), "too wide choices still fit")

  local data = merge.new_user_data()
  data.settings.columns = saved
  local copy = merge.sanitize_user(json.decode(json.encode(data)))
  equal(json.encode(copy.settings.columns), json.encode(saved), "the columns survive saving")
  equal(json.encode(columns.sanitize({ widths = { name = "x", vendor = 1, nope = 90 }, hidden = { name = true, rating = 1 } })),
    json.encode(columns.new()), "wrong values are dropped")
  equal(json.encode(columns.sanitize("text")), json.encode(columns.new()), "no saved columns")

  merge.set_field(data, "a|b", "description", " mine ")
  equal(data.plugins["a|b"].overrides.description, "mine", "own description")
  merge.set_field(data, "a|b", "description", "  ")
  equal(data.plugins["a|b"], nil, "an empty description brings the default back")
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
