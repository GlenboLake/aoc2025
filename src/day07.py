import os.path
from collections import defaultdict
from collections.abc import Collection
from pathlib import Path
from pprint import pprint
from typing import NamedTuple

input_dir = Path(os.path.normpath(os.path.join(
    __file__,
    '../../input/'
)))


def parse_input(filename):
    with open(filename) as f:
        text = f.read()

    start: int = 0
    splitters: dict[int, set[int]] = defaultdict(set)

    for row, line in enumerate(text.splitlines()):
        for col, ch in enumerate(line):
            if ch == 'S':
                start = col
            elif ch == '^':
                splitters[row].add(col)

    return start, splitters


def part1(start: int, splitters: dict[int, Collection[int]]):
    splits = 0
    beams = {start}
    for row in sorted(splitters):
        new_beams = set()
        for beam in beams:
            if beam in splitters[row]:
                splits += 1
                new_beams.update({beam - 1, beam + 1})
            else:
                new_beams.add(beam)
        beams = new_beams

    return splits


def part2(start: int, splitters: dict[int, Collection[int]]):
    beams = {start: 1}
    for row in sorted(splitters):
        new_beams = defaultdict(int)
        for beam, count in beams.items():
            if beam in splitters[row]:
                new_beams[beam - 1] += count
                new_beams[beam + 1] += count
            else:
                new_beams[beam] += count
        beams = new_beams
    return sum(beams.values())


def main():
    sample_start, sample_splitters = parse_input(input_dir / 'sample07.txt')

    assert part1(sample_start, sample_splitters) == 21
    assert part2(sample_start, sample_splitters) == 40

    start, splitters = parse_input(input_dir / 'day07.txt')
    print('Part 1:', part1(start, splitters))
    print('Part 2:', part2(start, splitters))


if __name__ == '__main__':
    main()
