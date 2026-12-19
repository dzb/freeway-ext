# Freeway Ext 2.0.6 Release Notes

> Version: 2.0.6 (2026-12-19) | Highlight: **The adapter train moves to core 2.0.6 and follows the metrics module into freeway-http.**

Freeway Ext 2.0.6 is the compatibility train for Freeway core 2.0.6. The parent
version, project version and `freeway.version` all move to `2.0.6`, so adapters
build against and publish consistently with core.

## Highlights

### Core 2.0.6 train

Every module POM, Jeno manifest/lockfile, the standalone `benchmark` and
`demo/registry-server` consumers, and `build.sh` pin core 2.0.6.

### Metrics module follows core

Core moved `MetricsDefault`, `MetricsSnapshot` and `MetricsHandler` from
`freeway-cloud`'s `com.jujin.freeway.cloud.observe` package into
`freeway-http`'s `com.jujin.freeway.http.metrics` package and added
`MetricsModule`. The Fleet client and server tests import `MetricsDefault` from
the new package; no adapter production code needed to change.

## Compatibility

- Core compatibility: **2.0.6**.
- Jeno 0.3.12+ is required; lockfiles use format v4.
- The Maven reactor has 11 modules; consumers build separately after
  `mvn -DskipTests install`.

## Verification

- Core 2.0.6 built from tag `v2.0.6` with Jeno 0.3.12; `./build.sh`: 11/11
  modules + 2 consumers green.
- Maven reactor tests pass against core 2.0.6; standalone `benchmark` and
  `demo/registry-server` builds succeed; `spotless:check` and
  `ci/release-gate.sh 2.0.6` pass.
