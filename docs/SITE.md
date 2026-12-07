# Learn Lean

Lean is an open source proof assistant and functional programming language.
You can write mathematical statements, build programs, and give proofs that
Lean checks. This course introduces Lean through mathematics and software
verification, with separate lessons for each path.

## What Lean does

A proof assistant helps you express a claim precisely and check its proof.
You supply definitions, assumptions, and a sequence of logical steps.
Lean tracks what remains to prove, and its small checking core, called the
kernel, checks the finished proof.
The [official Lean overview](https://lean-lang.org/) describes both its
programming and proof features.

In mathematics, a claim might say that addition is associative, so regrouping
the terms leaves the sum unchanged.
In software, a claim might say that reversing a list preserves its length.
A proof can cover every input allowed by the statement, while example tests
check selected inputs. The statement and its assumptions determine what the
proof establishes.

## How Lean came about

Leonardo de Moura started Lean at Microsoft Research in 2013.
The project aimed to combine interactive proof development with automated
tools for finding proofs, while checking the resulting arguments.
It was designed for both mathematics and reasoning about complex systems.
The official book, [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Introduction/#about-lean),
describes that origin and the system's goals.

The lessons here use Lean 4, the current generation of the language.
The wider Lean community also develops Mathlib, a library of mathematical
definitions and proofs. These introductory lessons use Lean 4.36.0 and its
bundled libraries, so you do not need to install Mathlib.

## Install Lean or try it in your browser

You can edit and run the examples in a browser from the lesson pages.
Select **Run in this page** to use the official Lean web editor.
You do not need a local installation for that route.

For a local installation, follow these steps.

1. Install [Git](https://git-scm.com/downloads) and [VS Code](https://code.visualstudio.com/).
2. In VS Code, install the **Lean 4** extension published by **leanprover**.
3. Follow the extension's setup guide to install Lean through Elan, its version manager.
4. Clone this course and build its examples with the commands below.

```sh
git clone https://github.com/rahuldave/lean.git
cd lean
lake build
```

Lake is Lean's build tool. The project's `lean-toolchain` file selects
Lean 4.36.0, and Elan downloads that version on first use.
Open the cloned folder in VS Code to see proof goals as you work.
The [installation guide](INSTALL.md) covers terminal installation, other
editors, Windows, and setup problems.
These steps follow the [official installation guide](https://lean-lang.org/install/).

## Choose a learning path

### [Mathematics and geometry](MATH.md)

Start here to learn how to write and check mathematical arguments.
The lessons begin with calculations and equalities, then prove facts about
addition and lists by induction. Later lessons introduce direct proofs,
case analysis, rewriting, contradiction, and other proof methods.

The geometry lessons include diagrams and proofs about vertically opposite
angles, the angle sum of a triangle, and exterior angles.
They prove relations between rational angle measures from stated geometric
assumptions. They do not build a model of the plane from points and lines.
The track includes an exercise workspace and worked answers.

### [Software verification from Python](TUTORIAL.md)

Start here if you know Python and want to prove claims about programs.
The course introduces functional programming. It then covers contracts for
inputs and outputs, list transformations, stack operations, equivalent
implementations, and a state machine that stays within its capacity.

The final chapter connects a restricted Python program to a Lean model and
checks its contracts. It explains which parts of that connection remain
trusted. The earlier proofs concern the Lean programs, and the Python
comparisons use example tests.

The software course has practice pages with exercises and completed pages
with worked answers and recorded output. You can switch between versions
of each chapter. The linked tutorial above also gives the full course as
one page.

## How to use the lessons

Choose either path and follow its linked lesson sequence.
Attempt the exercises before reading the worked answers.
Each lesson has a browser editor, downloadable Lean code, and output from
a checked build where the example produces output.

An exercise can contain `sorry`, which marks an unfinished proof.
Lean may accept it with a warning. Replace every `sorry` and check the
result before treating the exercise as complete.

## Practice track

Work through the chapters in order. Each chapter combines a worked lesson
with an exercise that you complete yourself. The editor includes the
definitions needed for that exercise, so the code can run as a single file.

Select **Run in this page** to load your code in the official Lean web
editor below it. The web editor checks your code on its server and shows
results and proof goals. You can also open it in a separate tab.

A starter can contain `sorry`, which marks an unfinished proof. Lean may
accept that file with a warning. Replace every `sorry` and check the
result before treating your exercise as complete.

Your draft is saved in this browser when local storage is available.
The completed track has answers and output from a checked build.

## Completed track

Read the worked lessons, exercise answers, and results together.
Every completed chapter is compiled with Lean 4.36.0 when this site is
built. The displayed output comes from that run. The builder also checks
that the named proofs do not depend on unfinished proofs.

Use **Run in this page** to edit a completed example and inspect the
results yourself. Use the practice track when you want to attempt an
exercise before reading its answer.

The Python comparisons run finite example tests. The formal proofs concern
the Lean implementations. The state-machine chapter models sequential
occupancy changes and states the limits of that model.
