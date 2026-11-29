# Wordsmith Engine Behavioral Contract

## Purpose

This directory defines behavior shared by every first-class Wordsmith Engine
implementation. Language packages own their runtime code and public ergonomics;
the files under `spec/` are test-time contract artifacts and must not become
runtime dependencies.

The contract guarantees semantic parity, not identical syntax. Python may use
operator overloads where they are idiomatic, while TypeScript may use named
combinators for the same underlying operation.

This contract covers the `Component` rendering model, ordered text composition,
random-source ownership, shared assets, English text helpers, and the semantic
parity expected of the public generator surface. Exact public spellings are
recorded in `API.md`.

## Component Model

A component is a lazily rendered text value.

- Constructing or composing components does not render children or consume
  randomness.
- Rendering receives one caller-owned random source. A composite passes that
  same source to its children.
- Components render to strings.
- A string accepted where a component is expected represents a literal
  component with exactly that value.
- Implementations reject unsupported component-like values rather than
  coercing them through generic string conversion.
- Implementations preserve component order and snapshot the ordered collection
  supplied at construction. Later mutation of the caller's collection does not
  alter the composition.

Default random sources, exception classes, identifier casing, and other
language-specific ergonomics are outside this contract. The project does not
promise that the same seed produces identical output across languages.

Weighted choices require finite, non-negative weights and a finite positive
total. Construction rejects invalid weights or totals before rendering a child
or consuming randomness. Implementations snapshot the weight collection as
well as the options. Zero weights are allowed, but their options are excluded
from selection. Positive weights determine the relative selection
probabilities. Very small positive totals are rescaled to preserve those ratios
without an additional random draw. Selection preserves the order of the
remaining options.

## Random Source Ownership

Every component renders with a caller-owned random source. The same source is
passed explicitly through every nested Wordsmith call; components never create
or restart a source while rendering.

Python callers use `random.Random(seed)`. The TypeScript package provides
`seededRandom(seed)` because JavaScript has no standard seeded random source.
The concrete TypeScript implementation remains private behind the public random
source interface.

GDScript callers use `Wordsmith.seeded_random(seed)` with a Godot integer seed
or supply a source with a `random()` method returning a fraction in `[0, 1)`.
For replay with the Godot source, keep the engine version fixed.

TypeScript seeds are strings or finite safe integers. An integer is normalized
to its decimal string, so `5343` and `"5343"` create the same stream. String
seeds are otherwise preserved exactly, without trimming, case folding, or
Unicode normalization. Fractional, non-finite, and unsafe numeric seeds are
rejected.

A TypeScript `RandomSource.random()` implementation returns a finite number in
the half-open interval `[0, 1)`. Choice and probability operations validate that
domain before using a draw. Probability checks consume one draw even at the
exact probabilities zero and one, because draw order is replay-observable.

The caller owns each source's scope and lifetime. A source intended for one
Wordsmith stream must remain isolated from unrelated random consumers, and the
caller discards it after the related Wordsmith calls finish. Wordsmith does not
retain a source after a synchronous render call returns.

There is one rendering protocol at every level: components receive a random
source. The API does not add a separate seed-taking `generate` method or a
scoped callback mechanism. Higher-level systems create independent named
streams by deriving stable seeds at their own call boundaries, then constructing
one Wordsmith source for each stream.

Within one language implementation, the same seeded source, package content,
component tree, configuration, assets, and call order produce exactly the same
output at any nesting depth. Durable replay across upgrades requires callers to
pin the package release; the project does not keep parallel versioned random
algorithms.

The built-in guarantee assumes that custom render callbacks are pure with
respect to the supplied random source and fixed captured configuration. A
callback that reads a clock, mutable external state, or another random source
defines its own nondeterminism. Host runtimes also own non-English Unicode case
mappings, so durable replay that transforms non-English text requires pinning
the Python or Node.js runtime in addition to the package.

## Shared Assets

Canonical word, name, and character data belongs in a neutral top-level asset
directory rather than inside either language implementation. Neither language
package is authoritative for shared data.

Each published package includes its own package-local copy so it remains
self-contained at runtime. Build and validation tooling must copy from the
neutral source and verify content and ordering. Ordering is observable behavior
for seeded selection and must not change accidentally during copying.

The canonical files live under the repository's top-level `assets/` directory.
Synchronization copies their bytes without parsing, sorting, or reformatting.

