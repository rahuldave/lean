"""Compile the course examples and render a static GitHub Pages site."""

from __future__ import annotations

import hashlib
import html
import json
from pathlib import Path
import posixpath
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from typing import Any
from urllib.parse import quote, unquote, urlsplit

import markdown
from pygments.formatters import HtmlFormatter


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "_site"
REPOSITORY = "https://github.com/rahuldave/lean"
PROJECT = "lean-v4.36.0"
CHAPTERS: list[dict[str, Any]] = json.loads((ROOT / "docs/course.json").read_text())
MATH_CHAPTERS: list[dict[str, Any]] = json.loads((ROOT / "docs/math.json").read_text())
LAKE = shutil.which("lake") or str(Path.home() / ".elan/bin/lake")


def command(
    arguments: list[str],  # Program and arguments, with no shell expansion.
) -> str:  # Captured standard output.
    """Run a required build command and surface any failure."""
    result = subprocess.run(arguments, cwd=ROOT, text=True, capture_output=True)
    if result.returncode:
        raise RuntimeError(result.stdout + result.stderr)
    return result.stdout.strip()


def sections(
    text: str,  # Markdown with second-level section headings.
) -> dict[str, str]:  # Section heading mapped to its body.
    """Split a document at its second-level headings."""
    parts = re.split(r"(?m)^## (.+)\n", text)
    return {parts[index]: parts[index + 1].strip() for index in range(1, len(parts), 2)}


def flatten(
    path: Path,  # Local Lean module to expand.
    seen: set[Path],  # Local modules already expanded in this example.
    imports: set[str],  # External imports retained at the top.
) -> str:  # Standalone source body with local imports expanded.
    """Inline local dependencies so the public web editor needs one file."""
    if path in seen:
        return ""
    seen.add(path)
    bodies: list[str] = []
    own: list[str] = []
    for line in path.read_text().splitlines():
        match = re.fullmatch(r"import ([\w.]+)", line)
        if not match:
            own.append(line)
        elif match[1].startswith("LearnLean"):
            dependency = ROOT / (match[1].replace(".", "/") + ".lean")
            bodies.append(flatten(dependency, seen, imports))
        else:
            imports.add(line)
    bodies.append("\n".join(own).strip())
    return "\n\n".join(body for body in bodies if body)


def solution_sections() -> dict[str, str]:
    """Read exercise answers directly from the checked Lean source."""
    source = (ROOT / "LearnLean/Verification/Solutions.lean").read_text()
    source = source.split("end LearnLean.Verification.Solutions")[0]
    parts = re.split(r"(?m)^-- SECTION: (\w+)\n", source)
    return {parts[index]: parts[index + 1].strip() for index in range(1, len(parts), 2)}


def exercise_source(
    chapter: dict[str, Any],  # Chapter metadata.
    completed: bool,  # Whether to include the worked answer.
    answers: dict[str, str],  # Checked answer sections.
) -> str:  # A standalone file ready for Lean.
    """Combine a worked lesson, an exercise, and executable observations."""
    imports = {"import Std"}
    body = flatten(ROOT / chapter["module"], set(), imports)
    task = answers[chapter["section"]] if completed else chapter["starter"]
    return (
        "\n".join(sorted(imports)) + "\n\n" + body + "\n\n"
        "namespace LearnLean.Verification.Solutions\n\n" + task + "\n\n"
        "end LearnLean.Verification.Solutions\n\n"
        "open LearnLean.Verification\n\n" + chapter["evaluate"]
    )


def proof_names(
    source: str,  # Standalone Lean source.
) -> list[str]:  # Fully qualified names of its theorems.
    """Find the named proofs for an unfinished-proof dependency audit."""
    namespaces: list[str] = []
    names: list[str] = []
    for line in source.splitlines():
        if match := re.match(r"namespace ([\w.]+)$", line):
            namespaces.append(match[1])
        elif re.match(r"end [\w.]+$", line):
            namespaces.pop()
        elif match := re.match(r"theorem (\w+)", line):
            names.append(".".join([*namespaces, match[1]]))
    return names


