--[[
  tag_list.lua

  The default tags: what a plugin is, more precisely than its category.
  data/tag_plugins.lua gives one of them to each known plugin.

  Each line is { tag, category, description }:
    tag          lower case, 24 characters at most
    category     given to the plugins that are not in the catalog; must be
                 a category or an alias of data/taxonomy.lua
    description  shown for a plugin that has no description of its own, 120
                 characters at most
]]

return {
  -- EQ
  { "parametric eq", "EQ", "Parametric EQ. Free choice of frequency, gain and width for each band." },
  { "dynamic eq", "EQ", "Dynamic EQ. Bands that react to the level, to fix a frequency only when it is too loud." },
  { "graphic eq", "EQ", "Graphic EQ. Fixed bands with one slider each." },
  { "linear phase eq", "EQ", "Linear phase EQ. Changes tone without phase shift, mostly for mastering." },
  { "passive eq", "EQ", "Passive EQ in the Pultec tradition. Broad, musical boosts and cuts." },
  { "console eq", "EQ", "EQ section of a mixing console. Quick tone shaping with character." },
  { "vintage eq", "EQ", "EQ modeled on classic hardware. Musical curves with some color." },
  { "mastering eq", "EQ", "Mastering EQ. Gentle, precise tone changes on a full mix." },
  { "tilt eq", "EQ", "Tilt EQ. Balances lows against highs with one control." },
  { "matching eq", "EQ", "EQ that analyzes the sound and suggests or matches a tonal balance." },
  { "resonance suppressor", "EQ", "Finds and reduces harsh resonances automatically." },
  { "air eq", "EQ", "High frequency enhancer. Adds air and presence." },
  { "low end tool", "EQ", "Shapes and tightens the low end of a track or mix." },

  -- Dynamics
  { "fet compressor", "Compressor", "FET compressor (1176 style). Very fast and punchy, for drums, vocals and bass." },
  { "opto compressor", "Compressor", "Optical compressor (LA-2A style). Smooth, slow leveling for vocals and bass." },
  { "vca compressor", "Compressor", "VCA compressor. Firm, punchy control for drums and groups." },
  { "vari-mu compressor", "Compressor", "Vari-mu tube compressor (Fairchild style). Smooth, warm glue for buses." },
  { "diode compressor", "Compressor", "Diode bridge compressor (Neve style). Thick and colored." },
  { "bus compressor", "Compressor", "Bus compressor. Glues drums or a full mix together." },
  { "multiband compressor", "Compressor", "Multiband compressor. Controls each frequency range separately." },
  { "parallel compressor", "Compressor", "Parallel compressor. Adds density and keeps the original transients." },
  { "spectral compressor", "Compressor", "Spectral dynamics. Works on many narrow frequency bands at once." },
  { "clean compressor", "Compressor", "Clean, flexible compressor. Controls dynamics with little color." },
  { "character compressor", "Compressor", "Compressor with a strong color of its own." },
  { "vintage compressor", "Compressor", "Compressor modeled on classic hardware." },
  { "leveler", "Compressor", "Rides the level automatically, before or instead of compression." },
  { "ducker", "Utility", "Sidechain ducking. Makes room for the kick or another track." },
  { "limiter", "Limiter", "Limiter. Stops peaks and raises the loudness." },
  { "multiband limiter", "Limiter", "Multiband limiter. Loudness with separate control of each range." },
  { "clipper", "Limiter", "Clipper. Shaves peaks for more loudness with little pumping." },
  { "gate", "Gate and Expander", "Gate. Closes when the signal is quiet, to remove noise and bleed." },
  { "expander", "Gate and Expander", "Expander. Increases dynamics, or lowers the quiet parts gently." },
  { "transient shaper", "Transient Shaper", "Transient shaper. More or less attack and sustain." },
  { "de-esser", "De-esser", "De-esser. Reduces harsh S sounds on vocals." },

  -- Saturation and distortion
  { "tube saturation", "Saturation and Distortion", "Tube saturation. Warmth and harmonics from tube circuits." },
  { "tape saturation", "Saturation and Distortion", "Tape saturation. Rounds peaks and adds warmth." },
  { "console saturation", "Saturation and Distortion", "Console color. Subtle analog saturation for tracks and buses." },
  { "saturation", "Saturation and Distortion", "Saturation. Adds harmonics, density and warmth." },
  { "preamp", "Saturation and Distortion", "Preamp emulation. Color and drive from an input stage." },
  { "distortion", "Saturation and Distortion", "Distortion. From light grit to total destruction." },
  { "overdrive", "Saturation and Distortion", "Overdrive. Soft, amp-like breakup." },
  { "fuzz", "Saturation and Distortion", "Fuzz. Thick, square distortion." },
  { "multiband distortion", "Saturation and Distortion", "Multiband distortion. A different drive for each frequency range." },
  { "waveshaper", "Saturation and Distortion", "Waveshaper or wavefolder. New harmonics from the shape of the wave." },
  { "exciter", "Saturation and Distortion", "Exciter. Adds harmonics for presence and clarity." },
  { "bass enhancer", "Saturation and Distortion", "Bass enhancer. Adds harmonics or sub to make bass heard." },
  { "amp sim", "Creative Multi-FX", "Guitar or bass amp simulation." },
  { "cabinet sim", "Creative Multi-FX", "Speaker cabinet simulation, to place after an amp." },
  { "guitar pedal", "Saturation and Distortion", "Emulation of a guitar pedal." },

  -- Lo-fi
  { "bitcrusher", "Lo-fi, Tape and Vintage", "Bitcrusher. Reduces bit depth and sample rate for digital grit." },
  { "tape machine", "Lo-fi, Tape and Vintage", "Tape machine emulation. Saturation, tone and movement of tape." },
  { "cassette", "Lo-fi, Tape and Vintage", "Cassette emulation. Narrow, noisy and unstable." },
  { "vinyl", "Lo-fi, Tape and Vintage", "Vinyl simulation. Crackle, noise and worn tone." },
  { "lo-fi", "Lo-fi, Tape and Vintage", "Lo-fi effect. Makes a sound old, worn or degraded." },
  { "vintage sampler", "Lo-fi, Tape and Vintage", "Sound of vintage samplers. Crunchy converters and filters." },
  { "wow and flutter", "Lo-fi, Tape and Vintage", "Wow and flutter. Unstable pitch, like a tired tape machine." },
  { "speaker simulation", "Lo-fi, Tape and Vintage", "Speakers, phones, radios and other small devices." },
  { "noise generator", "Lo-fi, Tape and Vintage", "Adds noise or texture to a sound." },

  -- Stereo
  { "stereo widener", "Stereo and Imaging", "Stereo widener. Makes a sound wider." },
  { "auto-pan", "Stereo and Imaging", "Auto-pan. Moves a sound between left and right." },
  { "panner", "Stereo and Imaging", "Panning tool. Places a sound in the stereo field." },
  { "mid/side tool", "Stereo and Imaging", "Mid/side processing. Treats the center and the sides separately." },
  { "stereo tool", "Stereo and Imaging", "Controls the width, balance and placement of a stereo signal." },
  { "spatial audio", "Stereo and Imaging", "Spatial or binaural placement of a sound in 3D." },

  -- Filter
  { "filter", "Filter", "Filter. Cuts or sweeps part of the spectrum." },
  { "synth filter", "Filter", "Synthesizer filter as an effect, with resonance and modulation." },
  { "envelope filter", "Filter", "Envelope filter or wah. The filter follows the level or a pedal." },
  { "creative filter", "Filter", "Creative filter: morphing, combs, vowels or sequenced movement." },
  { "phase rotator", "Filter", "All-pass filters. Smears or moves phase without changing the tone balance." },

  -- Mix bus and mastering
  { "channel strip", "Channel Strip and Console", "Channel strip. EQ, dynamics and drive in one window." },
  { "console emulation", "Channel Strip and Console", "Console emulation for every channel and the mix bus." },
  { "vocal chain", "Channel Strip and Console", "Complete vocal chain in one plugin." },
  { "drum processor", "Channel Strip and Console", "Drum processing in one plugin." },
  { "bass processor", "Channel Strip and Console", "Bass processing in one plugin." },
  { "guitar processor", "Channel Strip and Console", "Guitar mixing chain in one plugin." },
  { "mix bus processor", "Mastering", "Mix bus processor. Several finishing stages in one window." },
  { "mastering suite", "Mastering", "Mastering suite. EQ, dynamics, width and loudness in one plugin." },

  -- Modulation
  { "chorus", "Chorus", "Chorus. Thickens and widens a sound with detuned copies." },
  { "ensemble", "Ensemble", "Ensemble. Lush, multi-voice chorus of string machines." },
  { "doubler", "Ensemble", "Doubler. Artificial double tracking for vocals and guitars." },
  { "flanger", "Flanger", "Flanger. Sweeping comb filter, metallic or jet-like." },
  { "phaser", "Phaser", "Phaser. Sweeping notches for a liquid movement." },
  { "tremolo", "Tremolo and Vibrato", "Tremolo. Regular changes of volume." },
  { "vibrato", "Tremolo and Vibrato", "Vibrato. Regular changes of pitch." },
  { "rotary speaker", "Modulation", "Rotary speaker (Leslie style). For organs, guitars and synths." },
  { "ring modulator", "Modulation", "Ring modulator. Metallic, bell-like tones." },
  { "frequency shifter", "Modulation", "Frequency shifter. Moves all frequencies by the same amount." },
  { "volume shaper", "Modulation", "Draws or sequences volume changes: pumping, gating and rhythms." },
  { "modulation", "Modulation", "Modulation effect with several types: chorus, flanger, phaser and more." },

  -- Delay
  { "tape delay", "Delay and Echo", "Tape delay. Warm, wobbling repeats of tape echo machines." },
  { "analog delay", "Delay and Echo", "Analog delay (bucket brigade). Dark, soft repeats." },
  { "digital delay", "Delay and Echo", "Digital delay. Clean, precise repeats." },
  { "multi-tap delay", "Delay and Echo", "Multi-tap delay. Rhythmic patterns of echoes." },
  { "granular delay", "Delay and Echo", "Granular or pitched delay. Repeats turned into textures." },
  { "dub delay", "Delay and Echo", "Dub delay. Filtered, saturated feedback to play live." },
  { "creative delay", "Delay and Echo", "Creative delay. Repeats with modulation, effects or unusual routing." },
  { "delay", "Delay and Echo", "Delay. Echoes with several styles." },

  -- Reverb
  { "algorithmic reverb", "Reverb and Space", "Algorithmic reverb. Flexible rooms, halls and plates." },
  { "convolution reverb", "Reverb and Space", "Convolution reverb. Real spaces and devices from impulse responses." },
  { "plate reverb", "Reverb and Space", "Plate reverb. Dense and bright, a classic for vocals and snares." },
  { "spring reverb", "Reverb and Space", "Spring reverb. The boing of guitar amps and dub mixers." },
  { "hall reverb", "Reverb and Space", "Hall reverb. Long, wide spaces for strings, pads and vocals." },
  { "room reverb", "Reverb and Space", "Room reverb. Short, natural spaces." },
  { "chamber reverb", "Reverb and Space", "Echo chamber. Smooth, dense space of classic studios." },
  { "shimmer reverb", "Reverb and Space", "Shimmer reverb. Pitch-shifted tails for ethereal pads." },
  { "ambient reverb", "Reverb and Space", "Ambient reverb. Huge, evolving spaces for drones and pads." },
  { "vintage digital reverb", "Reverb and Space", "Sound of the first digital reverbs: lush, grainy, modulated." },
  { "creative reverb", "Reverb and Space", "Creative reverb. Unusual, modulated or distorted spaces." },
  { "de-reverb", "Utility", "Removes room sound from a recording." },

  -- Pitch, texture, glitch
  { "pitch correction", "Pitch, Granular and Glitch", "Pitch correction. Tunes vocals, gently or as an effect." },
  { "pitch shifter", "Pitch, Granular and Glitch", "Pitch shifter. Moves a sound up or down." },
  { "harmonizer", "Pitch, Granular and Glitch", "Harmonizer. Adds voices at chosen intervals." },
  { "voice changer", "Pitch, Granular and Glitch", "Changes the pitch, formants or character of a voice." },
  { "vocoder", "Creative Multi-FX", "Vocoder or talkbox. Makes a synth speak with a voice." },
  { "granular", "Pitch, Granular and Glitch", "Granular effect. Breaks a sound into small grains." },
  { "glitch", "Pitch, Granular and Glitch", "Glitch effect. Random or sequenced breaks in the sound." },
  { "stutter", "Pitch, Granular and Glitch", "Stutter and beat repeat. Rhythmic repeats and cuts." },
  { "half-time", "Pitch, Granular and Glitch", "Half-time. Slows loops down in sync." },
  { "tape stop", "Pitch, Granular and Glitch", "Tape stop, scratch and time effects." },
  { "spectral effect", "Creative Multi-FX", "Spectral effect. Freezes, blurs or rearranges frequencies." },
  { "resonator", "Creative Multi-FX", "Resonator. Turns any sound into tuned, ringing notes." },
  { "sequenced multi-fx", "Creative Multi-FX", "Step-sequenced chain of effects." },
  { "modular effects", "Creative Multi-FX", "Modular effects. Build your own chain with modulation." },
  { "multi-fx", "Creative Multi-FX", "Several effects in one plugin." },
  { "transition effect", "Creative Multi-FX", "Builds and drops: many effects on one control." },

  -- Repair
  { "noise reduction", "Utility", "Noise reduction. Removes hiss, hum and background noise." },
  { "de-clicker", "Utility", "Removes clicks, crackle and mouth noise." },
  { "audio repair", "Utility", "Audio repair. Several restoration tools." },
  { "voice isolation", "Utility", "Separates a voice from everything else." },
  { "de-breath", "Utility", "Lowers or removes breaths in a vocal." },

  -- Metering and utility
  { "spectrum analyzer", "Metering and Analysis", "Spectrum analyzer. Shows the frequency content." },
  { "loudness meter", "Metering and Analysis", "Loudness meter. LUFS and true peak readings." },
  { "vu meter", "Metering and Analysis", "VU meter, for gain staging." },
  { "oscilloscope", "Metering and Analysis", "Oscilloscope. Shows the shape of the wave." },
  { "stereo meter", "Metering and Analysis", "Shows stereo width and phase correlation." },
  { "metering suite", "Metering and Analysis", "Several meters in one window: level, spectrum, stereo and loudness." },
  { "reference tool", "Metering and Analysis", "Compares a mix with reference tracks." },
  { "mix checker", "Metering and Analysis", "Checks a mix for problems, or on other speakers." },
  { "tuner", "Metering and Analysis", "Tuner, pitch or key detection." },
  { "gain", "Utility", "Gain, phase and level utility." },
  { "phase alignment", "Utility", "Aligns the time or phase of several tracks." },
  { "vocal alignment", "Utility", "Aligns the timing or pitch of one vocal with another." },
  { "room correction", "Utility", "Corrects the response of speakers or headphones." },
  { "headphone monitoring", "Utility", "Simulates speakers or studios on headphones." },
  { "monitor control", "Utility", "Monitor section: mono, mid/side, solo and level checks." },
  { "plugin host", "Utility", "Hosts other plugins, in chains or in parallel." },
  { "routing tool", "Utility", "Sends audio between tracks, computers or devices." },
  { "dither", "Utility", "Dither. Last step before reducing bit depth." },
  { "mic modeling", "Utility", "Microphone modeling." },
  { "test tool", "Utility", "Test signals, clicks and helper tools." },
}
