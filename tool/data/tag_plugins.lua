--[=[
  tag_plugins.lua

  One default tag for each known effect plugin, by vendor:

    v("Vendor", [[
      tag: Plugin Name; Other Plugin
    ]])

  Tags come from data/tag_list.lua. Plugin names are written without the
  vendor; case, spaces, punctuation and version numbers are ignored when
  they are compared with the installed plugins (see core/library.lua).

  A plugin listed here but not in the catalog gets the category and the
  description of its tag. v(vendor, list, true) is for plugins with very
  common names: they only match when the vendor is the right one.

  Sources: public product names and descriptions of the vendors; for
  Airwindows, the index published with its MIT licensed source code.
  Plugin and vendor names belong to their respective owners.
]=]

local vendors = {}

local function v(vendor, list, strict)
  vendors[#vendors + 1] = { vendor = vendor, list = list, strict = strict == true }
end

v("2CAudio", [[
  stereo tool: Precedence
  algorithmic reverb: Aether; Breeze; Breeze 2
  creative reverb: B2
  resonator: Kaleidoscope
]])

v("A.O.M.", [[
  parametric eq: tranQuilizr; tranQuilizr G2
  limiter: Invisible Limiter; Invisible Limiter G2
  stereo tool: Stereo Imager D
]])

v("Aberrant DSP", [[
  cassette: SketchCassette; SketchCassette II
  lo-fi: Digitalis
]])

v("Accusonus", [[
  leveler: ERA Voice Leveler
  gate: Drumatom
  de-esser: ERA De-Esser
  drum processor: Beatformer
  de-reverb: ERA Reverb Remover; ERA-R
  noise reduction: ERA Noise Remover; ERA-N
  audio repair: ERA De-Clipper; ERA Plosive Remover; ERA Voice AutoEQ
]])

v("Acon Digital", [[
  parametric eq: Equalize
  chorus: Multiply
  algorithmic reverb: Verberate; Verberate Immersive
  de-reverb: DeVerberate
  noise reduction: DeNoise; Extract:Dialogue
  de-clicker: DeClick
  audio repair: DeClip; DeFilter; DeHum
]])

v("Acustica Audio", [[
  passive eq: Purple
  vari-mu compressor: Ultramarine
  channel strip: Cream; Pink; Sand
  multi-fx: Nebula
]], true)

v("Airwindows", [[
  parametric eq: AngleEQ; AverMatrix; BezEQ; BezEQ2; BezEQ3; BezEQ4; BiquadStack; EQ; FatEQ; Hull2; Parametric; ResEQ; ResEQ2; SmoothEQ; SmoothEQ2; SmoothEQ3; Stonefire
  graphic eq: PearEQ; PearLiteEQ
  passive eq: Baxandall; Baxandall2; Baxandall3
  console eq: MackEQ
  tilt eq: ToneSlant
  resonance suppressor: Preponderant
  air eq: Air; Air2; Air3; Air4; Energy; Energy2; PurestAir; Silken
  low end tool: Elliptical; Hermepass; Infrasonic; Sidepass; SubTight
  vari-mu compressor: Pressure4; Pressure5; Pressure6; VariMu
  bus compressor: curve; Logical4; Recurve; X2Buss
  clean compressor: BeziComp; ButterComp; ButterComp2; Dynamics; Dynamics2; Dynamics3; PurestSquish; StoneFireComp
  character compressor: BrassRider; Compresaturator; DrumSlam; Overheads; Podcast; PodcastDeluxe; Pop; Pop2; Pop3; Pyewacket; Surge; SurgeTide; Swell; Thunder
  limiter: BlockParty; Meltdown
  clipper: ADClip7; ADClip8; ADClip9; AQuickVoiceClip; ClipOnly; ClipOnly2; ClipOnly3; ClipSoftly; Facet; FinalClip; Hypersoft; Longhand; OneCornerClip
  gate: DigitalBlack; Gatelope; SoftGate
  transient shaper: Point; Smooth
  de-esser: Acceleration; Acceleration2; DeBess; DeEss; EverySlew; GoldenSlew; PlatinumSlew; Slew; Slew2; Slew3; Slew4
  tube saturation: Hard Vacuum; HardVacuum; Tube; Tube2
  tape saturation: Discontapeity; Dubly; Dubly2; Dubly3; Sinew; Tape; TapeBias; TapeFat; TapeHack; TapeHack2
  console saturation: Apicolypse; BussColors4; Calibre; Cider; Crystal; Desk; Desk4; Elation; Luxor; Neverland; Precious; TransDesk; TubeDesk; ZOutputStage
  saturation: Channel4; Channel5; Channel6; Channel7; Channel8; Channel9; ChannelX; Coils; Coils2; Creature; Density; Density2; Density3; Discontinuity; Dyno; Focus; Hype; Inflamer; Interstage; Mojo; PurestDrive; PurestSaturation; PurestWarm; PurestWarm2; PurestWarm3; Remap; Righteous4; ShortBuss; SingleEndedTriode; Spiral; Spiral2; SquareRoot; Sweeten; Zoom
  preamp: Mackity
  distortion: Bite; Cojones; Dirt; Disintegrate; Distortion; Drive; DustBunny; Edge; HighImpact; Huge; Loud; NCSeventeen; PowerSag; PowerSag2; UnBox
  overdrive: Weave
  multiband distortion: MultiBandDistortion
  waveshaper: Fracture; Fracture2; Nikola; Pafnuty; Pafnuty2; Shape; Trianglizer; uLawDecode; uLawEncode
  exciter: Exciter
  bass enhancer: BassKit; DubCenter; DubSub; DubSub2; FathomFive; Floor; OrbitKick; Weight
  amp sim: BassAmp; BassDrive; BigAmp; ChimeyDeluxe; ChimeyGuitar; ChimeyGuitar2; CrickBass; FireAmp; GrindAmp; LeadAmp; LilAmp; MidAmp; PointyDeluxe; PointyGuitar; PunchyDeluxe; PunchyDeluxe2; Wolfbot
  cabinet sim: Cabs; Cabs2
  guitar pedal: Gringer; GuitarConditioner
  bitcrusher: BitGlitter; DeRez; DeRez2; DeRez3; DeRez4; DeRez5; HipCrush
  tape machine: ChromeOxide; FromTape; IronOxide5; IronOxideClassic; IronOxideClassic2; ToTape5; ToTape6; ToTape7; ToTape8; ToTape9
  vinyl: CrunchyGrooveWear; Deckwrecka; GrooveWear; ToVinyl4
  vintage sampler: DeBez; Donut; Pockey; Pockey2
  wow and flutter: Flutter; Flutter2
  noise generator: DarkNoise; ElectroHat; Noise; TapeDust; TapeDustFix; Texturize; TexturizeMS; VoiceOfTheStarship
  stereo widener: Srsly; Srsly2; Srsly3; StereoFX; SweetWide; Wider
  auto-pan: AutoPan
  panner: BitDualPan; BitShiftPan; PurestDualPan
  mid/side tool: EdIsDim; MidSide; MoNoam
  filter: Average; Biquad; Biquad2; BiquadDouble; BiquadHiLo; BiquadNonLin; BiquadOneHalf; BiquadPlus; BiquadTriple; Capacitor; Capacitor2; FastDistance; Highpass; Highpass2; Hull; Hypersonic; HypersonX; Isolator; Isolator2; Isolator3; Kalman; Lowpass; Lowpass2; Pear; Pear2; PrimeFIR; RetroBass; SideDull; Ultrasonic; UltrasonicLite; UltrasonicMed; UltrasonX
  synth filter: AngleFilter; Aura; Dattorro; Holt; Holt2; Suzan; XBandpass; XHighpass; XLowpass; XNotch; XRegion; YBandpass; YHighpass; YLowpass; YNotBandpass; YNotch; YNotHighpass; YNotLowpass; YNotNotch; ZAcidLowpass; ZBandpass; ZBandpass2; ZHighpass; ZHighpass2; ZLowpass; ZLowpass2; ZNotch; ZNotch2; ZRegion; ZRegion2
  phase rotator: PhaseNudge
  channel strip: CStrip; CStrip2
  console emulation: AtmosphereBuss; AtmosphereChannel; C5RawBuss; C5RawChannel; Console0Buss; Console0Channel; Console4Buss; Console4Channel; Console5Buss; Console5Channel; Console5DarkCh; Console6Buss; Console6Channel; Console7Buss; Console7Cascade; Console7Channel; Console7Crunch; Console8BussHype; Console8BussIn; Console8BussOut; Console8ChannelHype; Console8ChannelIn; Console8ChannelOut; Console8LiteBuss; Console8LiteChannel; Console8SubHype; Console8SubIn; Console8SubOut; Console9Buss; Console9Channel; ConsoleLABuss; ConsoleLAChannel; ConsoleMCBuss; ConsoleMCChannel; ConsoleMDBuss; ConsoleMDChannel; EveryConsole; PDBuss; PDChannel; PurestConsole2Buss; PurestConsole2Channel; PurestConsole3Buss; PurestConsole3Channel; PurestConsole4; PurestConsoleBuss; PurestConsoleChannel
  mastering suite: DubPlate; DubPlate2; Mastering; Mastering2
  chorus: Chorus; ChorusEnsemble; StereoChorus; TakeCare
  ensemble: Ensemble; StereoEnsemble
  doubler: ADT; StereoDoubler; TripleSpread
  tremolo: Tremolo; TremoSquare
  vibrato: GalacticVibe; Vibrato
  ring modulator: RingModulator
  tape delay: TapeDelay; TapeDelay2
  creative delay: Echojam; PitchDelay
  delay: Doublelay; PurestEcho; SampleDelay
  algorithmic reverb: Chamber; Chamber2; CreamCoat; Distance2; MatrixVerb; NonlinearSpace; PocketVerbs; Reverb; Ultralight; Ultralight2; Verbity; Verbity2; VerbSevens; VerbSixes; VerbThic; VerbTiny
  plate reverb: kPlate140; kPlate240; kPlateA; kPlateB; kPlateC; kPlateD
  hall reverb: kBeyond; kCathedral; kCathedral2; kCathedral3; kCathedral4; kCathedral5; kCyberCity; kGuitarHall; kRockstar; kRockstar2
  room reverb: kGuitarHall2; kStation; kWoodRoom; WoodenBox; WoodenChest
  chamber reverb: kChamberAR
  ambient reverb: Galactic; Galactic2; Galactic3; Infinity; Infinity2; kAlienSpaceship; kCosmos
  vintage digital reverb: CrunchCoat; MV; MV2
  creative reverb: BrightAmbience; BrightAmbience2; BrightAmbience3; ClearCoat; CloudCoat; Distance; Distance3; Hombre; Melt; StarChild; StarChild2
  pitch shifter: GlitchShifter; PitchNasty
  glitch: ContentHideD
  spectral effect: LRConvolve; LRConvolve2; LRConvolve3; Silhouette
  multi-fx: Airwindows Consolidated
  noise reduction: DeHiss; DeNoise
  de-clicker: DeCrackle
  mix checker: PeaksOnly; SlewOnly; SlewSonic; SubsOnly
  gain: Balanced; BitShiftGain; DCVoltage; EveryTrim; Flipity; HermeTrim; LeftoMono; LRFlipTimer; MSFlipTimer; PurestFade; PurestGain; RightoMono
  phase alignment: Golem; SampleUndelay
  headphone monitoring: Cans; CansAW
  monitor control: Monitoring; Monitoring2; Monitoring3; VoiceTrick
  dither: Beam; BuildATPDF; Dark; Ditherbox; DitherFloat; DitherMeDiskers; DitherMeTimbers; DoublePaul; HighGlossDither; NaturalizeDither; NodeDither; NotJustAnotherCD; NotJustAnotherDither; PaulDither; PaulWide; RawGlitters; RawTimbers; SpatializeDither; StudioTan; TapeDither; TPDFDither; TPDFWide; VinylDither
  test tool: SoftClock; SoftClock2; SoftClock3
]], true)

v("Analog Obsession", [[
  passive eq: Rare; RareSE
  console eq: Harqules; HLQSE; MERICA; SSQ
  vintage eq: BLENDEQ; MaxBax
  mastering eq: N492ME
  fet compressor: FETish
  opto compressor: LALA; YALA
  vca compressor: dBComp
  vari-mu compressor: Kolin; VariMoon
  diode compressor: BritPressor
  bus compressor: BUSTERse
  multiband compressor: KolinMB
  character compressor: COMBOX
  console saturation: Konsol
  preamp: BritPre; PreBOX; TuPRE
  distortion: Distox
  guitar pedal: PEDALz
  channel strip: BritChannel; CHANNEV; FrankCS
  vocal chain: SweetVox
  drum processor: SweetDrums
  algorithmic reverb: Room041
]])

v("Antares", [[
  clean compressor: AVOX Punch
  de-esser: AVOX Sybil; Sybil
  tube saturation: AVOX Warm
  vocal chain: Vocal Prep
  doubler: AVOX Choir; AVOX Duo; Choir; Duo
  pitch correction: Auto-Tune 2026; Auto-Tune Access; Auto-Tune Artist; Auto-Tune EFX; Auto-Tune EFX+; Auto-Tune Evo; Auto-Tune Hybrid; Auto-Tune Live; Auto-Tune Pro; Auto-Tune Pro X
  harmonizer: Harmony Engine; Harmony Engine Evo; Harmony Player
  voice changer: Articulator; Aspire; AVOX Articulator; AVOX Aspire; AVOX Mutator; AVOX Throat; AVOX Throat Evo; Metamorph; Mutator; Throat
  vocoder: Auto-Tune Vocodist; Vocodist
  stutter: Auto-Tune Slice
  mic modeling: Mic Mod; Mic Mod EFX
]])

v("APU Software", [[
  clean compressor: APU Loudness Compressor
  limiter: APU Loudness Limiter
  loudness meter: APU Loudness Meter
]])

v("Arturia", [[
  mastering eq: EQ SITRAL-295
  fet compressor: Comp FET-76
  vca compressor: Comp VCA-65
  vari-mu compressor: Comp TUBE-STA
  diode compressor: Comp DIODE-609
  bus compressor: Bus FORCE
  limiter: Bus PEAK
  tube saturation: Dist TUBE-CULTURE
  preamp: Pre 1973; Pre TridA; Pre V76
  overdrive: Dist OPAMP-21
  multiband distortion: Dist COLDFIRE
  exciter: Bus EXCITER-104
  tape machine: Tape J-37
  cassette: Tape MELLO-FI
  synth filter: Filter M12; Filter MINI; Filter SEM; M12 Filter; Mini Filter; SEM Filter
  chorus: Chorus DIMENSION-D; Chorus JUN-6
  flanger: Flanger BL-20
  phaser: Phaser BI-TRON
  tape delay: Delay TAPE-201
  analog delay: Delay BRIGADE; Delay MEMORY-BRIGADE
  delay: Delay ETERNITY
  algorithmic reverb: Rev INTENSITY
  plate reverb: Rev PLATE-140
  spring reverb: Rev SPRING-636
  vintage digital reverb: Rev LX-24
  granular: Efx FRAGMENTS
  sequenced multi-fx: Efx MOTIONS
  multi-fx: Efx AMBIENT; Efx REFRACT
]])

v("Auburn Sounds", [[
  spectral compressor: Lens
  gate: Renegate
  transient shaper: Couture
  panner: Panagement; Panagement 2
  pitch correction: Graillon; Graillon 2; Graillon 3
  pitch shifter: Inner Pitch; Inner Pitch 2
]])

v("Audified", [[
  vintage compressor: U73b Compressor
  console saturation: STA Preamp; U78 Saturator
  exciter: STA Enhancer
  amp sim: GK Amplification
  vocal chain: ToneSpot Voice Pro
  drum processor: ToneSpot Drum Pro
  bass processor: ToneSpot Bass Pro
  guitar processor: ToneSpot Acoustic Pro; ToneSpot Electric Pro
  mix checker: MixChecker; MixChecker Pro
]])

v("Audio Assault", [[
  saturation: HeadCrusher
  amp sim: Amp Locker; Blacksun; Duality Bass Studio; Hellbeast; RVXX; Sigma
  drum processor: Druminator
]])

v("Audio Damage", [[
  character compressor: Rough Rider; Rough Rider 3
  distortion: Kombinat; Kombinat Dva; Kombinat Tri
  fuzz: FuzzPlus; FuzzPlus 3
  synth filter: Filterstation; FilterStation 2
  chorus: Fluid
  flanger: Liquid
  phaser: Phase Two
  volume shaper: BigSeq
  tape delay: Ratshack Reverb
  dub delay: Dubstation; Dubstation 2
  creative delay: Other Desert Cities; Ronin
  algorithmic reverb: Eos; Eos 2
  pitch shifter: Discord; Discord 4
  glitch: Automaton
  stutter: Replicant; Replicant 2
]])

v("Audio Ease", [[
  speaker simulation: Speakerphone; Speakerphone 2
  spatial audio: 360pan; Indoor
  convolution reverb: Altiverb; Altiverb 7; Altiverb 8
]])

v("Audiomovers", [[
  routing tool: LISTENTO; LISTENTO Receiver; OMNIBUS
]])

v("Audiority", [[
  bus compressor: LDC2 Compander; Solidus VCA500
  preamp: Pre X7
  distortion: Distortion 1; Heavy Pedal mkII; Klirrton Grindstein; The Abuser
  overdrive: Dr Drive; Green Reaper
  fuzz: Big Goat; Blue Face
  exciter: Harmonic Maximizer
  amp sim: L12X Solid State Amplifier
  tremolo: Tube Modulator
  tape delay: Echoes T7E; Echoes T7E MkII
  creative delay: Deleight
  algorithmic reverb: XenoVerb
  vintage digital reverb: Space Station UM282
  pitch shifter: Pitch Shifter 910
  granular: GrainSpace
]])

v("AudioThing", [[
  parametric eq: Blindfold EQ; Things - Flip EQ
  waveshaper: Wave Box
  exciter: Type A; Type B
  bitcrusher: Things - Crusher
  tape machine: Reels
  vinyl: Vinyl Strip
  lo-fi: Wires
  vintage sampler: miniBit
  speaker simulation: Speakers
  creative filter: Filterjam
  tremolo: Things - Motor
  tape delay: Outer Space
  dub delay: Dub Filter
  creative delay: Moon Echo
  convolution reverb: Fog Convolver; Fog Convolver 2
  spring reverb: Springs
  vocoder: Talkbox
  granular: Things - Bubbles; Things - Texture
  spectral effect: Frostbite
  resonator: Gong Amp
]])

v("Avid", [[
  distortion: Sci-Fi
  bitcrusher: Lo-Fi
]], true)

v("BABY Audio", [[
  resonance suppressor: Smooth Operator; Smooth Operator Pro
  parallel compressor: I Heart NY; IHNY-2; Parallel Aggressor
  tape saturation: TAIP
  lo-fi: Super VHS
  chorus: Magic Switch
  creative delay: Comeback Kid; Magic Dice
  algorithmic reverb: Crystalline
  creative reverb: Spaced Out
  voice changer: Humanoid
  granular: Grainferno
  transition effect: Transit; Transit 2
]])

v("BeatSkillz", [[
  tube saturation: Valvesque
  vintage sampler: SampleX; SampleX V3
]])

v("Bettermaker", [[
  mastering eq: EQ232D; Passive Equalizer
  bus compressor: Bus Compressor DSP
  limiter: Mastering Limiter
]])

v("Black Rooster Audio", [[
  parametric eq: ProEQ-7
  passive eq: VEQ-1P; VEQ-5
  console eq: KH-EQ1; OmniTec-67A
  fet compressor: VLA-FET
  opto compressor: VLA-2A; VLA-2A Mark II; VLA-3A
  vca compressor: BlackAsh SC-5
  tape saturation: Magnetite
  preamp: VPRE-31A; VPRE-376; VPRE-562A; VPRE-73
  amp sim: Cypress TT-15; Edelweiss
  filter: VHL-3C
  plate reverb: RO-140; RO-GOLD
  spring reverb: RO-SPR
]])

v("Black Salt Audio", [[
  low end tool: Low Control
  clipper: BSA Clipper
  gate: Silencer
  distortion: Escalator
  speaker simulation: Telofi
]])

v("BLEASS", [[
  dynamic eq: BLEASS Motion EQ
  clean compressor: BLEASS Compressor
  limiter: BLEASS Limiter
  saturation: BLEASS Saturator
  bitcrusher: BLEASS Lo-Fi
  synth filter: BLEASS Filter
  chorus: BLEASS Chorus
  phaser: BLEASS Phaser
  tremolo: BLEASS Tremolo
  delay: BLEASS Delay
  algorithmic reverb: BLEASS Reverb
  shimmer reverb: BLEASS Shimmer
  harmonizer: BLEASS Voices
  granular: BLEASS Granulizer
  half-time: BLEASS SlowMachine
]])

v("Blue Cat Audio", [[
  parametric eq: Blue Cat's Parametr'EQ; Blue Cat's Triple EQ
  linear phase eq: Blue Cat's Liny EQ
  multiband compressor: Blue Cat's MB-5 Dynamix
  clean compressor: Blue Cat's Dynamics
  limiter: Blue Cat's Protector
  distortion: Blue Cat's Destructor
  amp sim: Blue Cat's Axiom; Blue Cat's Free Amp; Blue Cat's Re-Guitar
  chorus: Blue Cat's Chorus
  flanger: Blue Cat's Flanger; Blue Cat's Stereo Flanger
  phaser: Blue Cat's Phaser; Blue Cat's Stereo Phaser
  multi-tap delay: Blue Cat's Late Replies
  modular effects: Blue Cat's Plug'n Script
  spectrum analyzer: Blue Cat's FreqAnalyst; Blue Cat's FreqAnalyst Multi; Blue Cat's FreqAnalyst Pro
  vu meter: Blue Cat's Digital Peak Meter Pro; Blue Cat's DP Meter Pro
  oscilloscope: Blue Cat's Oscilloscope Multi
  stereo meter: Blue Cat's StereoScope Multi; Blue Cat's StereoScope Pro
  gain: Blue Cat's Gain
  plugin host: Blue Cat's MB-7 Mixer; Blue Cat's PatchWork
  routing tool: Blue Cat's Connector; Blue Cat's Freeceiver
]])

v("Bogren Digital", [[
  amp sim: Ampknob; Ampknob RevC
]])

v("BOOM Library", [[
  sequenced multi-fx: Enrage
]])

v("Boz Digital Labs", [[
  console eq: The Hoser; The Hoser XT
  tilt eq: T-Bone; T-Bone 2
  low end tool: Little Foot; Mongoose
  character compressor: +10dB Compressor; Manic Compressor
  clipper: Big Clipper; Big Clipper 2
  gate: Gatey Watey
  transient shaper: Transgressor; Transgressor 2
  distortion: Provocative
  bass enhancer: Bark of Dog; Bark of Dog 2; Bark of Dog 3; Das Boot
  panner: Pan Knob
  drum processor: El Clapo; Sasquatch; Sasquatch 2
  delay: Imperial Delay
]])

v("Brainworx", [[
  dynamic eq: bx_dynEQ V2
  console eq: bx_2098 EQ
  mastering eq: bx_digital V2; bx_digital V3; bx_hybrid V2
  resonance suppressor: bx_refinement
  low end tool: bx_subfilter
  opto compressor: bx_opto; bx_opto Pedal
  bus compressor: bx_glue; bx_townhouse Buss Compressor
  limiter: bx_limiter; bx_limiter True Peak
  multiband limiter: bx_XL V2
  saturation: bx_saturator V2
  distortion: bx_blackdist2; bx_distorange; bx_metal2
  overdrive: bx_greenscreamer; bx_yellowdrive
  bass enhancer: bx_boom; bx_boom V3; bx_subsynth
  amp sim: bx_bassdude; bx_megadual; bx_megasingle; bx_rockergain100; bx_rockrack; bx_rockrack V3
  stereo widener: bx_shredspread; bx_stereomaker
  mid/side tool: bx_control V2; bx_panEQ; bx_solo
  filter: bx_cleansweep; bx_cleansweep Pro; bx_cleansweep V2
  channel strip: bx_console AMEK 200; bx_console AMEK 9099; bx_console Focusrite SC; bx_console N; bx_console SSL 4000 E; bx_console SSL 4000 G; bx_console SSL 9000 J; bx_enhancer
  mastering suite: bx_masterdesk; bx_masterdesk Classic; bx_masterdesk Pro; bx_masterdesk True Peak
  chorus: bx_bluechorus2
  digital delay: bx_delay 2500
  algorithmic reverb: bx_aura
  room reverb: bx_rooMS
  pitch correction: bx_crispytuner
  metering suite: bx_meter
  tuner: bx_tuner
]])

v("Cableguys", [[
  multiband compressor: CompressorShaper
  transient shaper: DrumShaper; Snapback
  waveshaper: CrushShaper; DriveShaper
  noise generator: NoiseShaper
  stereo widener: WidthShaper
  auto-pan: PanCake; PanCake 2; PanShaper
  synth filter: FilterShaper; FilterShaper Core; FilterShaper XL
  volume shaper: VolumeShaper; VolumeShaper 6
  modulation: LiquidShaper
  creative reverb: ReverbShaper
  half-time: HalfTime
  tape stop: TimeShaper
  sequenced multi-fx: ShaperBox; ShaperBox 2; ShaperBox 3
]])

v("Caelum Audio", [[
  expander: Beef
  tape saturation: Tape Cassette Pro; Tape Pro
  cassette: Tape Cassette; Tape Cassette 2
  chorus: Choric
  modulation: Flux Pro
]])

v("Camel Audio", [[
  distortion: CamelCrusher
  multi-fx: CamelPhat; CamelSpace
]])

v("Celemony", [[
  wow and flutter: Capstan
  pitch correction: Melodyne; Melodyne 5; Melodyne 5 ARA
]])

v("Chowdhury DSP", [[
  overdrive: ChowCentaur
  guitar pedal: BYOD
  tape machine: CHOW Tape Model; ChowTapeModel
  phaser: ChowPhaser
  creative delay: ChowMatrix
  test tool: ChowMultiTool
]])

v("Cockos", [[
  parametric eq: ReaEQ
  multiband compressor: ReaXcomp
  clean compressor: ReaComp
  limiter: ReaLimit
  gate: ReaGate
  delay: ReaDelay
  algorithmic reverb: ReaVerbate
  convolution reverb: ReaVerb
  pitch correction: ReaTune
  pitch shifter: ReaPitch
  vocoder: ReaVocode
  modular effects: ReaJS
  noise reduction: ReaFir
  routing tool: ReaInsert; ReaStream
]])

v("Cradle", [[
  low end tool: The Prince
  mix bus processor: The God Particle
]])

v("Crane Song", [[
  tape saturation: Phoenix; Phoenix II
]])

v("CrumplePop", [[
  leveler: Levelmatic
  noise reduction: AudioDenoise AI; EchoRemover AI; RustleRemover AI; TrafficRemover AI; WindRemover AI
  de-breath: PopRemover AI
]])

v("Cymatics", [[
  lo-fi: Origin
  drum processor: Diablo; Diablo Lite
]], true)

v("Cytomic", [[
  bus compressor: The Glue
  overdrive: The Scream
  synth filter: The Drop
]])

v("D16 Group", [[
  limiter: Frontier
  tube saturation: Redoptor; Redoptor 2
  multiband distortion: Devastor; Devastor 2
  vintage sampler: Decimort; Decimort 2
  chorus: Syntorus; Syntorus 2
  flanger: Antresol
  phaser: Fazortan; Fazortan 2
  modulation: Godfazer
  multi-tap delay: Tekturon
  delay: Sigmund; Sigmund 2
  algorithmic reverb: Toraverb; Toraverb 2
  room reverb: Spacerek
]])

v("Dada Life", [[
  distortion: Sausage Fattener
  transition effect: Endless Smile
]])

v("dblue", [[
  bitcrusher: dblue Crusher
  tape stop: dblue TapeStop
]])

v("de-essr", [[
  de-esser: de-essr
]])

v("Dear Reality", [[
  spatial audio: dearVR AMBI MICRO; dearVR MICRO; dearVR MUSIC; dearVR PRO; dearVR PRO 2
  algorithmic reverb: EXOVERB; EXOVERB MICRO
  headphone monitoring: dearVR MIX; dearVR MONITOR
]])

v("Denis Tihanov", [[
  algorithmic reverb: OrilRiver
]])

v("Denise", [[
  character compressor: Dragon Fire; Punisher
  distortion: God Mode
  bass enhancer: Bass XL; Bass XXL; Sub Generator
  cassette: Bad Tape; Bad Tape 2
  noise generator: Noize; Noize 2
  creative filter: Motion Filter; The Sweeper
  delay: Slappy
  plate reverb: Perfect Plate; Perfect Plate XL
  room reverb: Perfect Room; Perfect Room 2
]])

v("Devious Machines", [[
  multiband compressor: Multiband X6
  ducker: Duck
  noise generator: Texture
  harmonizer: Pitch Monster
  sequenced multi-fx: Infiltrator; Infiltrator 2
]])

v("discoDSP", [[
  character compressor: NightShine
]])

v("DMG Audio", [[
  parametric eq: EQuality; EQuick; EQuilibrium
  dynamic eq: Essence
  bus compressor: TrackComp; TrackComp 2
  multiband compressor: Multiplicity
  clean compressor: Compassion
  limiter: TrackLimit
  multiband limiter: Limitless
  gate: TrackGate
  expander: Expurgate
  de-esser: TrackDS
  multi-fx: PitchFunk
  metering suite: Dualism; TrackMeter
  gain: TrackControl
]])

v("Dreamtonics", [[
  voice changer: Synthesizer V Studio 2 Core ARA Plugin
  voice changer: Vocoflex
]])

v("Eventide", [[
  parametric eq: SplitEQ
  vintage eq: EQ45; EQ65
  character compressor: Omnipressor
  transient shaper: Fission; Physion; Physion Mk II
  distortion: CrushStation
  fuzz: PitchFuzz
  channel strip: E-Channel; UltraChannel
  chorus: TriceraChorus
  doubler: MicroPitch; MicroPitch Immersive
  flanger: Instant Flanger; Instant Flanger Mk II
  phaser: Instant Phaser; Instant Phaser Mk II
  tremolo: TremoloPan; Undulator
  rotary speaker: Rotary Mod
  multi-tap delay: H3000 Band Delays; UltraTap
  granular delay: Crystals
  algorithmic reverb: UltraReverb
  spring reverb: Spring
  room reverb: Tverb
  shimmer reverb: ShimmerVerb
  ambient reverb: Blackhole; Blackhole Immersive
  vintage digital reverb: 2016 Stereo Room; SP2016; SP2016 Reverb
  creative reverb: MangledVerb; Temperance; Temperance Lite; Temperance Pro
  pitch shifter: H910 Dual Harmonizer; H910 Harmonizer; H949 Dual Harmonizer; H949 Harmonizer
  harmonizer: Octavox; Quadravox
  multi-fx: H3000 Factory
  phase alignment: Precision Time Align
]])

v("Excite Audio", [[
  console eq: Lifeline EQ Module; LL EQ Module
  clean compressor: Lifeline Comp Module; LL Comp Module
  preamp: Lifeline Pre Module; LL Pre Module
  lo-fi: Lifeline Wear Module; LL Wear Module
  channel strip: Lifeline Console; Lifeline Console Lite
  modulation: Lifeline Mod Module; LL Mod Module
  creative reverb: Lifeline Expanse
  sequenced multi-fx: Motion Dimension; Motion Fractal; Motion Harmonic
  spectrum analyzer: VISION 4X
]])

v("Exponential Audio", [[
  algorithmic reverb: NIMBUS; Phoenix Surround; PhoenixVerb; Stratus
  creative reverb: R2; R4; Symphony
  multi-fx: Excalibur
]])

v("FabFilter", [[
  dynamic eq: Pro-Q; Pro-Q 2; Pro-Q 3; Pro-Q 4
  multiband compressor: Pro-MB
  clean compressor: Pro-C; Pro-C 2
  limiter: Pro-L; Pro-L 2
  gate: Pro-G
  de-esser: Pro-DS
  multiband distortion: Saturn; Saturn 2
  synth filter: Micro; Simplon; Volcano; Volcano 2; Volcano 3
  creative delay: Timeless; Timeless 2; Timeless 3
  algorithmic reverb: Pro-R; Pro-R 2
]])

v("Fielding DSP", [[
  exciter: Reviver
]])

v("Flux", [[
  mastering eq: Epure
  clean compressor: Alchemist; Pure Compressor; Solera
  limiter: Elixir; Pure Limiter
  expander: Pure DCompressor; Pure Expander
  transient shaper: BitterSweet; BitterSweet Pro
  stereo tool: StereoTool
  spatial audio: Ircam HEar; SPAT; Spat Revolution
  algorithmic reverb: Ircam Verb; Verb Session
  voice changer: Ircam TRAX; TRAX Source Filter; TRAX Transformer
  metering suite: MiRA; MiRA Session; Pure Analyzer
]])

v("Focusrite", [[
  parametric eq: Scarlett EQ
  console eq: Midnight EQ; Red 2 Equaliser
  matching eq: FAST Balancer; FAST Equaliser; FAST Reveal
  vca compressor: Red 3 Compressor
  clean compressor: FAST Compressor; Midnight Compressor; Scarlett Compressor
  limiter: FAST Limiter
  gate: Scarlett Gate
  algorithmic reverb: FAST Verb; Scarlett Reverb
]])

v("Freakshow Industries", [[
  glitch: Backmask; Dumpster Fire
  tape stop: Mishby
]])

v("Fuse Audio Labs", [[
  vintage eq: RS-W2395C
  vintage compressor: VCL-25A; VCL-373; VCL-515; VCL-864U
  tube saturation: TCS-68
  distortion: Dozer-Drive
  tape machine: Flywheel
  analog delay: Bucket-500
  plate reverb: VREV-140
  spring reverb: VREV-666
]])

v("Glitchmachines", [[
  multiband distortion: Subvert
  granular delay: Hysteresis
  glitch: Cataract; Convex; Fracture; Fracture XT
  modular effects: Quadrant
]])

v("Goodhertz", [[
  tilt eq: Tiltshift; Tone Control
  character compressor: Vulf Compressor
  limiter: Faraday Limiter
  tape saturation: Tupe
  lo-fi: Lossy
  wow and flutter: Wow Control
  panner: Panpot
  mid/side tool: Midside; Midside Matrix
  tremolo: Trem Control; Tremolo Control
  creative reverb: Megaverb
  gain: Loudness
  headphone monitoring: CanOpener; Canopener Studio
  dither: Good Dither
]])

v("granulr", [[
  granular: granulr
]])

v("Gvst", [[
  graphic eq: GGraphic
  multiband compressor: GMulti
  limiter: GLim
  clipper: GClip
  gate: GGate
  chorus: GChorus
  delay: GDelay
  pitch correction: GSnap
]])

v("Harrison", [[
  console eq: AVA Legacy Q
  mastering eq: AVA Mastering EQ
  multiband compressor: AVA Multi-Band Compressor
  spectral compressor: AVA Spectral Compressor
  de-esser: AVA De-Esser
  channel strip: 32C Channel; 32Classic Channel Strip
  vocal chain: AVA Vocal Flow
  drum processor: AVA Drum Flow
  bass processor: AVA Bass Flow
]])

v("HEDD", [[
  phase alignment: HEDD Lineariser; Lineariser
]])

v("HOFA", [[
  dynamic eq: IQ-EQ
  clean compressor: IQ-Comp
  limiter: IQ-Limiter
  convolution reverb: IQ-Reverb
  spectrum analyzer: IQ-Analyser
]])

v("HoRNet", [[
  graphic eq: Graffio; HoRNet Graffio
  passive eq: HoRNet SW34EQ
  matching eq: HoRNet TotalEQ
  fet compressor: HoRNet Fat-FET
  multiband compressor: HoRNet Multicomp; HoRNet Multicomp Plus
  spectral compressor: HoRNet ThirtyOne
  leveler: HoRNet AutoGain Pro; HoRNet The Normalizer
  limiter: HoRNet Magnus; HoRNet Magnus Lite
  de-esser: HoRNet Sybilla; HoRNet Sybilla Pro
  tape saturation: HoRNet Tape
  console emulation: HoRNet AnalogStage
  chorus: HoRNet Chorus60
  delay: HoRNet DeeLay
  convolution reverb: HoRNet Spaces
  loudness meter: HoRNet ELM128; HoRNet LU Meter
  vu meter: HoRNet VU Meter
]])

v("Ignite Amps", [[
  passive eq: PTEq-X
  tube saturation: TPA-1
  overdrive: TS-999; TS-999 SubScreamer; TSB-1 Tyrant Screamer
  amp sim: Emissary; NRR-1; ProFET; SHB-1; The Anvil
  cabinet sim: Libra; NadIR
]])

v("IK Multimedia", [[
  parametric eq: Classic EQ; EQual
  graphic eq: EQ PG
  passive eq: Vintage EQ-1A; Vintage Tube Program Equalizer EQP-1A
  console eq: EQ 73; EQ 81; EQ PA; EQ PB
  mastering eq: Master EQ 432
  matching eq: Master Match
  fet compressor: Black 76
  opto compressor: Opto Compressor; White 2A
  vari-mu compressor: Dyna-Mu; Vintage Compressor Model 670; Vintage Tube Compressor Model 670
  bus compressor: Bus Compressor
  multiband compressor: Quad Comp
  clean compressor: Classic Comp; Precision Comp/Limiter
  character compressor: Comprexxor
  limiter: Brickwall Limiter; Stealth Limiter
  multiband limiter: Classic Multi-Band Limiter; Quad Lim
  clipper: Classic Clipper
  de-esser: De-Esser
  saturation: Saturator X
  amp sim: AmpliTube; AmpliTube 4; AmpliTube 5; TONEX
  tape machine: Tape Machine 24; Tape Machine 440; Tape Machine 80; Tape Machine 99
  stereo widener: Quad Image
  channel strip: British Channel
  vocal chain: Joe Chiccarelli Vocal Strip
  mix bus processor: MixBox
  mastering suite: Lurssen Mastering Console; ONE; T-RackS 5; T-RackS 6
  rotary speaker: Leslie
  tape delay: Tape Echo
  creative delay: Space Delay
  algorithmic reverb: CSR Inverse
  plate reverb: CSR Plate
  hall reverb: CSR Hall
  room reverb: CSR Room; Fame Studio Reverb; The Farm Stone Room
  chamber reverb: Sunset Sound Studio Reverb
  room correction: ARC; ARC 2; ARC 3; ARC 4; ARC X
  mic modeling: Mic Room
]], true)

v("illformed", [[
  sequenced multi-fx: dblue Glitch; Glitch; Glitch 2; Glitch2
]])

v("Image-Line", [[
  multiband compressor: Maximus
  pitch correction: Pitcher
  tape stop: Gross Beat
]])

v("Imaginando", [[
  chorus: DLYM
  tape delay: K7D
]])

v("Impact Soundworks", [[
  leveler: Peak Rider; Peak Rider 2
]])

v("Inear Display", [[
  creative delay: Incipit
  multi-fx: Eurydice
]])

v("Inphonik", [[
  vintage sampler: RX950; RX950 Classic AD/DA Converter
]])

v("iZotope", [[
  parametric eq: Neutron 3 Equalizer; Ozone 9 Equalizer
  dynamic eq: Neutron 3 Unmask; Ozone 9 Dynamic EQ
  passive eq: Ozone 9 Vintage EQ
  matching eq: Ozone 9 Clarity; Ozone 9 Match EQ; Ozone 9 Stabilizer
  resonance suppressor: Velvet
  low end tool: Ozone 12 Bass Control; Ozone 9 Low End Focus
  multiband compressor: Neutron 3 Compressor; Ozone 9 Dynamics
  parallel compressor: Neutron 3 Density
  spectral compressor: Neutron 3 Sculptor; Ozone 9 Spectral Shaper
  vintage compressor: Ozone 9 Vintage Compressor
  limiter: Ozone 9 Maximizer; Ozone 9 Vintage Limiter
  clipper: Neutron 5 Clipper
  gate: Neutron 3 Gate
  expander: Ozone 12 Unlimiter
  transient shaper: Neutron 3 Transient Shaper; Ozone 9 Impact
  de-esser: RX 9 De-ess
  tube saturation: Plasma
  tape saturation: Ozone 9 Vintage Tape
  multiband distortion: Trash; Trash 2
  exciter: Neutron 3 Exciter; Ozone 9 Exciter
  vinyl: Vinyl
  stereo widener: Ozone 9 Imager; Ozone Imager; Ozone Imager 2
  creative filter: Mobius Filter
  channel strip: Neutron; Neutron 3; Neutron 4; Neutron 5; Neutron Elements; Neutron Pro
  vocal chain: Nectar; Nectar 3; Nectar 4; Nectar Elements; Nectar Pro
  mix bus processor: Ozone 12 Stem EQ; Ozone 9 Master Rebalance
  mastering suite: Ozone; Ozone 10; Ozone 11; Ozone 12; Ozone 9; Ozone Elements; Ozone Pro
  delay: Cascadia; DDLY; DDLY Dynamic Delay
  algorithmic reverb: Aurora; Equinox; Neoverb
  de-reverb: RX 9 De-reverb
  harmonizer: Nectar 4 Backer; Nectar 4 Voices
  vocoder: VocalSynth; VocalSynth 2
  stutter: Stutter Edit; Stutter Edit 2
  multi-fx: FXEQ
  noise reduction: RX 9 Guitar De-noise; RX 9 Spectral De-noise; RX 9 Voice De-noise
  de-clicker: RX 9 De-click; RX 9 De-crackle; RX 9 Mouth De-click
  audio repair: RX 9 Breath Control; RX 9 De-clip; RX 9 De-hum; RX 9 De-plosive; RX 9 Repair Assistant
  voice isolation: RX 9 Dialogue Isolate
  metering suite: Insight; Insight 2
  reference tool: Audiolens; Tonal Balance Control; Tonal Balance Control 2; Tonal Balance Control 3
  gain: Relay
  phase alignment: Neutron 5 Phase
  routing tool: RX 9 Connect; RX 9 Monitor
]])

v("JMG Sound", [[
  transient shaper: Nanopulse
  creative reverb: Hyperspace
]])

v("Joey Sturgis Tones", [[
  character compressor: Gain Reduction; Gain Reduction 2; Gain Reduction Deluxe
  limiter: Finality Advanced; Finality Lite
  clipper: Clip; JST Clip
  transient shaper: Transify
  de-esser: Sibilance
  distortion: Del Destructo
  amp sim: Bassforge Hellraiser; Bassforge Rex Brown; Toneforge Ben Bruce; Toneforge Guilty Pleasure; Toneforge Jason Richardson; Toneforge Jeff Loomis; Toneforge Menace; Toneforge Misha Mansoor
  bitcrusher: Pixelator
  stereo widener: SideWidener; Sidewidener 2
  vocal chain: BG-Vocals; Howard Benson Vocals
  drum processor: BG-Drums
  tape delay: Soar
]])

v("Kazrog", [[
  opto compressor: Avalon VT-747SP
  clipper: KClip; KClip 3; KClip Zero
  saturation: True Iron
  exciter: Synth Warmer
  amp sim: Thermionik
  cabinet sim: Recabinet
  loudness meter: True Dynamics
]])

v("Kiive Audio", [[
  passive eq: Warmy EP1A; Warmy EP1A Tube EQ
  bus compressor: NFuse
  character compressor: Complexx; Xtressor
  limiter: XTMax
  tape machine: Tape Face
]])

v("Kilohearts", [[
  parametric eq: Carve EQ; kHs 3-Band EQ; kHs Carve EQ; kHs Slice EQ; Slice EQ
  clean compressor: kHs Compressor; kHs Dynamics
  limiter: kHs Limiter
  gate: kHs Gate
  transient shaper: kHs Transient Shaper
  saturation: Faturator
  distortion: kHs Distortion
  waveshaper: kHs Phase Distortion; kHs Shaper; Phase Distortion
  bitcrusher: kHs Bitcrush
  stereo widener: kHs Haas
  stereo tool: kHs Channel Mixer; kHs Stereo
  synth filter: kHs Filter; kHs Ladder Filter
  creative filter: kHs Comb Filter; kHs Formant Filter; kHs Nonlinear Filter
  phase rotator: Disperser
  chorus: kHs Chorus
  ensemble: kHs Ensemble
  flanger: kHs Flanger
  phaser: kHs Phaser
  ring modulator: kHs Ring Mod
  frequency shifter: kHs Frequency Shifter
  volume shaper: kHs Trance Gate
  delay: kHs Delay
  algorithmic reverb: kHs Reverb
  convolution reverb: kHs Convolver
  pitch shifter: kHs Pitch Shifter
  tape stop: kHs Reverser; kHs Tape Stop
  resonator: kHs Resonator
  modular effects: Multipass; Snap Heap
  gain: kHs Gain
]])

v("Klanghelm", [[
  vari-mu compressor: MJUC; MJUC jr.
  character compressor: DC1A; DC1A3; DC8C; DC8C3
  saturation: IVGI; IVGI2; SDRR; SDRR2; SDRR2tube
  spring reverb: TENS; TENSjr
  vu meter: VUMT; VUMT deluxe; VUMTdeluxe
]])

v("Klevgrand", [[
  character compressor: Korvpressor
  de-esser: Esspresso
  preamp: REAMP
  bitcrusher: Degrader
  cassette: DAW Cassette
  stereo widener: Haaze; Haaze 2
  mastering suite: Grand Finale; Grand Finale 2
  volume shaper: Kuvert
  modulation: Svep
  creative delay: Vandelay
  algorithmic reverb: Kleverb; Roverb; Walls
  convolution reverb: Revolv
  noise reduction: Brusfri
  routing tool: Gaffel
]])

v("KORG", [[
  synth filter: ARP 2600 FX; Filter Ark; MS-20FX
  multi-fx: KAOSS PAD; MDE-X
]])

v("Korneff Audio", [[
  character compressor: Pawn Shop Comp; Pawn Shop Comp 2; Talkback Limiter
  limiter: El Juan Limiter
  stereo widener: WOW Thing
  channel strip: Amplified Instrument Processor
  mix bus processor: Puff Puff mixPass
  delay: Echoleffe Tape Delay
  room reverb: Micro Digital Reverberator
]])

v("Krotos", [[
  voice changer: Dehumaniser; Dehumaniser 2; Dehumaniser Simple Monsters
]])

v("Kuassa", [[
  passive eq: EVE-EP1A; EVE-MP5
  console eq: EVE-AT1; EVE-AT4
  clean compressor: Efektor CP3603 Compressor
  limiter: Kratos 2 Maximizer
  gate: Efektor Silencer
  distortion: Efektor DS3603 Distortion
  overdrive: Efektor OD3603 Overdrive
  fuzz: Efektor FZ3603 Fuzz
  amp sim: Amplifikation 360; Amplifikation Caliburn; Amplifikation Creme; Amplifikation Lancaster; Amplifikation Matchlock; Amplifikation Vermilion; Cerberus; Cerberus Bass Amp
  envelope filter: Efektor WF3607 Wah
  chorus: Efektor CH3604 Chorus
  flanger: Efektor FL3606 Flanger
  phaser: Efektor PH3605 Phaser
  delay: Efektor DL3606 Delay
  spring reverb: Efektor RV3604 Reverb
]])

v("Kush Audio", [[
  passive eq: Electra; Electra 2; Electra DSP
  mastering eq: Hammer DSP; Hammer EQ
  air eq: Clariphonic; Clariphonic DSP; Clariphonic DSP MkII
  character compressor: AR-1; Novatron; UBK-1
  preamp: Omega 458A; Omega A; Omega N; Omega TWK
  plate reverb: Goldplate
]])

v("Leapwing Audio", [[
  low end tool: RootOne
  multiband compressor: DynOne; DynOne 3
  limiter: LimitOne
  mid/side tool: CenterOne
  stereo tool: StageOne; StageOne 2
  vocal chain: Al Schmitt; Joe Chiccarelli; UltraVox
]])

v("LePou", [[
  amp sim: HyBrit; Le456; LeCto; LeGion; LeXtac; SoloC
  cabinet sim: LeCab; LeCab 2
]])

v("Lese", [[
  lo-fi: Codec
]])

v("Lexicon", [[
  algorithmic reverb: LexResonantChords; MPX Native Reverb
  plate reverb: LexPlate; LexVintagePlate
  hall reverb: LexConcertHall; LexHall; LexRandomHall; LexRichHall
  room reverb: LexAmbience; LexRoom
  chamber reverb: LexChamber
]])

v("Lindell Audio", [[
  passive eq: Lindell PEX-500; Lindell TE-100; PEX-500
  fet compressor: 7X-500; Lindell 7X-500; Lindell LiN76
  opto compressor: Lindell LiN2A
  vari-mu compressor: Lindell MU-66
  diode compressor: Lindell 254E
  bus compressor: Lindell 80 Bus; Lindell SBC
  multiband compressor: Lindell 354E
  de-esser: Lindell 902 De-esser
  preamp: 6X-500; Lindell 6X-500
  channel strip: Lindell 50 Series; Lindell 69 Series; Lindell 80 Channel; Lindell 80 Series; Lindell ChannelX
]])

v("Line 6", [[
  amp sim: Helix Native; Metallurgy Doom; Metallurgy Modern; Metallurgy Thrash; POD Farm; POD Farm 2
  tape delay: Echo Farm
]])

v("LiquidSonics", [[
  algorithmic reverb: Cinematic Rooms; Cinematic Rooms Professional; Tai Chi; Tai Chi Lite
  convolution reverb: Reverberate; Reverberate 2; Reverberate 3; Reverberate LE
  plate reverb: Lustrous Plates; Lustrous Plates Surround
  hall reverb: Seventh Heaven; Seventh Heaven Professional
  vintage digital reverb: HD Cart
  creative reverb: Illusion
]])

v("lkjb", [[
  linear phase eq: QRange
  console eq: Luftikus
  exciter: ReFine
]])

v("Lunacy Audio", [[
  saturation: BEAM Volt
  synth filter: BEAM Filter
  multi-tap delay: BEAM Taps
  delay: BEAM Time
  algorithmic reverb: BEAM Space
  creative reverb: BEAM Haze
  granular: BEAM Grains
  modular effects: BEAM
  multi-fx: BEAM Bismuth
]])

v("Mastering the Mix", [[
  matching eq: MIXROOM
  resonance suppressor: RESO
  low end tool: BASSROOM
  multiband limiter: LIMITLESS
  exciter: ANIMATE
  reference tool: REFERENCE; REFERENCE 2; REFERENCE 3
  mix checker: EXPOSE; EXPOSE 2; LEVELS
  phase alignment: FUSER
]])

v("MathewLane", [[
  stereo widener: StereoDelta
  mid/side tool: DrMS; DrMS 5
]])

v("McDSP", [[
  parametric eq: FilterBank
  dynamic eq: AE400; AE600
  console eq: 4020 Retro EQ
  multiband compressor: MC2000; ML4000
  character compressor: 4030 Retro Compressor; CompressorBank
  limiter: 4040 Retro Limiter
  de-esser: DE555
  tape saturation: Analog Channel
  speaker simulation: FutzBox
  channel strip: Channel G
  vocal chain: SA-2 Dialog Processor
  delay: EC-300; EC-300 Echo Collection
  modular effects: 6060 Ultimate Module Collection
  noise reduction: NF575; NR800
]])

v("MeldaProduction", [[
  parametric eq: MEqualizer; MTurboEQ
  dynamic eq: MAutoDynamicEq; MDynamicEq
  linear phase eq: MEqualizerLinearPhase; MEqualizerLP; MFreeformEqualizer
  vintage eq: MFreeformAnalogEq
  matching eq: MAutoEqualizer
  multiband compressor: MDynamicsMB
  spectral compressor: MSpectralDynamics; MSpectralDynamicsLE
  clean compressor: MCompressor; MDynamics; MModernCompressor
  character compressor: MTurboComp; MTurboCompLE
  leveler: MAGC; MAutoVolume; MDrumLeveler
  limiter: MDynamicsLimiter; MLimiter; MLimiterX; MUltraMaximizer
  multiband limiter: MLimiterMB
  expander: MRatio; MRatioMB
  transient shaper: MTransient; MTransientMB
  saturation: MSaturator; MSaturatorMB
  multiband distortion: MDistortionMB
  waveshaper: MWaveFolder; MWaveShaper; MWaveShaperMB
  bass enhancer: MBassador
  amp sim: MAmp; MGuitarArchitect; MTurboAmp
  cabinet sim: MCabinet
  bitcrusher: MBitFun; MBitFunMB
  noise generator: MNoiseGenerator
  stereo widener: MStereoExpander; MStereoGenerator; MStereoSpread
  auto-pan: MAutopan; MAutopanMB
  panner: MSpectralPan
  stereo tool: MAutoStereoFix; MStereoProcessor
  filter: MBandPass
  creative filter: MComb; MCombMB; MWobbler
  drum processor: MDrumEnhancer; MDrumStrip
  chorus: MChorus; MChorusMB
  doubler: MDoubleTracker; MUnison
  flanger: MFlanger; MFlangerMB
  phaser: MPhaser; MPhaserMB
  tremolo: MTremolo; MTremoloMB
  vibrato: MVibrato; MVibratoMB
  rotary speaker: MVintageRotary
  ring modulator: MRingModulator; MRingModulatorMB
  frequency shifter: MFreqShifter; MFreqShifterMB
  delay: MDelayMB; MTurboDelay
  algorithmic reverb: MCharmVerb; MReverb; MReverbMB; MTurboReverb; MTurboReverbLE
  convolution reverb: MConvolutionEZ; MConvolutionMB
  pitch correction: MAutoPitch
  harmonizer: MHarmonizerMB
  vocoder: MVocoder
  spectral effect: MFreeformPhase; MMorph; MSpectralDelay; MTransformer
  sequenced multi-fx: MRhythmizer; MRhythmizerMB
  modular effects: MSoundFactory; MXXX; MXXXCore
  spectrum analyzer: MAnalyzer; MMultiAnalyzer
  loudness meter: MLoudnessAnalyzer
  oscilloscope: MOscilloscope
  stereo meter: MStereoScope
  reference tool: MCompare
  tuner: MTuner
  gain: MUtility
  phase alignment: MAutoAlign
  test tool: MCCGenerator; MMetronome; MNotepad; MOscillator; MRecorder
]])

v("Mercuriall", [[
  overdrive: Greed Smasher; TSC
  amp sim: Ampbox; Euphoria; ReAxis; Spark; SS-11X; U530
]], true)

v("Metric Halo", [[
  multiband compressor: Multiband Dynamics
  expander: Multiband Expander
  transient shaper: TransientControl
  de-esser: Precision DeEsser
  console saturation: Character
  channel strip: ChannelStrip; ChannelStrip 3
  creative delay: Dirty Delay
  algorithmic reverb: HaloVerb
]])

v("Michael Willis", [[
  plate reverb: Dragonfly Plate Reverb
  hall reverb: Dragonfly Hall Reverb
  room reverb: Dragonfly Early Reflections; Dragonfly Room Reverb
]])

v("Minimal Audio", [[
  character compressor: Fuse Compressor
  distortion: Rift; Rift Feedback Lite
  synth filter: Hybrid Filter
  creative filter: Morph EQ; Rift Filter Lite
  chorus: Flex Chorus
  phaser: Ripple Phaser
  multi-tap delay: Cluster Delay
  algorithmic reverb: Swarm Reverb
  vocoder: Evoke
]])

v("Mixland", [[
  tilt eq: Tilt
  opto compressor: Vac Attack
]])

v("ML Sound Lab", [[
  amp sim: Amped ML5; Amped Roots; Amped Stevie T
]])

v("Moog", [[
  saturation: MF-109S Saturator
  synth filter: MF-101S; MF-101S Lowpass Filter
  creative filter: MF-105S; MF-105S Murf
  chorus: MF-108S; MF-108S Cluster Flux
  phaser: MF-103S; MF-103S 12-Stage Phaser
  ring modulator: MF-102S; MF-102S Ring Modulator; MF-107S FreqBox
  analog delay: MF-104S; MF-104S Analog Delay
]])

v("Native Instruments", [[
  passive eq: Passive EQ
  console eq: Solid EQ
  vintage eq: Enhanced EQ
  fet compressor: VC 76
  opto compressor: VC 2A
  vca compressor: VC 160
  vari-mu compressor: Vari Comp
  bus compressor: Solid Bus Comp
  clean compressor: Solid Dynamics
  character compressor: Supercharger; Supercharger GT
  transient shaper: Transient Master
  distortion: Dirt; Driver
  amp sim: Guitar Rig; Guitar Rig 5; Guitar Rig 6; Guitar Rig 6 FX; Guitar Rig 7; Guitar Rig 7 FX; Guitar Rig Pro
  bitcrusher: Bite
  chorus: Choral
  flanger: Flair
  phaser: Phasis
  frequency shifter: Freak
  delay: Replika; Replika XT
  algorithmic reverb: RC 24; RC 48
  creative reverb: Raum
  sequenced multi-fx: Molekular; The Finger
  modular effects: Absynth 6 FX; Reaktor 6 FX; Reaktor FX
  multi-fx: The Mouth
]])

v("Neural DSP", [[
  overdrive: Fortin NTS
  amp sim: Archetype Abasi; Archetype Abasi X; Archetype Cory Wong; Archetype Cory Wong X; Archetype Gojira; Archetype Gojira X; Archetype John Mayer X; Archetype Misha Mansoor X; Archetype Nolly; Archetype Nolly X; Archetype Petrucci; Archetype Petrucci X; Archetype Plini; Archetype Plini X; Archetype Rabea; Archetype Rabea X; Archetype Tim Henson; Archetype Tom Morello; Darkglass Ultra; Fortin Cali; Fortin Cali Suite; Fortin Nameless; Fortin Nameless Suite; Fortin Nameless Suite X; Mesa Boogie Mark IIC+; Morgan Amps Suite; Omega Ampworks Granophyre; Parallax; Parallax X; Soldano SLO-100; Soldano SLO-100 X; Tone King Imperial; Tone King Imperial MKII
]])

v("Newfangled Audio", [[
  matching eq: EQuivocate
  character compressor: Invigorate
  multiband limiter: Elevate; Elevate Mastering Limiter
  clipper: Saturate
  transient shaper: Articulate; Punctuate
  creative delay: Recirculate
]])

v("Nicky Romero", [[
  ducker: Kickstart; Kickstart 2
]])

v("Nomad Factory", [[
  passive eq: Pulse-Tec EQs
  bass enhancer: Cosmos
  tape machine: Magnetic; Magnetic II
  multi-fx: Magma
]], true)

v("NUGEN Audio", [[
  matching eq: Aligner; SEQ-S; SEQ-ST
  low end tool: Monofilter; Monofilter Elements
  leveler: DynApt
  limiter: ISL; ISL 2
  stereo widener: Stereoizer; Stereoizer Elements
  stereo tool: Stereoplacer
  spatial audio: Halo Downmix; Halo Upmix
  convolution reverb: Paragon; Paragon ST
  spectrum analyzer: Visualizer
  loudness meter: LM-Correct; MasterCheck; MasterCheck Pro; VisLM; VisLM 2
  metering suite: Halo Vision
  routing tool: Sigmod
]])

v("Nuro Audio", [[
  vocal chain: Xvox; Xvox Pro
]])

v("oeksound", [[
  matching eq: bloom
  resonance suppressor: soothe; soothe2
  transient shaper: spiff
]])

v("Ohm Force", [[
  distortion: Predatohm
  multiband distortion: Ohmicide; Ohmicide:Melohman
  filter: Frohmage
  synth filter: QuadFrohmage
  phaser: Mobilohm
  multi-tap delay: OhmBoyz
]])

v("Output", [[
  multiband distortion: Thermal
  granular: Portal
  sequenced multi-fx: Movement
]])

v("Overloud", [[
  passive eq: Gem EQP
  console eq: Gem EQ495; Gem EQ550; Gem EQ84
  air eq: Gem Dopamine
  fet compressor: Gem Comp76
  opto compressor: Gem OTD-2
  vari-mu compressor: Gem Comp670
  bus compressor: Gem Comp G
  amp sim: Mark Studio; Mark Studio 2; TH-U; TH2; TH3
  tape machine: Gem TapeDesk
  vocal chain: Gem Voice
  modulation: Gem Modula
  analog delay: Gem Echoson
  algorithmic reverb: Breverb; Breverb 2
  convolution reverb: REmatrix; REmatrix Player
]])

v("Plogue", [[
  vintage sampler: chipcrusher; chipcrusher 2
  modular effects: Bidule
]])

v("Plugin Alliance", [[
  graphic eq: SPL EQ Ranger Plus
  passive eq: SPL Free Ranger; SPL Passeq
  console eq: AMEK EQ 200
  mastering eq: AMEK EQ 250; Bettermaker EQ232D; Dangerous BAX EQ Master; Dangerous BAX EQ Mix; elysia museq; elysia museq master; Knif Audio Soma; Millennia NSEQ-2; SPL PQ
  air eq: Maag EQ2; Maag EQ4
  fet compressor: Purple Audio MC77
  opto compressor: ACME Audio Opticom XLA-3; Millennia TCL-2; NEOLD U2A; Shadow Hills Mastering Compressor; Shadow Hills Mastering Compressor Class A
  vari-mu compressor: SPL IRON
  bus compressor: ADPTR Streamliner; elysia alpha compressor; elysia alpha master; elysia alpha mix; Vertigo VSC-2
  multiband compressor: ADPTR Sculpt
  clean compressor: Unfiltered Audio Zip
  character compressor: elysia mpressor; Looptrotter Emperor; Looptrotter Monster Compressor
  vintage compressor: NEOLD OLDTIMER; NEOLD U17; NEOLD V76U73
  limiter: fiedler audio gravitas MDS
  transient shaper: elysia nvelope; SPL Attacker; SPL Attacker Plus; SPL Transient Designer; SPL Transient Designer Plus
  de-esser: SPL De-Esser; SPL De-Esser Dual-Band
  tube saturation: Looptrotter SA2RATE 2; NEOLD BIG AL; SPL TwinTube
  saturation: Black Box Analog Design HG-2; Black Box Analog Design HG-2MS; elysia karacter; elysia karacter mix; elysia phil's cascade; Vertigo VSM-3
  preamp: Louder Than Liftoff Silver Bullet; Louder Than Liftoff Silver Bullet mk2
  exciter: ADPTR Hype; SPL Vitalizer MK2-T
  amp sim: Ampeg B-15N; Ampeg SVT-3PRO; Ampeg SVTVR Classic; Chandler GAV19T; Diezel Herbert; Diezel VH4; ENGL E646 VS; ENGL E765 RT; ENGL Savage 120; Friedman BE100; Friedman Buxom Betty; Friedman DS40; Fuchs Overdrive Supreme 50; Fuchs Train II; Gallien Krueger 800RB; Suhr PT100; Suhr SE100; THD BiValve
  tape machine: NEOLD WARBLE
  stereo widener: SPL BiG
  stereo tool: fiedler audio stage
  drum processor: SPL DrumXchanger
  de-reverb: SPL De-Verb; SPL De-Verb Plus
  metering suite: SPL HawkEye
  reference tool: ADPTR MetricAB
]])

v("Plugin Boutique", [[
  stereo widener: StereoSavage; StereoSavage 2
]])

v("Polyverse", [[
  stereo widener: Wider
  creative filter: Filterverse; Supermodal
  volume shaper: Gatekeeper
  algorithmic reverb: Comet
  voice changer: Manipulator
  stutter: I Wish
]])

v("Positive Grid", [[
  amp sim: BIAS AMP; BIAS AMP 2; BIAS FX; BIAS FX 2; BIAS X
  guitar pedal: BIAS Distortion; BIAS Modulation; BIAS Pedal
  delay: BIAS Delay
]])

v("Process.Audio", [[
  exciter: Sugar
  metering suite: Decibel
]])

v("PSP Audioware", [[
  parametric eq: PSP McQ
  passive eq: PSP NobleQ; PSP NobleQex
  console eq: PSP ConsoleQ; PSP E27
  vintage eq: PSP ClassicQ; PSP preQursor; PSP preQursor2; PSP RetroQ
  mastering eq: PSP MasterQ; PSP MasterQ2; PSP Neon; PSP Neon HR
  fet compressor: PSP FETpressor
  vari-mu compressor: PSP oldTimer; PSP oldTimerME
  bus compressor: PSP BussPressor
  multiband compressor: PSP oldTimerMB
  clean compressor: PSP Impressor; PSP MasterComp; PSP MixPressor2
  limiter: PSP TwinL; PSP Xenon
  tube saturation: PSP VintageWarmer; PSP VintageWarmer 2; PSP VintageWarmer LE
  console saturation: PSP BinAmp
  saturation: PSP MixSaturator2; PSP Saturator
  exciter: PSP MixTreble2
  bass enhancer: PSP MixBass2
  stereo widener: PSP PseudoStereo; PSP StereoEnhancer
  stereo tool: PSP StereoController; PSP StereoController2
  synth filter: PSP N2O; PSP Nitro; PSP stompFilter
  channel strip: PSP InfiniStrip
  rotary speaker: PSP L'otary; PSP L'otary2
  tape delay: PSP stompEcho
  digital delay: PSP 42; PSP 84; PSP 85; PSP Lexicon PCM 42
  multi-tap delay: PSP 608 MultiDelay
  delay: PSP stompDelay
  algorithmic reverb: PSP EasyVerb
  plate reverb: PSP 2445
  spring reverb: PSP Nexcellence; PSP SpringBox
  resonator: PSP PianoVerb; PSP PianoVerb2
  vu meter: PSP TripleMeter; PSP VintageMeter; PSP VU3
  stereo meter: PSP StereoAnalyser
  monitor control: PSP Auralcontrol
  dither: PSP X-Dither
]])

v("Pulsar Audio", [[
  mastering eq: Pulsar 8200; Pulsar Massive; Pulsar W495
  fet compressor: Pulsar 1178
  vari-mu compressor: Pulsar Mu
  bus compressor: Pulsar VM-COMP
  character compressor: Pulsar Smasher
  tape delay: Echorec; Pulsar Echorec
  spring reverb: Primavera; Pulsar Primavera
]])

v("Pulsar Modular", [[
  tape machine: P821 MDN Tape
]])

v("Puremagnetik", [[
  lo-fi: Lore
  granular delay: Driftmaker
]])

v("Relab", [[
  algorithmic reverb: QuantX; VSR S24
  plate reverb: 176; Relab 176
  vintage digital reverb: LX480; LX480 Complete; LX480 Essentials; Sonsig Rev-A
]])

v("Rob Papen", [[
  distortion: RP-Distort; RP-Distort 2
  auto-pan: RP-AMod
  synth filter: Predator FX
  delay: RP-Delay
  algorithmic reverb: RP-Verb; RP-Verb 2
  multi-fx: MasterMagic
  plugin host: Prisma
]])

v("Roland", [[
  chorus: BOSS CE-1; Dimension D; JUNO-60 CHORUS
  flanger: SBF-325; SBF-325 Stereo Flanger
  tape delay: RE-201; RE-201 Space Echo
  digital delay: SDE-3000
  vintage digital reverb: SRV-2000
]])

v("Safari Pedals", [[
  tape delay: Fox Echo Chorus
  creative reverb: Flamingo Verb
]])

v("Samplicity", [[
  room reverb: Berlin Studio
]])

v("Signum Audio", [[
  clean compressor: SKYE Dynamics
  limiter: BUTE Limiter; BUTE Limiter 2
  loudness meter: BUTE Loudness Analyser; BUTE Loudness Analyser 2
]])

v("Sinevibes", [[
  distortion: Corrosion
  chorus: Blend
  rotary speaker: Whirl
  creative delay: Dispersion
  algorithmic reverb: Luminance
  stutter: Fraction
]], true)

v("Sir Audio Tools", [[
  clipper: StandardCLIP
  gate: StandardGATE
  convolution reverb: SIR2; SIR3
]])

v("Slate Digital", [[
  parametric eq: Infinity EQ; Infinity EQ 2
  vintage eq: AirEQ; Eiosis AirEQ
  air eq: Fresh Air
  fet compressor: FG-116; FG-116 Blue Series
  opto compressor: FG-2A
  vca compressor: FG-401
  vari-mu compressor: FG-MU; VBC FG-MU
  bus compressor: FG-Grey; FG-Red; VBC; VBC FG-Grey; VBC FG-Red; VBC Rack; Virtual Buss Compressors
  multiband compressor: MO-TT
  character compressor: FG-Stress
  transient shaper: Eiosis E2 Transienter
  de-esser: e2deesser; Eiosis e2deesser
  tape machine: Virtual Tape Machines; VTM
  channel strip: Virtual Mix Rack; VMR
  console emulation: VCC Channel; VCC Mixbuss; Virtual Console Collection
  drum processor: Trigger; Trigger 2
  mastering suite: FG-X; FG-X 2; FG-X Mastering Processor
  delay: Repeater
  convolution reverb: VerbSuite Classics
  pitch correction: MetaTune
  multi-fx: Murda Melodies
  mic modeling: ML-1; Virtual Microphone System
]])

v("Smartelectronix", [[
  algorithmic reverb: Ambience
  pitch shifter: MadShifta
  stutter: Livecut; SupaTrigga
  spectrum analyzer: Fre(a)koscope
  oscilloscope: s(M)exoscope
]])

v("Softube", [[
  graphic eq: Abbey Road Brilliance Pack
  passive eq: Passive Equalizer; Summit Audio EQF-100; Tube-Tech ME 1B; Tube-Tech PE 1C
  console eq: Active Equalizer; Trident A-Range; Trident A-Range EQ
  vintage eq: Abbey Road RS127 Box; Abbey Road RS127 Rack; Focusing Equalizer
  mastering eq: Chandler Limited Curve Bender; Weiss EQ MP; Weiss EQ1
  fet compressor: FET Compressor; FET Compressor Mk II
  opto compressor: Summit Audio TLA-100A; Tube-Tech CL 1B; Tube-Tech CL 1B mk II
  vca compressor: Chandler Limited Germanium Compressor
  diode compressor: Chandler Limited Zener Limiter
  bus compressor: Bus Processor
  multiband compressor: Drawmer 1973; Drawmer S73; Tube-Tech SMC 2B; Tube-Tech SMC 2B Multi-Band Compressor
  clean compressor: Weiss Compressor/Limiter
  character compressor: Dyna-mite; Valley People Dyna-mite
  limiter: Weiss MM-1; Weiss MM-1 Mastering Maximizer
  clipper: Clipper
  gate: Valley People Dyna-mite Gate
  transient shaper: Transient Shaper
  de-esser: Weiss Deess
  tape saturation: Dirty Tape
  saturation: Harmonics; Harmonics Analog Saturation Processor; Saturation Knob
  amp sim: Amp Room; Bass Amp Room; Marshall Bluesbreaker 1962; Marshall JMP 2203; Marshall Plexi Super Lead 1959; Marshall Silver Jubilee 2555; Metal Amp Room; Vintage Amp Room
  cabinet sim: Celestion Speaker Shades; Marshall Cabinet Collection
  bitcrusher: OTO Biscuit; OTO Biscuit 8-bit Effects
  tape machine: Tape; Tape Multi
  stereo widener: Widener
  creative filter: Mutronics Mutator
  channel strip: American Class A; British Class A; Console 1; Console 1 Mixing System; Solid State Logic SL 4000 E; Summit Audio Grand Channel; Tube-Tech Classic Channel
  guitar processor: Acoustic Feedback; Acoustic Feedback II
  mix bus processor: Flow Mastering Suite
  mastering suite: Weiss DS1-MK3
  doubler: Fix Doubler
  phaser: Fix Phaser
  modulation: Fix Flanger and Doubler
  tape delay: Tape Echoes
  algorithmic reverb: TSAR-1 Reverb; TSAR-1R Reverb
  spring reverb: Spring Reverb
  creative reverb: Wasted Space
  modular effects: Modular FX; Softube Modular FX
]])

v("Sonalksis", [[
  parametric eq: SV-517
  clean compressor: SV-315
  gate: SV-719
  bitcrusher: Digital Grimebox
  gain: FreeG
]])

v("Sonarworks", [[
  voice changer: SoundID VoiceAI; SoundID VoiceAI Plugin
  room correction: Reference 4 Headphone Edition; Reference 4 Systemwide; SoundID Reference; SoundID Reference Plugin
]])

v("sonible", [[
  parametric eq: prime:EQ; proximity:EQ; proximity:EQ+
  matching eq: frei:raum; pure:EQ; smart:EQ; smart:EQ 2; smart:EQ 3; smart:EQ 4; smart:EQ live
  spectral compressor: smart:comp; smart:comp 2; smart:comp 3
  clean compressor: pure:comp
  limiter: pure:limit; smart:limit
  gate: smart:gate
  transient shaper: entropy:EQ; entropy:EQ+
  de-esser: pure:deess; smart:deess
  algorithmic reverb: pure:verb; smart:reverb; smart:reverb 2
  loudness meter: true:level
  reference tool: true:balance
]])

v("Sonic Anomaly", [[
  opto compressor: SLAX
  limiter: Unlimited
  transient shaper: Transpire
]])

v("Sonimus", [[
  console eq: Burnley 73; SonEQ; SonEQ Pro
  console emulation: Britson; Satson; Satson CS
]])

v("Sonnox", [[
  parametric eq: Claro
  dynamic eq: Oxford Dynamic EQ
  console eq: Oxford EQ; Oxford R3 EQ
  clean compressor: Oxford Dynamics; Oxford R3 Dynamics
  limiter: Oxford Limiter
  gate: Oxford Drum Gate
  transient shaper: Oxford Envolution; Oxford TransMod
  de-esser: Oxford SuprEsser; Oxford SuprEsser DS
  exciter: Inflator; Oxford Inflator
  doubler: VoxDoubler; VoxDoubler Thicken; VoxDoubler Widen
  algorithmic reverb: Oxford Reverb
  noise reduction: Oxford DeNoiser
  de-clicker: Oxford DeBuzzer; Oxford DeClicker
  mix checker: Codec Toolbox; Fraunhofer Pro-Codec
  monitor control: ListenHub
]])

v("Sonosaurus", [[
  spectral effect: PaulXStretch
  routing tool: SonoBus
]])

v("Sound Particles", [[
  panner: Brightness Panner; Energy Panner
]])

v("Sound Radix", [[
  dynamic eq: SurferEQ; SurferEQ 2
  leveler: POWAIR
  expander: Drum Leveler
  phase alignment: Auto-Align; Auto-Align 2; Auto-Align Post; Auto-Align Post 2; Pi
  plugin host: 32 Lives
]])

v("Soundtheory", [[
  resonance suppressor: Gullfoss; Gullfoss Live; Gullfoss Master
  saturation: Kraftur
]])

v("Soundtoys", [[
  passive eq: Sie-Q
  character compressor: Devil-Loc; Devil-Loc Deluxe
  gate: Little Deverb
  tube saturation: Little Radiator; Radiator
  distortion: Decapitator
  auto-pan: PanMan
  synth filter: FilterFreak; FilterFreak 1; FilterFreak 2; FilterFreak1; FilterFreak2
  doubler: Little MicroShift; MicroShift
  phaser: PhaseMistress
  tremolo: Tremolator
  granular delay: Crystallizer
  creative delay: Little PrimalTap; PrimalTap
  delay: EchoBoy; EchoBoy Jr.
  plate reverb: Little Plate; SuperPlate
  ambient reverb: SpaceBlender
  voice changer: AlterBoy; Little AlterBoy
  plugin host: Effect Rack
]])

v("SSL", [[
  parametric eq: Native X-EQ 2; SSL Native X-EQ 2; X-EQ 2
  mastering eq: Fusion Violet EQ; SSL Fusion Violet EQ
  air eq: Fusion HF Compressor; SSL Fusion HF Compressor
  bus compressor: Bus Compressor 2; Native Bus Compressor; Native Bus Compressor 2; SSL Native Bus Compressor; SSL Native Bus Compressor 2
  character compressor: Blitzer; Listen Mic Compressor; LMC+; SSL Blitzer; SSL LMC+
  limiter: SSL X-Limit
  gate: SSL Sourcerer; SSL X-Gate
  de-esser: SSL DeEss
  tube saturation: SSL Native X-ValveComp; X-ValveComp
  saturation: Fusion Transformer; Fusion Vintage Drive; Native X-Saturator; SSL Fusion Transformer; SSL Fusion Vintage Drive; X-Saturator
  bass enhancer: SSL SubGen
  stereo widener: Fusion Stereo Image; SSL Fusion Stereo Image
  channel strip: 4K B; 4K E; 4K G; Channel Strip 2; Native Channel Strip; Native Channel Strip 2; SSL 4K B; SSL 4K E; SSL 4K G; SSL Native Channel Strip 2
  vocal chain: Native Vocalstrip 2; SSL Native Vocalstrip 2; Vocalstrip 2
  drum processor: Drumstrip; Native Drumstrip; SSL Native Drumstrip
  guitar processor: Guitarstrip; SSL Guitarstrip
  delay: Native X-Delay; SSL X-Echo
  algorithmic reverb: FlexVerb; Native FlexVerb; SSL Native FlexVerb
  plate reverb: SSL PlateVerb
  metering suite: SSL Meter; SSL Meter Pro
  phase alignment: SSL Native X-Phase; X-Phase
]])

v("Steinberg", [[
  console eq: Equalizer 601; RND Portico 5033; Vintage Equalizer 601
  fet compressor: Compressor 276; Vintage Compressor 276
  opto compressor: Compressor 260
  bus compressor: RND Portico 5043
  tape machine: Vintage Open Deck
  channel strip: Sweet Spot Morphing Channel Strip
  algorithmic reverb: RoomWorks
  convolution reverb: REVerence
  plate reverb: REV-X Plate
  hall reverb: REV-X Hall
  room reverb: REV-X Room
]])

v("Steven Slate", [[
  headphone monitoring: VSX; VSX Plugin
]])

v("Stillwell Audio", [[
  console eq: 1973
  vintage eq: Vibe EQ
  fet compressor: The Rocket
  vca compressor: Major Tom
  clipper: Event Horizon
  transient shaper: Transient Monster
  waveshaper: Bad Buss Mojo
]])

v("STL Tones", [[
  amp sim: AmpHub; Tonality Andy James; Tonality Howard Benson; Tonality Will Putney; ToneHub
]])

v("Sugar Bytes", [[
  creative filter: WOW 2; WOW2
  stutter: Artillery; Artillery 2
  sequenced multi-fx: Effectrix; Effectrix 2; Looperator
  multi-fx: Turnado; Turnado 2
]])

v("Supertone", [[
  voice changer: Shift; Supertone Shift
  voice isolation: Clear; GOYO; Supertone Clear
]])

v("Surge Synth Team", [[
  modular effects: Surge XT Effects
]])

v("Surreal Machines", [[
  character compressor: Recourse
  transient shaper: Crack; Impact
  tape delay: Diffuse; Magnetic
  creative delay: Modnetic
]], true)

v("Synchro Arts", [[
  pitch correction: RePitch; RePitch Elements; RePitch Standard
  vocal alignment: Revoice Pro; VocAlign Pro; VocAlign Project; VocAlign Project 5; VocAlign Standard; VocAlign Ultra
]])

v("TAL Software", [[
  tube saturation: TAL-Tube
  bitcrusher: TAL-Bitcrusher
  vintage sampler: TAL-DAC
  synth filter: TAL-Filter; TAL-Filter-2
  chorus: TAL-Chorus-LX
  flanger: TAL-Flanger
  phaser: TAL-Phaser
  tremolo: TAL-Tremolo
  dub delay: TAL-Dub; TAL-Dub-2; TAL-Dub-3; TAL-Dub-X
  plate reverb: TAL-Reverb-2; TAL-Reverb-3; TAL-Reverb-4
  vocoder: TAL-Vocoder; TAL-Vocoder-2
]])

v("TBProAudio", [[
  parametric eq: gEQ12
  tilt eq: sTilt
  matching eq: Euphonia
  resonance suppressor: DSEQ; DSEQ3
  leveler: AMM; GainRider; GainRider 2; GainRider 3
  limiter: LA xLimit
  channel strip: CS-5501
  loudness meter: dpMeter; dpMeter4; dpMeter5
  vu meter: mvMeter; mvMeter2
  monitor control: ISOL8
]])

v("TC Electronic", [[
  clean compressor: DYN 3000
  limiter: BRICKWALL HD
  mastering suite: Finalizer; MASTER X HD
  flanger: TC1210; TC1210 Spatial Expander
  digital delay: TC2290; TC2290 Dynamic Delay
  hall reverb: VSS3 Native; VSS4 HD
  vintage digital reverb: DVR250; TC8210; TC8210 Reverb
  loudness meter: LM2n; LM6n
]])

v("Techivation", [[
  resonance suppressor: M-Clarity; M-Clarity 2; T-Clarity
  clean compressor: M-Compressor; T-Compressor
  leveler: M-Leveller
  ducker: M-Blender
  limiter: AI-Loudener; M-Loudener
  transient shaper: AI-Impactor; T-Puncher
  de-esser: T-De-Esser; T-De-Esser 2; T-De-Esser Plus; T-De-Esser Pro
  tube saturation: T-Warmer
  exciter: T-Exciter
]])

v("Tokyo Dawn Labs", [[
  dynamic eq: TDR Nova; TDR Nova GE
  console eq: TDR VOS SlickEQ; TDR VOS SlickEQ GE
  mastering eq: TDR VOS SlickEQ M
  low end tool: TDR Elliptical
  bus compressor: TDR Feedback Compressor; TDR Feedback Compressor II
  clean compressor: TDR Arbiter; TDR Kotelnikov; TDR Kotelnikov GE
  character compressor: Molot GE; TDR Molot GE; TDR Molotok
  limiter: Limiter 6 GE; TDR Limiter 6 GE
  spectrum analyzer: TDR Prism
  mix checker: SimuLathe CUT; SimuLathe REF; TDR SimuLathe CUT; TDR SimuLathe REF
]])

v("Tone Empire", [[
  opto compressor: OptoRED
  vari-mu compressor: Firechild; Firechild V2
  character compressor: Fire The Limiter
  tape machine: Reelight; Reelight Pro; TM700
]])

v("Tone Projects", [[
  mastering eq: Hendyamps Michelangelo; Michelangelo
  low end tool: Basslane; Basslane Pro
  bus compressor: Unisum; Unisum Mastering Compressor
  saturation: Kelvin
]])

v("Tone2", [[
  synth filter: BiFilter; BiFilter2; FilterBank3
]])

v("Toneboosters", [[
  parametric eq: TB FlX; TB FlX4
  dynamic eq: TB Equalizer; TB Equalizer 4; TB Equalizer Pro
  bus compressor: TB BusCompressor; TB BusCompressor 4
  multiband compressor: TB MBC
  clean compressor: TB Compressor; TB Compressor 4
  limiter: TB Barricade; TB Barricade 4
  gate: TB Gate; TB Gate 4
  de-esser: TB Sibalance; TB Sibilance
  exciter: TB Enhancer; TB Enhancer 4
  tape machine: TB Ferox; TB Reelbus; TB ReelBus 4
  vintage sampler: TB TimeMachine
  mastering suite: TB Broadcast
  algorithmic reverb: TB EarlyBird Reverb; TB Reverb; TB Reverb 4
  pitch correction: TB Voice Pitcher
  loudness meter: TB EBULoudness
  headphone monitoring: Morphit; TB Isone; TB Morphit
  dither: TB Dither
]])

v("Tritik", [[
  bitcrusher: Krush
  chorus: Echorus
  phaser: Irid
  delay: tkDelay
  resonator: Moodal
]])

v("Two Notes", [[
  amp sim: Genome
  cabinet sim: Torpedo Wall of Sound; Wall of Sound
]])

v("u-he", [[
  parametric eq: Uhbik-Q
  dynamic eq: Filterscape Q6; FilterscapeQ6
  character compressor: Presswerk
  tape machine: Satin
  synth filter: Filterscape; Runciter; Uhbik Runciter
  flanger: Uhbik-F
  phaser: Uhbik-P
  tremolo: Uhbik-T
  frequency shifter: Uhbik-S
  analog delay: Colour Copy
  creative delay: MFM2; More Feedback Machine
  delay: Uhbik-D
  algorithmic reverb: Protoverb; Uhbik-A; ZRev
  spring reverb: Twangstrom; Twangström
  granular: Uhbik-G
  modular effects: ZebraFX; Zebrify
]])

v("UJAM", [[
  distortion: UFX CRUSH
  creative filter: UFX FILTER
  algorithmic reverb: UFX REVERB
  multi-fx: FIN-NEO; Finisher BOOST; Finisher DYNAMO; Finisher FLUXX; Finisher MICRO; Finisher NEO; Finisher RETRO; Finisher VOODOO
]])

v("Unfiltered Audio", [[
  clean compressor: Zip
  clipper: Indent; Indent 2
  gate: G8; G8 Dynamic Gate
  waveshaper: Dent; Dent 2
  vinyl: Needlepoint
  lo-fi: LO-FI-AF; Lo-Fi-AF
  creative delay: Instant Delay; Sandman; Sandman Pro
  hall reverb: TAILS
  pitch shifter: Fault
  granular: Silo
  spectral effect: SpecOps
  modular effects: BYOME; Triad
]])

v("United Plugins", [[
  character compressor: FirePresser
  vintage compressor: Royal Compressor
  transient shaper: FireCharger
  console saturation: Front DAW
  saturation: Satyrus; Satyrus 2
  distortion: Cyberdrive
  lo-fi: Retronaut
  stereo widener: Expanse 3D
  creative filter: QuickAF
  vocal chain: Voxessor
  drum processor: Urban Puncher
  guitar processor: DIFIX
  mastering suite: FireMaster
  modulation: Orbitron
  algorithmic reverb: MorphVerb
  hall reverb: Verbum Entropic Hall
  ambient reverb: Hyperspace
  transition effect: Transmutator
]])

v("Universal Audio", [[
  parametric eq: Cambridge; Cambridge EQ
  graphic eq: API 560; API 560 Graphic EQ
  passive eq: Pultec EQP-1A; Pultec EQP-1A EQ; Pultec HLF-3C; Pultec HLF-3C EQ; Pultec MEQ-5; Pultec MEQ-5 EQ; Pultec Pro EQ
  console eq: API 550A; API 550A EQ; Harrison 32C; Harrison 32C EQ; Harrison 32C SE; Helios Type 69; Helios Type 69 Preamp and EQ Collection; Neve 1073; Neve 1073 Legacy; Neve 1073 Preamp & EQ; Neve 1081; Neve 1081 Classic Console EQ; Neve 1084; Neve 31102; Neve 31102 Console EQ
  vintage eq: Hitsville EQ
  mastering eq: Chandler Limited Curve Bender Mastering EQ; Hitsville Mastering EQ; Manley Massive Passive; Manley Massive Passive EQ; Massive Passive
  fet compressor: 1176 Classic FET Compressor; 1176 Rev A; 1176 Rev A Compressor; 1176AE; 1176AE Compressor; 1176LN; 1176LN Rev E; 1176LN Rev E Compressor; 1176SE; UA 1176 Rev A; UA 1176AE; UA 1176LN Rev E
  opto compressor: LA-2A; LA-3A; Teletronix LA-2; Teletronix LA-2 Compressor; Teletronix LA-2A; Teletronix LA-2A Gray; Teletronix LA-2A Gray Compressor; Teletronix LA-2A Silver; Teletronix LA-2A Silver Compressor; Teletronix LA-2A Tube Compressor; Teletronix LA-3A; Teletronix LA-3A Compressor
  vca compressor: dbx 160; dbx 160 Compressor; dbx 160 Compressor/Limiter
  vari-mu compressor: Fairchild 660; Fairchild 670; Fairchild 670 Legacy; Fairchild Tube Limiter Collection; Manley Variable Mu; Manley Variable Mu Limiter Compressor; UA 175-B; UA 175B; UA 175B & 176 Tube Compressor Collection; UA 176
  diode compressor: Neve 2254/E; Neve 33609; Neve 33609 Compressor; Neve 33609C
  bus compressor: API 2500; API 2500 Bus Compressor; SSL 4000 G Bus Compressor; SSL G Bus Compressor
  multiband compressor: Precision Multiband
  character compressor: EL8 Distressor; Empirical Labs Distressor; Empirical Labs EL8 Distressor
  limiter: Precision Limiter; Precision Maximizer
  de-esser: Precision De-Esser
  tube saturation: Culture Vulture; Thermionic Culture Vulture
  tape saturation: Empirical Labs FATSO; Empirical Labs FATSO Jr; Empirical Labs FATSO Sr
  preamp: 610-B Preamp and EQ; UA 610 Tube Preamp; UA 610-A Tube Preamp; UA 610-B Tube Preamp; V76 Preamplifier
  distortion: Bermuda Triangle; Bermuda Triangle Distortion
  exciter: Precision Enhancer Hz; Precision Enhancer kHz; Vertigo Sound VSM-3
  bass enhancer: Little Labs VOG; Little Labs Voice Of God
  amp sim: Ampeg SVT-VR Bass Amplifier; Ampeg SVT-VR Classic; ANTI 1992; ANTI 1992 High Gain Amp; Dream 65; Dream 65 Reverb Amplifier; Enigmatic 82; Enigmatic 82 Overdrive Special; Fender 55 Tweed Deluxe; Knuckles 92; Knuckles 92 Rev F Dual Amp; Lion 68; Lion 68 Super Lead Amp; Marshall Plexi Classic; Paradise Guitar Studio; Ruby 63; Ruby 63 Top Boost Amp; Showtime 64; Showtime 64 Tube Amp; Woodrow 55; Woodrow 55 Instrument Amp
  guitar pedal: Big Muff Pi; Ibanez Tube Screamer TS808; Pro Co RAT; ProCo RAT
  tape machine: Ampex ATR-102; Ampex ATR-102 Mastering Tape Recorder; ATR-102; Oxide; Oxide Tape Recorder; Studer A800; Studer A800 Multichannel Tape Recorder; Studer A800 Tape Recorder; Verve Analog Machines; Verve Analog Machines Essentials
  synth filter: Moog Multimode Filter; Moog Multimode Filter Collection
  channel strip: API Vision; API Vision Channel Strip; Avalon VT-737 Tube Channel Strip; Avalon VT-737sp; Century Tube Channel Strip; LA-6176 Signature Channel Strip; Manley VOXBOX; Manley VOXBOX Channel Strip; Neve 88RS; Neve 88RS Channel Strip; Neve 88RS Legacy; SSL 4000 E Channel Strip; SSL E Channel Strip; SSL E Series Channel Strip; UA 6176
  console emulation: Neve Summing Amp
  vocal chain: Topline Vocal Suite
  chorus: Boss CE-1 Chorus Ensemble; Brigade Chorus; Brigade Chorus Pedal; Roland Dimension D; Studio D Chorus
  flanger: Astra Flanger; MXR Flanger/Doubler
  phaser: Moon Phaser
  rotary speaker: Waterfall Rotary; Waterfall Rotary Speaker
  modulation: Astra Modulation Machine
  tape delay: EP-34 Tape Echo; Galaxy Tape Echo; Orion Tape Echo; Roland RE-201 Space Echo
  analog delay: Starlight Echo Station
  delay: Cooper Time Cube; Cooper Time Cube Delay; Cooper Time Cube MkII Delay; Del-Verb Ambience Companion
  algorithmic reverb: DreamVerb; Golden Reverberator
  plate reverb: EMT 140; EMT 140 Classic Plate Reverberator; EMT 140 Plate Reverb; Pure Plate; Pure Plate Reverb
  spring reverb: AKG BX 20; AKG BX 20 Spring Reverb
  room reverb: Ocean Way Studios; Ocean Way Studios Deluxe; RealVerb Pro; Sound City; Sound City Studios
  chamber reverb: Capitol Chambers; Hitsville Chambers; Hitsville Reverb Chambers
  vintage digital reverb: AMS RMX16; AMS RMX16 Expanded; AMS RMX16 Expanded Digital Reverb; EMT 250; EMT 250 Electronic Reverb; Lexicon 224; Lexicon 224 Digital Reverb; Lexicon 480L; Lexicon 480L Digital Reverb and Effects
  pitch correction: Auto-Tune Realtime; Auto-Tune Realtime Advanced; Auto-Tune Realtime X
  pitch shifter: AMS DMX 15-80 S; Eventide H910; Eventide H910 Harmonizer
  noise reduction: C-Suite C-Axe; C-Suite C-Vox; C-Suite C-Vox Noise and Ambience Reduction; C-Vox
  phase alignment: Little Labs IBP; Little Labs IBP Workstation
  mic modeling: Bill Putnam Mic Collection; Hemisphere Mic Collection; Ocean Way Microphone Collection; Sphere DLX; Sphere LX; Sphere Mic Collection
]])

v("UVI", [[
  opto compressor: Opal
  tape saturation: Tape Color; UVI Tape Color
  creative filter: Shade
  drum processor: Drum Replacer
  chorus: Tape Chorus; Thorus; UVI Tape Chorus
  flanger: Tape Flanger; UVI Tape Flanger
  phaser: Phasor
  rotary speaker: Rotary
  tape delay: Tape Delay; UVI Tape Delay
  digital delay: Dual Delay X
  delay: Relayer
  algorithmic reverb: Sparkverb
  plate reverb: Plate
]], true)

v("Valhalla DSP", [[
  flanger: Valhalla Space Modulator; ValhallaSpaceModulator
  frequency shifter: Valhalla Freq Echo; ValhallaFreqEcho
  creative delay: Valhalla UberMod; ValhallaUberMod
  delay: Valhalla Delay; ValhallaDelay
  algorithmic reverb: Valhalla Room; ValhallaRoom
  plate reverb: Valhalla Plate; ValhallaPlate
  shimmer reverb: Valhalla Shimmer; ValhallaShimmer
  ambient reverb: Valhalla Supermassive; ValhallaSupermassive
  vintage digital reverb: Valhalla VintageVerb; ValhallaVintageVerb
  creative reverb: Valhalla FutureVerb; ValhallaFutureVerb
]])

v("Variety of Sound", [[
  console eq: BootEQ mkII
  mastering eq: BaxterEQ
  opto compressor: ThrillseekerLA
  vari-mu compressor: ThrillseekerVBL
  bus compressor: Density mkIII
  clean compressor: SlickHDR
  tape saturation: FerricTDS
  saturation: TesslaPRO; TesslaPRO mkII; TesslaSE
  exciter: ThrillseekerXTC
  mid/side tool: Rescue; RescueMK2
  channel strip: NastyVCS
  tape delay: NastyDLA; NastyDLA mkII
  algorithmic reverb: epicVerb
  plate reverb: epicPLATE; epicPLATE mkII
]])

v("Vengeance Sound", [[
  ducker: Multiband Sidechain
  filter: Philta CM; Philta XL
  glitch: Glitch Bitch
]])

v("Venn Audio", [[
  clipper: Free Clip; Free Clip 2; V-Clip
]])

v("Venomode", [[
  parametric eq: DeeQ
  exciter: Maximal; Maximal 2; Maximal 3
]], true)

v("vladg", [[
  dynamic eq: Nova-67P
  character compressor: Molot
  limiter: Limiter No.6; Limiter No6; LimiterNo6
]])

v("Voxengo", [[
  parametric eq: PrimeEQ
  dynamic eq: GlissEQ; TEOTE
  graphic eq: Marvel GEQ
  matching eq: CurveEQ
  spectral compressor: Soniformer
  clean compressor: Deft Compressor; Polysquasher
  character compressor: Crunchessor; Marquis Compressor
  limiter: Elephant
  transient shaper: TransGainer; Transmodder
  tube saturation: Lampthruster; Tube Amp; VariSaturator; Warmifier
  waveshaper: Powershaper
  exciter: HarmoniEQ; Overtone GEQ; Shinechilla
  bass enhancer: LF Max Punch
  amp sim: Boogex
  stereo widener: Stereo Touch
  mid/side tool: MSED
  spatial audio: Spatifier
  vocal chain: Voxformer
  drum processor: Drumformer
  delay: Tempo Delay
  algorithmic reverb: OldSkoolVerb; OldSkoolVerb Plus
  convolution reverb: Pristine Space
  multi-fx: Analogflux Suite
  noise reduction: Redunoise
  spectrum analyzer: SPAN; SPAN Plus
  stereo meter: Correlometer
  phase alignment: Latency Delay; PHA-979; Sound Delay
]])

v("W.A.Production", [[
  ducker: Pumper; Pumper 2; Pumper 3
  limiter: Vocal Limiter
  transient shaper: Puncher; Puncher 2
  distortion: Heat; Outlaw
  auto-pan: PsychoPan
  delay: Mutant Delay; SphereDelay
  creative reverb: Mutant Reverb
]])

v("Waldorf", [[
  synth filter: D-Pole
]])

v("Wave Arts", [[
  multiband compressor: MultiDynamics
  limiter: FinalPlug
  tube saturation: Tube Saturator; Tube Saturator Vintage
  spatial audio: Panorama
  channel strip: TrackPlug
  algorithmic reverb: MasterVerb
]])

v("Waves", [[
  parametric eq: eMo-F2; eMo-Q4; eMo-Q4 Equalizer; H-EQ; Q1; Q10; Q2; Q3; Q4; Q6; Q8; REQ; REQ 2; REQ 4; REQ 6
  dynamic eq: F6; F6-RTA; F8; F8-RTA
  graphic eq: API 560; GEQ; GEQ Classic; GEQ Modern
  linear phase eq: LinEQ; LinEQ Broadband; LinEQ Lowband
  passive eq: PuigTec; PuigTec EQP-1A; PuigTec EQP1A; PuigTec MEQ5
  console eq: API 550; API 550A; API 550B; Manny Marroquin EQ; Scheps 73; SSL G-Equalizer; SSLEQ; V-EQ3; V-EQ4
  vintage eq: Abbey Road RS56; Abbey Road RS56 Passive EQ; RS56 Passive EQ
  matching eq: Q-Capture; Q-Clone
  resonance suppressor: Curves Equator; Silk Vocal; X-FDBK
  air eq: OneKnob Brighter
  fet compressor: CLA-76
  opto compressor: CLA-2A; CLA-3A
  vca compressor: BSS DPR-402; dbx 160; DPR-402
  vari-mu compressor: Abbey Road RS124; PuigChild; PuigChild 660; PuigChild 670; RS124
  bus compressor: API 2500; SSL G-Master Buss Compressor; SSLComp
  multiband compressor: C4; C6; C6-SideChain; LinMB
  parallel compressor: MaxxVolume; MV2; Scheps Parallel Particles
  spectral compressor: Curves AQ; Curves AQ Live
  clean compressor: C1 comp; C1 comp-gate; C1 comp-sc; H-Comp; RAxx; RComp; Renaissance Axx; Renaissance Compressor
  character compressor: OneKnob Pressure
  vintage compressor: Kramer PIE; Kramer PIE Compressor; V-Comp
  leveler: Bass Rider; Bass Rider Live; Playlist Rider; Renaissance Vox; RVox; Vocal Rider; Vocal Rider Live
  ducker: OneKnob Pumper
  limiter: L1; L1 limiter; L1 Ultramaximizer; L1+ Ultramaximizer; L2; L2 Ultramaximizer; L4 Ultramaximizer; OneKnob Louder
  multiband limiter: L3 Multimaximizer; L3 UltraMaximizer; L3-16; L3-LL Multimaximizer; L3-LL Ultramaximizer; L316
  gate: eMo-D5; eMo-D5 Dynamics
  expander: C1 gate; Primary Source Expander; PSE
  transient shaper: Smack Attack; Trans-X; Trans-X Multi; Trans-X Wide; TransX; TransX Multi; TransX Wide
  de-esser: DeEsser; eMo-D5 DeEss; Manny Marroquin Triple D; RDeEsser; Sibilance; Sibilance-Live
  tube saturation: BB Tubes; Lil Tube; Magma BB Tubes
  saturation: Abbey Road Saturator
  preamp: REDD.17; REDD.37-51; REDD17; REDD37-51
  distortion: Berzerk; Berzerk Distortion; Manny Marroquin Distortion; OneKnob Driver
  exciter: Aphex Vintage Exciter; Infected Mushroom Pusher; Vitamin; Vitamin Sonic Enhancer
  bass enhancer: LoAir; MaxxBass; OneKnob Phatter; RBass; Renaissance Bass; Submarine
  amp sim: GTR Amp; GTR Solo; GTR ToolRack; GTR3 Amp; GTR3 ToolRack; PRS Archon; PRS Dallas; PRS SuperModels; PRS V9; Voltage Amps
  guitar pedal: GTR Stomp; GTR Stomps; GTR3 Stomp 2; GTR3 Stomp 4; GTR3 Stomp 6
  tape machine: J37; J37 Tape; Kramer Master Tape; Kramer Tape
  vinyl: Abbey Road Vinyl; Abbey Road Vinyl Light
  lo-fi: Lofi Space; Retro Fi
  stereo widener: PS22 Split; PS22 Spreader; PS22 StereoMaker; PS22 XSplit; S1 Imager; S1 Shuffler
  auto-pan: Brauer Motion
  panner: S360 Imager; S360 Panner
  mid/side tool: Center; S1 MS Matrix
  spatial audio: B360 Ambisonics Encoder
  synth filter: MetaFilter; OneKnob Filter
  channel strip: AudioTrack; CLA MixHub; EMI TG12345; Kramer HLS; Kramer HLS Channel; Magma Channel Strip; Magma Tube Channel Strip; MixHub; RChannel; Renaissance Channel; Scheps Omni Channel; Scheps Omni Channel 2; SSL E-Channel; SSL EV2; SSL EV2 Channel; SSL G-Channel; SSLChannel
  console emulation: NLS Buss; NLS Channel; NLS Non-Linear Summer
  vocal chain: Butch Vig Vocals; CLA Vocals; Eddie Kramer Vocal Channel; Eddie Kramer VX; EKramer VC; Greg Wells VoiceCentric; JJP Vocals; Maserati VX1
  drum processor: CLA Drums; Eddie Kramer DR; Eddie Kramer Drum Channel; EKramer DR; JJP Drums; Maserati DRM
  bass processor: CLA Bass; Eddie Kramer Bass Channel; Eddie Kramer BS; EKramer BS; JJP Bass; Maserati B72
  guitar processor: CLA Guitars; Eddie Kramer GT; Eddie Kramer Guitar Channel; EKramer GT; JJP Guitars; Maserati ACG; Maserati GTi
  mix bus processor: Greg Wells MixCentric; Greg Wells PianoCentric; Greg Wells ToneCentric
  mastering suite: Abbey Road TG Mastering; Abbey Road TG Mastering Chain; Abbey Road TG Mastering Live
  doubler: Abbey Road Reel ADT; Doubler; Doubler2; Doubler4; Reel ADT
  flanger: MetaFlanger
  phaser: Enigma
  modulation: MondoMod
  multi-tap delay: SuperTap; SuperTap 2; SuperTap 2-Taps; SuperTap 6; SuperTap 6-Taps
  creative delay: CLA Epic; Space Rider
  delay: H-Delay; H-Delay Hybrid Delay; Manny Marroquin Delay
  algorithmic reverb: H-Reverb; H-Reverb Hybrid Reverb; Manny Marroquin Reverb; OneKnob Wetter; Renaissance Reverb; RVerb; TrueVerb
  convolution reverb: IR-1; IR-L; IR-L efficient; IR-L full; IR-Live; IR1; IR1 full; IR360
  plate reverb: Abbey Road Plates; Abbey Road Reverb Plates
  spring reverb: Magma Springs
  chamber reverb: Abbey Road Chambers
  de-reverb: Clarity Vx DeReverb; Clarity Vx DeReverb Pro
  pitch correction: Waves Tune; Waves Tune LT; Waves Tune Real-Time
  pitch shifter: SoundShifter; SoundShifter Graphic; SoundShifter Parametric; SoundShifter Pitch; Torque; UltraPitch; UltraPitch 3 Voices; UltraPitch 6 Voices; UltraPitch Shift
  harmonizer: Waves Harmony
  voice changer: Vocal Bender
  vocoder: Morphoder; OVox; OVox Vocal ReSynthesis
  multi-fx: CLA Effects; CLA Unplugged; Eddie Kramer FX; Eddie Kramer FX Channel; EKramer FX; JJP Strings and Keys; Kaleidoscopes; Maserati GRP; Maserati HMX; MultiMod Rack; Multimod Rack; StudioVerse
  noise reduction: Clarity Vx; Clarity Vx Pro; NS1; NS1 Noise Suppressor; W43; WNS; WNS Noise Suppressor; X-Noise; Z-Noise
  de-clicker: X-Click; X-Crackle
  audio repair: X-Hum
  de-breath: DeBreath
  spectrum analyzer: PAZ Analyzer; PAZ Frequency
  loudness meter: WLM Loudness Meter; WLM Plus; WLM Plus Loudness Meter
  vu meter: Abbey Road TG Meter Bridge; Dorrough; Dorrough Meter; Dorrough Stereo; VU Meter
  stereo meter: PAZ Position
  metering suite: PAZ Meters
  tuner: GTR Tuner; Key Detector
  phase alignment: InPhase; InPhase LT; Sub Align
  vocal alignment: Sync Vx
  room correction: TRACT
  headphone monitoring: Abbey Road Studio 3; CLA Nx; Nx; Nx Germano Studios New York; Nx Ocean Way Nashville; Nx Virtual Mix Room
  plugin host: StudioRack
  dither: IDR
  test tool: eMo Generator
]])

v("Wavesfactory", [[
  matching eq: Equalizer
  ducker: Trackspacer; Trackspacer 2.5; Trackspacer25
  transient shaper: Quantum
  exciter: Spectre
  cassette: Cassette
  noise generator: SnareBuzz
  tape delay: Echo Cat
]])

v("WaveTracing", [[
  vintage sampler: SP950
]])

v("Xfer Records", [[
  multiband compressor: OTT
  synth filter: Serum 2 FX; Serum FX; SerumFX
  chorus: Dimension Expander; DimensionExpander
  volume shaper: LFO Tool; LFOTool
]])

v("XILS-lab", [[
  vocoder: XILS V+
]])

v("XLN Audio", [[
  lo-fi: RC-20 Retro Color
  drum processor: DS-10 Drum Shaper
]])

v("Youlean", [[
  loudness meter: Youlean Loudness Meter; Youlean Loudness Meter Pro
]])

v("Zynaptiq", [[
  matching eq: UNFILTER
  exciter: INTENSITY
  bass enhancer: SUBSPACE
  ambient reverb: ADAPTIVERB
  de-reverb: UNVEIL
  pitch shifter: PITCHMAP
  vocoder: ORANGE VOCODER; ORANGE VOCODER NANO
  spectral effect: MORPH; MORPH 2; WORMHOLE
  audio repair: UNCHIRP
]])

return vendors
