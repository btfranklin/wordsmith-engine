extends SceneTree


func _initialize() -> void:
	var rng := Wordsmith.seeded_random(5343)
	print(Wordsmith.RomanEraName.new().render(rng))
	print(Wordsmith.GladiatorEpithet.new().render(rng))
	print(Wordsmith.GladiatorName.new().render(rng))
	quit()
