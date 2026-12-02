import BeeperPA.Stair26.PublicTable

namespace State27
open BeeperPA
open BeeperPA.Stair26

/-- Copy state 2 and redirect the marked arm of state 11 to its copy. -/
def machine : Spec.Machine :=
  { entry := 0, table := PublicTable.machine.table.set 11
      (⟨true, .L, some 26⟩, ⟨false, .R, some 12⟩) ++
      [(⟨false, .R, some 22⟩, ⟨false, .L, some 8⟩)] }

theorem size : machine.table.length = 27 := by decide

/-- Parse the same numeric table that a reader can run or inspect. -/
def machineText : String := include_str "machine.tm"

set_option maxRecDepth 4096 in
theorem literal_binding : Spec.parseMachine machineText = some machine := by decide

private def erase (q : Nat) := if q = 26 then 2 else q
private def project (c : Spec.Config) : Spec.Config :=
  { c with state := c.state.map erase }
private def eraseArm (a : Spec.Trans) : Spec.Trans := { a with next := a.next.map erase }
private def arm (m : Spec.Machine) (q : Nat) (b : Bool) : Option Spec.Trans :=
  (Spec.lookupRow m.table q).map fun row => if b then row.2 else row.1

private theorem arms : ∀ (i : Fin 27) (b : Bool),
    (arm machine i.val b).map eraseArm = arm PublicTable.machine (erase i.val) b ∧
    ((arm machine i.val b).bind Spec.Trans.next = some 26 ↔ erase i.val = 11 ∧ b = false) := by
  decide

private def advance (c : Spec.Config) : Option Spec.Trans → Spec.Config
  | none => { c with state := none }
  | some a => ⟨a.next, a.dir.stepHead c.head, fun p => if p = c.head then a.write else c.tape p⟩

private theorem step_eq (m : Spec.Machine) (c : Spec.Config) (q : Nat) (h : c.state = some q) :
    Spec.step m c = advance c (arm m q (c.tape c.head)) := by
  simp only [Spec.step, h, arm]
  cases Spec.lookupRow m.table q <;> rfl

private theorem step_projects (c : Spec.Config) :
    project (Spec.step machine c) = Spec.step PublicTable.machine (project c) ∧
    ((Spec.step machine c).state = some 26 ↔ (project c).state = some 11 ∧ c.tape c.head = false) := by
  cases hs : c.state with
  | none => simp [Spec.step, project, hs]
  | some q =>
    have hp : (project c).state = some (erase q) := by simp [project, hs]
    rw [step_eq machine c q hs, step_eq PublicTable.machine (project c) (erase q) hp, hp]
    change project (advance c (arm machine q (c.tape c.head))) =
        advance (project c) (arm PublicTable.machine (erase q) (c.tape c.head)) ∧ _
    by_cases h : q < 27
    · obtain ⟨eq, mark⟩ := arms ⟨q,h⟩ (c.tape c.head)
      rw [←eq]
      cases ha : arm machine q (c.tape c.head) with
      | none => simpa [ha, advance, project] using mark
      | some a => exact ⟨rfl, by simpa [ha, advance, project, eraseArm] using mark⟩
    · have he : erase q = q := by simp [erase, show q ≠ 26 by omega]
      have hn := (PATrace.lookupRow_none_iff machine.table q).2 (by rw [size]; omega)
      have ho := (PATrace.lookupRow_none_iff PublicTable.machine.table q).2 (by rw [PublicTable.spec_binding.2.2]; omega)
      simp [arm, hn, ho, he, advance, project, show q ≠ 11 by omega]

theorem run_projects (t : Nat) : project (Spec.run machine t) = Spec.run PublicTable.machine t := by
  induction t with
  | zero => rfl
  | succ t ih => exact (step_projects _).1.trans (congrArg (Spec.step PublicTable.machine) ih)

/-- Entering state 26 on move t+1 is exactly the source event on that move. -/
theorem event_iff (t : Nat) : Spec.BeepAt machine 26 t ↔ MarkedBeepAt PublicTable.machine 11 false t := by
  unfold MarkedBeepAt
  rw [←run_projects t]
  exact (step_projects _).2

theorem infinite : Spec.BeepsInfinitelyOften machine 26 := by
  intro N
  obtain ⟨t, ht, h⟩ := PublicTable.never_stops_beeping N
  exact ⟨t, Nat.le_of_lt ht, (event_iff t).mpr h⟩

/-- The sentence here uses the new machine's designated-state trace formula. -/
theorem independent : ¬ Spec.PA.Derives (Spec.beepsInfinitelyOftenForm machine 26) ∧
    ¬ Spec.PA.Derives (.neg (Spec.beepsInfinitelyOftenForm machine 26)) := by
  refine ⟨pa_unprovable_infinitely_often machine 26
    (fun t env ht h => (beepAtForm_exact machine 26 t env ht).mp h) (fun α => ?_),
    pa_not_derives_neg_infinitely_often machine 26 infinite⟩
  let s := PublicTable.simulation
  obtain ⟨b, _, hF, hquiet⟩ := s.exists_super_F_quiet_battle α
  refine ⟨s.tDisp (s.restartIdx b + 1), ?_, fun t hNt htF hbeep => ?_⟩
  · exact Nat.le_trans (by omega : 1 ≤ s.restartIdx b + 1) (s.idx_le_tDisp _)
  · exact hquiet t hNt (Nat.lt_of_le_of_lt htF hF) ((event_iff t).mp hbeep)

#print axioms literal_binding
#print axioms size
#print axioms event_iff
#print axioms infinite
#print axioms independent
end State27
