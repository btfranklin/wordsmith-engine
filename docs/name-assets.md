# Name Assets

`assets/Given Names.json` contains the canonical grouped given-name lists used by
`GivenName` and `AncientGivenName`.

The generated data comes from Wikidata Query Service results, using English
labels for items classified as male, female, or unisex given names. Wikidata
structured data is published under CC0-1.0. The grouped asset records the
refresh date and source URL in its `_meta` section.

Grouping rules:

- `english_speaking`: English-language given names.
- `latin_american`: Spanish-language and Portuguese-language given names.
- `eastern`: Japanese, Chinese, Korean, Vietnamese, Thai, Hindi, Sanskrit,
  Arabic, and Persian given names.
- `ancient`: Ancient Greek, Latin, Egyptian, Biblical Hebrew, Sumerian, and
  Akkadian given names.

Unisex given names are intentionally included in both the male and female lists.
Curated additions supplied by B.T. Franklin are included in the English-speaking
group.

The updater stops if any culture or gender query returns no names. Curated
additions do not hide an empty query result. The updater writes a complete
temporary file before it replaces the canonical asset, so a failed refresh
preserves the previous file.

From the repository root, refresh and synchronize the asset with:

```bash
python tools/update_name_assets.py
python tools/sync_assets.py
```

## Roman-era arena names

`assets/Roman Era Names.json` contains single names for fictional characters.
The list draws on names from Italy and territories that came under Roman rule,
including Britain, Gaul, Iberia, North Africa, Egypt, the Balkans, and the
eastern Mediterranean. It includes personal names and bynames from different periods. Each entry has equal weight.

Examples of the source material include Severa and Lepidina in
[a letter from Vindolanda](https://romaninscriptionsofbritain.org/inscriptions/TabVindol291),
Regina on [a tombstone from South Shields](https://romaninscriptionsofbritain.org/inscriptions/1065),
and Eutyches on [a portrait from Roman Egypt](https://www.metmuseum.org/art/collection/search/547951).

`assets/Gladiator Epithet Parts.json` contains the English parts used in gladiator epithets. For example, a wager verb combines with a stake, such as
“risked” and “the price of a mule.” An arena reputation combines a standing
with an audience. Three patterns call a Roman place generator to supply
a town or region. See [the generator rules](../spec/BEHAVIOR.md#gladiator-names).

## Roman place names

`assets/Roman Place Parts.json` contains curated sound fragments, settlement
terms, and grammatical endings. A vowel at the end of an onset meets a
consonant at the start of a core. Each core ends in a consonant before a
Latin ending. Provincial compounds have their own lists. Feminine territorial
names take qualifiers such as *Maritima*. The town patterns supply separate
endings for peoples, patrons, colonies, and springs.

Historical models include *Noviomagus* and *Isca Dumnoniorum* in the
[index of Latin site names](https://romaninscriptionsofbritain.org/sites/latin-name).
*Pannonia Superior* and *Hispania Tarraconensis* illustrate provincial names
in the [Pleiades gazetteer](https://pleiades.stoa.org/indexes/published?b_start%3Aint=5260).
The parts generate fictional names and can also produce real names by chance.

## Person name styles

`assets/Person Name Styles.json` contains the ordered tables for varied
given-name formats and modifier categories. It also contains the literal
values for professional titles, generation suffixes, and credentials. Run the
asset synchronization command after edits. List and table order affect replay.

## Place and organization parts

`assets/Place and Organization Parts.json` contains project-authored word lists
for `TavernName`, `LandmarkName`, and `OrganizationName`. These lists are covered
by the repository license. They contain tavern animals and objects, landmark
features and compound parts, and organization symbols, trades, and concepts.
They are fictional naming vocabulary, not a register of real places or groups.

Edit this canonical file, then run `python tools/sync_assets.py`. Package copies
must preserve its bytes and list order. `tools/validate_assets.py` checks the
required keys and rejects empty lists, empty entries, and duplicate entries.

## Business, celestial, and creature parts

The following canonical assets contain project-authored naming vocabulary,
covered by the repository license:

- `assets/Business Name Parts.json`: colors, animals, trades, and shop types.
- `assets/Celestial Name Parts.json`: celestial objects and concepts.
- `assets/Creature Name Parts.json`: appearance roots, body parts, habitats,
  descriptors, animals, behavior adjectives, and creature types.

These lists support fictional names. They are not registers of companies,
astronomical objects, or species. Edit canonical assets and synchronize them
with `python tools/sync_assets.py`. Validation checks the required keys and
nonempty, unique entries. Preserve list order for seeded selection.

## Magic and event vocabulary

The following project-authored assets are covered by the repository license.
Each reusable word concept owns a flat ordered list:

| Component | Canonical asset |
| --- | --- |
| `ArtifactObject` | `assets/Artifact Objects.json` |
| `SpellEffect` | `assets/Spell Effects.json` |
| `MagicalConcept` | `assets/Magical Concepts.json` |
| `OperationColor` | `assets/Operation Colors.json` |
| `Season` | `assets/Seasons.json` |

Private recipe lists stay grouped by generator:

- `assets/Spell Name Parts.json`: modifiers, commands, and targets.
- `assets/Operation Name Parts.json`: operation adjectives.
- `assets/Festival Name Parts.json`: festival types, themes, and suffixes.

Artifact names have no private word lists. They compose public components.
Artifact and spell names share `MagicalConcept`. Operation colors retain a
distinct short-name palette. Existing animal, symbol, material, weapon, place,
and time components keep their own assets and behavior.

Edit only canonical assets, then run `python tools/sync_assets.py`. Validation
checks the recipe keys and nonempty, unique list entries. Preserve every
list's order because seeded selection depends on it.
