# Reproduction tools

Run from the repository root:

```sh
python3 tools/reproduce.py test
python3 tools/reproduce.py core
python3 tools/reproduce.py census --size 8
```

The shared command forwards census flags to the existing model-specific tool. Add `--build` for Lean checking, and use `census --help` for the supported options. See the [reproduction guide](../docs/README.md) for the exact scope. This command does not turn a partial proof or a simulation into a numerical theorem.
