#!/bin/bash
# build.sh — the Jeno build for the freeway-ext adapters.
#
# Core must be built first:
#   cd ../freeway && ./build.sh
#   cd ../freeway-ext && ./build.sh
#
# Core's vendor/ is copied into this repository's vendor/ because a descriptor
# cannot carry a filesystem path to a different local Jeno repository. The
# Maven reactor remains the compatibility build and the release channel.
set -e

EXT=$(cd "$(dirname "$0")" && pwd)
CORE="${CORE:-$EXT/../freeway}"
JENO="${JENO:-$HOME/.jeno/bin/jeno}"
VENDOR="$EXT/vendor"
LOGS="$EXT/build-logs"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; NC='\033[0m'

if [ ! -f "$CORE/vendor/freeway-commons/2.0.3/freeway-commons-2.0.3.jeno.toml" ]; then
    echo -e "${RED}Missing core 2.0.3 in $CORE/vendor — run ../freeway/build.sh first${NC}" >&2
    exit 1
fi

mkdir -p "$VENDOR" "$LOGS"
cp -r "$CORE/vendor/." "$VENDOR/"

vendor_module() {
    local module=$1
    (cd "$EXT/$module" && "$JENO" package)
    (cd "$EXT/$module" && "$JENO" publish "local:$VENDOR")
}

build_module() {
    local module=$1
    echo -e "\n${YELLOW}==== $module ====${NC}"
    (cd "$EXT/$module" && "$JENO" lock)
    if [ -d "$EXT/$module/src/main/java" ] || [ -d "$EXT/$module/src/main/resources" ]; then
        (cd "$EXT/$module" && "$JENO" build)
        (cd "$EXT/$module" && "$JENO" test) > "$LOGS/$module.log" 2>&1
        grep -aE "tests:" "$LOGS/$module.log" | tail -1 || echo "  (no tests)"
        vendor_module "$module"
    else
        (cd "$EXT/$module" && "$JENO" test) > "$LOGS/$module.log" 2>&1
        grep -aE "tests:" "$LOGS/$module.log" | tail -1 || echo "  (no tests)"
    fi
    echo -e "${GREEN}==== $module done ====${NC}"
}

echo "========================================="
echo " Jeno building freeway-ext — 11 modules + 2 consumers"
echo "========================================="

build_module freeway-fleet-protocol
build_module freeway-logging-testkit
build_module freeway-http-adapter-testkit
build_module freeway-http-jetty
build_module freeway-http-undertow
build_module freeway-mq-kafka
build_module freeway-cloud-consul
build_module freeway-cloud-k8s
build_module freeway-db-hikari
build_module freeway-cloud-fleet
build_module freeway-fleet-server

build_consumer() {
    local consumer=$1
    echo -e "\n${YELLOW}==== $consumer (consumer) ====${NC}"
    (cd "$EXT/$consumer" && "$JENO" lock)
    (cd "$EXT/$consumer" && "$JENO" build)
    (cd "$EXT/$consumer" && "$JENO" test) > "$LOGS/$(basename "$consumer").log" 2>&1
    grep -aE "tests:" "$LOGS/$(basename "$consumer").log" | tail -1 || echo "  (no tests)"
    echo -e "${GREEN}==== $consumer done ====${NC}"
}

build_consumer benchmark
build_consumer demo/registry-server

echo ""
echo "========================================="
echo -e " Jeno build complete: ${GREEN}11/11 modules + 2 consumers green${NC}"
echo "========================================="
