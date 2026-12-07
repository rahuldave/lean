# Software verification with Lean, starting from Python

This tutorial teaches you to write a small program, state what it should
do, and prove that the implementation meets that specification. You need
Python experience with functions, lists, and conditions. The tutorial
introduces the functional programming and proof techniques as you need them.

The worked examples cover request limits, list transformations, stacks,
refactoring, and resource occupancy. Each chapter has a Lean file that
compiles in this project. The Python counterparts help explain the programs.
The proofs check the Lean implementations.

## How to work through the tutorial

On a new computer, follow [the installation instructions](INSTALL.md) first.

Start with [Lesson 1](LearnLean/Lesson01.lean) if `def`, `#eval`, and `rfl`
are unfamiliar. The old lesson about building addition is optional.
We return to [Lesson 3](LearnLean/Lesson03.lean) in chapter 2.

Open this folder in VS Code. Keep the chapter file beside this tutorial.
Place the cursor inside a proof to inspect its state in Lean Infoview.
A proof state lists the available assumptions and the remaining goal.
The symbol `⊢` marks the goal, which is the claim you still need to prove.

Run these commands from the project folder.

```sh
source "$HOME/.elan/env"
lake build
python3 examples/python_reference.py
```

`lake build` checks every worked proof, including the solutions.
The Python command checks selected examples. To check one Lean file, use
`lake env lean` followed by its path.

```sh
lake env lean LearnLean/Verification/FunctionalBasics.lean
```

After each chapter, try its prompt in
[Verification/Exercises.lean](LearnLean/Verification/Exercises.lean).
That file imports the worked chapters but does not import the solutions.
Keep incomplete attempts in comments when you want the whole project to build.

## 0. Learn the functional programming vocabulary

Read [FunctionalBasics.lean](LearnLean/Verification/FunctionalBasics.lean).
The Python counterparts live in [python_reference.py](examples/python_reference.py).

### Read types and function calls

Lean functions name the input and output types. `Nat` means nonnegative
whole numbers, while `Int` includes negative whole numbers too.
Both are unbounded integer types, so these examples do not model machine overflow.

```lean
def addOne (n : Nat) : Nat := n + 1
```

The input is `n`, its type is `Nat`, and the result type after the
parentheses is also `Nat`. The expression after `:=` computes the result.
Write `addOne 3` to call it. A definition can use several lines without
changing its meaning.

| Python | Lean | Meaning |
| --- | --- | --- |
| `f(x)` | `f x` | Apply a function. |
| `list[int]` | `List Int` | A list of integers. |
| `Callable[[int], int]` | `Int → Int` | A function from integers to integers. |
| `lambda x: x + 1` | `fun x => x + 1` | A function without a name. |
| `[f(x) for x in xs]` | `xs.map f` | Transform every element. |
| `None` or a value | `Option Int` | Explicit absence or a present integer. |

Lean catches a type mismatch before running the program. Passing a string
to `addOne` fails because a string has the wrong type.
The type alone does not say that the function adds one. A behavioral claim
requires a specification and a proof.

### Pass functions as values

Python already lets you pass a function to another function. Lean uses the
same idea, with a type for the function argument.

```lean
def applyTwice (f : Nat → Nat) (n : Nat) : Nat := f (f n)
```

`f : Nat → Nat` says that `f` takes a natural number and returns one.
For example, `applyTwice addOne 3` computes five.
`applyTwice (fun n => n * 2) 3` computes twelve.

The Python counterpart is `apply_twice(lambda n: n + 1, 3)`.
A function that takes a function as an argument is called a higher-order function.
You will use this idea to transform the elements of a list.

### Build new values instead of changing inputs

The list examples return new lists. They do not modify a caller's input.
For example, pushing onto our stack will return `value :: stack`, where
`::` constructs a list with a new first element and the existing rest.

`let` gives an immutable local name to a value.
In `nextTwo`, the original input `n` keeps its meaning while `next` names
the result of adding one.

```lean
def nextTwo (n : Nat) : List Nat :=
  let next := n + 1
  [next, next + 1]
```

Returning a new value makes behavior easier to state. We can specify the
result in terms of the input without also describing changes through aliases.
The Python examples use copies for the same reason.

