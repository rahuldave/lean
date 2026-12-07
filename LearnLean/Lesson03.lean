/-
Lesson 3: write a recursive program and prove a property of it.

List Nat is the type of lists of natural numbers.
[] is the empty list; x :: xs has first element x and remaining list xs.
Run this file with: lake env lean LearnLean/Lesson03.lean
-/

namespace LearnLean.Programming

def incrementAll : List Nat → List Nat
  | [] => []
  | x :: xs => Nat.succ x :: incrementAll xs

def length : List Nat → Nat
  | [] => 0
  | _ :: xs => Nat.succ (length xs)

#eval incrementAll [2, 4, 6]
#eval length [2, 4, 6]

-- Incrementing every element preserves the length of every input list.
-- Induction on a list checks the empty case and the case x :: xs.
theorem length_incrementAll (xs : List Nat) :
    length (incrementAll xs) = length xs := by
  induction xs with
  | nil =>
      rfl
  | cons x xs ih =>
      change Nat.succ (length (incrementAll xs)) = Nat.succ (length xs)
      rw [ih]

end LearnLean.Programming
