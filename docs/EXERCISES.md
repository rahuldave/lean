# Software verification exercises

## 0. Functional programming

Use `applyTwice` with a lambda that adds three to its input. Start at four
and predict the result before evaluating it.

Use `mapNumbers` to triple every element of `[1, 2, 3]`.
Evaluate `firstOr 99 [0]` and explain why it differs from `firstOr 99 []`.

Hint: `fun n => ...` creates a function, and `#eval` displays a value.

## 1. Request contracts

Prove that `capRequest limit requested` never exceeds `requested`.
The worked lesson already establishes the separate bound on `limit`.

Hint: unfold `Contracts.capRequest`, split the conditional, and use
`omega` to solve the arithmetic goals. The assumption in each branch tells
you which comparison holds.

## 2. List programs

Implement `doubleEvery`, which doubles each natural number in a list.
Then prove that the output has the same length as the input.

The starter currently leaves each element unchanged. Fix the implementation
and replace the unfinished proof.

Hint: match the empty and nonempty cases. Use list induction for the proof.
For a stronger follow-up, specify the values as well as the length.

## 3. A safe stack

Implement `peek`, which returns the top element without removing it.
An empty stack should produce `none`.
Prove that peeking after pushing returns the pushed value, and prove the
empty case too.

Hint: inspect the shape of the list. A correct implementation makes both
proofs reduce with `rfl`.

## 4. A verified refactor

Prove that applying `reverseFast` twice returns the original list.
Use the equivalence theorem from the worked lesson.

Hint: first prove how `reverseSlow` handles an appended pair of lists.
Use that result to prove the double-reversal property for `reverseSlow`,
then transfer it to `reverseFast`. This exercise needs intermediate lemmas.

## 5. An invariant over time

Implement `drain` by setting occupancy to zero while preserving capacity.
Prove that the resulting state is valid without assuming that the original
state was valid. Also prove that capacity stays unchanged.

The starter returns its input unchanged. It preserves capacity but cannot
guarantee a valid result for an invalid input.

Hint: zero is at most every natural number. The capacity claim should
follow by reduction after you implement the record update.

## 6. Verifying a Python program

Prove that the generated model of `cap_to_limit` never exceeds `requested`.
The worked lesson already proves the other bound on `limit`.

Hint: use `change` to expose the conditional, then split its branches.
The theorem concerns the specified model of the supported Python subset.
It does not establish correctness of arbitrary Python code or the translator itself.
