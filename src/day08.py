import heapq
import operator
from collections import defaultdict, deque
from collections.abc import Collection
from functools import reduce
from itertools import islice
from typing import NamedTuple

from src.common import input_dir


class Vec3(NamedTuple):
    x: int
    y: int
    z: int

    def __str__(self):
        return f'{self.x},{self.y},{self.z}'

    @staticmethod
    def from_string(string):
        x, y, z = map(int, string.split(','))
        return Vec3(x, y, z)


def distance(v1: Vec3, v2: Vec3):
    dx = v1.x - v2.x
    dy = v1.y - v2.y
    dz = v1.z - v2.z
    return dx ** 2 + dy ** 2 + dz ** 2


Pair = tuple[Vec3, Vec3]
Circuit = set[Vec3]


def parse_input(filename: str):
    with open(filename) as f:
        return [Vec3.from_string(line) for line in f]


def map_distances(points: Collection[Vec3]):
    distances: list[tuple[int, Vec3, Vec3]] = []
    heapq.heapify(distances)
    for a in points:
        for b in points:
            if a < b:
                d = distance(a, b)
                heapq.heappush(distances, (d, a, b))
    while distances:
        yield heapq.heappop(distances)


def get_circuit(start_point, connections) -> Circuit:
    circuit: Circuit = set()
    queue = deque([start_point])
    while queue:
        neighbor = queue.popleft()
        if neighbor in circuit:
            continue
        circuit.add(neighbor)
        queue.extend(connections[neighbor])
    return circuit


def part1(points: Collection[Vec3], num_connections: int):
    distances = map_distances(points)

    connections: dict[Vec3, set[Vec3]] = defaultdict(set)
    for d, a, b in islice(distances, num_connections):
        # print(f'{d:<8} Connected {ids[a]} and {ids[b]} ({a}--{b})')
        connections[a].add(b)
        connections[b].add(a)

    to_scan = set(points)
    circuits: list[Circuit] = []
    while to_scan:
        circuit = get_circuit(to_scan.pop(), connections)
        to_scan.difference_update(circuit)
        circuits.append(circuit)
    sorted_circuits = sorted(circuits, key=len, reverse=True)
    # for circuit in sorted_circuits:
    #     print(f'{len(circuit)}: {sorted(circuit)}')
    return reduce(operator.mul, map(len, sorted_circuits[:3]))


def part2(points: Collection[Vec3]) -> int:
    distances = map_distances(points)

    root = next(iter(points))  # Any node can be the root
    size = len(points)
    connections: dict[Vec3, set[Vec3]] = defaultdict(set)
    for _, a, b in distances:
        connections[a].add(b)
        connections[b].add(a)

        if len(get_circuit(root, connections)) == size:
            return a.x * b.x
    raise ValueError("Full circuit not achieved")


def main():
    sample_input = parse_input(input_dir / 'sample08.txt')
    assert part1(sample_input, 10) == 40
    assert part2(sample_input) == 25272

    points = parse_input(input_dir / 'day08.txt')
    print('Part 1:', part1(points, 1000))
    print('Part 2:', part2(points))


if __name__ == '__main__':
    main()