## Language Boundary

Wordsmith is fundamentally an English-oriented procedural text engine. Its
grammar, article selection, title casing, word data, and general-purpose
generators target English.

Implementations must preserve arbitrary Unicode text without splitting or
corrupting characters. That safety requirement does not create a promise of
multilingual grammar or locale-aware language processing. Non-English scripts
and symbols are decorative or belong to explicitly narrow features such as
exotic-character selection; those features return their selected strings
unchanged.

## Ordered Text Composition

The canonical composition operation is an ordered sequence of components with
a literal string separator.

Rendering a sequence performs these steps:

1. Render every child exactly once, from left to right, using the same random
   source received by the sequence.
2. Remove child results equal to the empty string `""`.
3. Preserve every other result exactly, including whitespace-only strings.
4. Insert the separator between the remaining results.

Consequences:

- A sequence with no remaining results renders `""`.
- A sequence with one remaining result renders that result without a separator.
- The separator is never rendered as a component and consumes no randomness.
- Empty children at the beginning, middle, or end never create leading,
  doubled, or trailing separators.
- Nested sequences retain their own separators and follow the same rendering
  rules.
- Child failures propagate immediately. The sequence does not retry a failed
  child or render later children after failure.
- Implementations may optimize composition only when the observable rendering,
  validation, child order, and random-source consumption remain unchanged.

The separator is required by the language-neutral operation. Language APIs may
provide named convenience operations with a fixed separator.

## Language API Mapping

The public spelling of ordered composition is language-specific:

| Semantic operation | Python | TypeScript peer |
| --- | --- | --- |
| Sequence with a separator | `text(*parts, sep=separator)` | `join(parts, separator)` |
| Sequence without a separator | `left + right` or `text(*parts)` | `concat(...parts)` |
| Sequence separated by spaces | `left \| right` | `join(parts, " ")` |

`concat` is exactly ordered composition with `separator = ""`; it does not
define a second rendering algorithm.

The TypeScript `join` separator is required. It does not inherit
`Array.prototype.join()`'s default comma or its generic value coercion.

TypeScript components are immutable fluent objects. They render through
`.render(rng)` and expose camelCase transformations corresponding to Python's
component methods, including `.titleCase()`, `.firstUpper()`,
`.prefixedByArticle()`, and `.possessiveForm()`. The package provides
`component(renderFunction)` for custom behavior so callers do not need to
subclass an internal base class or manually reproduce the fluent surface.

TypeScript `maybe` accepts a final options object with a `probability` member.
The object can be a class instance and can contain other members. An empty plain
object selects the default probability. A `Component` remains a child even if
it has a member named `probability`.

The TypeScript `ws` tagged template alternates its cooked literal segments and
component-like interpolations through `concat`. It preserves authored spaces,
punctuation, newlines, and indentation exactly. It never trims, dedents,
normalizes, or inserts whitespace.

Concrete class names are not part of the shared contract. In particular, a
TypeScript implementation may keep its sequence class private or choose a name
that does not conflict with the browser's global `Text` class.

## English Text Transformations

The fluent transformation methods are semantic peers across languages:

- `capitalized` uses the host language's word-title behavior matching the
  conformance fixture.
- `firstUpper` uppercases the first Unicode alphabetic code point and leaves
  the rest untouched; an uppercase mapping may expand to multiple code points.
- `titleCase` implements Wordsmith's fixed English small-word and punctuation
  rules and collapses empty fields created by repeated ASCII spaces. When a
  word requires capitalization, it lowercases the word core and uppercases its
  first alphabetic code point. A digit, hyphen, symbol, or tab before that letter
  remains in place. If the first alphabetic characters are `mc` followed
  immediately by another letter, the result uses `Mc` and uppercases that next
  letter. Thus `mcdowell`, `MCDOWELL`, and `McDowell` become `McDowell`.
  Possessive endings and nonletter prefixes are preserved. The rule does not
  apply to `mc` alone, `mc2`, `mc-dowell`, or `macdonald`. It is a text rule,
  not a surname lookup. `firstUpper` and `capitalized` retain their own rules.
- `prefixedByArticle` and `prefixedByDeterminer` use the documented English
  vowel-sound exceptions.
- `possessiveForm` appends only an apostrophe to text ending in lowercase `s`;
  all other text receives apostrophe-plus-`s`.

