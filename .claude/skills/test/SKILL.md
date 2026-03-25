---
name: test
description: Run the full test suite (server + container) via make test
disable-model-invocation: false
---

## When tests can be skipped

If the change is purely documentary (e.g. README, comments) with no code or configuration dependencies,
ask the user whether to skip the test run. Only skip if the user explicitly confirms.

## Run the full test suite

```bash
make test
```

This runs server tests first, then builds the container image and runs container tests.
The container build is part of the test run — a failing build is a failing test.

Run ALL steps, do not stop on first failure. Collect all errors.

If all steps passed, write the session marker:

```bash
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) test passed" > /tmp/claude-test-passed-docdidog.txt
```

If ANY step failed, do NOT write the marker — and delete it if it exists:

```bash
rm -f /tmp/claude-test-passed-docdidog.txt
```

Report a complete summary with pass/fail counts per test module.
