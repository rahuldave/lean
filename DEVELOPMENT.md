# Build the documentation site

The website is built from `TUTORIAL.md`, `INSTALL.md`, the Lean sources,
and the files in `docs/`. Keep explanations in those source files.
The generated `_site/` directory is ignored by Git.
`MATH.md` supplies the original math track and the illustrated geometry lessons.

## Preview locally

Install Lean by following [the installation guide](INSTALL.md).
Use Python 3.11 or later for the site builder.
These terminal commands create a separate environment on macOS or Linux.

```sh
python3 -m venv .venv-docs
source .venv-docs/bin/activate
python -m pip install -r docs-requirements.txt
python scripts/build_site.py
python -m http.server 8000 --directory _site
```

Open `http://localhost:8000/` in a browser. Stop the preview server with
Control-C when you finish.

The builder checks the Lean project and runs the Python comparisons.
It also checks the Python source/model connection and the rejected-bug experiment
from chapter 6. Regenerate the model with `python3 scripts/translate_python.py --write`
after changing `examples/python_to_verify.py`.

It then compiles each completed browser example as a standalone Lean file
and captures its output. It also checks that the named proofs do not depend
on unfinished proofs.
A failure stops the build. The builder also checks local links in the generated site.

## Edit the course

| File | Purpose |
| --- | --- |
| `TUTORIAL.md` | Worked explanations, divided into numbered chapters. |
| `MATH.md` | Original math lessons, other proof methods, and diagram explanations. |
| `INSTALL.md` | Installation and troubleshooting. |
| `docs/SITE.md` | Home page and track introductions. |
| `docs/EXERCISES.md` | Exercise prompts and hints. |
| `docs/course.json` | Chapter order, starter code, and expressions to evaluate. |
| `docs/math.json` | The linked sequence of math lessons and their source files. |
| `LearnLean/Verification/Solutions.lean` | Answers, grouped by section comments for the site builder. |
| `docs/assets/` | Styles and browser interactions. |

The completed examples inline local imports so each runs as a single file.
The browser runner uses the official Lean web editor with project
`lean-v4.36.0`. The editor runs Lean code on the playground server.
GitHub Pages serves the documentation and the recorded build output.

## Publish

Push changes to the `main` branch of `rahuldave/lean`.
The GitHub Actions workflow checks the course, builds the pages, and
deploys the resulting artifact to GitHub Pages.

Check the repository's Actions tab for the build and deployment result.
The public site is [rahuldave.github.io/lean](https://rahuldave.github.io/lean/).