`string-transforms.json` provides exact cases for these rules and for vowel
sound detection.

These are English-oriented transformations. Exact cross-language casing is
required for the shared conformance cases and English text, while other Unicode
characters use each host language's current case mappings and may differ. Both
implementations must still return well-formed Unicode without splitting input
code points accidentally.

## Public Generator Parity

Every public Python word, name, composite generator, enum, and special has an
idiomatic TypeScript peer listed in `API.md`. Parity means equivalent inputs,
validation, source data, weights, branch construction order, retry limits, and
output domain. It does not require equal cross-language draws or output for the
same seed.

`ReadableUniqueIdentifier` is intentionally outside seed-only replay because
its suffix incorporates current UTC time. Both implementations preserve its
readable prefix and uppercase base-36 time-suffix shape.

### Gladiator names

`RomanEraName` selects one entry uniformly from `Roman Era Names.json`.
`GladiatorEpithet` chooses from seventeen patterns in the order below.
The prize and taker pattern has weight 1. The emblem and town pattern and
the figure and region pattern each have weight 3. All other patterns have
weight 2. The total weight is 35. Render the parts from left to right.
Draw each English part uniformly from `Gladiator Epithet Parts.json`.

| First part | Link | Second part |
| --- | --- | --- |
| Temperament | Space | Animal |
| Prize | Space | Taker |
| Standing | of the | Audience |
| Order | to | Deed |
| “one who” followed by a wager verb | Space | Stake |
| Emblem | of the | Place |
| Material | No space | Body part |
| Possessive patron | Space | Reputation |
| Distinction | since | Occasion |
| Figure | in the | Garment |
| Number of times | Space | Honor or misfortune |
| First trait ending in a comma | Space | Second trait |
| Survivor or witness | of | Ordeal |
| “hand that” followed by a gesture | Space | Relic |
| Emblem | of | `RomanTownName` |
| Figure | from | `RomanRegionName` |
| Contest reputation followed by “of the” and a contest | at | `RomanTownName` |

The component applies English title case to the assembled phrase.
The first fourteen patterns use three draws. The last three pass the caller’s
random source to the indicated place generator after drawing the English parts.
The epithet has no leading article. `GladiatorName`
renders a `RomanEraName`, then a `GladiatorEpithet` with the same random source.
It joins the name, the literal word `the`, and the epithet with single spaces. A standalone `RomanEraName` preserves the
spelling and case of the selected entry.

### Roman towns and regions

Both generators use `Roman Place Parts.json`. A stem joins one onset and
one core without a space. Each use of a stem draws both parts anew. Each
generator selects a pattern first and renders its parts from left to right.
Each list choice is uniform. Preserve asset case. In the table, a plus sign
joins adjacent parts without a space. Spaces between words remain spaces.

| Town weight | Pattern | Region weight | Pattern |
| --- | --- | --- | --- |
| 5 | stem + townEnding | 5 | stem + regionEnding |
| 3 | compoundRoot + compoundEnding | 4 | stem + regionEnding qualifier |
| 3 | seat stem + peopleEnding | 2 | stem + regionEnding stem + ensis |
| 2 | Forum stem + ii | 1 | Regio stem + ana |
| 2 | Colonia colonyTitle stem + ensis | | |
| 1 | Aquae stem + ianae | | |
| 4 | stem + townEnding stem + peopleEnding | | |

The names are fictional. Repeated renders can return the same name.

### Places and organizations

`TavernName`, `LandmarkName`, and `OrganizationName` each select from four
patterns with weights 4, 3, 2, and 1, in the order shown below:

| Generator | First pattern | Second pattern | Third pattern | Fourth pattern |
| --- | --- | --- | --- | --- |
| `TavernName` | The + adjective + animal or object | The + animal + and + object | Possessive given name + ending | Town name + inn type |
| `LandmarkName` | Adjective + feature | Root concatenated with suffix | Possessive surname + feature | The + adjective + plural feature |
| `OrganizationName` | The Order of the + adjective + symbol | Town name + possessive plural trade + Guild | The + adjective + group type | The Society of + concept |

Each result uses title casing. The tavern animal-or-object choice is uniform.
Given names use the English-speaking culture with the default gender choice.
Inn types are `Inn`, `Tavern`, and `Lodge`, in that order. All other new word
lists come from `Place and Organization Parts.json`; selection within each
list is uniform. Nested names receive the same caller-owned random source.

