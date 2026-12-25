class_name TerrainOverlay
extends Node2D

var terrain_view: IslandTerrainView
var _accum: float = -1.0
var _was_active: bool = false


func _process(delta: float) -> void:
	if terrain_view == null:
		return
	var has_fog: bool = false
	if terrain_view.sim != null:
		for sid in TerrainData.SEA_SECTOR_ORDER:
			if String(sid) != "home_bay" and not terrain_view.sim.is_sector_unlocked(String(sid)):
				has_fog = true
				break
	var active: bool = terrain_view.show_flood_ring or has_fog
	if not active:
		if _was_active:
			_was_active = false
			queue_redraw()
		return
	_was_active = true
	if terrain_view.show_flood_ring or _accum < 0.0:
		_accum = 0.0
		queue_redraw()
		return
	_accum += delta
	if _accum >= 0.033:
		_accum = 0.0
		queue_redraw()


func _draw() -> void:
	if terrain_view != null:
		terrain_view.draw_surface_overlay(self)
