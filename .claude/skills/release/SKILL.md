---
name: release
description: Cut a new release — bump version, run tests, build and tag Docker image, create GitHub release
disable-model-invocation: false
---

Cut a new release of the docdidog server and container image.

## Steps

### 1. Pre-flight checks

- Verify the test marker exists: `/tmp/claude-test-passed-docdidog.txt`. If not, stop and tell the user to run `/test` first.
- Verify the working directory is clean (`git status`). If there are uncommitted changes, stop.
- Ask the user: **"What is the new version number?"** (e.g. `1.8.0`). Wait for the answer before proceeding.

### 2. Version bump

Update the version in all files — make sure they all end up identical:

- `container/Makefile`: `VERSION := <new>`
- `container/Dockerfile`: `LABEL org.opencontainers.image.version="<new>"`
- `server/openapi.yaml`: `version: <new>`
- `bin/docdidog`: `VERSION="<new>"`
- `bin/docdidog-serve`: `VERSION="<new>"`

### 3. Run tests again

```bash
make test
```

If tests fail, stop. Do not proceed.

### 4. Commit and tag

```bash
git add container/Makefile container/Dockerfile server/openapi.yaml bin/docdidog bin/docdidog-serve
git commit -m "chore: release v<new>"
git tag v<new>
```

### 5. Build Docker image

```bash
make build
```

### 6. Handoff to user

The following steps require credentials and explicit user confirmation — report them clearly:

```bash
# Push git tag
git push origin v<new>

# Push Docker image
docker push yaccob/docdidog:<new>
docker push yaccob/docdidog:latest

# Create GitHub release
gh release create v<new> --title "v<new>" --notes "..."
```

Ask the user to run these, or ask for explicit confirmation before running each one.
