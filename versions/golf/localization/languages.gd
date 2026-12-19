extends RefCounted

const NAMES := {
	"en":"English", "fr":"Français", "it":"Italiano", "de":"Deutsch",
	"es":"Español", "pt_BR":"Português (Brasil)", "pl":"Polski", "ru":"Русский",
	"tr":"Türkçe", "ja":"日本語", "ko":"한국어", "zh_CN":"简体中文"
}

static func resolve(locale: String) -> String:
	var base := locale.replace("-", "_").get_slice("_",0).to_lower()
	for code in NAMES:
		if code.get_slice("_",0) == base:
			return code
	return "en"

static func apply(choice: String, save_web := true) -> String:
	var system := OS.get_locale()
	if OS.has_feature("web"):
		system = JavaScriptBridge.eval("navigator.language")
	var active := choice if NAMES.has(choice) else resolve(system)
	TranslationServer.set_locale(active)
	if OS.has_feature("web") and save_web:
		# The loader needs this preference before Godot can access user://.
		var value := choice if NAMES.has(choice) else ""
		JavaScriptBridge.eval("try { localStorage.setItem('sinaps.locale', '%s'); } catch (_) {}" % value)
		JavaScriptBridge.eval("document.documentElement.lang = '%s'" % active.replace("_","-"))
	return active
