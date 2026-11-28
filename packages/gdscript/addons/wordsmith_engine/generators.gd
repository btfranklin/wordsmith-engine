extends RefCounted

const Core = preload("core.gd")
const Names = preload("names.gd")
const Words = preload("words.gd")

const Album = preload("generators/album.gd")
const AlbumTitle = Album.AlbumTitle

const BusinessCelestialCreature = preload("generators/business_celestial_creature.gd")
const CompoundCreatureName = BusinessCelestialCreature.CompoundCreatureName
const BusinessName = BusinessCelestialCreature.BusinessName
const CelestialBodyName = BusinessCelestialCreature.CelestialBodyName
const CreatureName = BusinessCelestialCreature.CreatureName

const GroupsPlaces = preload("generators/groups_places.gd")
const BandName = GroupsPlaces.BandName
const TownName = GroupsPlaces.TownName
const CriminalGangName = GroupsPlaces.CriminalGangName

const Literary = preload("generators/literary.gd")
const LiteraryTitle = Literary.LiteraryTitle
const SimpleLiteraryTitle = Literary.SimpleLiteraryTitle
const UnusualLiteraryTitle = Literary.UnusualLiteraryTitle

const MagicAndEvent = preload("generators/magic_and_event.gd")
const ArtifactName = MagicAndEvent.ArtifactName
const SpellName = MagicAndEvent.SpellName
const OperationName = MagicAndEvent.OperationName
const FestivalName = MagicAndEvent.FestivalName

const Materials = preload("generators/materials.gd")
const FictionalElementName = Materials.FictionalElementName
const FictionalMineralName = Materials.FictionalMineralName

const Movie = preload("generators/movie.gd")
const SimpleMovieTitle = Movie.SimpleMovieTitle
const HighConceptMovieTitle = Movie.HighConceptMovieTitle
const MovieTitle = Movie.MovieTitle

const Nautical = preload("generators/nautical.gd")
const NauticalShipName = Nautical.NauticalShipName

const PlacesOrganizations = preload("generators/places_organizations.gd")
const HeraldicSymbol = PlacesOrganizations.HeraldicSymbol
const CompoundLandmarkName = PlacesOrganizations.CompoundLandmarkName
const TavernName = PlacesOrganizations.TavernName
const LandmarkName = PlacesOrganizations.LandmarkName
const OrganizationName = PlacesOrganizations.OrganizationName

const RomanPlaces = preload("generators/roman_places.gd")
const RomanRegionName = RomanPlaces.RomanRegionName
const RomanTownName = RomanPlaces.RomanTownName


class GladiatorName extends Core.Component:
	var _name := Core.join([Names.RomanEraName.new(), "the", Words.GladiatorEpithet.new()], " ")

	func render(rng) -> String:
		return _name.render(rng)
