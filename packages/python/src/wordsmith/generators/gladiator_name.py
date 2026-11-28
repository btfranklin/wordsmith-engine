"""Generate gladiator names."""

from __future__ import annotations

from dataclasses import dataclass
import random
from typing import ClassVar

from wordsmith.core import Component, text
from wordsmith.names.roman_era_name import RomanEraName
from wordsmith.words import GladiatorEpithet


@dataclass(frozen=True)
class GladiatorName(Component):
    """Combine a Roman-era name with a gladiator epithet."""

    _name: ClassVar[Component] = text(
        RomanEraName(),
        "the",
        GladiatorEpithet(),
        sep=" ",
    )

    def make_text(self, rng: random.Random) -> str:
        return self._name.make_text(rng)
