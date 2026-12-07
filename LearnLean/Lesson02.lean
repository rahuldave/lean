/-
Lesson 2: build addition and prove its laws.

We use Lean's natural numbers, but define our own addition.
Nat.succ n means the next natural number after n.
Run this file with: lake env lean LearnLean/Lesson02.lean
-/

namespace LearnLean.Arithmetic

-- Recursion defines a function by reducing an input to a smaller case.
-- Adding zero returns a. Adding succ b takes one step after adding b.
def add (a : Nat) : Nat → Nat
  | 0 => a
  | Nat.succ b => Nat.succ (add a b)

#eval add 2 3

-- This law follows directly from the first line of the definition.
theorem add_zero (a : Nat) : add a 0 = a := by
  rfl

-- This law follows directly from the second line.
theorem add_succ (a b : Nat) : add a (Nat.succ b) = Nat.succ (add a b) := by
  rfl

-- To prove a claim for every n, induction checks zero and a next step.
-- In the next step, ih is the proof already assumed for the smaller n.
theorem zero_add (n : Nat) : add 0 n = n := by
  induction n with
  | zero =>
      rfl
  | succ n ih =>
      -- change unfolds add to display the expression we want to rewrite.
      change Nat.succ (add 0 n) = Nat.succ n
      -- rw replaces add 0 n with n, using the equality ih.
      rw [ih]

-- Associativity says that grouping the additions does not change the sum.
theorem add_assoc (a b c : Nat) : add (add a b) c = add a (add b c) := by
  induction c with
  | zero =>
      rfl
  | succ c ih =>
      change Nat.succ (add (add a b) c) = Nat.succ (add a (add b c))
      rw [ih]

end LearnLean.Arithmetic
