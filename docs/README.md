# Artifact documentation

Start with the [repository README](../README.md) for the numerical results and exact proof status. See the [release checklist](RELEASE_CHECKLIST.md) before distributing the artifact.

## Common entry points

```sh
python3 tools/reproduce.py test
python3 tools/reproduce.py core
python3 tools/reproduce.py census --size 8
```

The census command emits or selects source. Add `--build` to ask Lean to check it. Read the reported scope: source generation, coverage, a witness, and an exact theorem make different claims. The existing model-specific commands remain supported.

## Research and proof guides

- [Generate and check a census](CENSUS_PROOF_COMMAND.md)
- [Archive checker](ARCHIVE_CENSUS.md)
- [Later nonhalting assignments](LATER_CENSUS_LEAVES.md)
- [Window certificates](WINDOW_PROOFS.md)
- [Growing-word certificates](GROWING_WORD_PROOFS.md)
- [Separated pieces](SEPARATED_PROOFS.md)
- [Related work and attribution](RELATED_WORK.md)
- [Historical computational notes](archive/SEARCH_RESULTS.md)
- [Historical build log](../REPOSITORY_BUILD_LOG.txt)
