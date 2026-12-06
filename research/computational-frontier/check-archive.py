"""Check that the size-10 frontier listed for the replay is the censused frontier."""
import json
from pathlib import Path
import sys


def require(condition, error):
    if not condition:
        raise ValueError(error)


def compare(raw, growth, frontier):
    def key(row):
        m = row["machine"]
        require(
            isinstance(m, list)
            and len(m) == 3
            and m[0] and m[2]
            and all(isinstance(s, str) and not (set(s) - {"0", "1"}) for s in m)
            and sum(map(len, m)) == 10,
            "invalid size-10 description",
        )
        return tuple(m)

    raw_keys = {key(r) for r in raw}
    require(len(raw_keys) == len(raw) == 46080, "incomplete raw size-10 census")
    halt = [r for r in raw if r["kind"] == "halt"]
    cycle = [r for r in raw if r["kind"] == "cycle"]
    open_keys = {key(r) for r in raw if r["kind"] == "unresolved"}
    require(
        len(halt) == 37770
        and len(halt) + len(cycle) + len(open_keys) == len(raw)
        and all(type(r["t"]) is int and r["t"] >= 0 for r in halt)
        and max(r["t"] for r in halt) == 1099
        and all(type(r["period"]) is int and r["period"] > 0 for r in cycle),
        "unexpected raw size-10 census",
    )

    growth_keys = {key(r) for r in growth}
    require(
        len(growth_keys) == len(growth) and growth_keys == open_keys,
        "size-10 growth records do not match raw undecided cases",
    )
    final_open = {key(r) for r in growth if r["proof"] is None}
    require(
        all(
            r["proof"] is None
            or r["proof"]["kind"] == "growing_word"
            and type(r["proof"]["period"]) is int and r["proof"]["period"] > 0
            for r in growth
        ),
        "invalid size-10 growing-word record",
    )
    replay_keys = {key(r) for r in frontier}
    require(
        all(r["kind"] == "unresolved" for r in frontier)
        and len(replay_keys) == len(frontier) == 1019 and replay_keys == final_open,
        "size-10 replay is not the exact archived frontier",
    )


if __name__ == "__main__":
    data = Path(sys.argv[1])
    compare(*(json.loads((data / name).read_text())["rows"] for name in (
        "size_10.json", "ca_growth_10.json", "ca_deep_all_10.json"
    )))
    print("Archive audit: all 1,019 size-10 open descriptions match the replay frontier.")
