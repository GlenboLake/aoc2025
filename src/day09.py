from itertools import combinations
from typing import cast

from common import input_dir

Point = tuple[int, int]


def parse_input(filename) -> list[Point]:
    with open(filename) as f:
        return [
            cast("Point", tuple(map(int, line.split(','))))
            for line in f
        ]


def part1(points: list[Point]):
    return max(
        (abs(x1 - x2) + 1) * (abs(y1 - y2) + 1)
        for (x1, y1), (x2, y2) in combinations(points, 2)
    )


def intersects(line: tuple[Point, Point], rect: tuple[Point, Point]):
    line_start, line_end = sorted(line)
    left, right = sorted({rect[0][0], rect[1][0]})
    top, bottom = sorted({rect[0][1], rect[1][1]})
    is_horizontal = line_start[1] == line_end[1]

    if is_horizontal:
        parallel_range = top, bottom  # Coordinate range of rect edges parallel to line
        line_const = line_start[1]
        normal_range = left, right  # Coordinate range of rect edges normal to line
        line_range = line_start[0], line_end[0]
    else:
        parallel_range = left, right
        line_const = line_start[0]
        normal_range = top, bottom
        line_range = line_start[1], line_end[1]
    if line_const not in range(parallel_range[0] + 1, parallel_range[1]):
        # Horizontal line above or below the rect is not a problem
        return False
    if max(line_range) <= min(normal_range):
        # Horizontal line fully to the left of the rect is not a problem
        return False
    if min(line_range) >= max(normal_range):
        # Horizontal line fully to the right of the rect is not a problem
        return False
    return True


def part2(points: list[Point]):
    def line_segments():
        for i, (bx, by) in enumerate(points):
            ax, ay = points[i - 1]
            distance = abs(bx - ax) + abs(by - ay)
            yield distance, (ax, ay), (bx, by)

    lines = [(a, b) for _, a, b in sorted(line_segments(), reverse=True)]

    def all_rects():
        for (x1, y1), (x2, y2) in combinations(points, 2):
            area = (abs(x1 - x2) + 1) * (abs(y1 - y2) + 1)
            yield area, (x1, y1), (x2, y2)

    rects = sorted(all_rects(), reverse=True)

    return next(
        area for area, *rect in rects
        if not any(intersects(line, rect) for line in lines)
    )


def main():
    sample = parse_input(input_dir / 'sample09.txt')
    assert part1(sample) == 50
    assert part2(sample) == 24

    points = parse_input(input_dir / 'day09.txt')
    print('Part 1:', part1(points))
    print('Part 2:', part2(points))


if __name__ == '__main__':
    main()
