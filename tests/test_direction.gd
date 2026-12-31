extends SceneTree
const Police = preload("res://game/police.gd")
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	assert(Police.intercept(1,8,Vector3.FORWARD,Vector3.ZERO).x>0)
	assert(Police.intercept(2,8,Vector3.FORWARD,Vector3.ZERO).x<0)
	assert(Police.investigate(1,3,Vector3.RIGHT,Vector3.ZERO,0)==Vector3.RIGHT)
	assert(Police.investigate(1,1,Vector3.RIGHT,Vector3.ZERO,0)!=Vector3.RIGHT)
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	assert(game.player.get_node("Torso").find_child("Head*",true,false)!=null)
	for stage in [0,2]:
		game.state.stage = stage
		game.player.position = game.locations[stage]+Vector3.BACK*2
		game.interact()
		await physics_frame
		await physics_frame
		assert(is_instance_valid(game.cast_actor))
		assert(game.sound.speech.stream.resource_path.ends_with("arjun.wav" if stage==0 else "maya.wav"))
		game.frame_conversation(.44)
		assert(game.cast_actor.get_node("ArmR/Elbow").rotation.x>1)
		game.handle_action(KEY_ENTER)
		assert(game.cast_actor==null and not game.sound.speech.playing)
	for i in game.campaign.CHAPTERS.size():
		game.sound.dialogue(game.campaign.CHAPTERS[i].title)
		assert(game.sound.speech.stream.resource_path.ends_with("chapter%d.wav" % i))
	game.queue_free()
	await create_timer(.2).timeout
	print("Direction, voices and police tactics passed")
	quit()
