/-
Lesson 1: calculate, define a function, and prove an equality.

Lean imports its core library automatically. We need no import here.
Nat is the type of natural numbers: 0, 1, 2, 3, and so on.
Run this file with: lake env lean LearnLean/Lesson01.lean
-/

namespace LearnLean.Basics

-- #eval computes a value. Try changing the numbers.
#eval 2 + 3
#eval 3 * 4

-- #check shows the type of an expression.
#check (7 : Nat)
#check Nat.add

-- def gives a name to a value or function.
-- n is the input; the Nat after the parentheses is the output type.
def double (n : Nat) : Nat := n + n

#eval double 7
#check double

-- An example asks Lean to check a proof of the stated claim.
-- rfl proves equality when both sides reduce to the same expression.
example : 2 + 3 = 5 := by
  rfl

example : double 4 = 8 := by
  rfl

-- A theorem gives a name to a checked proof.
theorem double_zero : double 0 = 0 := by
  rfl

-- Here n can be any natural number. Unfolding double gives n + n.
theorem double_definition (n : Nat) : double n = n + n := by
  rfl

-- Computing double 7 checks one input. A theorem about n covers every n.
-- Continue with Lesson02.lean, then try the exercises in Exercises.lean.

end LearnLean.Basics
