import LearnLean.Lesson03

/-
Chapter 2: strengthen the specification of the existing list program.
An output of the right length can still contain the wrong values.
-/

namespace LearnLean.Verification.ListPrograms

open LearnLean.Programming

-- This is the property we proved in the original Lesson 3.
example (xs : List Nat) : length (incrementAll xs) = length xs := by
  exact length_incrementAll xs

-- A wrong implementation can preserve length too.
def replaceWithZeros : List Nat → List Nat
  | [] => []
  | _ :: xs => 0 :: replaceWithZeros xs

theorem zeros_preserve_length (xs : List Nat) :
    length (replaceWithZeros xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change Nat.succ (length (replaceWithZeros xs)) = Nat.succ (length xs)
      rw [ih]

example : replaceWithZeros [2, 4] ≠ incrementAll [2, 4] := by
  decide

-- List.map applies a function to every element, preserving order.
-- Equality with this reference specifies the complete output list.
theorem incrementAll_matches_map (xs : List Nat) :
    incrementAll xs = xs.map Nat.succ := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change Nat.succ x :: incrementAll xs = Nat.succ x :: xs.map Nat.succ
      rw [ih]

end LearnLean.Verification.ListPrograms