### Match data shapes and recurse

A list is either empty, written `[]`, or has a first element `x` and a
remaining list `xs`, written `x :: xs`. Pattern matching gives a branch
for each shape. Recursion calls the same function on the smaller remaining list.

```lean
def mapNumbers (f : Nat → Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => f x :: mapNumbers f xs
```

For an empty list, there is no work. For a nonempty list, transform the
first element, recursively transform the rest, and construct the result.
For example, `mapNumbers addOne [1, 2, 3]` gives `[2, 3, 4]`.
Lean's built-in `List.map` performs this kind of transformation.

The notation `xs |> mapNumbers addOne` passes `xs` to the expression on
the right. It has the same result as `mapNumbers addOne xs`.
You can read a sequence of these operators as a pipeline of transformations.

Each recursive call above consumes a smaller list. Lean checks that this
recursion terminates. In a Python recursive function, the interpreter does
not normally require such a justification.

### Represent missing results in the type

The first element of an empty list does not exist. `Option Nat` represents
that possibility with two constructors, `none` and `some value`.
A constructor builds a value of a data type.

```lean
def first? : List Nat → Option Nat
  | [] => none
  | x :: _ => some x
```

`first? []` returns `none`, while `first? [0]` returns `some 0`.
The underscore means that this branch does not use the remaining list.
The question mark is part of the function's name.
To consume the result, match on both `none` and `some value`, as `firstOr`
does in the companion file.

The Python counterpart uses a return type such as `int | None`.
In Lean, `Option Nat` requires callers to account for absence when extracting
a natural number. Chapter 3 uses the same idea for a stack operation.

### Keep loops and effects in perspective

Lean supports loops and local mutation too. `sumWithLoop` in the companion
file uses `let mut` and `for` inside `Id.run` to compute a sum.
`Id.run` returns the value of that block without external effects.
The recursive version expresses the same intended operation by splitting a list.

A left fold starts with an initial value and updates it for each element
from left to right. That partial result is called an accumulator.
`sumWithFold` starts at zero and adds each element with
`xs.foldl (fun total x => total + x) 0`.

A pure function computes a result without external effects such as writing
a file. External effects use types such as `IO`, which the existing
`Main.lean` uses to print results. You can learn those facilities later.
The proofs here concern functions over values.

Try the chapter 0 prompts before continuing. In particular, predict the
result of `firstOr 99 [0]`, then check it in Lean.

## 1. Specify a request cap

Read [Contracts.lean](LearnLean/Verification/Contracts.lean).
Suppose an application limits a request to an available allowance.
A small request should pass through unchanged, and a larger request should
be reduced to the limit.

For nonnegative inputs, the Python implementation computes
`requested if requested <= limit else limit`. The Python counterpart rejects
negative inputs. The Lean signature excludes them by using `Nat`.

```lean
def capRequest (limit requested : Nat) : Nat :=
  if requested ≤ limit then requested else limit
```

The companion file first checks concrete examples with `#guard`.
Unlike `#eval`, which displays a value, `#guard` makes a false check fail.
Passing examples confirm particular inputs. A theorem can cover every input
represented by its parameters.

### Prove a postcondition

A postcondition is a claim about a function's result. Our first one says
that the capped request stays within the limit.

```lean
theorem capRequest_within_limit (limit requested : Nat) :
    capRequest limit requested ≤ limit := by
  unfold capRequest
  split
  next enough => exact enough
  next _ => exact Nat.le_refl limit
```

`theorem` names the claim, and the expression after the colon states it.
The parameters range over all natural numbers. `by` begins a proof script.
A tactic is a command that helps construct the proof Lean checks.

`unfold` exposes the function's definition. `split` creates one goal for
each branch of the conditional. In the first branch, `enough` names the
assumption that the request fits, which is exactly what we need to prove.
In the second branch, the result equals the limit, so the goal reduces to
the fact that the limit is at most itself.

The following trace shows the two branches after unfolding. Each branch
produces a result that satisfies the bound.

```text
requested ≤ limit
        |
        +-- true  --> result = requested --> use the branch assumption
        |
        +-- false --> result = limit     --> use limit ≤ limit
```

