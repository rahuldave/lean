import LearnLean.Lesson01
import LearnLean.Lesson02
import LearnLean.Lesson03

namespace LearnLean.Practice

/-
Your workspace. Add your definitions and proofs below these instructions.
Run: lake env lean LearnLean/Exercises.lean

1. After Lesson 1, define triple (n : Nat) : Nat using addition.
   Evaluate triple 4. Prove triple 0 = 0 with rfl.

2. After Lesson 2, prove the following statement about our own addition.
   Hint: induct on b, unfold add with change, then use rw [ih].

   theorem succ_add (a b : Nat) :
       LearnLean.Arithmetic.add (Nat.succ a) b =
         Nat.succ (LearnLean.Arithmetic.add a b) := by
     ...

3. After Lesson 3, define a function that doubles every number in a list.
   Prove that it preserves length, using the same proof pattern.

The dots above are a sketch inside a comment, not a Lean proof.
Keep unfinished work in comments while you want lake build to pass.
-/

-- Start exercise 1 here.

end LearnLean.Practice
