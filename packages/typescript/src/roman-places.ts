import romanPlaceParts from "./assets/Roman Place Parts.json" with { type: "json" };
import { Component, oneOf, type RandomSource, weightedOneOf, ws } from "./core.js";

function part(category: keyof typeof romanPlaceParts) {
  return oneOf(...romanPlaceParts[category]);
}

const stem = ws`${part("onset")}${part("core")}`;
const townBase = ws`${stem}${part("townEnding")}`;
const people = ws`${stem}${part("peopleEnding")}`;
const regionBase = ws`${stem}${part("regionEnding")}`;

const romanTownName = weightedOneOf(
  [5, townBase],
  [3, ws`${part("compoundRoot")}${part("compoundEnding")}`],
  [3, ws`${part("seat")} ${people}`],
  [2, ws`Forum ${stem}ii`],
  [2, ws`Colonia ${part("colonyTitle")} ${stem}ensis`],
  [1, ws`Aquae ${stem}ianae`],
  [4, ws`${townBase} ${people}`],
);

const romanRegionName = weightedOneOf(
  [5, regionBase],
  [4, ws`${regionBase} ${part("qualifier")}`],
  [2, ws`${regionBase} ${stem}ensis`],
  [1, ws`Regio ${stem}ana`],
);

export class RomanTownName extends Component {
  constructor() {
    super();
    Object.freeze(this);
  }

  override render(rng: RandomSource): string {
    return romanTownName.render(rng);
  }
}

export class RomanRegionName extends Component {
  constructor() {
    super();
    Object.freeze(this);
  }

  override render(rng: RandomSource): string {
    return romanRegionName.render(rng);
  }
}
