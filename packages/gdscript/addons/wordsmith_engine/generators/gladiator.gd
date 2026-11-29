extends RefCounted

const Core = preload("../core.gd")
const Names = preload("../names.gd")
const Words = preload("../words.gd")
const RomanPlaces = preload("roman_places.gd")


class GladiatorEpithet extends Core.Component:
	var _epithet := Core.weighted_one_of([
		[2, Core.join([_part("temper"), _part("animal")], " ")],
		[1, Core.join([_part("prize"), _part("taker")], " ")],
		[2, Core.join([_part("standing"), "of the", _part("audience")], " ")],
		[2, Core.join([_part("order"), "to", _part("deed")], " ")],
		[2, Core.join(["one who", _part("wagerVerb"), _part("stake")], " ")],
		[2, Core.join([_part("emblem"), "of the", _part("place")], " ")],
		[2, Core.concat([_part("material"), _part("body")])],
		[2, Core.join([_part("patron"), _part("reputation")], " ")],
		[2, Core.join([_part("distinction"), "since", _part("occasion")], " ")],
		[2, Core.join([_part("figure"), "in the", _part("garment")], " ")],
		[2, Core.join([_part("tally"), _part("honor")], " ")],
		[2, Core.join([_part("contrastFirst"), _part("contrastLast")], " ")],
		[2, Core.join([_part("survivor"), "of", _part("ordeal")], " ")],
		[2, Core.join(["hand that", _part("gesture"), _part("relic")], " ")],
		[3, Core.join([_part("emblem"), "of", RomanPlaces.RomanTownName.new()], " ")],
		[3, Core.join([_part("figure"), "from", RomanPlaces.RomanRegionName.new()], " ")],
		[2, Core.join([_part("contestRole"), "of the", _part("contest"), "at", RomanPlaces.RomanTownName.new()], " ")],
	]).title_case()

	static func _part(key: String) -> Words.Vocabulary:
		return Words.Vocabulary.new("Gladiator Epithet Parts", key)

	func render(rng) -> String:
		return _epithet.render(rng)


class GladiatorName extends Core.Component:
	var _name := Core.join([Names.RomanEraName.new(), "the", GladiatorEpithet.new()], " ")

	func render(rng) -> String:
		return _name.render(rng)
