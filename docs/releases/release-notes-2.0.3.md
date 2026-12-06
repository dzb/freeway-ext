# Freeway Ext 2.0.3 Release Notes

> Version: 2.0.3 (2026-12-05) | Highlight: **The adapter train moves to core 2.0.3, adds a Jeno build for every module, and refreshes the third-party baseline.**

Freeway Ext 2.0.3 is the compatibility train for Freeway core 2.0.3. The parent
version and `freeway.version` both move to `2.0.3`, so adapters build against
and publish consistently with core.

## Highlights

### Jeno build for the whole ext tree

The 11 library modules (HTTP engines, Kafka, Fleet client/server/protocol,
Consul, Kubernetes, Hikari, and the two testkits) now carry
`jeno.toml`/`jeno.lock`. `build.sh` seeds `vendor/` from a core checkout,
locks, builds, tests and publishes the adapters in dependency order, then
builds the `benchmark` and `demo/registry-server` consumers with Jeno as well.
Maven remains the compatibility build; every module keeps its POM, but ext releases are Jeno-only.

### Dependency baseline

slf4j-api 2.0.20, Kafka Clients 4.4.0, SQLite JDBC 3.54.1.0, Spotless 3.12.0,
Maven Surefire 3.6.1, Undertow 2.4.4.Final, Logback 1.6.8,
dependency-review-action 5.0.1, Jetty 12.1.14 and H2 2.5.252.

### Consumers are outside the extension composition

`benchmark` and `demo/registry-server` are standalone Maven/Jeno consumers, not
part of the Maven reactor and not published. The testkits stay with the
adapters: `freeway-http-adapter-testkit` is the published contract API, while
`freeway-logging-testkit` is test-only.

## Compatibility

- Core compatibility: **2.0.3**.
- Jeno 0.3.12+ is required; lockfiles use format v4.
- The Maven reactor has 11 modules; consumers build separately after
  `mvn -DskipTests install`.

## Verification

- Maven reactor: **262 tests, 0 failures** (7 skipped).
- Standalone benchmark: **41 tests, 0 failures**.
- Jeno cascade (`./build.sh`): **291 tests, 0 failures** (7 skipped; the demo
  has no tests).
