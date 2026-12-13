## The seven sound options of GDD rules 4 and 23 (ADR-0012 Key Interfaces; ADR-0015 Decision 10).
## Built by App's `OptionsHandout` through `from_options` (set or default); tests build by hand.
class_name SoundOptions
extends RefCounted

## Rule 23's output modes.
enum OutputMode { STEREO, MONO }

## The data words of `OutputMode`, in enum order (`sound.output_mode`'s words).
const OUTPUT_WORDS: Array[StringName] = [&"stereo", &"mono"]

## Master, steps 0 to `volume_steps` (formula 1); applies on top of the other four.
var master_volume: int = 0
## The Music group's volume.
var music_volume: int = 0
## The Effects and the Ambience groups' volume (rule 4).
var effects_volume: int = 0
## The Voices group's volume.
var voices_volume: int = 0
## The Interface group's volume.
var interface_volume: int = 0
## Stereo or the mono sum (rule 23; story 016).
var output_mode: SoundOptions.OutputMode = SoundOptions.OutputMode.STEREO
## Silence while the window has no focus (rule 23; story 016).
var mute_in_background: bool = false


## Reads every `sound.*` option (set or default) from `view`; queries only, keeps no reference.
static func from_options(view: OptionsView) -> SoundOptions:
	var options: SoundOptions = SoundOptions.new()
	options.master_volume = view.option_whole(&"sound.master_volume")
	options.music_volume = view.option_whole(&"sound.music_volume")
	options.effects_volume = view.option_whole(&"sound.effects_volume")
	options.voices_volume = view.option_whole(&"sound.voices_volume")
	options.interface_volume = view.option_whole(&"sound.interface_volume")
	options.output_mode = maxi(OUTPUT_WORDS.find(view.option_word(&"sound.output_mode")), 0) as SoundOptions.OutputMode
	options.mute_in_background = view.option_flag(&"sound.mute_in_background")
	return options
