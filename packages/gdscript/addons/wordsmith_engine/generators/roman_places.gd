extends RefCounted

const Core = preload("../core.gd")
const Words = preload("../words.gd")


class Parts:
	static func pick(key: String) -> Words.Vocabulary:
		return Words.Vocabulary.new("Roman Place Parts", key)

	static func stem() -> Core.Component:
		return Core.concat([pick("onset"), pick("core")])


class RomanTownName extends Core.Component:
	var _base := Core.concat([Parts.stem(), Parts.pick("townEnding")])
	var _people := Core.concat([Parts.stem(), Parts.pick("peopleEnding")])
	var _name := Core.weighted_one_of([
		[5, _base],
		[3, Core.concat([Parts.pick("compoundRoot"), Parts.pick("compoundEnding")])],
		[3, Core.join([Parts.pick("seat"), _people], " ")],
		[2, Core.join(["Forum", Core.concat([Parts.stem(), "ii"])], " ")],
		[2, Core.join(["Colonia", Parts.pick("colonyTitle"), Core.concat([Parts.stem(), "ensis"])], " ")],
		[1, Core.join(["Aquae", Core.concat([Parts.stem(), "ianae"])], " ")],
		[4, Core.join([_base, _people], " ")],
	])

	func render(rng) -> String:
		return _name.render(rng)


class RomanRegionName extends Core.Component:
	var _base := Core.concat([Parts.stem(), Parts.pick("regionEnding")])
	var _name := Core.weighted_one_of([
		[5, _base],
		[4, Core.join([_base, Parts.pick("qualifier")], " ")],
		[2, Core.join([_base, Core.concat([Parts.stem(), "ensis"])], " ")],
		[1, Core.join(["Regio", Core.concat([Parts.stem(), "ana"])], " ")],
	])

	func render(rng) -> String:
		return _name.render(rng)
