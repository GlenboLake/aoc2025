from collections.abc import Collection, Iterable
from typing import Self

from common import input_dir

Point = tuple[int, int]


class Shape:
    def __init__(self, *coords: Point):
        self.coords = list(coords)
        self.packed_size = len(self.coords)
        xs = sorted(x for x, _ in self.coords)
        ys = sorted(y for _, y in self.coords)
        self.boxed_size = (
                (xs[-1] - xs[0] + 1) *
                (ys[-1] - ys[0] + 1)
        )

    @classmethod
    def parse(cls, text) -> Self:
        coords = set()
        for y, line in enumerate(text.splitlines()):
            for x, ch in enumerate(line):
                if ch == '#':
                    coords.add((x, y))
        return cls(*coords)


class Region:
    def __init__(self, size: tuple[int, int], quantities: Collection[int]):
        self.width, self.height = size
        self.quantities = quantities

    def __repr__(self):
        return f'{self.__class__.__name__}({self.width, self.height}, {self.quantities})'

    @property
    def area(self):
        return self.width * self.height

    @classmethod
    def parse(cls, text: str) -> Self:
        size, _, amounts = text.partition(': ')
        width, _, height = size.partition('x')
        amounts = amounts.split()
        return cls(
            (int(width), int(height)),
            [int(value) for value in amounts]
        )

    def check(self, shapes: Collection[Shape]):
        assert len(shapes) == len(self.quantities)
        counts = {shape: quantity for shape, quantity in zip(shapes, self.quantities)}
        packed_area = sum(
            shape.packed_size * quantity
            for shape, quantity in counts.items()
        )
        boxed_area = sum(
            shape.boxed_size * quantity
            for shape, quantity in counts.items()
        )
        if boxed_area < self.area:
            # print(f'{self.width}x{self.height} region can EASILY fit the presents')
            return True
        if packed_area < self.area:
            # Consider that presents may or may not fit depending on the need to overlap.
            # Assume that it will be. If that doesn't produce the real answer, an
            # actual packing algorithm will be necessary
            print(f'{self.width}x{self.height} region can POSSIBLY fit the presents')
            return True
        # print(f'{self.width}x{self.height} region CANNOT fit the presents')
        return False


def parse_input(filename) -> tuple[list[Shape], list[Region]]:
    shape_texts: Iterable[str]
    region_text: str

    with open(filename) as f:
        *shape_texts, region_text = f.read().strip().split('\n\n')
    shapes = [Shape.parse(chunk.split('\n', maxsplit=1)[-1]) for chunk in shape_texts]
    regions = [Region.parse(region) for region in region_text.splitlines()]
    return shapes, regions


def solve(shapes: Collection[Shape], regions: list[Region]):
    return sum(
        1 for region in regions
        if region.check(shapes)
    )


def main():
    sample_shapes, sample_regions = parse_input(input_dir / 'sample12.txt')
    print('Sample:', solve(sample_shapes, sample_regions))
    shapes, regions = parse_input(input_dir / 'day12.txt')
    print(solve(shapes, regions))


if __name__ == '__main__':
    main()
