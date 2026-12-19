extends Node2D
## The caller owns progress. No map collision, session state or autonomous timers.
func set_progress(progress: float) -> void:
    var t := clampf(progress, 0.0, 1.0)
    for item in get_children():
        if item is not Sprite2D or not item.has_meta("state"):
            continue
        var state := str(item.get_meta("state"))
        if state.begins_with("phase-"):
            item.visible = state == "phase-%d" % mini(7, floori(t * 8))
        elif state.begins_with("unlock-"):
            item.visible = t > 0 and t < 1 and state == "unlock-%d" % mini(15, floori(t * 16))
        elif state == "open":
            item.visible = t >= 1
        elif state == "closed":
            item.visible = t < 1 if not has_node("unlock-0") else t <= 0