### State assumptions and strengthen the specification

A precondition is an assumption under which a guarantee holds.
Here, a request that fits must be returned unchanged.

```lean
theorem capRequest_preserves_small (limit requested : Nat)
    (h : requested ≤ limit) : capRequest limit requested = requested := by
  simp [capRequest, h]
```

The parameter `h` is evidence for the precondition. `simp` simplifies the
definition using that evidence, which selects the first branch.
The companion file also proves the result for the other branch.

The bound alone is an incomplete specification. `alwaysZero` also satisfies
it for every input, but incorrectly discards a request of three when the
limit is five. A checked counterexample in the file demonstrates the difference.
The preservation requirement distinguishes that bug from the desired behavior.

Exercise 1 adds another postcondition. Prove that the result never exceeds
the original request. The hint introduces `omega`, a bundled proof tactic
for integer and natural-number arithmetic of this kind.

## 2. Strengthen the original list example

Read [ListPrograms.lean](LearnLean/Verification/ListPrograms.lean).
Our original `incrementAll` corresponds to the Python comprehension
`[value + 1 for value in values]`, restricted to nonnegative integers.
Lesson 3 proves that the result has the same length as its input.

Preserving length does not specify the output values. A function that
replaces every element with zero preserves length too. The new chapter
defines that wrong implementation and proves that it meets the length claim.

We can state a stronger requirement by comparing the complete output with
a reference operation. `xs.map Nat.succ` increments every element in order.

```lean
theorem incrementAll_matches_map (xs : List Nat) :
    incrementAll xs = xs.map Nat.succ := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change Nat.succ x :: incrementAll xs = Nat.succ x :: xs.map Nat.succ
      rw [ih]
```

Equality of the lists covers their values, order, and length.
The proof uses induction, which follows the same data structure as the
recursive program. For an empty list, both programs return empty lists.
For a nonempty list, both produce the same first element, leaving the
claim about the rest.

`ih` is the induction hypothesis, which proves the claim for that rest.
`change` restates the goal using expressions that reduce to the same values.
`rw [ih]` rewrites the remaining call using the known equality.
`rfl` closes an equality when both sides reduce to the same expression.

List equality is a useful specification when a trusted reference is easy
to read. You still need to inspect the reference to confirm it expresses
the intended operation. For exercise 2, implement a new list transformation
and prove its length property before attempting a stronger output property.

## 3. Verify a stack API

Read [Stack.lean](LearnLean/Verification/Stack.lean).
An API is the set of operations a caller can use. Our stack API has
`push` and `pop`, with the first list element at the top.
`Int` lets the stack hold negative as well as positive integers.

A type alias gives a type another name. The companion file uses
`abbrev Stack := List Int`, like Python's `Stack = list[int]`.

Popping returns an optional pair. A pair groups two values, here the
popped integer and the remaining stack. The type `Int × Stack` describes
that pair, and `Option` adds the possibility of an empty input.

```lean
def pop : Stack → Option (Int × Stack)
  | [] => none
  | value :: rest => some (value, rest)
```

We want pushing and then popping to recover both the pushed value and
the original stack.

```lean
theorem pop_push (value : Int) (stack : Stack) :
    pop (push value stack) = some (value, stack) := by
  rfl
```

The proof is short because the definitions reduce directly to the required
pair. It covers every integer and every stack.
The Python analogue is `pop(push(value, stack)) == (value, stack)`.
Our Python versions also return new lists rather than mutating the inputs.

The chapter also proves `pop stack = none ↔ stack = []`.
The symbol `↔` means that both directions hold. An empty stack produces
`none`, and producing `none` implies that the stack was empty.
The proof uses `cases` to inspect the empty and nonempty input shapes.

The deliberately wrong `badPop` returns the right top element but discards
the remaining stack. Its counterexample explains why our contract includes
the rest as well as the popped value. Exercise 3 asks you to implement
`peek` and specify its behavior.

## 4. Verify a refactor

Read [Refactoring.lean](LearnLean/Verification/Refactoring.lean).
Suppose a clear implementation is easy to understand but builds its result
with repeated appends. We want to change the implementation while preserving
the returned value.