def check_example(
    code: str,  # Completed standalone source.
    label: str,  # File label for diagnostics.
) -> dict[str, Any]:  # Real output and audit details.
    """Compile a completed exercise and audit its named proofs."""
    names = proof_names(code)
    with tempfile.TemporaryDirectory(prefix="lean-site-") as folder:
        source = Path(folder) / f"{label}.lean"
        source.write_text(code)
        output = command([LAKE, "env", "lean", str(source)])
        if "warning:" in output:
            raise RuntimeError(f"Completed example has warnings: {label}\n{output}")
        source.write_text(code + "\n" + "\n".join(f"#print axioms {name}" for name in names))
        audit = command([LAKE, "env", "lean", str(source)])
        if "sorryAx" in audit:
            raise RuntimeError(f"Unfinished proof in {label}")
    return {"output": output, "proofs": len(names), "sha256": hashlib.sha256(code.encode()).hexdigest()}


def relative(
    target: str,  # Site-relative destination.
    current: str,  # Page being rendered.
) -> str:  # Link relative to the current page.
    """Keep every link valid under the /lean/ GitHub Pages prefix."""
    return posixpath.relpath(target, posixpath.dirname(current) or ".")


def rendered(
    text: str,  # Markdown body.
    current: str,  # Current site page.
) -> str:  # HTML with links adjusted for the site.
    """Render prose and link source files to the public repository."""
    result = markdown.markdown(text, extensions=["fenced_code", "tables", "toc", "codehilite"])

    def replace_link(match: re.Match[str]) -> str:
        """Resolve a Markdown link in the generated HTML."""
        target = html.unescape(match[1])
        if target.startswith(("https://", "http://", "#", "mailto:")):
            return match[0]
        path, _, fragment = target.partition("#")
        document = {"README.md": "index.html", "TUTORIAL.md": "tutorial.html", "INSTALL.md": "install.html", "MATH.md": "math/index.html"}
        destination = relative(document[path], current) if path in document else f"{REPOSITORY}/blob/main/{quote(path)}"
        if fragment:
            destination += "#" + fragment
        return f'href="{html.escape(destination, quote=True)}"'

    result = re.sub(r'href="([^"]+)"', replace_link, result)
    return re.sub(
        r'src="docs/assets/([^"]+)"',
        lambda match: f'src="{relative("assets/" + match[1], current)}"',
        result,
    )


def chapter_links(
    mode: str,  # Practice or completed track.
    current: str,  # Current page.
    active: int | None = None,  # Selected chapter, if any.
) -> str:  # Sidebar navigation.
    """Render the linked chapter sequence in the current track."""
    items = []
    for chapter in CHAPTERS:
        destination = relative(f'{mode}/{chapter["slug"]}.html', current)
        selected = ' aria-current="page"' if chapter["number"] == active else ""
        items.append(f'<a href="{destination}"{selected}><span>{chapter["number"]}</span>{html.escape(chapter["title"])}</a>')
    return "".join(items)


def page(
    title: str,  # Page title.
    body: str,  # Rendered page content.
    destination: str,  # Site-relative output path.
    mode: str = "practice",  # Sidebar track.
    active: int | None = None,  # Active chapter.
) -> None:
    """Write a complete accessible page with shared navigation."""
    url = lambda target: relative(target, destination)
    is_math = destination.startswith("math/")
    is_general = destination in {"index.html", "install.html"}
    if is_general:
        sidebar = "".join(
            f'<a href="{url(target)}"'
            + (' aria-current="page"' if destination == target else '')
            + f'>{label}</a>'
            for target, label in (
                ("index.html", "About Lean"),
                ("install.html", "Install Lean"),
                ("math/index.html", "Mathematics and geometry"),
                ("practice/index.html", "Software practice"),
                ("completed/index.html", "Software worked answers"),
            )
        )
        nav_label = "Start here"
        track_switch = ""
    elif is_math:
        sidebar = "".join(
            f'<a href="{url("math/" + item["slug"] + ".html")}"'
            + (' aria-current="page"' if item["number"] == active else '')
            + f'><span>{item["number"]}</span>{html.escape(item["title"])}</a>'
            for item in MATH_CHAPTERS
        )
        nav_label = "Math track"
        track_switch = f'<a class="selected" href="{url("math/index.html")}">Math overview</a>'
    else:
        sidebar = chapter_links(mode, destination, active)
        nav_label = "Software track"
        track_switch = f'<a href="{url("practice/index.html")}" class="{"selected" if mode == "practice" else ""}">Practice</a><a href="{url("completed/index.html")}" class="{"selected" if mode == "completed" else ""}">Completed</a>'
    track_navigation = f'<div class="track-switch">{track_switch}</div>' if track_switch else ""
    document = f'''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} · Learn Lean</title>
<meta name="description" content="Learn what Lean is, where it came from, and how to install it. Explore mathematical proofs, illustrated geometry, and software verification from Python.">
<link rel="stylesheet" href="{url('assets/site.css')}"><link rel="stylesheet" href="{url('assets/syntax.css')}">
<script src="{url('assets/site.js')}" defer></script></head>
<body><a class="skip" href="#main">Skip to content</a>
<header class="topbar"><a class="brand" href="{url('index.html')}"><span class="brand-mark">⊢</span>Learn Lean</a>
<nav aria-label="Main"><a href="{url('install.html')}">Install</a><a href="{url('math/index.html')}">Math</a><a href="{url('practice/index.html')}">Software</a><a href="{REPOSITORY}">GitHub</a>
<button class="menu-button" type="button" aria-expanded="false" aria-controls="sidebar">{'Menu' if is_general else 'Chapters'}</button></nav></header>
<div class="layout"><aside id="sidebar"><p class="nav-label">{nav_label}</p>
{track_navigation}
<nav class="chapter-nav" aria-label="Chapters">{sidebar}</nav>
<div class="sidebar-note"><a href="{url('math/index.html')}">Math and geometry</a><br><a href="{url('practice/index.html')}">Software verification</a><br>Lean 4.36.0.<br>No Mathlib required.</div></aside>
<main id="main">{body}<footer>Source and proofs are available on <a href="{REPOSITORY}">GitHub</a>. Built with Lean 4.36.0.</footer></main></div></body></html>'''
    output = OUT / destination
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(document)


