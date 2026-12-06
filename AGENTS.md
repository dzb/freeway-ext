# Repository Guidelines

`freeway-ext` holds Freeway's optional extensions: the HTTP engine adapters,
the message-queue and connection-pool adapters, the Fleet registry
client/server, and the shared adapter testkits. The benchmark suite and the
registry demo are standalone consumers, not part of the extension set. It
consumes Freeway core as a dependency — core never depends on it. Keep changes
scoped, explicit, and convention over configuration.

This file is the single home for ext-repo conventions: build, module layout, naming,
design rules, testing, commit rules. Framework-wide conventions live in the core
repository — [AGENTS.md](https://github.com/dzb/freeway/blob/main/AGENTS.md) and
[docs/ARCHITECTURE.md](https://github.com/dzb/freeway/blob/main/docs/architecture.md)
— and apply here unchanged.

## Build

Requires JDK 25+ and **Jeno 0.3.12+**. Jeno is the primary build; the Maven
reactor remains the compatibility build. Core must be built first:

```bash
cd ../freeway && ./build.sh                 # core: 7 Jeno modules into core/vendor
cd ../freeway-ext && ./build.sh             # 11 modules + benchmark/demo consumers
```

`build.sh` copies core's `vendor/` into this repository's `vendor/` (a
descriptor cannot reference a path in a different local Jeno repository), then
locks, builds, tests and publishes each adapter in dependency order. `vendor/`
and `build-logs/` are local artifacts, never committed.

The Maven loop compiles against the **installed** core snapshot pinned by
`<freeway.version>`, so install core before building here, and reinstall it
after every core change — a stale snapshot hides ABI changes and surfaces them
later as a `NoSuchMethodError`:

```bash
cd ../freeway && mvn -DskipTests install     # core first
cd ../freeway-ext

mvn test                                     # the 11 reactor modules
mvn -pl freeway-http-undertow -am test       # one adapter + its upstream modules
mvn -pl freeway-http-adapter-testkit,freeway-http-jetty test   # the testkit is not installed
mvn spotless:check                           # format gate — not part of `mvn test`

# Standalone consumers (not in the reactor): install core and this reactor first
mvn -DskipTests install
mvn -f benchmark/pom.xml verify
mvn -f demo/registry-server/pom.xml verify
```

CI (GitHub Actions) runs both build paths: the Jeno cascade after building core
(11 modules and the two consumers), and the Maven loop (install the 11-module
reactor, then verify the standalone benchmark and demo). It clones core `main`, installs that snapshot, and builds
against it, so an adapter left behind by a core change fails against the core
it will actually consume. CI is verification-only: it never signs or deploys.
Ext releases are Jeno repositories only ([docs/release.md](docs/release.md));
the tag workflow publishes `gh-pages`, smoke-consumes it and creates the
GitHub release. Maven Central publishing is disabled in the reactor POM.

- **The format gate is not in the test lifecycle**: `spotless:check` is bound to
  `verify` (google-java-format, which also removes unused imports), so run it explicitly
  before committing.
- **CI's Maven job is `mvn -B -ntp install`, then
  `mvn -f benchmark/pom.xml verify` and `mvn -f demo/registry-server/pom.xml verify`.**
  Signing and Central publishing are disabled in the reactor POM; use
  `mvn -o test` plus `mvn -o spotless:check` when there is no network.
- **Never run two builds over the same modules at once** — they share `target/`, and an
  incremental compile keeps the previous class, which turns an ABI break green.
- **A core change is verified only by a `clean` build here**: when core changes but ext
  sources do not, an incremental build sees "nothing to compile" and reuses the old
  `target/classes`, so a removed/renarrowed core type surfaces later as
  `NoSuchMethodError`/`IllegalAccessError` in a test run — or not at all. `mvn -o clean test`
  after installing core is the only proof.

## Module Map

The repository has three groups: published adapters, test infrastructure, and
standalone consumers.

### Published adapters

| Module | Purpose | Module dependencies |
|--------|---------|---------------------|
| `freeway-http-jetty` | Jetty 12 engine adapter (`HttpEngine`) | core ioc + http + commons; jetty-server, jetty-websocket-jetty-server, jetty-http2-server, jetty-alpn-*-server |
| `freeway-http-undertow` | Undertow engine adapter (`HttpEngine`) | core ioc + http + commons; undertow-core |
| `freeway-mq-kafka` | Kafka durable event stream plane (`KafkaEvents`: producer + subscription table + poller) | core ioc + cloud + commons; kafka-clients |
| `freeway-fleet-protocol` | Fleet wire contract: routes, headers, version and shared token keys | no runtime dependency |
| `freeway-cloud-fleet` | Fleet client/discovery/registry adapter (`FleetModule`, `FleetClient`, `FleetDiscovery`, `FleetRegistry`) and client-only Fleet keys | core ioc + cloud + commons + http; freeway-fleet-protocol; **no third-party client** |
| `freeway-fleet-server` | Standalone executable Fleet Server (`FleetServerMain`, embedded H2, dashboard, launchers, runtime lease keys) | core ioc + cloud + commons + http; freeway-fleet-protocol; H2; freeway-cloud-fleet (test) |
| `freeway-cloud-consul` | Consul service-discovery adapter (`ServiceRegistry` + `ServiceDiscovery`, bound primary) | core ioc + cloud + commons; **no third-party client** (JDK `HttpClient`) |
| `freeway-cloud-k8s` | Read-only Kubernetes EndpointSlice discovery adapter (`ServiceDiscovery`, bound primary; no `ServiceRegistry`) | core ioc + cloud + commons; Fabric8 Kubernetes client |
| `freeway-db-hikari` | HikariCP pool adapter (`Pool`) | core ioc + db; HikariCP |

HTTP/DB adapter modules are leaf nodes: each depends on core plus its own third-party
library. `freeway-cloud-consul` has no third-party client (the agent is reached with the
JDK `HttpClient`). Fleet is a first-party client/server pair (`server -> protocol`, with
the client only in server tests).

### Test infrastructure

| Module | Purpose | Module dependencies |
|--------|---------|---------------------|
| `freeway-http-adapter-testkit` | Shared fixtures (`EngineFixture`, `Pipelines`) and the contracts every engine must pass; published test-support API | core http + commons + cloud; JUnit at compile scope (the contracts *are* the API) |
| `freeway-logging-testkit` | Cross-JVM logging-backend integration tests (not published): Logback takeover, `auto`, the default staying Freeway's JUL provider, and JUL staying untouched in external mode | core commons; logback-classic at test scope |

### Consumers

| Directory | Purpose |
|-----------|---------|
| `benchmark` | JMH comparison suite and the `bench` CLI; standalone, not in the reactor, not published |
| `demo/registry-server` | Standalone Fleet registry demo; not in the reactor, not published |

Both consumers carry `jeno.toml` / `jeno.lock` and run at the end of `build.sh`
after the adapters; neither is in the reactor or published. Their standalone
Maven POMs remain for independent verification:
`mvn -f benchmark/pom.xml verify` and
`mvn -f demo/registry-server/pom.xml verify`.

## Naming

- Adapter packages: `com.jujin.freeway.{area}.{implementation}` (`http.jetty`,
  `db.hikari`).
- Artifact names follow the core convention: `freeway-{area}-{impl}`.
- Shared test API lives in `freeway-http-adapter-testkit`, package
  `com.jujin.freeway.http.testkit`.

## Design Rules

- **Core first, adapter second**: an adapter implements a core SPI (`HttpEngine`,
  `Pool`) and depends on core — never the reverse, and never on another
  adapter.
- **Adapters move with the core**: core deletes a superseded API shape instead of keeping
  a compatibility overload beside it, so a compile error after a core upgrade is the
  intended migration path — adapt the call site here and rebuild. Only a **clean** build
  proves the adaptation; `Wiring` losing its previous arity is the worked example.
- **Nothing is auto-discovered**: modules are selected by config or an explicit binding.
  The benchmark CLI disables SPI discovery (`BenchApp`) because both engines sit on its
  classpath and each binds `HttpEngine` as `primary()`; an ordinary application depends on
  exactly one adapter and never meets this.
- **Engine adapters stay self-contained**: the two engines share the testkit contracts and
  the core SPI, not an internal abstraction layer. Duplication between them is deliberate
  — a shared abstraction that then needs per-engine fixes misrepresents the engines (see
  `docs/audits/structure-consistency-1.5.2.md` §6).
- The reactor parent POM (the 11 modules) inherits its build plugins from
  `freeway-parent` (compiler 25, surefire, source, javadoc), disables the
  inherited GPG and Central publishing plugins, and pins core versions through
  `<freeway.version>` in `dependencyManagement`. The standalone `benchmark/` and `demo/registry-server/`
  POMs carry their own explicit versions.

## Testing

JUnit 6.1.3; tests live beside the module they cover and use the `*Test` suffix.

- **A new engine passes the testkit contracts** (`CompressionContract`,
  `ContextContract`, `HeaderBudgetContract`, `RemoteRpcContract`,
  `WebSocketUpgradeContract`) instead of copying another adapter's tests.
  `EngineFixture` assembles the server through `HttpModule` and `Pipelines`, so a
  contract cannot depend on one engine's assembly style.
- **Tests that need a real service are gated by an environment variable**
  (`FREEWAY_TEST_KAFKA`) and must be usable both ways: skipped without it, red against a
  dead address, green against a live one.
- **A cross-process test is the only shape that can catch a bridge misconfiguration** —
  same-JVM dispatch satisfies the assertions on its own, which is why `CrossJvmEventTest`
  spawns real JVMs and `KafkaEventsIntegrationTest` uses two containers.
- **Reverse-check a fix**: break it, watch the test go red, restore it. A test that passes
  for the wrong reason is worse than no test.

## Regressions to Watch

- **Kafka plane contract** — `freeway.kafka.topics` is the topic the plane sends to and
  its subscriber polls; the topic *is* the routing key (the 1.5 bridge header
  `ce-fwtopic` and `freeway.kafka.allowed-event-types` no longer exist).
  `freeway.kafka.client-id` must be unique per node, or `suppress-own` swallows the
  peer's events. `freeway.kafka.properties` may not override the adapter-owned client
  keys (`enable.auto.commit`, `auto.offset.reset`, group/servers, (de)serializers).
- **WebSocket sends are asynchronous**: the Jetty/Undertow sessions never block the
  calling (often receive/I/O) thread — send failures are logged rather than thrown, and
  `close()` returns immediately after starting the close handshake.
- **Engine parity is not a goal**: transport limits, dispatch, response writing, TLS/ALPN
  and 404 handling legitimately differ per engine. When touching one, run its own module's
  tests, not just the shared contracts.

## Commit Rules

- Never include `Co-Authored-By`, AI tool names, or any form of AI attribution in commit
  messages.
- Commit messages describe the change itself, never the process or tooling used.
- All commits appear under the user's name only.

## Further Reading

- Core [AGENTS.md](https://github.com/dzb/freeway/blob/main/AGENTS.md) — the repo-wide
  conventions this repository follows unchanged.
- [README.md](README.md) — which module to use, per use case.
- [docs/README.md](docs/README.md) — documentation index (audits, design, benchmarks, releases).
- [docs/release.md](docs/release.md) — release and publishing steps.
- [docs/audits/structure-consistency-1.5.2.md](docs/audits/structure-consistency-1.5.2.md)
  — the current structure audit and status record.
