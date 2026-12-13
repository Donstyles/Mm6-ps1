## Runs `DataCatalog.load_all` over a `MemoryDataSource` for a schema test and keeps what it made.
class_name DataHarness
extends RefCounted

var catalog: DataCatalog
var report: ValidationReport
var sink: RecordingLogSink
var logger: Log


## Loads `files` (`path -> text`) with `schemas` under `DataFixtures.ROOT`.
static func run(files: Dictionary, schemas: Array[Schema], ship_build: bool = false) -> DataHarness:
	var harness: DataHarness = DataHarness.new()
	harness.sink = RecordingLogSink.new()
	harness.logger = Log.new(harness.sink)
	harness.catalog = DataCatalog.new(MemoryDataSource.new(files), harness.logger, ship_build)
	harness.report = harness.catalog.load_all(DataFixtures.ROOT, schemas)
	return harness


## Returns the report's entries with `outcome`.
func entries_of(outcome: ValidationReport.Outcome) -> Array[ReportEntry]:
	var found: Array[ReportEntry] = []
	for entry: ReportEntry in report.entries():
		if entry.outcome == outcome:
			found.append(entry)
	return found


## Returns a one-file `{"schema": 1, "knobs": {...}}` text.
static func knobs_text(knobs: Dictionary, version: int = 1) -> String:
	return JSON.stringify({"schema": version, "knobs": knobs})


## Returns a one-file `{"schema": 1, "rows": [...]}` text.
static func rows_text(rows: Array, version: int = 1) -> String:
	return JSON.stringify({"schema": version, "rows": rows})
