#!/usr/bin/env bash
# Consume the published ext Jeno repository as a real user would: lock, build
# and run a tiny project against the Pages URL. A failed smoke test blocks release.
set -euo pipefail

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "usage: ci/smoke-consume.sh <version>" >&2
    exit 2
fi
version=$1
owner=${GITHUB_REPOSITORY_OWNER:-dzb}
repo=${GITHUB_REPOSITORY:-}
repo=${repo#*/}
repo=${repo:-freeway-ext}
base=${PAGES_BASE_URL:-https://${owner}.github.io/${repo}}
base=${base%/}
descriptor="$base/freeway-http-jetty/$version/freeway-http-jetty-$version.jeno.toml"
index="$base/freeway-http-jetty/$version/index.jeno.toml"
jeno=${JENO:-$HOME/.jeno/bin/jeno}

echo "waiting for $descriptor"
ok=0
for attempt in $(seq 1 30); do
    if curl -fsSI "$descriptor" >/dev/null 2>&1 \
        && curl -fsSI "$index" >/dev/null 2>&1; then
        ok=1
        break
    fi
    echo "  attempt $attempt/30: descriptor/index not visible yet"
    sleep 10
done
if [ "$ok" -ne 1 ]; then
    echo "Pages did not publish $descriptor and $index" >&2
    echo "First publish: enable Settings → Pages → Source = Deploy from a branch → gh-pages / (root)." >&2
    exit 1
fi

project=$(mktemp -d "${RUNNER_TEMP:-/tmp}/freeway-ext-smoke.XXXXXX")
cleanup() {
    rm -rf "$project"
}
trap cleanup EXIT
mkdir -p "$project/src/main/java/smoke"
cat > "$project/jeno.toml" <<TOML
[project]
name = "freeway-ext-smoke"
version = "0.0.0"
main = "smoke.Main"

[java]
version = 25

[limits]
max-depth = 5

[repos.freeway-ext]
type = "jeno"
url = "$base/"

[deps]
"freeway-http-jetty" = "freeway-ext:$version"
TOML
cat > "$project/src/main/java/smoke/Main.java" <<'JAVA'
package smoke;

import com.jujin.freeway.http.jetty.JettyHttpEngine;

public final class Main {
    public static void main(String[] args) {
        System.out.println("engine=" + JettyHttpEngine.class.getSimpleName());
    }
}
JAVA

(
    cd "$project"
    "$jeno" lock
    "$jeno" build
    output=$("$jeno" run)
    echo "$output"
    case "$output" in
        *engine=JettyHttpEngine*) ;;
        *) echo "smoke run produced unexpected output: $output" >&2; exit 1 ;;
    esac
)
