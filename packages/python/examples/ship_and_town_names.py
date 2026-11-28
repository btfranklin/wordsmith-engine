"""Generate nautical ship names and town names."""

from __future__ import annotations

import random

from wordsmith import NauticalShipName, RomanRegionName, RomanTownName, TownName


def main() -> None:
    rng = random.Random(11)

    print("Ship names:")
    for _ in range(10):
        print(NauticalShipName()(rng))

    print("\nTown names:")
    for _ in range(10):
        print(TownName()(rng))

    print("\nRoman town names:")
    for _ in range(10):
        print(RomanTownName()(rng))

    print("\nRoman region names:")
    for _ in range(10):
        print(RomanRegionName()(rng))


if __name__ == "__main__":
    main()
