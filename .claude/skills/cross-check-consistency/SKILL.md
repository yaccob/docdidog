---
name: cross-check-consistency
description: Cross-check consistency between server code, Dockerfile, tests, and documentation
disable-model-invocation: false
---

Cross-check that code, tests, and documentation are consistent. Discover the current state — do not rely on hardcoded assumptions.

## What to check

### 1. Diagram types: filter ↔ tests ↔ README ↔ Dockerfile

- Read `server/diagram-filter.lua` and extract all supported diagram type names.
- Read `server/test/test-diagrams.sh` and check which types have render tests.
- Read `README.md` and check which types are listed in the diagram type table.
- Check `container/Dockerfile` for any tool installs that are not covered by a diagram type, or vice versa.

Every supported diagram type must appear in all four places. Report any gap.

### 2. API: openapi.yaml ↔ server code ↔ server README

- Read `server/openapi.yaml` and extract all documented endpoints and parameters.
- Read `server/docdidog-server.mjs` and verify the endpoints actually exist.
- Read `server/README.md` and check it matches the API spec.
- Check that test files exercise each documented API parameter.

### 3. Version consistency

Check that the version number is identical in:
- `container/Makefile` (`VERSION :=`)
- `container/Dockerfile` (`LABEL ... version`)
- `server/openapi.yaml` (`version:`)
- `bin/docdidog` (`VERSION=`)
- `bin/docdidog-serve` (`VERSION=`)

### 4. Dockerfile correctness

- Are all tools referenced in `diagram-filter.lua` installed in the Dockerfile?
- Are there tool installs in the Dockerfile with no corresponding diagram type?
- Does the entrypoint logic match what `container/README.md` describes?

### 5. Test coverage

For each diagram type found in `diagram-filter.lua`:
- Is there a happy-path render test?
- Is there an error-case test (invalid input)?
- Are both HTML and PDF output paths tested?

## Output

Report findings as:
- **Errors** — factually wrong or broken (must fix)
- **Stale** — references to removed features (must fix)
- **Gaps** — missing test coverage or missing docs (should fix)
- **Suggestions** — improvements to clarity or structure (nice to have)

For each finding: source file, relevant line/content, what needs to change.

After the report, ask whether to apply fixes.
