extends SceneTree


func _initialize() -> void:
	var rng := Wordsmith.seeded_random(5343)
	print(Wordsmith.RomanTownName.new().render(rng))
	print(Wordsmith.RomanRegionName.new().render(rng))
	quit()
