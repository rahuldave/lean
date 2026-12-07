import Std

/-
Chapter 5: preserve an invariant over an arbitrary finite event history.
We model the occupancy count of a bounded resource, not its stored contents.
-/

namespace LearnLean.Verification.StateMachine

structure State where
  used : Nat
  capacity : Nat
  deriving Repr, DecidableEq

-- An invariant is a property every reachable state should satisfy.
def Valid (s : State) : Prop := s.used ≤ s.capacity

-- A full resource ignores a new arrival. Leaving an empty resource is a no-op.
def arrive (s : State) : State :=
  if s.used < s.capacity then { s with used := s.used + 1 } else s

def leave (s : State) : State := { s with used := s.used - 1 }

theorem arrive_preserves (s : State) (h : Valid s) : Valid (arrive s) := by
  unfold arrive
  split
  next room =>
    dsimp [Valid]
    omega
  next _ => exact h

theorem leave_preserves (s : State) (h : Valid s) : Valid (leave s) := by
  dsimp [Valid, leave] at *
  omega

inductive Event where
  | arrival
  | departure
  deriving Repr

def step (s : State) : Event → State
  | .arrival => arrive s
  | .departure => leave s

theorem step_preserves (s : State) (event : Event) (h : Valid s) :
    Valid (step s event) := by
  cases event with
  | arrival => exact arrive_preserves s h
  | departure => exact leave_preserves s h

def run (s : State) : List Event → State
  | [] => s
  | event :: events => run (step s event) events

theorem run_preserves (s : State) (events : List Event) (h : Valid s) :
    Valid (run s events) := by
  induction events generalizing s with
  | nil => exact h
  | cons event events ih =>
      exact ih (step s event) (step_preserves s event h)

-- An off-by-one bug: ≤ admits one more arrival when the resource is full.
def arriveBug (s : State) : State :=
  if s.used ≤ s.capacity then { s with used := s.used + 1 } else s

example : ¬ Valid (arriveBug { used := 0, capacity := 0 }) := by
  simp [Valid, arriveBug]

#guard (run { used := 0, capacity := 2 }
  [.arrival, .arrival, .arrival, .departure]).used == 1

end LearnLean.Verification.StateMachine
