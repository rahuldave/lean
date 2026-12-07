"""Check the Python translation boundary and demonstrate a rejected mutation."""

import ast
from pathlib import Path
import runpy
import shutil
import subprocess
import tempfile

from translate_python import SOURCE, TARGET, UnsupportedPython, translate


ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    """Check source parity, selected Python inputs, unsupported syntax, and a bug."""
    source = SOURCE.read_text()
    assert translate(source) == TARGET.read_text(), "The committed translation is stale."
    functions = runpy.run_path(str(SOURCE))
    for limit, requested in [(5, 3), (5, 8), (-4, -2), (-4, -9), (0, 0), (10**50, 10**60)]:
        result = functions["cap_to_limit"](limit, requested)
        assert result <= limit
        if requested <= limit:
            assert result == requested
    for number in [-10**50, -7, 0, 9, 10**50]:
        assert functions["add_two"](number) == number + 2
    unsupported = [
        "def f(x: int) -> int:\n    return abs(x)\n",
        "def f(x: int) -> int:\n    return x * x\n",
        "def f(x: int) -> int:\n    return True\n",
        "def f(x: int) -> int:\n    return missing\n",
        "def f(x: int) -> int:\n    if x <= 1:\n        return x\n",
        "def f(x: int) -> int:\n    while x <= 1:\n        x += 1\n    return x\n",
    ]
    for code in unsupported:
        try:
            translate(code)
        except UnsupportedPython:
            pass
        else:
            raise AssertionError("Unsupported syntax was silently accepted: " + ast.dump(ast.parse(code)))
    mutant = source.replace("return (number + 1) + 1", "return (number + 1) + 2")
    assert mutant != source
    model = (ROOT / "LearnLean/Verification/PythonModel.lean").read_text()
    generated = translate(mutant).replace("import LearnLean.Verification.PythonModel\n", "")
    proofs = (ROOT / "LearnLean/Verification/PythonVerification.lean").read_text()
    proofs = proofs.replace("import LearnLean.Verification.GeneratedPython\n", "")
    with tempfile.TemporaryDirectory(prefix="python-lean-mutation-") as folder:
        path = Path(folder) / "Mutation.lean"
        path.write_text(model + "\n" + generated + "\n" + proofs)
        lake = shutil.which("lake") or str(Path.home() / ".elan/bin/lake")
        result = subprocess.run([lake, "env", "lean", str(path)], cwd=ROOT, capture_output=True, text=True)
        assert result.returncode != 0 and "error:" in result.stdout, result.stdout + result.stderr
    print("Python source/model parity, finite examples, six rejected constructs, and a rejected +3 mutation passed.")


if __name__ == "__main__":
    main()
