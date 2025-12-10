import operator
import sys
from functools import reduce
from itertools import pairwise
from pathlib import Path
from pprint import pprint

input_dir = Path(__file__).parent.parent / 'input'


def parse_input(filename) -> list[str]:
    with open(filename) as f:
        lines = f.read().splitlines()

    splits = [
        i + 1 for i, column in enumerate(zip(*lines))
        if set(column) == {' '}
    ]

    problems = [
        '\n'.join(line[a:b - 1] for line in lines)
        for a, b in pairwise([0, *splits, sys.maxsize])
    ]

    return problems


def squid_math_1(problem: str):
    ops = {
        '+': operator.add,
        '*': operator.mul,
    }
    *addends, op = problem.splitlines()
    op = ops[op.strip()]
    return reduce(op, map(int, addends))


def part1(problems: list[str]):
    return sum(map(squid_math_1, problems))


def squid_math_2(problem: str):
    ops = {
        '+': operator.add,
        '*': operator.mul,
    }
    *addends, op = problem.splitlines()
    op = ops[op.strip()]
    addends = [
        int(''.join(digits))
        for digits in zip(*addends)
    ]
    return reduce(op, addends)


def part2(problems: list[str]):
    return sum(map(squid_math_2, problems))


def main():
    sample_problems = parse_input(input_dir / 'sample06.txt')
    assert part1(sample_problems) == 4277556
    assert part2(sample_problems) == 3263827

    problems = parse_input(input_dir / 'day06.txt')
    print('Part 1:', part1(problems))
    print('Part 2:', part2(problems))


if __name__ == '__main__':
    main()
