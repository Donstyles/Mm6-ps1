# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var en := Translation.new()
	en.locale = "en"
	en.add_message(&"cond.poisoned.name", &"Poisoned")
	en.add_message(&"ui.only_en", &"Only English")
	en.add_plural_message(&"ui.arrows", PackedStringArray(["{count} arrow", "{count} arrows"]))
	var fr := Translation.new()
	fr.locale = "fr"
	fr.add_message(&"cond.poisoned.name", &"Empoisonné")
	fr.add_plural_message(&"ui.arrows", PackedStringArray(["{count} flèche", "{count} flèches"]))
	TranslationServer.add_translation(en)
	TranslationServer.add_translation(fr)
	print("fallback setting: '%s'" % ProjectSettings.get_setting("internationalization/locale/fallback", "<none>"))
	for loc in ["en", "fr"]:
		TranslationServer.set_locale(loc)
		print("-- locale %s" % TranslationServer.get_locale())
		print("  present: %s" % TranslationServer.translate(&"cond.poisoned.name"))
		print("  only in en: %s" % TranslationServer.translate(&"ui.only_en"))
		print("  missing everywhere: '%s'" % TranslationServer.translate(&"ui.nowhere"))
		for n in [0, 1, 2, 5]:
			print("  plural n=%d: %s" % [n, TranslationServer.translate_plural(&"ui.arrows", &"", n)])
		print("  plural rules: '%s'" % TranslationServer.get_plural_rules(loc))
		print("  format_number 1234567.5: '%s'" % TranslationServer.format_number("1234567.5", loc))
	print("-- unknown locale xx")
	TranslationServer.set_locale("xx")
	print("  locale now %s, present: %s" % [TranslationServer.get_locale(), TranslationServer.translate(&"cond.poisoned.name")])
	print("== String.format with named placeholders")
	print("  all given: %s" % "{name} took {amount} harm".format({"name": "Corm", "amount": 7}))
	print("  one missing: %s" % "{name} took {amount} harm".format({"name": "Corm"}))
	print("  button: %s" % "Press {action:use}".format({"action:use": "[E]"}))
	quit()
