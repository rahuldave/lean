"""Python counterparts for TUTORIAL.md; these examples are not formally verified."""

from dataclasses import dataclass, replace
from typing import Callable, Literal


def apply_twice(
    function: Callable[[int], int],  # Transformation to apply twice.
    value: int,  # Initial input.
) -> int:  # Result after two applications.
    """Treat a function as a value, as Lean's applyTwice does."""
    return function(function(value))


def cap_request(
    limit: int,  # Nonnegative limit.
    requested: int,  # Nonnegative request.
) -> int:  # Request restricted to the limit.
    """Preserve a small request and cap a larger one."""
    if limit < 0 or requested < 0:
        raise ValueError("The Lean Nat example models nonnegative inputs.")
    return requested if requested <= limit else limit


def increment_all(
    values: list[int],  # Nonnegative values for comparison with Lean's List Nat.
) -> list[int]:  # New list with each element incremented.
    """Return a new list without changing the input."""
    return [value + 1 for value in values]


def push(
    value: int,  # Value to put on top.
    stack: list[int],  # Existing stack, with the top first.
) -> list[int]:  # New stack.
    """Push without mutating the input stack."""
    return [value, *stack]


def pop(
    stack: list[int],  # Stack to inspect without mutation.
) -> tuple[int, list[int]] | None:  # Top value and rest, or an empty result.
    """Represent the empty case explicitly in the return value."""
    if not stack:
        return None
    return stack[0], stack[1:]


def reverse_slow(
    values: list[int],  # List to reverse.
) -> list[int]:  # Reversed list.
    """Follow the recursive reference used in the Lean refactoring chapter."""
    if not values:
        return []
    return reverse_slow(values[1:]) + [values[0]]


def reverse_fast(
    values: list[int],  # List to reverse.
) -> list[int]:  # Reversed list.
    """Use Python's built-in iterator as a familiar alternative implementation."""
    return list(reversed(values))


@dataclass(frozen=True)
class State:
    """Immutable occupancy state; both fields model Lean's nonnegative Nat."""

    used: int  # Number of occupied slots.
    capacity: int  # Maximum number of occupied slots.


Event = Literal["arrival", "departure"]


def valid(
    state: State,  # State to check.
) -> bool:  # Whether the state meets the modeled domain and invariant.
    """Check nonnegative fields and the capacity bound."""
    return 0 <= state.used <= state.capacity


def arrive(
    state: State,  # Occupancy state before the arrival.
) -> State:  # State after accepting or ignoring the arrival.
    """Accept an arrival only when a slot is available."""
    if state.used < state.capacity:
        return replace(state, used=state.used + 1)
    return state


def leave(
    state: State,  # Occupancy state before the departure.
) -> State:  # State after a departure, bounded below by zero.
    """Match Lean's Nat subtraction, which stops at zero."""
    return replace(state, used=max(0, state.used - 1))


def run(
    state: State,  # Initial valid state.
    events: list[Event],  # Finite history in execution order.
) -> State:  # State after the complete history.
    """Apply each event to a new immutable state."""
    current = state
    for event in events:
        if event == "arrival":
            current = arrive(current)
        elif event == "departure":
            current = leave(current)
        else:
            raise ValueError(f"Unknown event: {event}")
    return current


def run_examples() -> None:
    """Check selected inputs; Lean supplies the general proofs for its versions."""
    assert apply_twice(lambda number: number + 1, 3) == 5
    assert cap_request(5, 3) == 3
    assert cap_request(5, 8) == 5
    assert cap_request(0, 8) == 0
    original = [2, 4, 6]
    assert increment_all(original) == [3, 5, 7]
    assert original == [2, 4, 6]
    assert pop([]) is None
    assert pop(push(-3, [1, 2])) == (-3, [1, 2])
    for values in [[], [0], [1, -2, 3], [2, 2, 1]]:
        assert reverse_fast(values) == reverse_slow(values)
    events: list[Event] = ["arrival", "arrival", "arrival", "departure"]
    final = run(State(0, 2), events)
    assert final == State(1, 2)
    assert valid(final)
    assert leave(State(0, 2)) == State(0, 2)
    print("Python example checks passed; these are finite tests, not proofs.")


if __name__ == "__main__":
    run_examples()
