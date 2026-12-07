import LearnLean

def main : IO Unit := do
  IO.println s!"double 7 = {LearnLean.Basics.double 7}"
  IO.println s!"our add 2 3 = {LearnLean.Arithmetic.add 2 3}"
  IO.println s!"incrementAll [2, 4, 6] = {LearnLean.Programming.incrementAll [2, 4, 6]}"
  IO.println s!"capRequest 5 8 = {LearnLean.Verification.Contracts.capRequest 5 8}"
  IO.println s!"pop [7, 1, 2] = {LearnLean.Verification.Stack.pop [7, 1, 2]}"
  IO.println s!"reverseFast [1, 2, 3] = {LearnLean.Verification.Refactoring.reverseFast [1, 2, 3]}"
