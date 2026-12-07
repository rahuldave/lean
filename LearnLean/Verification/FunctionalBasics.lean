import Std

/-
Chapter 0: functional programming for someone who knows Python.
Try the expressions before reading the proofs in the later chapters.
-/

namespace LearnLean.Verification.FunctionalBasics

def addOne (n : Nat) : Nat := n + 1

-- A function can be an argument. Nat → Nat is the type of such a function.
def applyTwice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

#guard applyTwice addOne 3 == 5
#guard applyTwice (fun n => n * 2) 3 == 12

-- let names an immutable value. The input n keeps its original meaning.
def nextTwo (n : Nat) : List Nat :=
  let next := n + 1
  [next, next + 1]

-- A list has two shapes: empty, or a first element followed by a smaller list.
def mapNumbers (f : Nat → Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => f x :: mapNumbers f xs

#guard mapNumbers addOne [1, 2, 3] == [2, 3, 4]
#guard ([1, 2, 3] |> mapNumbers (fun n => n + n)) == [2, 4, 6]

-- None and a present zero are different cases.
def first? : List Nat → Option Nat
  | [] => none
  | x :: _ => some x

def firstOr (fallback : Nat) (xs : List Nat) : Nat :=
  match first? xs with
  | none => fallback
  | some value => value

#guard first? [] == none
#guard first? [0] == some 0
#guard firstOr 99 [] == 99

-- Each recursive call consumes the rest of the list, so it terminates.
def sumRecursive : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumRecursive xs

-- A fold carries an accumulator through the list from left to right.
def sumWithFold (xs : List Nat) : Nat :=
  xs.foldl (fun total x => total + x) 0

-- Lean also supports local mutation and loops in a pure computation.
-- Id.run executes this block and returns its result without external effects.
def sumWithLoop (xs : List Nat) : Nat := Id.run do
  let mut total := 0
  for x in xs do
    total := total + x
  return total

#guard sumRecursive [1, 2, 3] == 6
#guard sumWithFold [1, 2, 3] == 6
#guard sumWithLoop [1, 2, 3] == 6

-- These last checks do not prove that the sum functions always agree.
-- Chapter 4 teaches how to prove an equivalence between implementations.

end LearnLean.Verification.FunctionalBasics
