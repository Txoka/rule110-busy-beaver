#!/usr/bin/env python3
"""Exercise the actual Lean kernel on accepted and rejected generated fixtures."""
import shutil
import subprocess
import uuid

from generate_window_lean import GEN, ROOT, generate


def main():
    suffix = uuid.uuid4().hex[:12]
    positive, negative = f"WindowSmoke{suffix}", f"WindowBad{suffix}"
    data = {
        "width": 14,
        "period": 1,
        "table": [["0" * 14]],
        "entries": [{"machine": ["0", "", "0"], "time": 4, "phase": 0}],
        "links": [{"source": ["00", "", "0"], "time": 0,
                   "target": ["0", "", "0"], "targetTime": 1, "shift": 1}],
    }

    def build(module, target):
        return subprocess.run(
            ["lake", "build", f"Rule110.GeneratedWindows.{module}.{target}"],
            cwd=ROOT / "lean", text=True, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )

    try:
        generate(data, positive, 64, 2)
        good = build(positive, "Verified")
        print(good.stdout)
        if good.returncode or "seedlink0Source_nonhalting" not in good.stdout:
            raise RuntimeError("expected both generated theorems to build")
        # A certificate accepting a halt-word prefix must be rejected.
        data["table"][0].append("01101001101000")
        generate(data, negative, 64, 2)
        bad = build(negative, "CheckP00")
        if not bad.returncode or "proved that the proposition" not in bad.stdout or "is false" not in bad.stdout:
            raise RuntimeError("expected Lean to reject the unsafe table:\n" + bad.stdout)
        print("Lean accepted both test theorems and rejected the unsafe certificate.")
    finally:
        for folder in (positive, negative):
            shutil.rmtree(GEN / folder, ignore_errors=True)


if __name__ == "__main__":
    main()
