## What a module asks the kit to show as a notice (Interface foundation rule 24; ADR-0011 Decision 6,
## Key Interfaces). Built by the poster, handed to `Notices.post` and not changed after. Title story
## 006 builds the smallest part: words and one to three choices, one of them safe. `any_input` and
## `answers_press` are carried for kit stories 022 and 024 and not read yet.
##
## Example:
## [codeblock]
## var ticket: NoticeTicket = kit.notices().post(NoticeRequest.ok(&"sys.flow.load_failed"))
## [/codeblock]
class_name NoticeRequest
extends RefCounted

## The one choice of a notice that only needs to be seen.
const CHOICE_OK: StringName = &"ok"

## The Text key of the notice's words.
var message_key: StringName = &""
## Values for the words' `{name}` places.
var args: Dictionary = {}
## The answers offered, one to three, in order.
var choices: Array[StringName] = []
## The answer `back` gives; one of `choices`.
var safe_choice: StringName = &""
## True when any press answers it (kit story 022); not read yet.
var any_input: bool = false
## The press a notice over a running world answers (rule 24, kit story 024); not read yet.
var answers_press: StringName = &""


## A notice of `message_key`'s words with the one safe choice `CHOICE_OK`.
static func ok(key: StringName) -> NoticeRequest:
	var request: NoticeRequest = NoticeRequest.new()
	request.message_key = key
	request.choices = [CHOICE_OK]
	request.safe_choice = CHOICE_OK
	return request
