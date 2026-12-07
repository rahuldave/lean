import LearnLean.Verification.FunctionalBasics
import LearnLean.Verification.Contracts
import LearnLean.Verification.ListPrograms
import LearnLean.Verification.Stack
import LearnLean.Verification.Refactoring
import LearnLean.Verification.StateMachine
import LearnLean.Verification.PythonVerification

/- Worked answers. Try Exercises.lean before reading this file. -/

namespace LearnLean.Verification.Solutions

-- SECTION: functional
#guard FunctionalBasics.applyTwice (fun n => n + 3) 4 == 10
#guard FunctionalBasics.mapNumbers (fun n => n + n + n) [1, 2, 3] == [3, 6, 9]
#guard FunctionalBasics.firstOr 99 [0] == 0

-- SECTION: contracts
theorem capRequest_le_requested (limit requested : Nat) :
    Contracts.capRequest limit requested ≤ requested := by
  unfold Contracts.capRequest
  split <;> omega

-- SECTION: lists
def doubleEvery : List Nat → List Nat
  | [] => []
  | x :: xs => (x + x) :: doubleEvery xs

theorem length_doubleEvery (xs : List Nat) :
    (doubleEvery xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change Nat.succ (doubleEvery xs).length = Nat.succ xs.length
      rw [ih]

-- SECTION: stack
def peek : Stack.Stack → Option Int
  | [] => none
  | value :: _ => some value

theorem peek_push (value : Int) (stack : Stack.Stack) :
    peek (Stack.push value stack) = some value := by
  rfl

theorem peek_empty : peek [] = none := by
  rfl

-- SECTION: refactoring
open Refactoring

theorem reverseSlow_append (xs ys : List Int) :
    reverseSlow (xs ++ ys) = reverseSlow ys ++ reverseSlow xs := by
  induction xs with
  | nil => simp [reverseSlow]
  | cons x xs ih => simp [reverseSlow, ih, List.append_assoc]

theorem reverseSlow_twice (xs : List Int) :
    reverseSlow (reverseSlow xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [reverseSlow, reverseSlow_append, ih]

theorem reverseFast_twice (xs : List Int) :
    reverseFast (reverseFast xs) = xs := by
  simp only [reverseFast_eq_reverseSlow]
  exact reverseSlow_twice xs

-- SECTION: states
def drain (s : StateMachine.State) : StateMachine.State := { s with used := 0 }

theorem drain_valid (s : StateMachine.State) : StateMachine.Valid (drain s) := by
  exact Nat.zero_le s.capacity

theorem drain_preserves_capacity (s : StateMachine.State) :
    (drain s).capacity = s.capacity := by
  rfl

-- SECTION: python
theorem python_cap_le_requested (limit requested : Int) :
    PythonModel.eval [limit, requested] GeneratedPython.cap_to_limit ≤ requested := by
  change (if requested ≤ limit then requested else limit) ≤ requested
  split <;> omega

end LearnLean.Verification.Solutions