def sequence(
    number: int,  # Current chapter.
    mode: str,  # Current track.
    current: str,  # Current page path.
) -> str:  # Previous and next chapter links.
    """Connect adjacent chapters without losing the selected track."""
    links = []
    if number:
        previous = CHAPTERS[number - 1]
        destination = relative(f'{mode}/{previous["slug"]}.html', current)
        links.append(f'<a href="{destination}">Previous: {html.escape(previous["title"])}</a>')
    else:
        links.append(f'<a href="{relative("install.html", current)}">Installation</a>')
    if number + 1 < len(CHAPTERS):
        following = CHAPTERS[number + 1]
        destination = relative(f'{mode}/{following["slug"]}.html', current)
        links.append(f'<a href="{destination}">Next: {html.escape(following["title"])}</a>')
    else:
        links.append(f'<a href="{relative(f"{mode}/index.html", current)}">Return to the track overview</a>')
    return '<nav class="sequence" aria-label="Chapter sequence">' + "".join(links) + "</nav>"


def workbench(
    code: str,  # Standalone code, including the exercise.
    filename: str,  # Download filename.
    current: str,  # Current page.
    completed: bool,  # Whether this is the checked answer.
    result: dict[str, Any],  # Actual compilation output.
    lesson: bool = False,  # Whether the source is a worked math lesson.
) -> str:  # Editor, runner, and any checked output.
    """Offer a browser editor while distinguishing unfinished and checked work."""
    download = relative(f"downloads/{filename}", current)
    link = f"https://live.lean-lang.org/#project={PROJECT}&code={quote(code, safe='')}"
    checked_label = "Checked lesson" if lesson else "Checked answer"
    payload = json.dumps({"code": code, "filename": filename, "completed": completed, "checkedLabel": checked_label, "jumpMarker": "namespace LearnLean.Practice" if current.startswith("math/") else "namespace LearnLean.Verification.Solutions"}, ensure_ascii=False).replace("<", "\\u003c")
    label = "Run the lesson" if lesson else ("Completed exercise" if completed else "Your exercise")
    state = f'<span class="status verified">{checked_label}</span>' if completed else '<span class="status pending">Not yet done</span>'
    instructions = "The editor contains the complete lesson. Edit it, then run the file to check your changes." if lesson else "The editor includes the worked lesson and the exercise at the end. Edit the exercise, then run the complete file."
    jump_button = '' if lesson else '<button type="button" id="jump-exercise">Jump to exercise</button>'
    checked = ""
    if completed:
        proof_note = (
            f'Its {result["proofs"]} named proofs have no unfinished-proof dependencies.'
            if result["proofs"] else 'The example checks passed; this chapter has no named theorems.'
        )
        checked = f'''<section class="checked-output"><h2>Output from the checked run</h2>
<p>This output is from the original completed file, compiled with Lean 4.36.0. {proof_note}</p>
<pre><code>{html.escape(result['output'] or 'All checks passed. This example produced no output.')}</code></pre>
<p class="fine-print">Source fingerprint: <code>{result['sha256'][:16]}</code></p></section>'''
    return f'''<section class="workbench" aria-label="Lean editor"><div class="workbench-heading"><h2>{label}</h2>{state}</div>
<p>{instructions}</p>
<label for="lean-editor">Standalone Lean source</label><textarea id="lean-editor" spellcheck="false" autocomplete="off" autocapitalize="off" wrap="off">{html.escape(code)}</textarea>
<script id="lean-source" type="application/json">{payload}</script>
<div class="editor-actions"><button type="button" id="run-code" class="primary">Run in this page</button>{jump_button}
<a id="open-lean" href="{html.escape(link, quote=True)}" target="_blank" rel="noopener">Open in Lean web editor</a>
<a id="download-code" href="{download}" download>Download .lean</a><button type="button" id="reset-code">Reset code</button></div>
<p class="editor-message" id="editor-message" role="status">{'This answer was checked during the site build.' if completed else 'Starter proofs may contain sorry. A warning about sorry means the proof is still unfinished.'}</p>
<div id="live-runner" class="live-runner" hidden></div></section>{checked}'''


