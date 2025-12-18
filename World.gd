extends Node3D

@onready var player_scene = preload("res://Player.tscn")

func _ready() -> void:
	if multiplayer.is_server():
		add_player(multiplayer.get_unique_id())
		
		multiplayer.peer_connected.connect(add_player)
		multiplayer.peer_disconnected.connect(remove_player)
		
		
		
func add_player(peer_id):
	var player = player_scene.instantiate()
	player.name = str(peer_id)
	add_child(player)
	
	player.position.x = randf_range(-5, 5)
	player.position.z = randf_range(-5, 5)
	player.position.y = 5
	
func remove_player(peer_id):
	var player = get_node_or_null(str(peer_id))
	
	if player:
		player.queue_free()
