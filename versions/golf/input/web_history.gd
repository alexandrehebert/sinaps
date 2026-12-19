extends RefCounted
## Bridge between browser history and the game's platform-independent navigation.

signal traversed(path: String)

var _history: JavaScriptObject
# Keep the callback alive for as long as the browser can call it.
var _callback: JavaScriptObject

func start() -> void:
	if not OS.has_feature("web"):
		return
	_history = JavaScriptBridge.get_interface("sinapsNavigation")
	if _history:
		_callback = JavaScriptBridge.create_callback(_on_traverse)
		_history.connectGame(_callback)

func sync(path: String) -> void:
	if _history:
		_history.sync(path)

func _on_traverse(args: Array) -> void:
	traversed.emit(args[0])
