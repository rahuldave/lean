import Std

/-
Chapter 3: describe success and failure in the return type.
The first list element is the top of this immutable stack.
-/

namespace LearnLean.Verification.Stack

abbrev Stack := List Int

def push (value : Int) (stack : Stack) : Stack := value :: stack

-- some (value, rest) carries both the popped value and the remaining stack.
-- none represents an empty input. There is no exceptional path to ignore.
def pop : Stack → Option (Int × Stack)
  | [] => none
  | value :: rest => some (value, rest)

theorem pop_empty : pop [] = none := by
  rfl

theorem pop_push (value : Int) (stack : Stack) :
    pop (push value stack) = some (value, stack) := by
  rfl

-- The two directions of ↔ rule out both false failures and false successes.
theorem pop_none_iff_empty (stack : Stack) : pop stack = none ↔ stack = [] := by
  cases stack with
  | nil => simp [pop]
  | cons value rest => simp [pop]

-- A bug that returns the right value but discards the rest of the stack.
def badPop : Stack → Option (Int × Stack)
  | [] => none
  | value :: _ => some (value, [])

example : badPop (push 7 [1, 2]) ≠ some (7, [1, 2]) := by
  decide

#guard pop (push (-3) [1, 2]) == some (-3, [1, 2])

end LearnLean.Verification.Stack