`reverseSlow` recursively reverses the rest of a list and appends its first
element. `reverseFast` uses a helper that accumulates the result by prepending.
An accumulator is the partial result carried between recursive calls.

```lean
def reverseAux (acc : List Int) : List Int → List Int
  | [] => acc
  | x :: xs => reverseAux (x :: acc) xs
```

For example, the helper processes `[1, 2, 3]` with accumulator states `[]`,
`[1]`, `[2, 1]`, and finally `[3, 2, 1]`.
The public function starts the helper with an empty accumulator.
Our target theorem says that `reverseFast xs = reverseSlow xs` for every list.

### Generalize the helper claim

The recursive call changes `acc`. A claim restricted to the empty
accumulator is too narrow to describe that call. Instead, give the helper
a specification for every accumulator.

```lean
theorem reverseAux_spec (xs acc : List Int) :
    reverseAux acc xs = reverseSlow xs ++ acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
      simp [reverseAux, reverseSlow, ih, List.append_assoc]
```

`++` appends lists. The helper's output is the reversed remaining input
followed by the accumulator. That equation explains the meaning of the
helper even in the middle of execution.

`generalizing acc` keeps the induction hypothesis valid for every accumulator.
We can then apply it to the changed accumulator `x :: acc`.
`List.append_assoc` states that regrouping appends preserves their result.
The simplifier combines those equalities with the function definitions.

### Transfer properties through equivalence

Setting the accumulator to `[]` proves that the public functions return
the same list. We can then reuse a length theorem about `reverseSlow`.

```lean
theorem length_reverseFast (xs : List Int) :
    (reverseFast xs).length = xs.length := by
  rw [reverseFast_eq_reverseSlow]
  exact length_reverseSlow xs
```

The first line rewrites the implementation to the reference. The second
line supplies the existing proof about that reference.
The equivalence theorem concerns returned values. It does not establish a
running-time bound, memory bound, or freedom from runtime resource exhaustion.

Exercise 4 is a stretch exercise about reversing twice. The worked answer
uses an intermediate theorem about appending lists before proving the main result.

## 5. Preserve an invariant across state changes

Read [StateMachine.lean](LearnLean/Verification/StateMachine.lean).
Consider a resource with a fixed capacity, such as a pool of worker slots.
The state records its occupancy and capacity. An arrival takes a slot when
one is available, and a departure releases a slot.

An invariant is a property we want to preserve at every reachable state.
Here, occupancy must remain within capacity.

```lean
def Valid (s : State) : Prop := s.used ≤ s.capacity
```

`Prop` is Lean's type of propositions, which are claims that can have proofs.
`State` is a structure with named fields, similar to a Python dataclass.
Both fields are natural numbers, so their types already exclude negative counts.

The arrival operation accepts a new user only while there is room.
The record update constructs a state with a new occupancy and the same capacity.

```lean
def arrive (s : State) : State :=
  if s.used < s.capacity then { s with used := s.used + 1 } else s
```

The departure operation subtracts one. Natural-number subtraction stops
at zero, so departing from an empty resource leaves it empty.
The Python counterpart uses `max(0, state.used - 1)` to match that rule.

### Check a transition before checking a history

`arrive_preserves` and `leave_preserves` assume `Valid s` and prove that
the resulting state is valid. The arrival proof splits its conditional
and uses `omega` for the arithmetic in the accepting branch.
The rejecting branch returns the original valid state.

`Event` describes the allowed inputs, an arrival or a departure.
`step` applies one event to a state. `run` applies a finite list of events
in order. A state machine is a program described by such states and transitions.

The main theorem covers any finite history, starting from any valid state.

```lean
theorem run_preserves (s : State) (events : List Event) (h : Valid s) :
    Valid (run s events) := by
  induction events generalizing s with
  | nil => exact h
  | cons event events ih =>
      exact ih (step s event) (step_preserves s event h)
```

An empty history leaves the state unchanged. For a nonempty history,
`step_preserves` proves that the next state is valid. The induction
hypothesis then handles the remaining events from that new state.
Because the theorem covers any finite history, it also covers every finite
prefix of a longer history.

The precondition is necessary. The theorem does not promise to repair an
initial state whose occupancy already exceeds capacity.
Exercise 5 asks for a separate reset operation that produces a valid state
even when the initial state violates that invariant.

