# The Wordsmith Engine

![Wordsmith Engine banner](https://raw.githubusercontent.com/btfranklin/wordsmith-engine/main/.github/social%20preview/wordsmith_engine_social_preview.jpg "The Wordsmith Engine")

Wordsmith Engine is a dependency-free, English-oriented procedural text
toolkit with Python, TypeScript, and GDScript implementations. It builds names,
titles, places, groups, vessels, fictional materials, and custom generators
from small lazy components.

## Install

```bash
pip install wordsmith-engine
npm install wordsmith-engine
```

Python 3.12–3.14:

```python
import random

from wordsmith import Adjective, Noun

rng = random.Random(5343)
ship_name = ("The" | Adjective() | Noun()).title_case()
print(ship_name(rng))
```

TypeScript 7 / ES2022:

```typescript
import { Adjective, Noun, join, seededRandom, ws } from "wordsmith-engine";

const rng = seededRandom(5343);
const shipName = join(["The", new Adjective(), new Noun()], " ").titleCase();
console.log(shipName.render(rng));

const callSign = ws`WS-${new Noun()}`;
console.log(callSign.render(rng));
```

For Godot 4.7 or later, install the add-on from the release ZIP. See the
[Godot package guide](packages/gdscript/README.md).

## Composition

Python uses its natural operator vocabulary:

- `left | right` joins with a space.
- `left + right` concatenates without a separator.
- `text(*parts, sep=separator)` joins with a chosen separator.

TypeScript uses component-aware functions:

- `join(parts, separator)` joins rendered parts.
- `concat(...parts)` concatenates rendered parts.
- `ws` is an exact tagged-template form of `concat`; it adds no whitespace.

Both languages provide uniform and weighted choices, optional parts, English
article/determiner helpers, title casing, first-letter uppercasing, and
possessive forms. Only an exact empty result is omitted during composition;
whitespace-only text is preserved.

Title casing uppercases the first alphabetic character in a word that requires
capitalization. Both packages turn `123hello world` into `123Hello World` and
preserve the digit prefix.
Title casing also normalizes the `Mc` prefix: `mcdowell` becomes `McDowell`,
and `mccormick` becomes `McCormick`.

The naming generators also expose reusable parts such as `TavernAnimal`,
`BusinessColor`, `BodyPart`, and `CelestialObjectType`, plus
`CompoundCreatureName`, `CompoundLandmarkName`, and `HeraldicSymbol`.
Specialized palettes stay separate. See [the naming component recipes](docs/naming-components.md).

## Deterministic streams

Every nested render receives the same caller-owned random source. Python uses
`random.Random(seed)`; TypeScript supplies `seededRandom(seed)` for string and
safe-integer seeds. Isolate that source from unrelated random consumers and
discard it after the related Wordsmith calls finish.

Custom TypeScript random sources return finite fractions in `[0, 1)`. Custom
components remain replayable only when their render functions depend on that
source and fixed captured configuration rather than clocks, external state, or
other random consumers.

Higher-level generators should derive stable named seeds for independent
Wordsmith streams. Seed identity belongs to the caller. The same seed is not
expected to produce the same text across languages.

Replay also depends on package content, assets, component structure, and call
order. Pin the package release when stored seeds must reproduce durable output.
When non-English text passes through host-provided case conversion, pin the
Python or Node.js runtime as well because Unicode mappings can change between
runtime releases.
`ReadableUniqueIdentifier` additionally includes the current time and is
therefore outside seed-only replay.

## Person names

`PersonName()` generates one given name and a surname. Set `style="varied"`
in Python or `style: "varied"` in TypeScript to get more formats. About
18% use a different given-name format. The mix uses two initials in place of
all given names 0.5% of the time and three initials 0.01% of the time.
About 3% get a title, generation suffix, or credential. You can set each field
explicitly.

For repeatable results across packages, call `person.from_hash(digest)` or
`await person.fromHash(digest)` with a hexadecimal SHA-256 digest. When
composing a title, apply title case to the surrounding words before you join
the person name. This preserves forms such as `R.R.`, `IV`, and `PhD.`.
See [the person-name options](spec/API.md#person-name-options).

## Included generators

- Names: `GivenName`, `Surname`, `PersonName`, `AlienName`,
  `AncientGivenName`, `RomanEraName`, `FantasyName`
- Arena names: `GladiatorName` pairs a Roman-era name with a procedural English epithet,
  such as “Masclus the Last to Bow.” Some epithets name a town or region. Use `GladiatorEpithet` for the epithet alone.
- Titles: `LiteraryTitle`, `MovieTitle`, `AlbumTitle`, and their public variants
- Roman geography: `RomanTownName` and `RomanRegionName` generate fictional settlement
  and territory names from Roman naming patterns.
- Places and groups: `TownName`, `TavernName`, `LandmarkName`,
  `OrganizationName`, `BusinessName`, `CriminalGangName`, `BandName`
- Worlds and wildlife: `CelestialBodyName`, `CreatureName`
- Relics and magic: `ArtifactName`, `SpellName`
- Missions and events: `OperationName`, `FestivalName`
- Vessels: `NauticalShipName`
- Materials: `FictionalElementName`, `FictionalMineralName`,
  `ChemicalCompoundName`
- Specials: `ReadableUniqueIdentifier`, `ExoticCharacter`

See [the API mapping](spec/API.md) for the complete language-to-language
surface.

## Repository layout and development

```text
packages/
  python/        Python package, tests, and examples
  typescript/    TypeScript package, tests, and examples
  gdscript/      Godot add-on, tests, and examples
assets/          Canonical shared data
spec/            Shared behavior and conformance fixtures
docs/            Architecture, quality, and asset provenance
tools/           Repository-wide maintenance and validation
```

Install each package's development tools, then run the complete
repository gate from the root:

```bash
python tools/check.py
```

The root command does not install or update dependencies. It runs each
package's own complete check in sequence and stops at the first failure.
Package-specific checks remain available:

```bash
cd packages/python
pdm install --group dev
pdm run check

cd ../typescript
npm ci
npm run check
```

The packages release in version lockstep. Canonical behavior lives in
[spec/BEHAVIOR.md](spec/BEHAVIOR.md), with operational guidance under
[docs/](docs/README.md).
