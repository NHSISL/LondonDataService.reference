# Contributing

Suggestions of models that make UKHFD tables easier to use are welcome: open an issue first, so we
can agree what the model should hold. Please read `docs/design.md`.

- **No data.** Never include rows from the UKHFD share, or exports of it, in an issue or pull
  request. Tests use synthetic data (`integration_tests/`).
- **Adding a UKHD table** to the generated models: `docs/adding-a-table.md`.
- **A model of your own** (cleaning, unions, mappings): put it outside `models/ukhd/`, build it on
  the generated models with `ref()`, and give it a YAML file describing every column, with tests.
  Add synthetic examples and expected results to `integration_tests/` when it has logic to check.
- Run the checks in `CLAUDE.md` ("Before committing") and add a `CHANGELOG.md` entry.
- By contributing you agree that your contribution is licensed under the repository's licence
  (`LICENSE`). The licence may change before outside contributions are accepted (open question Q6).
