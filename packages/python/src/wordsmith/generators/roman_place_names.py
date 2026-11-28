"""Generate Roman-style town and region names."""

from __future__ import annotations

from dataclasses import dataclass
import random
from typing import ClassVar

from wordsmith.core import Component, one_of, weighted_one_of
from wordsmith.util import load_json

_PARTS: dict[str, list[str]] = load_json("Roman Place Parts.json")


def _part(key: str) -> Component:
    return one_of(*_PARTS[key])


_STEM = _part("onset") + _part("core")
_TOWN_BASE = _STEM + _part("townEnding")
_PEOPLE = _STEM + _part("peopleEnding")
_REGION_BASE = _STEM + _part("regionEnding")


@dataclass(frozen=True)
class RomanTownName(Component):
    """Generate a Roman-style town name."""

    _name: ClassVar[Component] = weighted_one_of(
        (5, _TOWN_BASE),
        (3, _part("compoundRoot") + _part("compoundEnding")),
        (3, _part("seat") | _PEOPLE),
        (2, "Forum" | (_STEM + "ii")),
        (2, "Colonia" | _part("colonyTitle") | (_STEM + "ensis")),
        (1, "Aquae" | (_STEM + "ianae")),
        (4, _TOWN_BASE | _PEOPLE),
    )

    def make_text(self, rng: random.Random) -> str:
        return self._name.make_text(rng)


@dataclass(frozen=True)
class RomanRegionName(Component):
    """Generate a Roman-style region name."""

    _name: ClassVar[Component] = weighted_one_of(
        (5, _REGION_BASE),
        (4, _REGION_BASE | _part("qualifier")),
        (2, _REGION_BASE | (_STEM + "ensis")),
        (1, "Regio" | (_STEM + "ana")),
    )

    def make_text(self, rng: random.Random) -> str:
        return self._name.make_text(rng)
