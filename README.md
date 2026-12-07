# Learn Lean through mathematics and software

Lean is an open source proof assistant and functional programming language.
This project teaches you to write mathematical proofs and verify programs
with Lean 4.36.0 and its bundled libraries. It includes lessons, checked
examples, exercises, and worked answers, with no Mathlib or other external
Lean packages.

Start with the [published course](https://rahuldave.github.io/lean/) for an
introduction to Lean, its origins, installation, and the two learning paths.
The lesson pages include browser editors and checked output.
For a new computer, follow the [installation instructions](INSTALL.md).

- [Mathematics and geometry](MATH.md) introduces calculations, equalities,
  induction, and other proof methods. Illustrated angle arguments prove
  conclusions from explicit assumptions, with exercises and worked answers.
- [Software verification from Python](TUTORIAL.md) introduces functional
  programming, contracts, lists, stacks, refactoring, and state machines.
  The final chapter connects restricted Python source to a Lean model.

## Open and run the project

Open the cloned folder in VS Code with the Lean 4 extension.

```sh
cd lean
code .
```

After installation, Lake builds projects, and Elan selects the Lean version
recorded in `lean-toolchain`.
If this terminal cannot find `lean`, load the installed environment.

```sh
source "$HOME/.elan/env"
```

Check all Lean examples, proofs, and worked answers with `lake build`.
Run the small demonstration program with `lake exe learn-lean`.

```sh
lake build
lake exe learn-lean
python3 examples/python_reference.py
```

The Python command needs Python 3.10 or later and no external packages.
It runs example tests of Python counterparts. The formal proofs concern
the Lean implementations.

## Follow the software track

| Chapter | Companion file | What you learn |
| --- | --- | --- |
| 0 | [FunctionalBasics.lean](LearnLean/Verification/FunctionalBasics.lean) | Functions as values, immutable data, patterns, recursion, and explicit failure. |
| 1 | [Contracts.lean](LearnLean/Verification/Contracts.lean) | Preconditions, postconditions, and specifications that miss bugs. |
| 2 | [ListPrograms.lean](LearnLean/Verification/ListPrograms.lean) | Strengthen the specification of the original list example. |
| 3 | [Stack.lean](LearnLean/Verification/Stack.lean) | Prove the behavior of successful and unsuccessful stack operations. |
| 4 | [Refactoring.lean](LearnLean/Verification/Refactoring.lean) | Prove that two implementations return the same result. |
| 5 | [StateMachine.lean](LearnLean/Verification/StateMachine.lean) | Preserve a capacity invariant across any finite event history. |
| 6 | [PythonVerification.lean](LearnLean/Verification/PythonVerification.lean) | Connect a restricted Python program to a Lean semantic model and check its contracts. |

Write your work in [the software exercises](LearnLean/Verification/Exercises.lean).
Read [the worked answers](LearnLean/Verification/Solutions.lean) after an attempt.
Compare familiar code in [the Python examples](examples/python_reference.py).
Chapter 6 adds [Python source to verify](examples/python_to_verify.py) and a
restricted translator. It also explains what remains trusted in that connection.

## Use the original lessons as background

[Lesson 1](LearnLean/Lesson01.lean) introduces definitions and `rfl`.
[Lesson 3](LearnLean/Lesson03.lean) introduces list recursion and induction.
The tutorial explains these ideas again in a software setting.
[Lesson 2](LearnLean/Lesson02.lean), which builds addition, is optional for this track.
The original [math exercises](LearnLean/Exercises.lean) remain available too.

To check an individual chapter, run this command.

```sh
lake env lean LearnLean/Verification/Contracts.lean
```

See [the site build instructions](DEVELOPMENT.md) to rebuild or preview the website.
