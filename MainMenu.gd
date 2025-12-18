extends Control

const PORT = 9999
const ADDR = "127.0.0.1"

func _on_host_button_pressed():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Hosting the Server...")
	start_game()
	
func _on_join_button_pressed():
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ADDR, PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Joining it!!!!!")
	start_game()
	
func start_game():
	hide()
	
	print("Game Started!!!")
	
	var world = load("res://World.tscn").instantiate()
	get_tree().root.add_child(world)
	
