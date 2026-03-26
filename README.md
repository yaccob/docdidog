# docdidog

Markdown to PDF/HTML with built-in support for diagrams and LaTeX math.
All diagrams render as **vector graphics** (PDF/SVG) for crisp output at any zoom level.

This repository contains the **server** and **container image**.
For the CLI see [docdidog-cli](https://github.com/yaccob/docdidog-cli),
for the VS Code extension see [docdidog-vscode](https://github.com/yaccob/docdidog-vscode).

## Supported Diagram Types

| Type | Syntax | Notes |
|------|--------|-------|
| PlantUML | `` ```plantuml `` | incl. C4, EBNF, Salt |
| Graphviz | `` ```graphviz `` | |
| Mermaid | `` ```mermaid `` | |
| Markmap | `` ```markmap `` | Interactive in HTML |
| TikZ | `` ```tikz `` | |
| Nomnoml | `` ```nomnoml `` | |
| DBML | `` ```dbml `` | |
| D2 | `` ```d2 `` | |
| WaveDrom | `` ```wavedrom `` | |
| Dir Tree | `` ```dir `` | docdidog native |

LaTeX math (`$...$` inline, `$$...$$` block) is supported natively via Pandoc.

> **Input format:** docdidog expects [GitHub Flavored Markdown](https://github.github.com/gfm/) (GFM) as input.

## Quick Start

```bash
# Render a file
docker run --rm -v "$PWD:/data" yaccob/docdidog -t html -o output.html myfile.md

# Start a persistent server
docker run -d -p 3300:3300 --name docdidog yaccob/docdidog docdidog-serve 3300
```

## Components

| Directory | Description |
|-----------|-------------|
| [`server/`](server/) | HTTP rendering server (Pandoc + Lua filter + diagram tools) |
| [`container/`](container/) | Docker/Podman image with all tools pre-installed |
| [`bin/`](bin/) | CLI scripts bundled into the container image |

## How It Works

docdidog wraps [Pandoc](https://pandoc.org/) with a custom Lua filter that intercepts
diagram code blocks, renders them via their respective tools, and passes the results
back to Pandoc for PDF or HTML output.

```
input.md → pandoc + diagram-filter.lua → HTML or PDF
                    ↓
           PlantUML, Graphviz, Mermaid, TikZ, ...
           (as subprocesses, concurrent)
```

## Why "docdidog"?

The name tells you exactly what it is all about: **doc** (documents) + **di** (diagrams) + **dog** (your loyal fetch-and-render companion).
It's the dog that brings diagrams into your documents.

## License

MIT
