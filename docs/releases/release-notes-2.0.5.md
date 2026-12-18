# Freeway Ext 2.0.5 Release Notes

> Version: 2.0.5 (unreleased) | Highlight: **The adapter train moves to core 2.0.5 and follows the metrics module into freeway-http.**

Freeway Ext 2.0.5 is the compatibility train for Freeway core 2.0.5. The parent
version, project version and `freeway.version` all move to `2.0.5`, so adapters
build against and publish consistently with core.

## Highlights

### Core 2.0.5 train

Every module POM, Jeno manifest/lockfile, the standalone `benchmark` and
`demo/registry-server` consumers, and `build.sh` pin core 2.0.5.

### Metrics module follows core

Core moved `MetricsDefault`, `MetricsSnapshot` and `MetricsHandler` from
`freeway-cloud`'s `com.jujin.freeway.cloud.observe` package into
`freeway-http`'s `com.jujin.freeway.http.metrics` package and added
`MetricsModule`. The Fleet client and server tests import `MetricsDefault` from
the new package; no adapter production code needed to change.

## Compatibility

- Core compatibility: **2.0.5**.
- Jeno 0.3.12+ is required; lockfiles use format v4.
- The Maven reactor has 11 modules; consumers build separately after
  `mvn -DskipTests install`.
