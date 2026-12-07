import LearnLean.Lesson01
import LearnLean.Lesson02
import LearnLean.Lesson03

/- Answers to the three original prompts in LearnLean/Exercises.lean. -/

namespace LearnLean.Math.Solutions

def triple (n : Nat) : Nat := n + n + n

theorem triple_zero : triple 0 = 0 := by
  rfl

theorem succ_add (a b : Nat) :
    Arithmetic.add (Nat.succ a) b = Nat.succ (Arithmetic.add a b) := by
  induction b with
  | zero => rfl
  | succ b ih =>
      change Nat.succ (Arithmetic.add (Nat.succ a) b) =
        Nat.succ (Nat.succ (Arithmetic.add a b))
      rw [ih]

def doubleEvery : List Nat → List Nat
  | [] => []
  | x :: xs => (x + x) :: doubleEvery xs

theorem length_doubleEvery (xs : List Nat) :
    Programming.length (doubleEvery xs) = Programming.length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change Nat.succ (Programming.length (doubleEvery xs)) =
        Nat.succ (Programming.length xs)
      rw [ih]

#eval triple 4
#eval doubleEvery [1, 2, 3]

end LearnLean.Math.Solutions
