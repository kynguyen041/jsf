from bisect import bisect_right
import random

from jsf import jsf


def final_populations(birth_rate, death_rate, initial, end_time, runs, seed):
    def rates(population, time):
        count = population[0]
        return [birth_rate * count, death_rate * count]

    stoichiometry = {
        "nu": [[1], [-1]],
        "nuReactant": [[1], [1]],
        "nuProduct": [[2], [0]],
        "DoDisc": [1],
    }
    config = {
        "dt": 1 / 64,
        "EnforceDo": [0],
        "SwitchingThreshold": [30],
    }

    saved_state = random.getstate()
    random.seed(seed)
    try:
        endpoints = []
        for _ in range(runs):
            populations, times, *_ = jsf(
                [initial], rates, stoichiometry, end_time,
                config=config, method="operator-splitting",
            )
            # JSF can finish a step just past the requested stopping time.
            index = bisect_right(times, end_time) - 1
            endpoints.append(populations[0][index])
        return endpoints
    finally:
        random.setstate(saved_state)
