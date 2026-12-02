# Why PA cannot decide whether state 26 keeps recurring

Start in state 0 with the head at cell 0 on a two-sided, all-zero tape. Number the moves from 1. Write `E(t)` for “move `t + 1` enters state 26.” Infinite beeping says that **for every cutoff `N`, there is a time `t ≥ N` with `E(t)`**. A machine can run forever and still eventually fall silent, so the event being counted matters.

## The same beep on each move

The proof first parses [machine.tm](machine.tm) and checks that it is exactly the table built by copying state 2 and redirecting the marked instruction. To compare configurations, map state 26 back to state 2 and leave the head and tape alone. Checking the 54 state/bit pairs gives two facts about a single step. The projected step agrees with Stair26’s step. A step enters state 26 exactly when the projected machine was in state 11 reading 0.

Both runs have the same blank starting configuration. Induction on the move count now gives the same projected configuration at every time, and the step check identifies every beep. Mira Cult proved that a marked step occurs beyond every cutoff. Each such step supplies a visit to state 26 beyond the same cutoff. [Upstream table and theorems][table]

## Why matching events is enough for the arithmetic proof

Two sentences can have the same truth value and differ in what PA can prove about them. Here the upstream proof gives something stronger. It exhibits intervals of silence long enough to exceed each of the fast-growing bounds used in its PA unprovability theorem. Since the two machines beep on precisely the same moves, the new machine inherits those very intervals, with their original endpoints.

The certificate applies the upstream unprovability theorem to **this table and beep state 26**. It supplies the inherited quiet intervals and the checked interpretation of the new table’s arithmetical event formula. This rules out a PA proof of infinite beeping. In the other direction, infinite beeping is true in the standard natural numbers. Soundness of PA therefore rules out a PA proof of its negation. Lean checks both conclusions in `State27.independent`. [Certificate](State27.lean) · [Mira Cult’s written Stair26 proof][written]

| Lean theorem in `State27` | What it checks |
| --- | --- |
| `literal_binding`, `size` | The checked machine parses from the shipped file and has 27 working states. |
| `run_projects` | At every time, relabeling 26 as 2 recovers the Stair26 configuration. |
| `event_iff` | A state beep and a transition beep occur on exactly the same move. |
| `infinite` | The blank-tape run visits state 26 beyond every cutoff. |
| `independent` | PA derives neither infinite beeping for this table nor its negation. |

[table]: https://github.com/Mira-Cult/math/blob/e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e/turing-machines/pa-independent-beepers/lean/BeeperPA/Stair26/PublicTable.lean
[written]: https://github.com/Mira-Cult/math/blob/e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e/turing-machines/pa-independent-beepers/machines/M26/PROOF.md
