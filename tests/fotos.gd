extends Node
## Tira fotos da vitrine: godot res://tests/fotos.tscn -- <pasta> <indices...>

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var v: Node = load("res://vitrine.tscn").instantiate()
	add_child(v)
	for s in a.slice(1):
		v.show_model(int(s))
		for i in 12:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/g%s.png" % [a[0], s])
	v.show_model(0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for i in 30:
		await get_tree().process_frame
	var t := Time.get_ticks_msec()
	for i in 120:
		await get_tree().process_frame
	print("cena ms/quadro ", (Time.get_ticks_msec() - t) / 120.0)
	print("FPS ", Engine.get_frames_per_second(), " prims ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