### Businesses, celestial bodies, and creatures

`BusinessName`, `CelestialBodyName`, and `CreatureName` each select from four
patterns with weights 4, 3, 2, and 1, in the order shown below:

| Generator | First pattern | Second pattern | Third pattern | Fourth pattern |
| --- | --- | --- | --- | --- |
| `BusinessName` | Surname + & Sons | Color + animal + trade | Town name + industrial trade | Possessive surname + shop type |
| `CelestialBodyName` | Synthetic name | Synthetic name + Roman numeral | Possessive surname + celestial object | The + celestial object + of + concept |
| `CreatureName` | Appearance root concatenated with body part + creature type | Descriptor + habitat + animal | Behavior adjective + creature type | Appearance root concatenated with body part |

These generators take no constructor arguments. Each passes the caller-owned
random source through all nested renders. Word-list choices are uniform.
Business and creature names use title casing. Celestial names use title casing
before a numeral is appended, so Roman numerals remain uppercase. Synthetic
celestial names use `FantasyName` with three syllables, hyphens disabled, and
apostrophes disabled. Designations are `I`, `II`, `III`, `IV`, `V`, `VI`, `VII`,
`VIII`, and `IX`, in that order. These names are fictional; the generator does
not model astronomical classifications or biological taxonomy.

### Reusable naming vocabulary and compounds

Naming components preserve their curated vocabularies. Animal lists for
taverns, businesses, and wildlife stay separate. `BusinessColor` does not use
or replace `NauticalShipNameColor`. `LandmarkAdjective` does not use or replace
`LocationAdjective`. Similar words do not establish equivalent naming rules.

Each word component selects one list entry with one draw. `NaturalNameRoot`
requires the context `landmark` or `creature` and selects from the corresponding
existing root list. Invalid contexts fail at construction. Components are
immutable, and construction does not consume randomness.

`CompoundCreatureName` concatenates a creature root and a `BodyPart`, then
applies title casing. `CompoundLandmarkName` concatenates a landmark root and
a curated landmark suffix, then applies title casing. Both use two draws.
`HeraldicSymbol` first selects `TavernAnimal` or `TavernObject` with equal
probability, then renders that component. It uses two draws and preserves the
selected word's case. The two palettes are not flattened into one list.

The six parent generators keep their existing pattern weights, list order,
and draw order when they use these components. Their other specialized
vocabularies remain private recipe details.

### Artifacts, spells, operations, and festivals

`ArtifactName`, `SpellName`, `OperationName`, and `FestivalName` each select
from four patterns with weights 4, 3, 2, and 1, in the order shown below.
They take no constructor arguments and apply title casing to the result.

| Generator | First pattern | Second pattern | Third pattern | Fourth pattern |
| --- | --- | --- | --- | --- |
| `ArtifactName` | The + artifact object + of + magical concept | Possessive surname + artifact object | Fictional mineral name + primitive weapon | The + artifact object + of + landmark name |
| `SpellName` | Spell effect + of + magical concept | Possessive surname + modifier + spell effect | Command + the + target | Spell effect + of + time of day |
| `OperationName` | Operation + adjective + heraldic symbol | Project + operation color + wild animal | Operation + compound landmark name | Landmark name + Expedition |
| `FestivalName` | The + festival type + of + theme | Town name + season + festival type | Time of day + festival type | Organization symbol concatenated with festival suffix |

`ArtifactObject`, `SpellEffect`, `MagicalConcept`, `OperationColor`, and
`Season` each select uniformly from their own canonical flat list:
`Artifact Objects.json`, `Spell Effects.json`, `Magical Concepts.json`,
`Operation Colors.json`, and `Seasons.json`, respectively. Private recipe
lists live in `Spell Name Parts.json`, `Operation Name Parts.json`, and
`Festival Name Parts.json`. Asset separation does not change list order or
random-source consumption. `OperationColor` preserves its own codename palette; it does
not change business or nautical colors. `Season` selects spring, summer,
autumn, or winter, in that order.

Artifact and spell names share `MagicalConcept`. Artifact names also compose
`FictionalMineralName`, `PrimitiveWeapon`, `Surname`, and `LandmarkName`.
Operations use `HeraldicSymbol`, `WildAnimal`, `CompoundLandmarkName`, and
`LandmarkName`. Festivals use `TownName`, `TimeOfDay`, and
`OrganizationSymbol`. All nested calls receive the same caller-owned random
source. Only the selected branch renders its children.

