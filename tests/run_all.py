"""Runs every tests/test_*.py against AutoSetup.lua and exits with 1 if one fails.

    pip install lupa
    python -I tests/run_all.py          # -v prints every test's output

Each test gets the addon file, and (except the two that bring their own stubs)
tests/test_bars.py, whose simulated WoW API the others reuse.
"""
import pathlib
import subprocess
import sys

here = pathlib.Path(__file__).resolve().parent
root = here.parent
addon = root / "AutoSetup.lua"
stubs = here / "test_bars.py"
OWN_STUBS = {"test_addon.py", "test_bars.py"}
verbose = "-v" in sys.argv

failed = []
for test in sorted(here.glob("test_*.py")):
    args = [sys.executable, "-I", str(test), str(addon)]
    if test.name not in OWN_STUBS:
        args.append(str(stubs))
    result = subprocess.run(args, cwd=root, capture_output=True, text=True, encoding="utf-8")
    ok = result.returncode == 0
    print(("ok      " if ok else "FAILED  ") + test.name)
    if verbose or not ok:
        print(result.stdout + result.stderr)
    if not ok:
        failed.append(test.name)

(root / "bodies.txt").unlink(missing_ok=True)  # written by test_addon.py for reading by hand
sys.exit(1 if failed else 0)
