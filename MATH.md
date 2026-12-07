# Math and simple geometry with Lean

The original three lessons and their exercise file are preserved in this
project. This track puts them beside short examples of other proof methods
and illustrated arguments about angles. Everything uses Lean's bundled
libraries. Mathlib is not required.

Follow the lessons in order, or start with the proof-method examples if
you already know the basics. The geometry lessons use direct reasoning,
rewriting, and cancellation. Their proofs do not use induction.

The diagrams illustrate Euclidean configurations. The formal geometry
examples use rational degree measures, which include fractions. Straight-line
and parallel-line facts appear as explicit assumptions, and Lean checks
the conclusions drawn from those facts. Deriving those assumptions from a
point-and-line model of the plane is outside these introductory examples.

## 1. Calculations and first proofs

Open the original [Lesson01.lean](LearnLean/Lesson01.lean).
Start by calculating with `#eval`, then inspect a type with `#check`.
For example, `#eval double 7` produces fourteen after the function's definition.

An equality proof checks a claim about those values.

```lean
example : double 4 = 8 := by
  rfl
```

`rfl` works because both sides reduce to the same expression.
It also proves `double n = n + n` for an arbitrary natural number `n`,
because that is the definition of `double`. No induction is needed.

Try changing the claimed result from eight to nine. Lean can compute the
left side, but the false equality will no longer have this proof.
Restore the correct result before continuing.

## 2. Addition and induction

Open the original [Lesson02.lean](LearnLean/Lesson02.lean).
This lesson defines addition from two cases. Adding zero returns the first
input, and adding a successor takes one step after a smaller addition.

The theorem `add_zero` follows from the definition with `rfl`.
The theorem `zero_add` needs a different argument because the definition
recurses on the second input. An unknown input cannot be reduced to zero
or a successor by calculation.

Induction handles both possibilities. Prove the zero case, then show that
the claim survives a successor step. The induction hypothesis gives the
claim for the smaller input, and `rw` substitutes that equality into the goal.

The associativity proof follows the same pattern. These proofs teach how
to follow a recursive definition. They are examples of one method, rather
than a requirement to use induction for every theorem.

## 3. A proof about lists

Open the original [Lesson03.lean](LearnLean/Lesson03.lean).
The program increments every element in a list. The theorem says that
the number of elements stays unchanged.

A list has an empty case and a case with a first element and a remaining
list. The induction follows those shapes. In the nonempty case, both
lengths are one more than the corresponding lengths of the remaining lists.

The final `rw [ih]` uses the equality already proved for that remainder.
The same idea appears in the [software tutorial](TUTORIAL.md), where we
also check the output values and their order.

## 4. Other ways to prove a claim

Open [ProofMethods.lean](LearnLean/Math/ProofMethods.lean).
Its examples use several mechanisms without induction.
`P` and `Q` stand for propositions, which are claims that can have proofs.
A parameter such as `h : P` supplies evidence for a claim.

| Method | Small example | Main idea |
| --- | --- | --- |
| Computation | `3 + 4 = 7` | Reduce both sides with `rfl`. |
| A direct proof | Given `h : P`, prove `P`. | Supply `h` with `exact`. |
| Implication | Prove `P → Q → P`. | Introduce the assumptions, then use the first one. |
| Both parts | Given `P ∧ Q`, prove `Q ∧ P`. | Use `constructor` to supply each part. |
| Case analysis | Given `P ∨ Q`, prove `Q ∨ P`. | Handle either kind of evidence with `cases`. |
| Rewriting | Given `a = b`, prove `a + 2 = b + 2`. | Replace equals with equals using `rw`. |
| A calculation chain | Given `a = b` and `b = c`, prove `a + 1 = c + 1`. | State the intermediate equalities with `calc`. |
| Contradiction | Prove that `P` and `¬ P` cannot both hold. | Use the negative claim on the positive evidence. |
| Cancellation | Given `a + 1 = b + 1`, prove `a = b`. | Apply an existing cancellation theorem. |
| Finite decision | Prove `7 ≠ 8`. | Use `decide` for a proposition with a decision procedure. |
| Arithmetic automation | Given `n + 2 ≤ 10`, prove `n ≤ 8`. | Use `omega` for these linear constraints. |

For rewriting, begin with this complete proof.

```lean
theorem replace_equal (a b : Nat) (h : a = b) : a + 2 = b + 2 := by
  rw [h]
```

The assumption `h` tells Lean that `a` can be replaced by `b`.
After that replacement, both sides are the same.
The theorem works for every pair of natural numbers that satisfies the assumption.

For a contradiction, a proof of `¬ P` is a function that takes evidence
for `P` and produces `False`. The example `not_both` extracts both pieces
of evidence from `h`, then applies one to the other.

Try changing `swap_and` to return `P ∧ Q ∧ P`. Use `constructor` and
the same evidence again. You can reuse a proof without consuming it.

## 5. Vertically opposite angles

