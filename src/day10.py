import sys
from itertools import combinations
from typing import NamedTuple, Self

import z3

from common import input_dir


class Machine(NamedTuple):
    target: list[bool]
    buttons: list[set[int]]
    joltage: list[int]

    @classmethod
    def parse(cls, text: str) -> Self:
        target_text, *buttons_text, joltage_text = text.split()
        target = [ch == '#' for ch in target_text[1:-1]]
        buttons = [
            set(map(int, button[1:-1].split(',')))
            for button in buttons_text
        ]
        joltage = list(map(int, joltage_text[1:-1].split(',')))
        return Machine(target=target, buttons=buttons, joltage=joltage)

    def part1(self) -> int:
        for button_count in range(1, len(self.buttons) + 1):
            for buttons in combinations(self.buttons, button_count):
                state = [False for _ in self.target]
                for button in buttons:
                    for light in button:
                        state[light] = not state[light]
                if state == self.target:
                    return button_count
        return sys.maxsize

    def part2(self):
        presses = z3.IntVector('button', len(self.buttons))
        s = z3.Optimize()
        s.add([c >= 0 for c in presses])
        for i, joltage in enumerate(self.joltage):
            counters = [presses[index] for index, button in enumerate(self.buttons) if i in button]
            s.add(z3.Sum(counters) == joltage)
        s.minimize(z3.Sum(presses))
        if s.check() == z3.sat:
            model = s.model()
            return sum(model[value].as_long() for value in model)
        raise ValueError(f'Could not solve: {self}')


def parse_input(filename: str) -> list[Machine]:
    with open(filename) as f:
        return [Machine.parse(line) for line in f]


def part1(machines: list[Machine]):
    return sum(
        machine.part1()
        for machine in machines
    )


def part2(machines: list[Machine]):
    return sum(
        machine.part2()
        for machine in machines
    )


def main():
    sample = parse_input(input_dir / 'sample10.txt')
    assert part1(sample) == 7
    assert part2(sample) == 33

    machines = parse_input(input_dir / 'day10.txt')
    print('Part 1:', part1(machines))
    print('Part 2:', part2(machines))


if __name__ == '__main__':
    main()
