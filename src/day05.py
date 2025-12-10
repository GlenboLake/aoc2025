from collections.abc import Iterable
from pathlib import Path
from typing import NamedTuple

input_dir = Path(__file__).parent.parent / 'input'


class Range(NamedTuple):
    start: int
    end: int

    @property
    def size(self):
        return self.end - self.start + 1

    def __contains__(self, item):
        return self.start <= item <= self.end


def parse_input(filename) -> tuple[list[Range], list[int]]:
    with open(filename) as f:
        text = f.read().rstrip()

    # Try to write this in a way that can directly translate to Zig
    lines = iter(text.splitlines())
    ranges: list[Range] = []
    ids: list[int] = []
    for line in lines:
        if not line:
            break
        start, end = line.split('-')
        ranges.append(Range(int(start), int(end)))
    for line in lines:
        ids.append(int(line))

    return ranges, ids


def ranges_overlap(a: Range, b: Range) -> bool:
    return max(a.start, b.start) <= min(a.end, b.end)


def merge_ranges(a: Range, b: Range) -> Range:
    """Assume the ranges can be merged, as checked with ranges_overlap"""
    return Range(min(a.start, b.start), max(a.end, b.end))


def condense_ranges(ranges: list[Range]):
    sorted_ranges = iter(sorted(ranges))
    merged_ranges = []
    current = next(sorted_ranges)
    for r in sorted_ranges:
        if ranges_overlap(current, r):
            current = merge_ranges(current, r)
        else:
            merged_ranges.append(current)
            current = r
    merged_ranges.append(current)

    return merged_ranges


def part1(ranges: list[Range], ids: list[int]):
    return sum(
        1
        for id_ in ids
        if any(id_ in r for r in condense_ranges(ranges))
    )


def part2(ranges: list[Range]):
    condensed = condense_ranges(ranges)
    return sum(r.size for r in condensed)


if __name__ == '__main__':
    sample_ranges, sample_ids = parse_input(input_dir / 'sample05.txt')
    ranges, ids = parse_input(input_dir / 'day05.txt')

    assert part1(sample_ranges, sample_ids) == 3
    print('Part 1:', part1(ranges, ids))
    assert part2(sample_ranges) == 14
    print('Part 2:', part2(ranges))