import Std

/-
Chapter 4: prove that a change of implementation preserves the result.
The helper theorem allows every accumulator value, not only an empty one.
-/

namespace LearnLean.Verification.Refactoring

def reverseSlow : List Int → List Int
  | [] => []
  | x :: xs => reverseSlow xs ++ [x]

def reverseAux (acc : List Int) : List Int → List Int
  | [] => acc
  | x :: xs => reverseAux (x :: acc) xs

def reverseFast (xs : List Int) : List Int := reverseAux [] xs

#guard reverseSlow [1, 2, 3] == [3, 2, 1]
#guard reverseFast [1, 2, 3] == [3, 2, 1]

-- The invariant explains what the helper means at every recursive call.
theorem reverseAux_spec (xs acc : List Int) :
    reverseAux acc xs = reverseSlow xs ++ acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
      simp [reverseAux, reverseSlow, ih, List.append_assoc]

theorem reverseFast_eq_reverseSlow (xs : List Int) :
    reverseFast xs = reverseSlow xs := by
  simp [reverseFast, reverseAux_spec]

-- Prove a property once for the reference, then transfer it to the refactor.
theorem length_reverseSlow (xs : List Int) :
    (reverseSlow xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [reverseSlow, ih]

theorem length_reverseFast (xs : List Int) :
    (reverseFast xs).length = xs.length := by
  rw [reverseFast_eq_reverseSlow]
  exact length_reverseSlow xs

end LearnLean.Verification.Refactoring
