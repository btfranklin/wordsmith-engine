import type { RandomSource } from "../core.js";
import { RomanEraName } from "../names.js";
import { GladiatorEpithet } from "../words.js";
import { StatelessComponent, spaced } from "./support.js";

const gladiatorName = spaced(new RomanEraName(), "the", new GladiatorEpithet());

export class GladiatorName extends StatelessComponent {
  render(rng: RandomSource): string {
    return gladiatorName.render(rng);
  }
}
