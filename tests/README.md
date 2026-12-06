# Regression tests

From the repository root:

```sh
python3 tools/reproduce.py test
```

Requires a C17 compiler. The test compares the native simulator with an independent scalar oracle and with the retained size-8 census. These checks do not replace the Lean proof build.
