import Std

/- Small proofs by several methods. None of these proofs uses induction. -/

namespace LearnLean.Math.ProofMethods

-- Computation: both sides reduce to the same value.
theorem three_plus_four : (3 : Nat) + 4 = 7 := by
  rfl

-- A direct proof can reuse an assumption.
theorem keep_fact (P : Prop) (h : P) : P := by
  exact h

-- To prove an implication, assume its input and prove its output.
theorem first_fact (P Q : Prop) : P → Q → P := by
  intro hp _hq
  exact hp

-- To prove an AND, supply evidence for both parts.
theorem swap_and (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  constructor
  · exact h.right
  · exact h.left

-- To use an OR, handle either piece of evidence.
theorem swap_or (P Q : Prop) (h : P ∨ Q) : Q ∨ P := by
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

-- Rewrite an expression using a known equality.
theorem replace_equal (a b : Nat) (h : a = b) : a + 2 = b + 2 := by
  rw [h]

-- A calculation chain states intermediate equalities explicitly.
theorem equality_chain (a b c : Nat) (hab : a = b) (hbc : b = c) :
    a + 1 = c + 1 := by
  calc
    a + 1 = b + 1 := by rw [hab]
    _ = c + 1 := by rw [hbc]

-- A contradiction: h contains both a proof of P and a proof that P is false.
theorem not_both (P : Prop) : ¬ (P ∧ ¬ P) := by
  intro h
  exact h.right h.left

-- Cancel equal addends by applying an existing theorem.
theorem cancel_one (a b : Nat) (h : a + 1 = b + 1) : a = b := by
  exact Nat.add_right_cancel h

-- A finite, decidable proposition can be checked by computation.
theorem seven_ne_eight : (7 : Nat) ≠ 8 := by
  decide

-- Arithmetic automation builds a checked proof of these linear constraints.
theorem small_bound (n : Nat) (h : n + 2 ≤ 10) : n ≤ 8 := by
  omega

#eval 3 + 4
#check replace_equal
#check small_bound

end LearnLean.Math.ProofMethods
