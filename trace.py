"""Print the moves that enter state 26 on the blank-tape run."""

import argparse
from pathlib import Path


def load_table(path):
    entry, *lines = path.read_text(encoding="ascii").splitlines()
    state = int(entry.split("=")[1])
    table = []
    for index, line in enumerate(lines):
        label, on_zero, on_one = line.split()
        if int(label) != index:
            raise ValueError(f"Expected row {index}, got {label}")
        table.append(tuple((int(a[0]), a[1], int(a[2:])) for a in (on_zero, on_one)))
    return state, table


def beep_moves(steps):
    state, table = load_table(Path(__file__).with_name("machine.tm"))
    head = 0
    ones = set()
    for move in range(1, steps + 1):
        write, direction, state = table[state][head in ones]
        if write:
            ones.add(head)
        else:
            ones.discard(head)
        head += 1 if direction == "R" else -1
        if state == 26:
            yield move


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("moves", type=int, help="number of moves to simulate")
    args = parser.parse_args()
    if args.moves < 0:
        parser.error("moves must be nonnegative")
    for move in beep_moves(args.moves):
        print(move)
