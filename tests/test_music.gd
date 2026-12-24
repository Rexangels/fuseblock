extends SceneTree

func _initialize() -> void:
	# Bound the test if a debug assertion interrupts the coroutine.
	create_timer(20.0).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var fx := SoundFX.new()
	fx._regular.bookmark = "user://test_regular.txt"
	fx._challenge.bookmark = "user://test_daily.txt"
	root.add_child(fx)
	var normal := fx._regular
	var daily := fx._challenge
	await create_timer(0.4).timeout
	assert(normal.playing)
	var first := normal.stream
	normal.seek(10.0)
	fx.set_music_mood(true, false, true)
	await create_timer(2.0).timeout
	assert(normal.stream_paused and daily.playing)
	fx.set_ad_ducking(true)
	assert(daily.stream_paused)
	fx.set_music_enabled(false)
	fx.set_ad_ducking(false)
	await process_frame
	assert(daily.stream_paused)
	fx.set_music_enabled(true)
	fx.set_music_mood(true, false)
	await create_timer(0.4).timeout
	assert(normal.get_playback_position() > 9.0)
	for i in 3:
		var previous := normal.stream
		normal.seek(previous.get_length() - 0.2)
		await create_timer(0.8).timeout
		assert(normal.playing and normal.stream != previous)
		print(normal.stream.resource_path)
	assert(normal.stream.resource_path == first.resource_path)
	fx.set_music_mood(true, false, true)
	await create_timer(0.4).timeout
	for i in 2:
		var previous := daily.stream
		daily.seek(previous.get_length() - 0.2)
		await create_timer(1.0).timeout
		assert(daily.playing and daily.stream != previous)
		print(daily.stream.resource_path)
	fx.queue_free()
	await process_frame
	print("Playlist tests passed")
	quit()
