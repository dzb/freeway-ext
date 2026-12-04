#!/bin/bash
# One-command benchmark reproduction: environment lock, JMH isolated hot paths,
# black-box split matrix. Usage: ./repro.sh [--dry-run]
# Full run takes ~1h machine time on a quiet box; --dry-run prints every
# command without executing (verifies the script itself in seconds).
set -euo pipefail
cd "$(dirname "$0")"

dry_run=false
case "$#:${1:-}" in
  0:) ;;
  1:--dry-run) dry_run=true ;;
  *) echo "Usage: $0 [--dry-run]" >&2; exit 2 ;;
esac

run() {
  if "$dry_run"; then
    printf 'DRY-RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

if [[ -s target/benchmark.classpath ]]; then
  CP="target/classes:$(<target/benchmark.classpath)"
elif "$dry_run"; then
  CP="target/classes:<dependencies from target/benchmark.classpath>"
else
  echo "Missing classpath. Build freeway-benchmark with Maven process-classes first." >&2
  exit 1
fi

CONC=32
REQS=20000
WARM=20000
RUNS=8
# Use only CPUs assigned to this process (containers may have non-contiguous masks).
set --
if command -v taskset >/dev/null 2>&1 && affinity=$(LC_ALL=C taskset -pc "$$" 2>/dev/null); then
  IFS=, read -ra ranges <<< "${affinity##*: }"
  cpus=()
  for range in "${ranges[@]}"; do
    first=${range%-*}
    last=${range##*-}
    for ((cpu=first; cpu<=last && ${#cpus[@]}<16; cpu++)); do cpus+=("$cpu"); done
  done
  half=$((${#cpus[@]} / 2))
  if ((half > 0)); then
    join_cpus() { local IFS=,; echo "$*"; }
    set -- "--taskset-server=$(join_cpus "${cpus[@]:0:half}")" \
           "--taskset-client=$(join_cpus "${cpus[@]:half:half}")"
  else
    echo "Only one CPU is available; split pinning is unavailable." >&2
  fi
fi

if "$dry_run"; then
  output_dir="../docs/benchmarks/<new run directory>"
else
  output_dir=$(mktemp -d "../docs/benchmarks/run-$(date +%F)-XXXXXX")
  echo "Results: $output_dir"
fi

describe_checkout() {
  local dir=$1
  if git -C "$dir" rev-parse --verify HEAD >/dev/null 2>&1; then
    git -C "$dir" show -s --format='%H %D' HEAD
    git -C "$dir" status --short
  else
    echo "unavailable"
  fi
}

core_state=$(describe_checkout ../../freeway)
extension_state=$(describe_checkout ..)
environment() {
  echo "=== environment lock ==="
  echo "core:"
  echo "$core_state"
  echo "extensions:"
  echo "$extension_state"
  uname -a
  run java -version 2>&1
  if command -v lscpu >/dev/null 2>&1; then
    lscpu 2>/dev/null || echo "CPU topology unavailable"
  fi
  if command -v free >/dev/null 2>&1; then free -g || true; fi
  if [[ $(uname -s) == Darwin ]]; then
    sysctl machdep.cpu.brand_string hw.physicalcpu hw.memsize || true
  fi
  printf 'Split pinning: %s\n' "${*:-none}"
}
if "$dry_run"; then environment "$@"; else environment "$@" | tee "$output_dir/environment.txt"; fi

echo "=== JMH (protocol flags from annotations; json beside the report) ==="
for bench in \
  com.jujin.freeway.bench.jmh.RouteIndexBenchmark \
  com.jujin.freeway.bench.jmh.JsonCodecBenchmark \
  com.jujin.freeway.bench.jmh.MultipartFormBenchmark \
  com.jujin.freeway.http.engine.FilterChainBenchmark \
  com.jujin.freeway.http.engine.Http1xParserBenchmark \
  com.jujin.freeway.http.engine.HttpExchangeLookupBenchmark \
  com.jujin.freeway.http.engine.HttpExchangeOutputBenchmark \
  com.jujin.freeway.http.engine.ws.WebSocketFrameBenchmark; do
  simple="${bench##*.}"
  run java -cp "$CP" org.openjdk.jmh.Main \
    -rf json -rff "$output_dir/${simple}.json" "$bench"
done

echo "=== black-box split matrix (one resident server + client per cell, via suite --fork) ==="
run java -cp "$CP" com.jujin.freeway.bench.BenchApp suite \
  --engines=freeway,freeway-native,jdk-native,robaho-native,undertow-native,undertow-vt,undertow-adapter,jetty-native,jetty-vt,jetty-adapter \
  --scenarios=ping,json \
  --concurrency=$CONC --requests=$REQS --warmup=$WARM --runs=$RUNS \
  --pause-millis=500 --median-last=5 "$@" --fork --output="$output_dir/http.md"
run java -cp "$CP" com.jujin.freeway.bench.BenchApp suite \
  --engines=freeway,undertow-native,undertow-vt,jetty-native,jetty-vt \
  --scenarios=ws_echo --mode=ws \
  --concurrency=$CONC --requests=$REQS --warmup=$WARM --runs=$RUNS \
  --pause-millis=500 --median-last=5 "$@" --fork --output="$output_dir/websocket.md"
if "$dry_run"; then echo "DRY_RUN_COMPLETE"; else echo "REPRO_COMPLETE"; fi