def validate_links() -> None:
    """Reject missing local HTML pages, assets, and downloads."""
    count = 0
    for page_path in OUT.rglob("*.html"):
        for target in re.findall(r'(?:href|src)="([^"]+)"', page_path.read_text()):
            address = urlsplit(html.unescape(target))
            if address.scheme or address.netloc or not address.path:
                continue
            destination = (page_path.parent / unquote(address.path)).resolve()
            if not destination.is_file():
                raise RuntimeError(f"Broken link from {page_path}: {target}")
            count += 1
    print(f"Validated {count} local site links.")


def build_math(
    report: dict[str, Any],  # Shared report of checked examples.
) -> None:
    """Publish original math lessons and new illustrated proof examples."""
    source = (ROOT / "MATH.md").read_text()
    explanations = sections(source)
    introduction = source.split("## 1.")[0]
    overview = rendered(introduction, "math/index.html") + '<ol class="track-list">'
    report["math"] = {}
    for index, chapter in enumerate(MATH_CHAPTERS):
        slug = chapter["slug"]
        current = f"math/{slug}.html"
        overview += f'<li><a href="{slug}.html"><span>{chapter["number"]}. {html.escape(chapter["title"])}</span><small>{"Workspace" if chapter.get("exercise") else "Checked lesson and output"}</small></a></li>'
        imports: set[str] = set()
        body = flatten(ROOT / chapter["module"], set(), imports)
        code = ("\n".join(sorted(imports)) + "\n\n" + body + "\n").lstrip()
        result = check_example(code, "math-" + slug)
        report["math"][slug] = result
        filename = f"math-{slug}.lean"
        (OUT / "downloads" / filename).write_text(code)
        explanation = next(value for heading, value in explanations.items() if heading.startswith(f'{chapter["number"]}.'))
        content = f'<p class="eyebrow">Math track / Lesson {chapter["number"]}</p><h1>{html.escape(chapter["title"])}</h1>'
        content += rendered(explanation, current)
        if chapter["number"] in (5, 6, 7):
            content += '<div class="scope-note"><h2>What Lean checks</h2><p>The proof uses rational angle measures and the geometric equalities stated as assumptions. It checks the angle reasoning from those facts. It does not derive those facts from a point-and-line model of the plane.</p></div>'
        completed = not chapter.get("exercise", False)
        content += workbench(code, filename, current, completed, result, lesson=completed)
        previous = "index.html" if not index else MATH_CHAPTERS[index - 1]["slug"] + ".html"
        following = "index.html" if index + 1 == len(MATH_CHAPTERS) else MATH_CHAPTERS[index + 1]["slug"] + ".html"
        content += f'<nav class="sequence" aria-label="Math lesson sequence"><a href="{previous}">Previous</a><a href="{following}">{"Math overview" if index + 1 == len(MATH_CHAPTERS) else "Next lesson"}</a></nav>'
        page(chapter["title"], content, current, active=chapter["number"])
        print(f'Checked math/{slug}: {result["proofs"]} named proofs.')
    page("Math and simple geometry", overview + '</ol>', "math/index.html")


