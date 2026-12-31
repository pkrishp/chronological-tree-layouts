import Std

/-!
  Verification for the chronological tree layouts study.
  Lean 4.12.0, standard library only. Run "lean ChronologicalLayouts.lean".
  The abstract trace theorems assume the stated allocation properties.
  The numerical results are for explicit worked examples only.
-/
namespace ChronologicalLayouts

structure Row where
  incoming : Nat
  outgoing : Nat
  children : Nat
  width : Nat

def bound (r : Row) := max r.incoming r.outgoing

-- The root reservation is included in the first incoming count.
def fits (r : Row) : Prop := r.incoming ≤ r.width ∧ r.outgoing ≤ r.width
def recurrence (r : Row) : Prop :=
  r.incoming + r.children = r.outgoing + 1

def total (f : Row → Nat) : List Row → Nat
  | [] => 0
  | r :: rs => f r + total f rs

theorem cumulativeBound (rs : List Row) (h : ∀ r ∈ rs, fits r) :
    total bound rs ≤ total Row.width rs := by
  induction rs with
  | nil => exact Nat.le_refl 0
  | cons r rs ih =>
    have f := h r (by simp)
    unfold fits at f
    have br : bound r ≤ r.width := by unfold bound; omega
    exact Nat.add_le_add br (ih (fun a ha => h a (by simp [ha])))

def leaf (r : Row) := if r.children = 0 then 1 else 0

theorem rowCorrection (r : Row) (h : recurrence r) :
    bound r = r.outgoing + leaf r := by
  unfold recurrence at h
  unfold bound leaf
  split <;> omega

theorem leafCorrection (rs : List Row) (h : ∀ r ∈ rs, recurrence r) :
    total bound rs = total Row.outgoing rs + total leaf rs := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    have a := rowCorrection r (h r (by simp))
    have b := ih (fun t ht => h t (by simp [ht]))
    simp only [total]
    omega

-- k is the largest width reached before the remaining rows.
-- The new-peak premise encodes the consequence of exhausting vacancies.
def noGapsAtNewPeak (k : Nat) : List Row → Prop
  | [] => True
  | r :: rs => fits r ∧ (k < r.width → r.width ≤ bound r) ∧
      noGapsAtNewPeak (max k r.width) rs

def peak (f : Row → Nat) (k : Nat) : List Row → Nat
  | [] => k
  | r :: rs => peak f (max k (f r)) rs

theorem peakFromCounts (rs : List Row) (k : Nat) (h : noGapsAtNewPeak k rs) :
    peak Row.width k rs = peak bound k rs := by
  induction rs generalizing k with
  | nil => rfl
  | cons r rs ih =>
    simp only [noGapsAtNewPeak] at h
    have hfit := h.1
    unfold fits at hfit
    have a : bound r ≤ r.width := by unfold bound; omega
    have b := h.2.1
    have e : max k (bound r) = max k r.width := by omega
    simp only [peak, e]
    exact ih _ h.2.2

theorem peakInvariant (xs ys : List Row)
    (hx : noGapsAtNewPeak 0 xs) (hy : noGapsAtNewPeak 0 ys)
    (same : xs.map bound = ys.map bound) :
    peak Row.width 0 xs = peak Row.width 0 ys := by
  have aux (rs : List Row) (k : Nat) :
      peak bound k rs = (rs.map bound).foldl max k := by
    induction rs generalizing k with
    | nil => rfl
    | cons r _ ih => exact ih _
  rw [peakFromCounts xs 0 hx, peakFromCounts ys 0 hy, aux, aux, same]

-- Columns 2, 3 and 4 assigned bijectively to three free children.
structure Places where
  x : Nat
  y : Nat
  z : Nat
deriving DecidableEq, Repr

def choices : List Places :=
  [⟨2,3,4⟩,⟨2,4,3⟩,⟨3,2,4⟩,⟨3,4,2⟩,⟨4,2,3⟩,⟨4,3,2⟩]

