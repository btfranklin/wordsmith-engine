# Wordsmith Engine for TypeScript

Composable, deterministic-friendly procedural text generation for TypeScript
and JavaScript.

The package is dependency-free, ESM-only, browser/bundler friendly, and ships
JavaScript plus TypeScript declarations. Wordsmith is fundamentally
English-oriented while preserving arbitrary Unicode text.

## Install

```shell
npm install wordsmith-engine
```

## Generate repeatable text

```typescript
import { LiteraryTitle, seededRandom } from "wordsmith-engine";

const rng = seededRandom("world:ships:5343");
const title = new LiteraryTitle();

console.log(title.render(rng));
```

The caller creates and owns the random source, passes it through every nested
Wordsmith render, and discards it when that generation operation is complete.
Keep unrelated procedural systems on independently derived named streams.

`seededRandom` accepts strings and finite safe integers. A numeric seed is
normalized to its decimal string, so `seededRandom(5343)` and
`seededRandom("5343")` produce the same TypeScript stream. Seeded output is
repeatable within an unchanged TypeScript package, asset set, component tree,
configuration, and call order; Python and TypeScript do not promise identical
output from the same seed.

A custom `RandomSource` must return a finite fraction in `[0, 1)` from each
`random()` call. Custom `component()` callbacks are replayable only when they
use that source and fixed captured configuration; clocks and external mutable
state remain the caller's responsibility. Pin the Node.js runtime as well as
the package when durable replay includes non-English host case conversion.

## Compose components

```typescript
import { Adjective, Noun, join, seededRandom, ws } from "wordsmith-engine";

const rng = seededRandom("example");
const subject = join([new Adjective(), new Noun()], " ").titleCase();
const sentence = ws`${subject}!`;

console.log(sentence.render(rng));
```

`join(parts, separator)` and `concat(...parts)` render children once from left
to right through the same random source. They omit exact empty strings while
preserving whitespace-only results. `ws` is a tagged-template spelling of
`concat`: it preserves template text exactly and adds no spacing or cleanup.

The `titleCase()` method uppercases the first alphabetic character in each word
that requires capitalization. A prefix stays in place: `123hello world` becomes
`123Hello World`, as it does in Python.
Title casing also normalizes the `Mc` prefix: `mcdowell` becomes `McDowell`,
and `mccormick` becomes `McCormick`.

`maybe` accepts a final options object with a `probability` member. Class
instances and objects with extra members are supported. Only `probability`
controls the choice. A component with a `probability` member remains a child.

`weightedOneOf` requires finite, non-negative weights with a finite positive
total. Invalid weights raise `RangeError` at construction. Zero weights are
allowed when the total is positive; their options are never selected.

`ReadableUniqueIdentifier` intentionally includes the current clock and is
therefore outside the seed-only replay guarantee.

The [generator gallery](https://github.com/btfranklin/wordsmith-engine/blob/main/packages/typescript/examples/generator-gallery.ts)
shows representative names, vessels, fictional materials, and exotic characters
generated from independently derived named streams.

`TavernName`, `LandmarkName`, and `OrganizationName` create names for inns,
natural features and ruins, and guilds, orders, and societies. Each takes no
constructor arguments and composes with the other components.

Use `RomanTownName` and `RomanRegionName`
for fictional settlements and regions of the Roman world.

Use `RomanEraName` for a single name from the Roman world. Use `GladiatorName`
to include an arena epithet, as in “Severa the Laurel Thief.” Use `GladiatorEpithet` for the epithet alone.

`BusinessName`, `CelestialBodyName`, and `CreatureName` use the same component
interface to create fictional company, celestial body, and creature names.
They also take no constructor arguments and use the caller-owned random source.

Reusable naming parts include `TavernAnimal`, `BusinessColor`, `BodyPart`,
`CreatureType`, and `CelestialObjectType`. `CompoundCreatureName`,
`CompoundLandmarkName`, and `HeraldicSymbol` compose smaller components.
`NaturalNameRoot` selects from a required `landmark` or `creature` context.
These components keep specialized vocabularies separate.

`ArtifactName`, `SpellName`, `OperationName`, and `FestivalName` add relics,
magic, missions, and celebrations. They reuse existing name and word
components. `ArtifactObject`, `SpellEffect`, `MagicalConcept`, `OperationColor`,
and `Season` are also available for custom compositions.

## Development

```shell
npm ci
npm run check
```

The shared behavioral contract and the Python peer live in the
[repository](https://github.com/btfranklin/wordsmith-engine).

## Person names

Use `new PersonName({ style: "varied" })` for a mix of given-name formats and
rare modifiers. Configure a fixed form with `givenNameFormat`, `prefix`,
`generation`, and `credentials`. Call `await person.fromHash(digest)` with a
hexadecimal SHA-256 digest for cross-language replay.
See [the person-name example](examples/generator-gallery.ts).
