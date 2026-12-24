--[[
  taxonomy.lua

  The categories, sub-categories and need tags used by the context menu and
  the browser. Edit this file to change them.

  Rules:
    - names must not contain ":" (it separates menu levels);
    - every category used in data/catalog.lua, data/catalog_vendors.lua and
      data/keywords.lua must be a category below, or an alias of one
      (tests/run.lua checks it);
    - a plugin has one primary category, an optional secondary category
      and any number of need tags;
    - a category can declare sub-categories in "subs" (the tool supports
      them), but none is used here.

  aliases: the catalog and the keyword rules describe plugins with finer
  categories ("Compressor", "Chorus"...). Each one is shown in the group
  it maps to. The same mapping converts categories chosen by the user with
  an earlier version of the tool. To split a group again, add the finer
  category to "categories" and remove its alias.

  types: the search tags that each finer category gives to its plugins, so
  that "compressor" finds compressors only, not the whole group.
]]

return {
  categories = {
    { name = "Creative and Sound Design", subs = {} },
    { name = "Delay and Reverb", subs = {} },
    { name = "Dynamics and Drive", subs = {} },
    { name = "EQ and Stereo", subs = {} },
    { name = "Filter and Lo-fi", subs = {} },
    { name = "Mix Bus and Mastering", subs = {} },
    { name = "Modulation", subs = {} },
    { name = "Utility and Metering", subs = {} },
  },

  aliases = {
    ["Pitch, Granular and Glitch"] = "Creative and Sound Design",
    ["Creative Multi-FX"] = "Creative and Sound Design",

    ["Delay and Echo"] = "Delay and Reverb",
    ["Reverb and Space"] = "Delay and Reverb",

    ["Compressor"] = "Dynamics and Drive",
    ["Limiter"] = "Dynamics and Drive",
    ["Gate and Expander"] = "Dynamics and Drive",
    ["Transient Shaper"] = "Dynamics and Drive",
    ["De-esser"] = "Dynamics and Drive",
    ["Saturation and Distortion"] = "Dynamics and Drive",

    ["EQ"] = "EQ and Stereo",
    ["Stereo and Imaging"] = "EQ and Stereo",

    ["Filter"] = "Filter and Lo-fi",
    ["Lo-fi, Tape and Vintage"] = "Filter and Lo-fi",

    ["Channel Strip and Console"] = "Mix Bus and Mastering",
    ["Mastering"] = "Mix Bus and Mastering",

    ["Chorus"] = "Modulation",
    ["Flanger"] = "Modulation",
    ["Phaser"] = "Modulation",
    ["Tremolo and Vibrato"] = "Modulation",
    ["Ensemble"] = "Modulation",

    ["Utility"] = "Utility and Metering",
    ["Metering and Analysis"] = "Utility and Metering",
  },

  types = {
    ["Compressor"] = { "compressor" },
    ["Limiter"] = { "limiter" },
    ["Gate and Expander"] = { "gate" },
    ["Transient Shaper"] = { "transient shaper" },
    ["De-esser"] = { "de-esser" },
    ["Saturation and Distortion"] = { "saturation", "distortion" },
    ["EQ"] = { "eq" },
    ["Stereo and Imaging"] = { "stereo" },
    ["Filter"] = { "filter" },
    ["Lo-fi, Tape and Vintage"] = { "lo-fi" },
    ["Channel Strip and Console"] = { "channel strip" },
    ["Mastering"] = { "mastering" },
    ["Chorus"] = { "chorus" },
    ["Flanger"] = { "flanger" },
    ["Phaser"] = { "phaser" },
    ["Tremolo and Vibrato"] = { "tremolo", "vibrato" },
    ["Ensemble"] = { "ensemble" },
    ["Modulation"] = { "modulation" },
    ["Delay and Echo"] = { "delay" },
    ["Reverb and Space"] = { "reverb" },
    ["Creative Multi-FX"] = { "multi-fx" },
    ["Metering and Analysis"] = { "metering" },
    ["Utility"] = { "utility" },
  },

  -- Plugins without a valid category are listed under this name.
  uncategorized = "Uncategorized",

  -- Need tags: what you want to achieve rather than what the plugin is.
  tags = {
    "warmth", "width", "punch", "glue", "clean up", "space", "movement",
    "grit", "lo-fi", "color", "loudness", "analysis", "sound design",
  },
}
