"""Expose the native simulator regression through shared unittest discovery."""

from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]


class NativeRunnerTests(unittest.TestCase):
    def test_against_scalar_and_retained_census(self):
        subprocess.run(
            [sys.executable, "search/test_rule110_c.py"], cwd=ROOT, check=True
        )


if __name__ == "__main__":
    unittest.main()
