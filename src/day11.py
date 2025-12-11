import re
from collections import defaultdict
from functools import lru_cache

import graphviz

from common import input_dir

Graph = dict[str, set[str]]


def parse_input(filename: str) -> Graph:
    with open(filename) as f:
        graph = {
            (items := re.split(r':? ', line.rstrip()))[0]: set(items[1:])
            for line in f
        }
    for value in list(graph.values()):
        for node in value:
            if node not in graph:
                graph[node] = set()
    return graph


def reverse(graph: Graph) -> Graph:
    new_graph: Graph = defaultdict(set)
    for parent, children in graph.items():
        for child in children:
            new_graph[child].add(parent)
    return new_graph


def show(graph: Graph):
    digraph = graphviz.Digraph()
    colors = {
        'you': 'green',
        'out': 'red',
        'svr': 'green',
        'dac': 'blue',
        'fft': 'blue',
    }
    nodes = set()
    for head, tails in graph.items():
        nodes.update({head, *tails})
        for tail in tails:
            digraph.edge(head, tail)
    for node, color in colors.items():
        if node in nodes:
            digraph.node(node, style='filled', fillcolor=color, shape='rect')
    digraph.view()


def all_downstream(graph: Graph, start_node: str) -> set[str]:
    result = set()
    to_scan = {start_node}
    while to_scan:
        node = to_scan.pop()
        result.update(graph[node])
        to_scan.update(graph[node])
    return result


def all_upstream(graph: Graph, start_node: str) -> set[str]:
    return all_downstream(reverse(graph), start_node)


def nodes_between(graph: Graph, start_node: str, end_node: str) -> set[str]:
    down = all_downstream(graph, start_node)
    up = all_upstream(graph, end_node)
    if between := up & down:
        return {start_node, end_node, *between}
    return set()


def count_paths(graph: Graph, start: str, end: str):
    useful_points = nodes_between(graph, start, end)

    @lru_cache
    def do_count(start_node: str, end_node: str):
        nonlocal graph
        if start_node not in useful_points:
            return 0
        if start_node == end_node:
            return 1
        return sum(do_count(node, end_node) for node in graph[start_node])

    return do_count(start, end)


def part1(graph: Graph, start_node='you') -> int:
    return count_paths(graph, start_node, 'out')


def part2(graph: Graph) -> int:
    dac_first = nodes_between(graph, 'dac', 'fft')
    fft_first = nodes_between(graph, 'fft', 'dac')
    total = 0
    if dac_first:
        total += (
            count_paths(graph, 'svr', 'dac') *
            count_paths(graph, 'dac', 'fft') *
            count_paths(graph, 'fft', 'out')
        )
    if fft_first:
        total += (
            count_paths(graph, 'svr', 'fft') *
            count_paths(graph, 'fft', 'dac') *
            count_paths(graph, 'dac', 'out')
        )
    return total


if __name__ == '__main__':
    assert part1(parse_input(input_dir / 'sample11_1.txt')) == 5
    assert part2(parse_input(input_dir / 'sample11_2.txt')) == 2

    show(parse_input(input_dir / 'day11.txt'))
    devices = parse_input(input_dir / 'day11.txt')
    print('Part 1:', part1(devices))
    print('Part 2:', part2(devices))