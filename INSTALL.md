# Install Lean and the lessons

Both the mathematics and software lessons use Lean 4.36.0 and its bundled
standard library. Mathlib is not required. You can read the lessons and
checked output on the website, or install the project to edit and check
proofs locally.

## Choose how to work

VS Code is optional. Lean checks the same source files regardless of the editor.

| Choice | What it gives you |
| --- | --- |
| Browser | Use the course pages to edit and run a standalone example without a local editor. |
| Any text editor and Rex | Save a `.lean` file, then check it with `lake env lean` in the terminal. |
| [Neovim with lean.nvim](https://github.com/Julian/lean.nvim) | Edit code and inspect live proof goals inside Neovim. |
| [Emacs with lean4-mode](https://github.com/leanprover-community/lean4-mode) | Edit Lean 4 files with language-server and proof-state support. |
| VS Code with Lean 4 | Use the extension's setup guide and Infoview panel. |

For a terminal workflow, install Elan with the command-line instructions below.
Open a file in your preferred editor, save it, and run these commands from
the project folder.

```sh
lake env lean LearnLean/Lesson01.lean
lake build
```

The terminal reports calculations and errors after each check. An editor
integration additionally shows the proof goal at your cursor as you work.
Follow each plugin's own setup guide for its current editor requirements.

## Install Lean through VS Code

The editor setup works on macOS, Linux, and Windows.

1. Install [Git](https://git-scm.com/downloads) and [VS Code](https://code.visualstudio.com/).
2. Open the Extensions panel in VS Code.
3. Install **Lean 4**, published by **leanprover**, with identifier `leanprover.lean4`.
4. Follow the extension's setup guide to install Elan and Lean.

Elan manages Lean versions. Lake is the build tool included with Lean.
The project's `lean-toolchain` file selects version 4.36.0 when you open
or build the project. Another project's Lean version can coexist with it.

If the setup guide does not open, create a file named `Test.lean`.
Then use the Lean menu marked `∀` to open its documentation and setup guide.
The [official installation page](https://lean-lang.org/install/) describes
the editor setup, and the [manual guide](https://lean-lang.org/install/manual/)
covers platform-specific alternatives.

### Command-line alternative for macOS and Linux

If you prefer a terminal installation, first check that Git and curl are available.

```sh
git --version
curl --version
```

On macOS, running `git --version` may prompt you to install Apple's command-line tools.
On Ubuntu or Debian, install missing tools with `sudo apt install git curl`.

Install Elan with the official installer, then load its environment.

```sh
curl --proto '=https' --tlsv1.2 -fsSL https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --default-toolchain none
source "$HOME/.elan/env"
```

This command installs the version manager. The project build below downloads
the pinned Lean toolchain on first use. Keep the editor extension if you
want interactive proof feedback.

On Windows, use the VS Code setup above or the Windows section of the
official manual guide. The `source` command in these instructions is for
Unix shells, not PowerShell.

## Get the project

Open a new terminal, then clone the repository.

```sh
git clone https://github.com/rahuldave/lean.git
cd lean
lake build
```

The first build may take time while Lean downloads. The project has no
external Lean packages to fetch. A successful build ends with
`Build completed successfully`.

If you choose VS Code, open the whole project folder. If `code` is available,
you can use it from the terminal.

```sh
code .
```

You can also choose **File**, then **Open Folder**, and select
the cloned `lean` folder in VS Code.
Open `LearnLean/Lesson01.lean` to start the math track, or
`LearnLean/Verification/FunctionalBasics.lean` to start the software track.

## Check the installation

Run these commands inside the project folder.

```sh
lean --version
lake build
lake exe learn-lean
lake env lean LearnLean/Verification/Contracts.lean
```

The version command should report Lean 4.36.0. The demonstration program
prints results including `capRequest 5 8 = 5` and
`reverseFast [1, 2, 3] = [3, 2, 1]`.
The final command checks one chapter. Successful proof checking can produce
no terminal output, so silence with a successful exit is expected there.

## Run the optional Python comparisons

The Python examples need Python 3.10 or later and no external packages.
On macOS or Linux, run these commands.

```sh
python3 --version
python3 examples/python_reference.py
```

On Windows with the Python launcher, use these commands instead.

```powershell
py --version
py examples/python_reference.py
```

The examples print a confirmation after their checks pass. They help you
compare familiar Python with Lean. The formal proofs cover the Lean versions.

## Fix common setup problems

| Symptom | What to check |
| --- | --- |
| `lean` or `lake` is missing | Open a new terminal after installation. On macOS or Linux, run `source "$HOME/.elan/env"`. |
| A local module cannot be found | Open the folder containing `lakefile.toml`, and run `lake build` there. |
| A direct `lean` command cannot find project imports | Use `lake env lean` followed by the file path. |
| Infoview is missing or stale | Open a `.lean` file, then use the command palette to restart the Lean server. |
| A proof contains `sorry` | The proof is unfinished even if Lean only reports a warning. |

Continue with lesson 1 of [mathematics and geometry](MATH.md),
or chapter 0 of [software verification from Python](TUTORIAL.md).
