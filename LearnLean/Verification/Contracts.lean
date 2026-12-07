import Std

/-
Chapter 1: specify a request cap, then check both branches.
Std is part of the Lean installation. This project has no Mathlib dependency.
Read TUTORIAL.md alongside this file.
-/

namespace LearnLean.Verification.Contracts

-- Nat restricts both inputs to nonnegative whole numbers.
def capRequest (limit requested : Nat) : Nat :=
  if requested ≤ limit then requested else limit

-- These checks exercise particular inputs. The theorems below cover all inputs.
#guard capRequest 5 3 == 3
#guard capRequest 5 8 == 5
#guard capRequest 0 8 == 0

-- A postcondition: the result stays within the limit.
theorem capRequest_within_limit (limit requested : Nat) :
    capRequest limit requested ≤ limit := by
  unfold capRequest
  split
  next enough => exact enough
  next _ => exact Nat.le_refl limit

-- A precondition: requested ≤ limit. Under it, preserve the request exactly.
theorem capRequest_preserves_small (limit requested : Nat)
    (h : requested ≤ limit) : capRequest limit requested = requested := by
  simp [capRequest, h]

-- The other branch is also part of the behavior we want to specify.
theorem capRequest_caps_large (limit requested : Nat)
    (h : ¬ requested ≤ limit) : capRequest limit requested = limit := by
  simp [capRequest, h]

-- A bad implementation still satisfies the first, weaker postcondition.
def alwaysZero (_limit _requested : Nat) : Nat := 0

theorem alwaysZero_within_limit (limit requested : Nat) :
    alwaysZero limit requested ≤ limit := by
  exact Nat.zero_le limit

-- A checked counterexample shows why the preservation requirement matters.
example : alwaysZero 5 3 ≠ capRequest 5 3 := by
  decide

end LearnLean.Verification.Contracts