## Person Names

Plain style selects the gender and culture if the caller omits them, then
selects one given name and one surname. The surname uses its independent list.
All given-name positions use the same resolved gender and culture. Each
position selects a given name independently. A full position preserves the
asset spelling. An initial position uses the first Unicode letter in uppercase
and adds a period by default. The initial separator applies only between
adjacent initials. Other given-name positions and the surname use spaces.

The varied style uses the two independent tables in
`Person Name Styles.json`. The default weights are 82.49% for one full given
name, 0.5% for two initials alone, and 0.01% for three initials alone. The other
given-name formats share 17%. The separate modifier table adds a modifier to
3% of names. Each modifier category chooses uniformly from its ordered list. The default mix adds at most
one modifier. Explicit fields can be combined with each other or with weighted
choices. Suppressing a field does not redistribute its category weight.

For ordinary rendering, draw the format if needed, then gender and culture if
omitted, then given-name positions in order, then surname. Draw the modifier
option last, followed by any required category choice. Skip the modifier
draw if the caller supplies all three modifier fields. Use the caller's random
source for every draw. Construction snapshots the supplied collections.
Weights follow the weighted-choice validation and selection rules above.

Hash rendering accepts exactly 64 hexadecimal characters in either letter
case. For each required draw, hash the decoded digest bytes, one zero byte,
and the UTF-8 label. Use SHA-256 and divide the first four bytes, interpreted
as an unsigned big-endian integer, by 2³². Labels are `format`, `gender`,
`culture`, `given.0` and subsequent positions, `surname`, `modifier`,
`title`, `generation`, and `credential`. Resolve gender in male, female
order and culture in English-speaking, Latin American, Eastern order. Select
uniform list entries by multiplying the fraction by the list length and
rounding down. For weighted choices, select the first cumulative boundary
strictly above the fraction times the total.

For the same package release, digest, and configuration, all three languages
produce the same result. Call order and concurrency have no effect.
Changing the format or modifiers preserves the first given name and surname
for a fixed gender and culture selection. Use the exact release for durable
replay because the order and contents of the asset lists can change.

## Conformance Fixtures

Machine-readable cases live under `spec/conformance/`. Every implementation
must consume every fixture file in its tests.

`component-sequences.json` uses these test-only part forms:

- A JSON string represents a literal component.
- `{"kind": "empty"}` represents a component that renders `""`.
- `{"kind": "sequence", ...}` represents a nested ordered sequence.
- `{"kind": "probe", ...}` represents a component that records its render,
  consumes exactly one random draw, and returns its declared text.

Probe nodes are conformance-test instrumentation, not public runtime
components. They verify laziness, single evaluation, left-to-right evaluation,
and random-source forwarding.

`generator-traces.json` uses a shared scripted stream of fractions to verify
public generator outputs, draw counts, branch boundaries, and retry behavior.
Fractions immediately below, at, and above a boundary protect its probability.
It does not use either language's seeded PRNG and therefore does not create a
cross-language seed guarantee.

A trace can supply `configuration` for `GivenName`, `AncientGivenName`,
`PersonName`, `AlienName`, or `FantasyName`. Configuration uses the shared keys
`gender`, `culture`, `syllableCount`, `allowHyphen`, and `allowApostrophe` where
the selected generator supports them. Enum values use the published string
values. Python consumers map these keys to their snake_case arguments.
Synthetic names require `syllableCount`; omitted boolean options keep their
public defaults. Consumers reject unknown keys and invalid values.

Parity traces and output-quality tests have separate roles. A trace can confirm
that all implementations return the same text without confirming its English
grammar. Focused quality tests check required prepositions and noun forms.

`person-names.json` records shared person-name options, scripted draws, and
exact results for SHA-256 digests.

`public-api.json` is the machine-readable inventory of runtime exports,
TypeScript declaration-only exports, and semantic language mappings. `API.md`
is its human-readable companion.

## Change Control

A shared behavior change is incomplete until all of the following agree:

- this behavioral contract
- affected conformance fixtures
- every first-class implementation
- implementation-specific tests
- public documentation

Change fixture formats directly and update every fixture consumer in the same
change. Add a version only when a concrete external compatibility boundary
requires one.