Open [VerticalAngles.lean](LearnLean/Math/VerticalAngles.lean).
Two straight lines cross at `O`. The opposite angles `α` and `β` each
share an adjacent angle `γ` on a straight line.
The configuration follows [Euclid I.15](https://mathcs.clarku.edu/~djoyce/elements/bookI/propI15.html).

![Two intersecting lines with opposite angles alpha and beta and a shared adjacent angle gamma.](docs/assets/geometry/vertical-angles.svg)

The diagram gives `α + γ = 180` and `β + γ = 180`.
Both sums equal the same straight angle. Cancel the shared angle to get
`α = β`.

```lean
theorem vertical_angles (α β γ : Rat)
    (first_line : α + γ = 180)
    (second_line : β + γ = 180) : α = β := by
  apply Rat.add_right_cancel γ
  calc
    α + γ = 180 := first_line
    _ = β + γ := second_line.symm
```

`Rat` is Lean's type of rational numbers. `apply` uses the cancellation
theorem and leaves the equality of the two sums as the new goal.
The `calc` block proves that equality in two steps. `.symm` reverses an equality.
For an adjacent angle of 55 degrees, either opposite angle measures 125 degrees.

## 6. The angles of a triangle

Open [TriangleAngles.lean](LearnLean/Math/TriangleAngles.lean).
Draw a line through `A` parallel to the base `BC`.
The triangle has angles `α`, `β`, and `γ`. The new line forms angles
`δ` and `ε` beside the angle at `A`.

![Triangle ABC with a line through A parallel to BC. Alternate interior angles pair delta with beta and epsilon with gamma.](docs/assets/geometry/triangle-angles.svg)

Alternate interior angles give `δ = β` and `ε = γ`.
That geometric fact is described in [Euclid I.29](https://mathcs.clarku.edu/~djoyce/java/elements/bookI/propI29.html).
Along the straight line through `A`, the adjacent angles give
`δ + α + ε = 180`.

Substitute the equal base angles into that equation, then reorder the sum.
The result is `α + β + γ = 180`, one conclusion of
[Euclid I.32](https://aleph0.clarku.edu/~djoyce/elements/bookI/propI32.html).
Our diagram uses a parallel through the top vertex to illustrate this argument.

```lean
theorem triangle_angle_sum (α β γ δ ε : Rat)
    (straight : δ + α + ε = 180)
    (alternate_left : δ = β)
    (alternate_right : ε = γ) : α + β + γ = 180 := by
  calc
    α + β + γ = β + α + γ := by rw [Rat.add_comm α β]
    _ = δ + α + ε := by rw [alternate_left, alternate_right]
    _ = 180 := straight
```

Each named assumption records a fact used from the construction.
`Rat.add_comm` swaps two addends. The next step rewrites equal angles,
and the final step uses the straight-angle assumption.
The proof is a chain of equalities, with no induction or search over triangles.

The numeric example in the file adds 70, 50, and 60 degrees to get 180.
That calculation illustrates the formula. The theorem proves the stated
implication for all rational measures satisfying its assumptions.

## 7. An exterior angle

Open [ExteriorAngle.lean](LearnLean/Math/ExteriorAngle.lean).
Extend the side `BC` past `C`. The angle between `CA` and the extension
is the exterior angle `e`. It shares a straight angle with the interior
angle `γ`.

![Triangle ABC with BC extended to D. The exterior angle e at C is adjacent to gamma.](docs/assets/geometry/exterior-angle.svg)

The previous lesson gives `α + β + γ = 180`.
The extended side gives `γ + e = 180`.
Both sums equal the same measure, so cancellation gives `e = α + β`.
The exterior angle equals the sum of the two interior angles away from it.
The exterior-angle result also appears in [Euclid I.32](https://aleph0.clarku.edu/~djoyce/elements/bookI/propI32.html).

The Lean proof first uses `Rat.add_left_cancel γ`, then connects the
equalities with `calc`. The theorem `exterior_from_parallel` reuses the
triangle theorem from the preceding file to supply its angle-sum premise.

For example, interior angles of 70 and 50 degrees give an exterior angle
of 120 degrees. A remaining interior angle of 60 degrees agrees with the
straight-line relation. Both calculations appear in the checked output.

## 8. The original math exercises

The original [Exercises.lean](LearnLean/Exercises.lean) remains your workspace.
Its prompts are comments, so the file initially compiles without an unfinished proof.
Write your attempts inside its `LearnLean.Practice` namespace.

1. Define `triple`, evaluate it at four, and prove that it returns zero at zero.
2. Prove `succ_add` for the addition function from lesson 2.
3. Double every number in a list, then prove that its length stays unchanged.

The first exercise uses computation and `rfl`.
The other exercises practice induction on recursive inputs.
For practice without induction, try the changes suggested in lesson 4
or replace one of the angle proofs with an explicit equality chain.

## 9. Worked exercise answers

Open [Math/Solutions.lean](LearnLean/Math/Solutions.lean) after an attempt.
The file contains answers to all three original prompts, including a
successor-addition proof about our own addition function.
It keeps those answers in a separate namespace, so the original workspace
does not import them.

Compare each answer with your attempt and inspect its proof state one line
at a time. Different proofs can establish the same claim.
The site checks these answers and the original lessons during every build.