theorem completeChoices (x y z : Nat)
    (hx : 2 ≤ x ∧ x ≤ 4) (hy : 2 ≤ y ∧ y ≤ 4) (hz : 2 ≤ z ∧ z ≤ 4)
    (hxy : x ≠ y) (hxz : x ≠ z) (hyz : y ≠ z) :
    Places.mk x y z ∈ choices := by
  simp [choices]
  omega

def dist (x y : Nat) := (x - y) + (y - x)

-- Section 1.6. B,C,D,E use four distinct columns in 2..5. F stays in 1.
-- The width on each row is the greatest column still occupied on this row.
def starW (b c d e : Nat) :=
  5 + max b (max c (max d e)) + max c (max d e) + max d e + e + 1

theorem sixRows (b c d e : Nat)
    (hb : 2 ≤ b ∧ b ≤ 5) (hc : 2 ≤ c ∧ c ≤ 5)
    (hd : 2 ≤ d ∧ d ≤ 5) (he : 2 ≤ e ∧ e ≤ 5)
    (hbc : b ≠ c) (hbd : b ≠ d) (hbe : b ≠ e)
    (hcd : c ≠ d) (hce : c ≠ e) (hde : d ≠ e) :
    20 ≤ starW b c d e ∧ starW 5 4 3 2 = 20 ∧ starW 2 3 4 5 = 26 := by
  refine ⟨?_, by decide, by decide⟩
  unfold starW
  omega

-- Section 3. x,y,z are the columns of B,D,E. F reuses B's column.
-- G inherits E's column. The first four rows have width four.
def originalW (p : Places) := 16 + 2 * max p.x p.z + p.z + 1
def firstD (p : Places) := dist p.x p.z + dist p.y p.x
def secondD (p : Places) := 2 * dist p.x p.z + dist p.y p.z

theorem eightRows :
    (∀ p ∈ choices, 25 ≤ originalW p ∧ 2 ≤ firstD p ∧
      3 ≤ secondD p ∧ (originalW p = 25 → 4 ≤ secondD p) ∧
      (secondD p = 3 → 26 ≤ originalW p)) ∧
    (∃ p ∈ choices, originalW p = 25 ∧ firstD p = 2 ∧ secondD p = 4) ∧
    (∃ p ∈ choices, originalW p = 26 ∧ secondD p = 3) := by decide

-- Trial 173. Columns of E,F,G. Sender paths B-E-G, D-H and C-F.
def trial173 (p : Places) : Nat × Nat :=
  (15 + max p.y p.z + p.z,
   dist 2 p.x + dist p.x p.z + dist 2 1 + dist 2 p.y)

theorem trial173Scores : choices.map trial173 =
    [(23,4),(22,4),(23,3),(21,5),(21,4),(20,6)] := by decide

-- Trial 18. Columns of C,D,F. E is in 5 and G inherits C's column.
-- Sender paths C-E-H and B-D-F-G.
def trial18 (p : Places) : Nat × Nat :=
  (25 + max p.x p.z + p.x,
   dist p.x 5 + dist 5 1 + dist 1 p.y + dist p.y p.z + dist p.z p.x)

theorem trial18Scores : choices.map trial18 =
    [(31,12),(30,12),(32,10),(31,12),(33,8),(33,10)] := by decide

theorem budgetOptimum :
    (∀ p ∈ choices, (trial18 p).1 ≤ 32 → 10 ≤ (trial18 p).2) ∧
    (∃ p ∈ choices, trial18 p = (32,10)) := by decide

-- For a nonnegative rational weight num/den, clear the positive denominator.
theorem missedByWeights (num den : Nat) (positive : 0 < den) :
    30 * den + 12 * num < 32 * den + 10 * num ∨
    33 * den + 8 * num < 32 * den + 10 * num := by omega

#print axioms cumulativeBound
#print axioms leafCorrection
#print axioms peakInvariant
#print axioms completeChoices
#print axioms sixRows
#print axioms eightRows
#print axioms trial173Scores
#print axioms trial18Scores
#print axioms budgetOptimum
#print axioms missedByWeights
end ChronologicalLayouts
