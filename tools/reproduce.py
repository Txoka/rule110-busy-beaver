#!/usr/bin/env python3
"""Shared entry point for the companion Busy Beaver verification artifacts."""

from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
CENSUS = ["tools/generate_census_proof.py"]
CORE = [sys.executable, "tools/build_proofs.py"]
CORE_DIR = ROOT

HELP = """Usage: python3 tools/reproduce.py COMMAND [OPTIONS]

  test       Run small computational regression tests.
  core       Build the shipped numerical Lean theorems and axiom audit.
  census     Forward options to the model's census proof generator.

Examples:
  python3 tools/reproduce.py test
  python3 tools/reproduce.py census --size 8 --build
  python3 tools/reproduce.py census --help

Census source generation alone does not establish a theorem.
"""


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(HELP, end="")
        return 0
    command, *args = argv
    if command == "test" and not args:
        cmd = [sys.executable, "-m", "unittest", "discover", "-s", "tests", "-v"]
        cwd = ROOT
    elif command == "core" and not args:
        cmd, cwd = CORE, CORE_DIR
    elif command == "census":
        cmd, cwd = [sys.executable, *CENSUS, *args], ROOT
    else:
        print(HELP, end="", file=sys.stderr)
        return 2
    try:
        result = subprocess.run(cmd, cwd=cwd)
    except FileNotFoundError as e:
        print(f"Required executable not found: {e.filename}", file=sys.stderr)
        return 127
    return result.returncode if result.returncode >= 0 else 128 - result.returncode


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
