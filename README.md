# Stair26 with a designated beep state

This 27-state binary Turing machine starts on a blank tape and visits state 26 infinitely often. Peano arithmetic (PA) can neither prove that it does so nor prove that it eventually stops visiting. Each visit occurs on exactly the move where Mira Cult’s **Stair26** fires its marked transition. [Stair26 and its proof][stair26] · [27-row machine table](machine.tm) · [Lean certificate](State27.lean)

## Why 27 when Stair26 already has 26 states?

It depends on what the observer can see. To hear a beep from Stair26, watch **state 11 and the bit under the head**. To hear the same beep here, watch **only which state the machine enters**.

| Machine | Working states | When the observer counts a beep |
| --- | ---: | --- |
| Mira Cult’s Stair26 | 26 | State 11 reads 0 |
| This conversion of Stair26 | **27** | The machine enters state 26 |
| Mira Cult’s M28 | 28 | The machine enters state 27 |

The bbchallenge wiki lists Stair26 and M28 under these two conventions. The comparison under the designated-state rule is **28 to 27**. The 27-state upper bound already follows from the published Stair26 table by copying a single row. Whether fewer states suffice remains open here. Mira Cult also published a machine called M27, which marks a transition and has a different table. [Wiki table, revision 12094][wiki] · [Mira Cult’s machine family][family]

## Where the extra state goes

On move 7, Stair26 reaches state 2 from state 5. That move is silent. On move 12, it reaches the *same state* from state 11 while reading 0. That move beeps. Watching every visit to state 2 would already give the wrong answer on move 7.

Give the marked arrival its own destination. Copy both instructions of state 2 into a new state numbered 26, then replace `1L2` with `1L26` in the read-0 column of row 11. Each writes 1 and moves left. Only the destination changes.

![A marked arrival goes to state 26 and a silent arrival goes to state 2. Both execute the same next instruction.](docs/state-split.svg)

Both copies take the same next step on either bit. Relabel 26 as 2 in a trace and you recover Stair26, including the head position and every tape cell. Only the marked instruction enters 26. Thus the observer can recover the beep from the state alone, with **no extra move**.

## Run the first 64 moves

From the repository root, run the simulator with Python 3. It prints one-based move numbers for entries to the beep state. The first move starts at time zero.

```console
$ python3 trace.py 64
12
16
56
60
```

## Check the infinite run and PA independence

The proof check needs Git with sparse checkout, Lean 4.33.1, and Lake. An [elan installation](https://lean-lang.org/install/) can select the version from `lean-toolchain`. The script needs network access to fetch the pinned upstream sources. It builds the imported proofs from source and asks Lean to check this repository’s `machine.tm` and certificate together.

```sh
./verify.sh
```

Lean prints the axioms used by each result. For `State27.independent` the list is `propext`, `Classical.choice`, and `Quot.sound`. The [proof guide](PROOF.md) explains how the argument gets from matching beeps to a statement about what PA can prove.

Mira Cult supplied Stair26, the underlying ordinal argument and its Lean formalization. This repository supplies the designated-state table, the proof relating the two runs, and the certificate for the new table’s own PA sentence. OpenAI Codex assisted with the conversion, certificate and repository. [Upstream attribution][credit]

[stair26]: https://github.com/Mira-Cult/math/tree/e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e/turing-machines/pa-independent-beepers/machines/M26
[family]: https://github.com/Mira-Cult/math/tree/e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e/turing-machines/pa-independent-beepers
[credit]: https://github.com/Mira-Cult/math/blob/e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e/turing-machines/pa-independent-beepers/ATTRIBUTION.md
[wiki]: https://wiki.bbchallenge.org/w/index.php?title=Logical_independence&oldid=12094#Beeping_TMs
