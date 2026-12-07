import LearnLean.Verification.FunctionalBasics
import LearnLean.Verification.Contracts
import LearnLean.Verification.ListPrograms
import LearnLean.Verification.Stack
import LearnLean.Verification.Refactoring
import LearnLean.Verification.StateMachine
import LearnLean.Verification.PythonVerification

namespace LearnLean.Verification.Practice

open FunctionalBasics

/-
Write your work below. The commented statements are prompts, not active proofs.
Remove a comment around a prompt when you are ready to implement it.
Run: lake env lean LearnLean/Verification/Exercises.lean
Worked answers are in Solutions.lean, which this file does not import.

After chapter 0:
  Evaluate applyTwice with a lambda that adds three to its input.
  Use mapNumbers to triple every element of [1, 2, 3].
  Predict firstOr 99 [0] before checking it.

After chapter 1:
  Prove that a capped request is never larger than the original request.
  Hint: unfold, split, then use omega to reason about each arithmetic case.

  theorem capRequest_le_requested (limit requested : Nat) :
      Contracts.capRequest limit requested ≤ requested := by
    ...

After chapter 2:
  Define doubleEvery : List Nat → List Nat using recursion.
  Prove (doubleEvery xs).length = xs.length for every xs.
  Hint: follow the list induction from Lesson 3.

After chapter 3:
  Define peek : Stack.Stack → Option Int without removing an element.
  Prove peek (Stack.push value stack) = some value.
  Also check the empty case.

After chapter 4 (stretch exercise):
  Prove Refactoring.reverseFast (Refactoring.reverseFast xs) = xs.
  Hint: first prove how reverseSlow handles xs ++ ys, then prove that
  reverseSlow applied twice returns xs. Transfer that result to reverseFast.

After chapter 5:
  Define drain (s : StateMachine.State) to set used to zero.
  Prove StateMachine.Valid (drain s) without requiring Valid s.
  Prove (drain s).capacity = s.capacity too.

Optional experiment:
  Change < to ≤ in arrive and try to check StateMachine.lean again.
  Restore it after inspecting the failed proof and the concrete counterexample.

After chapter 6:
  Prove that the generated Python cap_to_limit model never exceeds requested.
  Use PythonModel.eval [limit, requested] GeneratedPython.cap_to_limit.
  Read the chapter's trust-boundary explanation before interpreting the result.
-/

-- Start your first exercise here.

end LearnLean.Verification.Practice
