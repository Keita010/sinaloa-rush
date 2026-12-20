class_name AnimationLoader
extends RefCounted
## Carga animaciones externas en un AnimationPlayer y evita duplicar la extracción
## entre el jugador y el chef.


static func find_animation(res: Resource) -> Animation:
	if res is Animation:
		return res
	if res is AnimationLibrary:
		for anim_name in (res as AnimationLibrary).get_animation_list():
			if anim_name != "RESET":
				return (res as AnimationLibrary).get_animation(anim_name)
	if res is PackedScene:
		var instance := (res as PackedScene).instantiate()
		var source := instance.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var result: Animation = null
		if source:
			for anim_name in source.get_animation_list():
				if anim_name != "RESET":
					result = source.get_animation(anim_name)
					break
		instance.free()
		return result
	return null


## Añade las animaciones que falten en la librería principal del AnimationPlayer.
## Con `remap_to_skeleton` reasigna las pistas de hueso al Skeleton3D del modelo
## y, con `strip_hips_tracks`, quita posición/rotación de las caderas para que el
## modelo no se desplace al reproducir la animación.
static func add_missing_animations(
	anim_player: AnimationPlayer,
	files: Dictionary,
	loop_overrides: Dictionary = {},
	remap_to_skeleton := false,
	strip_hips_tracks := false
) -> void:
	if anim_player == null:
		return
	var lib: AnimationLibrary
	if anim_player.has_animation_library(&""):
		lib = anim_player.get_animation_library(&"")
	else:
		lib = AnimationLibrary.new()
		anim_player.add_animation_library(&"", lib)
	var skeleton_path := NodePath()
	if remap_to_skeleton or strip_hips_tracks:
		var root := anim_player.get_node(anim_player.root_node)
		var skeletons := root.find_children("*", "Skeleton3D", true, false)
		if skeletons.is_empty():
			push_warning("No se encontró Skeleton3D para remapear las animaciones")
			return
		skeleton_path = root.get_path_to(skeletons[0])

	for key in loop_overrides:
		if lib.has_animation(key):
			lib.get_animation(key).loop_mode = loop_overrides[key]

	for key in files:
		if lib.has_animation(key):
			continue
		var found := find_animation(files[key])
		if found == null:
			push_warning("No se encontró animación en: " + str(key))
			continue
		var anim := found
		if remap_to_skeleton or strip_hips_tracks:
			anim = found.duplicate() as Animation
			for i in range(anim.get_track_count() - 1, -1, -1):
				var bone := anim.track_get_path(i).get_concatenated_subnames()
				if bone == "":
					continue
				if (
					strip_hips_tracks
					and bone.ends_with("Hips")
					and anim.track_get_type(i) in [
						Animation.TYPE_ROTATION_3D,
						Animation.TYPE_POSITION_3D,
					]
				):
					anim.remove_track(i)
					continue
				if remap_to_skeleton:
					anim.track_set_path(i, NodePath("%s:%s" % [skeleton_path, bone]))
		if loop_overrides.has(key):
			anim.loop_mode = loop_overrides[key]
		lib.add_animation(key, anim)
