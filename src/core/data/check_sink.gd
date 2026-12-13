## Where a row check or a cross-file check says what it found. Each call adds one report entry
## (ADR-0007 Key Interfaces). Made by the catalog.
class_name CheckSink
extends RefCounted

var _report: ValidationReport
var _logger: Log
var _file: String
var _file_outcome: ValidationReport.Outcome
var _ship_build: bool
var _row_refused: bool = false
var _file_refused: bool = false


## Builds a sink writing entries about `file` into `report`. `file_outcome` is the outcome of a
## whole-file refusal (STOP for a required file, REFUSED otherwise).
func _init(report: ValidationReport, logger: Log, file: String, file_outcome: ValidationReport.Outcome, ship_build: bool) -> void:
	_report = report
	_logger = logger
	_file = file
	_file_outcome = file_outcome
	_ship_build = ship_build


## Refuses the row being checked and reports why.
func refuse_row(key_path: String, expected: String, found: Variant) -> void:
	_row_refused = true
	_add(ValidationReport.Outcome.REFUSED, key_path, expected, found, "row refused")


## Reports a value held to `held_to`; a check changes the row itself.
func hold(key_path: String, expected: String, found: Variant, held_to: Variant) -> void:
	_add(ValidationReport.Outcome.CLAMPED, key_path, expected, found, "held to %s" % str(held_to))


## Reports a value and keeps it. Nothing is reported in a release build.
func remark(key_path: String, expected: String, found: Variant) -> void:
	if _ship_build:
		return
	_add(ValidationReport.Outcome.REPORTED, key_path, expected, found, "kept")


## Refuses the whole file and reports why.
func refuse_file(key_path: String, expected: String, found: Variant) -> void:
	_file_refused = true
	_add(_file_outcome, key_path, expected, found, "file refused")


## Returns true when `refuse_row` was called.
func row_refused() -> bool:
	return _row_refused


## Returns true when `refuse_file` was called.
func file_refused() -> bool:
	return _file_refused


## Forgets a row refusal, before the next row.
func clear_row() -> void:
	_row_refused = false


func _add(outcome: ValidationReport.Outcome, key_path: String, expected: String, found: Variant, consequence: String) -> void:
	_report.add_entry(outcome, _file, key_path, expected, str(found), consequence)
	_logger.warn(&"data", "%s: %s: expected %s, found %s; %s" % [_file, key_path, expected, str(found), consequence])
