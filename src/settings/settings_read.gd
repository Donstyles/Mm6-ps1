## What `Settings.load_files` found (ADR-0015 Decision 4).
class_name SettingsRead
extends RefCounted

## Where a file's values came from.
enum Source { MAIN = 0, BAK = 1, BAK_OLD = 2, DEFAULTS = 3 }

## Where the options file's values came from.
var options_from: SettingsRead.Source = Source.DEFAULTS
## Where the bindings file's rows came from.
var bindings_from: SettingsRead.Source = Source.DEFAULTS
## True when defaults stand for an options file that existed or had a copy.
var told_options: bool = false
## True when defaults stand for a bindings file that existed or had a copy.
var told_bindings: bool = false
## Every drop, clamp, refusal and repeated key, for the log.
var report: ValidationReport = ValidationReport.new()