### Inspect a bug that breaks the proof

`arriveBug` changes `<` to `≤`. At capacity, it accepts one extra arrival.
The companion file checks a concrete counterexample with zero capacity.
The buggy operation turns zero occupants into one, violating the bound.

As an experiment, make that change in `arrive` itself. Check the file and
inspect the proof that fails. Then restore the correct guard.
Lean does not diagnose arbitrary bugs automatically. The required property
gives the checker a claim that the incorrect implementation cannot meet.

The model describes sequential occupancy changes. It contains no worker
identities, actual allocation, threads, locks, or concurrent interleavings.
Its theorem proves the occupancy invariant of the modeled transitions.
Those omitted behaviors need further models and specifications if they matter
to an application.

## 6. Verify a small Python program through a model

Read [PythonVerification.lean](LearnLean/Verification/PythonVerification.lean).
The earlier chapters prove properties of Lean implementations.
To connect a Python function to such a proof, we need to describe
its Python behavior and connect that description to the source.

The new [python_to_verify.py](examples/python_to_verify.py) contains actual Python
functions. A small translator reads that source with Python's `ast` parser
and generates a Lean program tree. A Lean evaluator gives meaning to the
tree, and the theorems state properties of its evaluation.

### Start with a deliberately small language

Lean is one possible verification tool. Other tools generate logical
conditions for an SMT solver, which is a program that reasons about
formulas in supported theories. Model checkers explore a system's possible
states and transitions. Some languages also support writing programs and
proofs together.

The programming language and the verification method are separate choices.
Ordinary compilation, type checking, and tests do not automatically prove
an application-specific behavioral contract. Translating to Lean is the
route used in this small example, not a requirement for other languages.

The examples take built-in Python integers and return an integer.
They support named parameters, integer literals, addition, subtraction,
unary minus, and an `if` with a single `<=` comparison.
Every branch must return explicitly. The translator rejects other syntax.

For example, `cap_to_limit` returns `requested` when `requested <= limit`
and returns `limit` otherwise. The function `add_two` adds one twice.
The source file is the input to verification, so changing that file changes
the generated model when you regenerate it.

The assumptions concern ordinary built-in `int` values, with the required
number of arguments. Python type annotations do not enforce that domain at
runtime. Booleans, custom objects, overloaded operators, integer subclasses,
and calls with missing arguments are outside this model.

