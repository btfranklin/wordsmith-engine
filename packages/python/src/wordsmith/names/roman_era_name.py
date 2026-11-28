"""Generate Roman-era names."""

from __future__ import annotations

from dataclasses import dataclass
import random
from typing import ClassVar

from wordsmith.core import Component
from wordsmith.util import load_json


@dataclass(frozen=True)
class RomanEraName(Component):
    """Select a Roman-era name from the asset list."""

    _options: ClassVar[list[str]] = load_json("Roman Era Names.json")

    def make_text(self, rng: random.Random) -> str:
        return rng.choice(self._options)
