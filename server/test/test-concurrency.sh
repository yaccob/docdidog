#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/helpers.sh"

section "concurrency"

# Two pandoc processes running concurrently in the same working directory
# must not collide on output filenames.
#
# Root cause: filecounter starts at 0 in every pandoc process, so concurrent
# invocations produce identical paths (img/graphviz-1.svg, img/mermaid-1.svg,
# etc.). The last writer wins; the other process embeds a wrong image.
#
# This test is deterministic (no timing dependency): the filename is derived
# purely from filecounter, which always starts at 0 in both processes.
test_concurrent_graphviz_no_filename_collision() {
  local shared_dir
  shared_dir=$(mktemp -d)
  cp "$FILTER" "$shared_dir/"

  # Two diagrams with distinct, identifiable node names
  local input_a='```graphviz
digraph { ANODE -> BNODE; }
```'
  local input_b='```graphviz
digraph { XNODE -> YNODE; }
```'

  # Run both processes concurrently in the SAME directory (no isolation)
  (cd "$shared_dir" && echo "$input_a" | pandoc --lua-filter=diagram-filter.lua --from=gfm -t html 2>/dev/null) \
    > "$shared_dir/out_a.html" &
  local pid_a=$!
  (cd "$shared_dir" && echo "$input_b" | pandoc --lua-filter=diagram-filter.lua --from=gfm -t html 2>/dev/null) \
    > "$shared_dir/out_b.html" &
  local pid_b=$!
  wait "$pid_a" "$pid_b"

  local src_a src_b
  src_a=$(grep -o 'src="[^"]*"' "$shared_dir/out_a.html" | head -1)
  src_b=$(grep -o 'src="[^"]*"' "$shared_dir/out_b.html" | head -1)

  rm -rf "$shared_dir"

  # Each process must reference a distinct output file
  if [[ -n "$src_a" && -n "$src_b" && "$src_a" != "$src_b" ]]; then
    PASS=$((PASS + 1))
    printf "  ${GREEN}PASS${RESET} %s\n" "Concurrent processes use distinct output filenames"
  else
    FAIL=$((FAIL + 1))
    ERRORS="${ERRORS}\n  FAIL: Concurrent processes use distinct output filenames (both got: ${src_a})"
    printf "  ${RED}FAIL${RESET} %s\n" "Concurrent processes use distinct output filenames"
    printf "       process A: %s\n" "$src_a"
    printf "       process B: %s\n" "$src_b"
  fi
}
test_concurrent_graphviz_no_filename_collision

print_summary
exit $FAIL