def main() -> None:
    """Verify the tutorial first, then produce all public site pages."""
    print(command([sys.executable, "scripts/translate_python.py", "--check"]))
    print(command([LAKE, "build"]))
    print(command([sys.executable, "scripts/check_python_model.py"]))
    print(command([sys.executable, "examples/python_reference.py"]))
    OUT.mkdir(exist_ok=True)
    (OUT / "assets").mkdir(exist_ok=True)
    (OUT / "downloads").mkdir(exist_ok=True)
    shutil.copyfile(ROOT / "docs/assets/site.css", OUT / "assets/site.css")
    shutil.copyfile(ROOT / "docs/assets/site.js", OUT / "assets/site.js")
    shutil.copytree(ROOT / "docs/assets/geometry", OUT / "assets/geometry", dirs_exist_ok=True)
    (OUT / "assets/syntax.css").write_text(HtmlFormatter(style="friendly").get_style_defs(".codehilite"))
    (OUT / ".nojekyll").touch()
    prose = sections((ROOT / "TUTORIAL.md").read_text())
    tasks = sections((ROOT / "docs/EXERCISES.md").read_text())
    copy = sections((ROOT / "docs/SITE.md").read_text())
    answers = solution_sections()
    report: dict[str, Any] = {"lean": PROJECT, "built_at": datetime.now(timezone.utc).isoformat(), "chapters": {}}
    for chapter in CHAPTERS:
        number = chapter["number"]
        lesson = next(body for heading, body in prose.items() if heading.startswith(f"{number}."))
        task = next(body for heading, body in tasks.items() if heading.startswith(f"{number}."))
        completed_code = exercise_source(chapter, True, answers)
        result = check_example(completed_code, chapter["slug"])
        report["chapters"][chapter["slug"]] = result
        print(f'Checked {chapter["slug"]}: {result["proofs"]} named proofs.')
        for mode in ("practice", "completed"):
            completed = mode == "completed"
            current = f'{mode}/{chapter["slug"]}.html'
            code = completed_code if completed else exercise_source(chapter, False, answers)
            filename = f'{chapter["slug"]}-{mode}.lean'
            (OUT / "downloads" / filename).write_text(code)
            opposite = "practice" if completed else "completed"
            switch = relative(f'{opposite}/{chapter["slug"]}.html', current)
            body = f'<p class="eyebrow">Chapter {number} / {mode.capitalize()}</p><h1>{html.escape(chapter["title"])}</h1>'
            body += f'<p class="mode-link"><a href="{switch}">Switch to the {opposite} version</a></p>'
            body += '<p><a href="#worked-lesson">Read the worked lesson</a>, then try the exercise below.</p>'
            body += '<section class="exercise-prompt"><h2>The exercise</h2>' + rendered(task, current) + '</section>'
            body += workbench(code, filename, current, completed, result)
            body += '<article class="lesson" id="worked-lesson"><h2>The worked lesson</h2>' + rendered(lesson, current) + '</article>'
            body += sequence(number, mode, current)
            page(chapter["title"], body, current, mode, number)
    home_copy = (ROOT / "docs/SITE.md").read_text().split("\n## Practice track\n", 1)[0]
    intro, overview = home_copy.split("\n## ", 1)
    home = '<div class="hero"><p class="eyebrow">Mathematics and software verification</p>' + rendered(intro, "index.html")
    home += '<div class="hero-actions"><a class="button primary" href="math/index.html">Explore mathematics</a><a class="button primary" href="practice/index.html">Explore software verification</a><a class="button" href="install.html">Install Lean</a></div></div>'
    home += rendered("## " + overview, "index.html")
    page("Start here", home, "index.html")
    for mode, heading in (("practice", "Practice track"), ("completed", "Completed track")):
        current = f"{mode}/index.html"
        body = f'<p class="eyebrow">The course</p><h1>{heading}</h1>' + rendered(copy[heading], current)
        body += '<ol class="track-list">'
        for chapter in CHAPTERS:
            destination = f'{chapter["slug"]}.html'
            badge = "Checked answer and output" if mode == "completed" else "Exercise to complete"
            body += f'<li><a href="{destination}"><span>{chapter["number"]}. {html.escape(chapter["title"])}</span><small>{badge}</small></a></li>'
        page(heading, body + '</ol>', current, mode)
    page("Installation", rendered((ROOT / "INSTALL.md").read_text(), "install.html"), "install.html")
    page("Full tutorial", rendered((ROOT / "TUTORIAL.md").read_text(), "tutorial.html"), "tutorial.html")
    build_math(report)
    (OUT / "results.json").write_text(json.dumps(report, indent=2))
    validate_links()
    print(f"Built {len(list(OUT.rglob('*.html')))} pages in {OUT}.")


if __name__ == "__main__":
    main()
