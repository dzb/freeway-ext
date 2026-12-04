#!/usr/bin/env bash
# Standalone registry-server demo launcher.
#
# Usage:
#   ./run.sh            # build + start the registry server on port 19090
#   ./run.sh --no-build # skip the maven package step
#
# Requires: JDK 25 and matching freeway artifacts in the local Maven repo
# (mvn install -DskipTests in the freeway repo root first).
set -euo pipefail
cd "$(dirname "$0")"

case "$#:${1:-}" in
  0:) mvn -q -f ../../pom.xml -pl demo/registry-server -am package -DskipTests ;;
  1:--no-build) ;;
  *) echo "Usage: $0 [--no-build]" >&2; exit 2 ;;
esac

echo "== starting registry server on http://127.0.0.1:19090 =="
exec java -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 \
  -cp target/registry-server-1.0-SNAPSHOT.jar demo.RegistryServer