Python integers have unlimited precision, as described in the
[Python numeric-types reference](https://docs.python.org/3/library/stdtypes.html#numeric-types-int-float-complex).
Lean's `Int` models their mathematical addition, subtraction, and comparison.
The examples do not model memory limits or interpreter failures.

### Follow the source into the proof

| File | Its role |
| --- | --- |
| `examples/python_to_verify.py` | The Python source under study. |
| `scripts/translate_python.py` | A restricted parser and translator that rejects unsupported constructs. |
| `LearnLean/Verification/GeneratedPython.lean` | The generated program trees and source-text fingerprint. |
| `LearnLean/Verification/PythonModel.lean` | The evaluator defining what the supported program trees mean. |
| `LearnLean/Verification/PythonVerification.lean` | Contracts and proofs about evaluating those trees. |

The generated tree for `add_two` describes an argument, the literal one,
and two additions. Its evaluator computes `(number + 1) + 1`.
The contract states that this result equals `number + 2` for every integer.

```lean
theorem add_two_contract (number : Int) :
    eval [number] add_two = number + 2 := by
  change (number + 1) + 1 = number + 2
  omega
```

`eval` comes from the semantic model, which defines program behavior.
`add_two` here is the tree generated from the Python source.
`change` unfolds evaluation to the arithmetic expression, then `omega`
proves the equality. The list `[number]` supplies the function's single argument.

The cap proofs similarly cover every pair of modeled integer inputs.
One says that the result never exceeds `limit`. Another says that a request
within the limit is returned unchanged. Exercise 6 asks for the other bound.

### Run the complete connection locally

Run these commands from the project folder.

```sh
python3 scripts/translate_python.py --write
lake build
python3 scripts/check_python_model.py
```

The first command regenerates the Lean trees from the Python file.
The build checks their contracts. The final command checks selected Python
inputs, rejects unsupported syntax, and tries a deliberately broken program.

Every site build also checks that the committed generated file matches
its Python source. A changed source with an old generated file fails that
check. A source-text fingerprint makes the version being modeled inspectable.

The mutation experiment changes Python's `(number + 1) + 1` into
`(number + 1) + 2`, regenerates its model in a temporary file, and asks
Lean to check the original contract. Lean rejects that changed program's
proof. The experiment leaves the real source unchanged.

Try the same change manually, regenerate, and inspect the build error.
Restore the correct Python source and regenerate again before continuing.

### Know which connection remains trusted

The Lean proof covers the program tree under the evaluator's defined
semantics. To interpret it as a claim about executing this Python source,
we trust Python's parser, our translator, and our choice of semantic rules.
The translator itself has not been proved correct, and the example does
not verify CPython's implementation.

The rejection checks and source-parity checks help expose mistakes in that
connection, but they are tests of the translator, not a general correctness proof.
For a stronger guarantee, prove that the translator preserves the relevant
Python semantics, or use a translation tool with that guarantee.

A larger Python language model would need to describe the features your
program uses. Mutation needs a model of memory and aliases. Exceptions,
loops, objects, and floating-point arithmetic each introduce further behavior
to specify. The example stays small so that you can inspect every rule.

The browser exercise runs the generated model and its Lean proofs.
Regenerating from changed Python source requires the local commands above.
No Mathlib or additional Python packages are required for the translator.

## Read a verified claim precisely

For each theorem, identify the inputs, assumptions, and conclusion.
The following table connects our examples to larger verification projects.

| Item to inspect | Example from this tutorial |
| --- | --- |
| Input domain | `Nat` excludes negative values; `List Int` permits negative elements. |
| Preconditions | `run_preserves` requires a valid initial state. |
| Guaranteed behavior | `pop_push` preserves the remaining stack as well as the popped value. |
| Missing requirements | A length theorem does not specify output values. |
| Implementation covered | The theorems concern these Lean functions. |
| Runtime covered | Runtime resource limits are outside these proofs. |

The Python counterparts in chapters 0 to 5 have finite example checks.
They are not automatically connected to the Lean functions by a correctness proof.
Chapter 6 adds an explicit connection for a restricted Python subset and
identifies the parts of that connection that remain trusted.
Verifying existing Python execution would require a model of the relevant
Python behavior and a justified connection between that model and the code.

## Continue with the exercises

Work through [Exercises.lean](LearnLean/Verification/Exercises.lean) one prompt at a time.
First predict a concrete result, then write the function or theorem.
Use the chapter proofs as patterns when you get stuck.
Compare your attempt with [Solutions.lean](LearnLean/Verification/Solutions.lean) afterward.

The solutions use `<;>` to apply the following tactic to every goal generated
by the tactic before it. They also use `simp only` to limit simplification
to the listed rules.

Each worked answer compiles with the project. The exercise prompts are
comments, so the starting project has no unfinished proof placeholders.
If you use `sorry` during an attempt, it marks an unfinished proof that
Lean accepts with a warning. Replace it before treating that attempt as verified.

For a next project, specify a small queue or a list filter. State the
observable behavior before writing the proof. For example, a filter should
keep exactly the matching elements in their original order.

## Sources and further reading

These explanations and companion files form a local tutorial. The readings
below give more background on the same techniques.

- [Functional Programming in Lean](https://leanprover.github.io/functional_programming_in_lean/introduction.html) teaches programming without assuming experience with functional programming. Its chapters on data types, proofs, and program equivalence support the progression used here.
- [Proving equivalence](https://leanprover.github.io/functional_programming_in_lean/programs-proofs/tail-recursion-proofs.html) develops the technique of generalizing an accumulator claim. The refactoring chapter applies that technique to list reversal.
- [A hands-on Introduction to Program Verification in Lean 4](https://shaie.ar/posts/verification-in-lean/), by Nicolás I. Schaievitch, connects recursive programs, their properties, and equivalence proofs through exercises. Our chapters add request contracts, specification counterexamples, a stack API, and an occupancy model.
