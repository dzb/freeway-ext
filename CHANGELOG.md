# Changelog

## 2.0.5 - unreleased

### Changed

- **Core compatibility train moves to 2.0.5**: the parent version and
  `freeway.version` move from `2.0.3` to `2.0.5`, matching core 2.0.5. Every
  module POM, Jeno manifest/lockfile, the standalone benchmark and demo, and
  `build.sh` now target core 2.0.5.
- **HTTP metrics moved to `freeway-http`**: `MetricsDefault` imports follow
  core's `com.jujin.freeway.http.metrics` package in the Fleet client and
  server tests.

## 2.0.3 - 2026-12-05

### Added

- **Fleet client transport hardening**: writes fan out concurrently, node
  failures are collected per node, `freeway.fleet.fanout-min-successes`
  controls the write threshold, and the client records transport-only
  `fleet.client.*` metrics. Member lifecycle and cache metrics remain
  core-owned.
- **Fleet Server is now an executable application**: `FleetServerMain`, an
  embedded dashboard/admin API, a shaded executable jar and Linux/macOS/Windows
  launchers are packaged as one `fleet-<version>.zip` binary distribution. `demo/registry-server`
  remains a non-published development demo.
- **Fleet server health and lease maintenance**: `LeaseStore.ping` /
  `evictExpired`, a `fleet-server` health contributor,
  `freeway.fleet.lease-ttl`, `freeway.fleet.eviction-interval`, periodic
  cleanup and `fleet.server.*` metrics.
- **Kubernetes discovery adapter**: `freeway-cloud-k8s` reads ready
  `EndpointSlice` endpoints and binds `ServiceDiscovery` only. Kubernetes
  owns membership; the adapter intentionally binds no `ServiceRegistry`.

### Changed

- **Release channel is Jeno-only**: ext no longer publishes to Maven Central.
  The reactor POM disables GPG signing and central-publishing
  (`skipPublishing`), and `mvn deploy` is a no-op. Releases are the immutable
  Jeno repository on GitHub Pages plus the offline tarball.
- **Consumers moved out of the reactor**: `freeway-benchmark` is now a
  standalone `benchmark/` consumer with its own POM and explicit dependency
  versions, and `demo/registry-server` is standalone as well. Neither is a
  Maven reactor module, part of the extension composition, the Jeno build or
  the published artifacts; the benchmark artifactId is unchanged. Build them
  after installing core and this reactor:
  `mvn -f benchmark/pom.xml verify` and
  `mvn -f demo/registry-server/pom.xml verify`.
- **Dependency updates**: slf4j-api 2.0.20 (#23, `1341be5`), Kafka Clients
  4.4.0 (#25, `839ae25`), SQLite JDBC 3.54.1.0 (#30, `c21c708`), Spotless
  3.12.0 (#32, `fbbb22d`), Maven Surefire 3.6.1 (#33, `f1cf95a`), Undertow
  2.4.4.Final (#24, `c79c463`), Logback 1.6.8 (#34, `e82bf35`),
  dependency-review-action 5.0.1 (#43, `60705f1`), Jetty 12.1.14 (#26,
  `ccae413`), H2 2.5.252 (#22, `4471cf2`). central-publishing 0.12.0 was
  already on main, so #29 was closed.
- **Adapters follow the core membership vocabulary**: Fleet and Consul now
  compose with `MemberModule`, `MemberHook` and `MemberReadiness`, and read the
  member identity/lifecycle keys under `freeway.cloud.member.*` (the
  `freeway.cloud.registry.type` backend declaration is unchanged).
- **Consul docs and tests** now describe the core lifecycle rather than the
  removed registration-package names; the local-backend assumption is gone.
- **Build trains**: the parent version, project version and `freeway.version`
  move to `2.0.3`, matching the core release and inheriting the `f2` / `F2`
  configuration input aliases.
- **Fleet write adapter is named by role**: `FleetRegistrar` → `FleetRegistry`,
  matching the `ServiceRegistry` contract and the existing `FleetDiscovery`
  read-side adapter.
- **Fleet key ownership follows the readers**: shared token keys remain in
  `FleetKeys`; client-only nodes/timeout/cache keys move to
  `FleetModule.ConfigKeys`. The Fleet server H2 dependency is now runtime, not
  test-only, so the published server artifact actually contains its default
  store.
- **Fleet client artifact follows the cloud adapter naming**: `freeway-fleet` →
  `freeway-cloud-fleet`; the adapter package is now
  `com.jujin.freeway.cloud.fleet`. The independent
  `freeway-fleet-protocol` and `freeway-fleet-server` modules keep their names.

- **Jeno build for the whole ext tree**: the 11 library modules plus the
  `benchmark` and `demo/registry-server` consumers carry `jeno.toml` /
  `jeno.lock`; `build.sh` locks, builds and tests them in dependency order and
  publishes the adapters. The Maven POMs stay the compatibility build.
  Requires Jeno 0.3.12+, which runs JMH's annotation processor on the
  benchmark; `vendor/` and `build-logs/` stay local.

### Verification

- `mvn -o verify -Dgpg.skip=true` on the 11-module reactor against core 2.0.3:
  **262 tests, 0 failures** (7 skipped).
- Standalone `mvn -f benchmark/pom.xml verify`: **41 tests, 0 failures**.
- Jeno 0.3.12 cascade (`./build.sh`, 11 modules + 2 consumers):
  **291 tests, 0 failures** (7 skipped; the demo has no tests).

## 2.0.0 - 2026-11-16

### Added

- **`freeway-logging-testkit`** (not published): cross-JVM logging-backend integration tests. Real
  Logback takes over the SLF4J binding under `-Dfreeway.log.system=logback` / `auto`; the default
  stays Freeway's JUL backend and reports the unselected Logback on the classpath. The probe also
  pins that Freeway leaves JUL untouched in external mode (no JUL handlers, no forwarding). A single
  JVM cannot verify the one-time SLF4J binding, so the probe runs in its own process.

### Changed

- **Readiness follows the explicit core capability**: `FleetRegistrar` and
  `ConsulServiceRegistry` implement `ReadinessAwareRegistry`; the removed
  `ServiceRegistry.supportsReadiness()` flag and default no-op methods are no
  longer claimed by adapters.
- **Benchmark follows EventBus channel vocabulary**: the bench CLI and listener
  tests use `publishEvent` / `EventSubscriber.ofEvent`, matching core 2.0.
- **Consul input bundle is named by role**: `ConsulWiring` → `ConsulOptions`,
  because every field is a caller-selectable value, not an object collaborator.
- **Adapters follow the core's input split**: the benchmark harness constructs
  `FreewayHttpEngine.Deps` + `Options`, and the adapter testkit constructs
  `RpcHttpClientDefault.Deps` + `Options`.
- **Documentation reorganised and translated to English**: the docs tree now
  follows the core conventions (`audits/`, `benchmarks/`, `design/`, `releases/`,
  lower-case kebab-case names, `docs/README.md` index); every remaining Chinese
  document and all historical CHANGELOG sections were translated.
- **Both HTTP adapters now compose `HttpTransport` / `HttpExchangeSupport`**: core 2.0 deleted
  `AbstractHttpContext` / `AbstractWebSocketSession`, so the extension points are two SPIs plus
  two final policy objects. `UndertowHttpContext` / `JettyHttpContext` are therefore gone,
  replaced by `UndertowHttpTransport` / `JettyHttpTransport` (implementing `HttpTransport`):
  they keep only the engine's request reading and response writing, while status/header
  validation, `Date`, `Content-Length`, the gzip decision, `Vary` and the body limit are all
  handled by the support. Engine dispatch builds a transport + support per request; the two
  `ThreadLocal` pools, `reset` and `setCompression` are gone — per-request objects remove the
  reset obligation and cross-request state bleed.
- **WebSocket sessions now compose `WebSocketTransport` / `WebSocketSessionSupport`**:
  `UndertowWebSocketSession` / `JettyWebSocketSession` are gone, replaced by
  `UndertowWebSocketTransport` / `JettyWebSocketTransport`. The 123-byte close-reason
  truncation now has exactly one implementation (in the support), instead of one per adapter.
- **Core API renames for 2.0**: `SslSettings` → `SslConfig`, `HttpEngine.secure()` →
  `isSecure()`, `ExchangeHandler.websocket()` → `matchWebSocket()`,
  `HttpResponse.output(byte[])` → `body(byte[])`, `send(int, String)` →
  `sendText(int, String)`; `ErrorHandler` → `ErrorMapper` (returns
  `Optional<ErrorResponse>` instead of writing the response and returning a boolean:
  `HttpServer` is the only write point).
- **Cloud surface renames for 2.0**: `Endpoint` → `ServiceEndpoint`, `Health` →
  `ServiceHealth`, `CloudException` → `RpcException`, `CloudHttpClientDefault` →
  `RpcHttpClientDefault`, `CloudDiscoveryModule` → `DiscoveryModule`,
  `Container.isActiveBinding` → `isActiveBindingMarked`, `JsonUtils.stringify` →
  `toJson`, `DatabaseStats` → `PoolStats`.
- **The testkit's contract shape follows core**: `Pipelines`' error-handler list now uses
  `ErrorMapper`; `ContextContract`'s shared-accounting assertion comments point at
  `HttpExchangeSupport` + `LimitedInputStream` and require "a fresh exchange per request"
  instead of "resetting a pooled context".

### Removed

- **`freeway-benchmark`'s dependency on a pooled `HttpContextImpl`**: the three HTTP
  benchmarks now build an `HttpExchangeSupport` + a new `BenchTransport` per op. Reusing one
  support would be blocked on the second write by the `committed` guard, which is not the
  production path.

### Redundancy cleanup under the 2.0 convergence principle

The criterion is core `TASTE.md`'s "one owner per fact", not "merge what looks duplicated".

- **Request-snapshot conversion exists once**: both adapters used to write
  `snapshotQueryParameters` / `snapshotHeaders` separately (one copy in the engine for
  WebSocket upgrades, one in the transport for the HTTP path), keeping two views of the same
  request consistent with two pieces of code. Conversion now belongs to the transport
  (`UndertowHttpTransport.snapshotHeaders/snapshotQueryParams`, the same names in
  `JettyHttpTransport`); the engine's WebSocket path calls them directly and its three private
  helpers are deleted. Path variables are snapshotted by `WebSocketMatch`'s compact constructor
  (it already used `List.copyOf`), so the adapters no longer copy them again.
- **Undertow no longer re-parses TLS protocols/cipher suites**: `SslConfig` already parses
  `freeway.http.ssl.protocols` / `ciphers` into `List<String>`, yet the adapter read the raw
  strings again through `prop(...)` and re-split them with a private `splitCommaSeparated` —
  two owners of one rule. It now reads `tls.protocols()` / `tls.ciphers()` directly, and the
  private `splitCommaSeparated`, the unused `keyStoreType` and the `prop(key, default)`
  overload are deleted. A new
  `UndertowTlsTest.restrictedProtocolsActuallyNarrowTheHandshake` pins that the parsed list
  actually reaches XNIO (deleting the `setSocketOption` turns it red).
- **Jetty's three `HttpConfiguration` sites converge on one factory**: the cleartext, TLS and
  h2c branches each reset `setSendDateHeader(false)` and
  `setRequestHeaderSize(maxHeaderBytes)`, so one missed change makes the Date or the header
  limit apply on only one branch. `httpConfiguration(config, secure)` is now the only
  construction point; `secure` only decides whether to add `SecureRequestCustomizer`.
- **`safeCorrelationId` is deleted from Undertow**: the support's header validation
  (`HttpHeaders.requireValidValue` rejects CTL) is already the only line of defence, and the
  adapter's UUID-replacement helper has no callers after the refactor. Jetty's method of the
  same name still has a caller (the WebSocket upgrade response), so it stays.
- **Kafka list parsing delegates to `SymbolSpec.splitList`**: `KafkaConfig.parseList`'s
  hand-written "trim, drop empty segments" was word-for-word the cascade's rule; it now
  delegates to the shared implementation, which remains the only owner of the rule.
- **Benchmark class names and README follow the 2.0 vocabulary**:
  `HttpContextLookupBenchmark` / `HttpContextOutputBenchmark` →
  `HttpExchangeLookupBenchmark` / `HttpExchangeOutputBenchmark` (the underlying type was
  already renamed to `HttpExchange`), with `repro.sh` updated; the README claim that "these
  types are package-private" is corrected — `HttpExchangeSupport` is public, and the genuine
  white-box packages are `Http1xParser` / `WebSocketFrame`.

### Fixed

- **The Kafka adapter test bound a second `JsonCodec`**: since 2.0 `JsonCodec` is a built-in
  IoC capability, and the explicit binding in `KafkaModuleContainerTest` coexisted with the
  built-in default, so `container.get(JsonCodec.class)` threw `AmbiguousBindingException`.
  The three bindings are deleted; the container's built-in provides it.

## 1.5.7 - 2026-11-02

### Fixed

- **Release bundles are no longer rejected by Central**: `central-publishing-maven-plugin`
  0.11.0 packed `maven-metadata-local.xml` / `_remote.repositories` into the bundle, and
  Central rejected the whole bundle on sight of a directory without a POM ("Bundle has
  content that does NOT have a .pom file"). Upgraded to 0.12.0 (already used by core); the
  plugin now removes that metadata before packaging.

- **The inbound header limit `maxHeaderBytes` used to be a per-engine constant**: Undertow
  hard-coded `MAX_HEADER_SIZE=8192`; Jetty's cleartext branch used a bare `ServerConnector`
  and did not even build the shared `HttpConfiguration`, so the new field (default 16 KiB)
  applied on neither adapter and was never reported. Undertow now reads `MAX_HEADER_SIZE` and
  maps it to HTTP/2's `HTTP2_SETTINGS_MAX_HEADER_LIST_SIZE`; Jetty's three branches share one
  `HttpConfiguration.setRequestHeaderSize` (the cleartext branch goes through
  `HttpConnectionFactory` too, so a Jetty default no longer overrides the shared config). The
  testkit gains `HeaderBudgetContract`: a 1 KiB budget rejects 4 KiB headers, a 16 KiB budget
  accepts them; both engines inherit it.
- **Consul did not implement the readiness seam**: `register(instance, Health)` used the
  interface default, so `ConsulClient.register` wrote the TTL check as `passing` — an
  unready instance became discoverable as soon as it registered; `markReady` was a default
  no-op, so core's readiness gate had no effect on Consul. It now writes `passing`/`critical`
  from `Health.ready()`, and `markReady` calls `/v1/agent/check/pass|fail` (404 answers false
  so the heartbeat re-registers; other non-2xx throw so core records unhealthy), with a test
  covering starting→passing.
- **`freeway.kafka.properties` may not override adapter-owned client keys**:
  `enable.auto.commit=true` would make Kafka advance offsets outside the subscriber's
  explicit commit, silently degrading handler-retry at-least-once into at-most-once;
  group/cluster/(de)serializer keys are the same. Startup rejects them and names the key.
- **The Consul module's assembly dependency is documented**: `ConsulModule` must be placed
  together with `CloudModule` (or at least `CloudDiscoveryModule`); the container declares a
  module class only once, so it cannot bring it in as a `@SubModule`.

## 1.5.6

### Removed

- **the `freeway-http` `tests` classifier dependency** (`pom.xml` dependencyManagement,
  `freeway-http-undertow`, `freeway-http-jetty`). It was declared from the initial import
  (2026-06-17), when the shared engine contract tests lived in the core's test tree — the only
  place they could be. `746e5b9` (2026-09-13) converged those contracts into this repo's own
  `freeway-http-adapter-testkit` module, where they are ordinary `src/main` classes, and the
  declaration was left behind. Verified unused rather than assumed: all 61 top-level classes in
  `freeway-http-x.y.z-tests.jar` were cross-checked against every Java source here — **zero**
  references, no wildcard import (the one `com.jujin.freeway.http.*` is in `freeway-benchmark`,
  which never declared it), no `Class.forName`, no class-name strings. Sharing between the two
  engines is the testkit's job, as `AGENTS.md` already states ("share the testkit contracts";
  "passes the testkit contracts instead of copying another adapter's tests"). undertow 39 + jetty
  35 + the rest of the reactor, all green after removal.

### Added

- **`freeway-cloud-consul` — Consul service-discovery adapter.** Binds `ServiceRegistry` and
  `ServiceDiscovery` **primary**, replacing core's `@Local` in-process defaults, so a
  non-Kubernetes deployment gets real cross-process discovery. It implements the four seam
  operations only: core's `RegistryLifecycleHook` still registers/renews/re-registers/unregisters,
  its `RegistryHealthContributor` deactivates itself once the active binding is no longer
  `@Local`, and `drainWindow()` (default `PT5S`) feeds
  `freeway.cloud.registry.shutdown-drain=auto` — none of that is re-implemented here.
  `Endpoint.scheme`/`basePath` travel in Consul `Meta` under reserved `freeway-*` keys
  (hyphens, not dots — Consul rejects a `Meta` key containing `.`; the outbound URL is rendered
  from all four fields, so dropping them would silently mis-call an https or path-prefixed
  service); application metadata is copied verbatim. The register payload writes an explicit
  `CheckID` (Consul would otherwise derive `service:{id}` and `renew` would 404) and arms the
  TTL check `Status: passing` (a TTL check starts critical, so without it the instance is
  undiscoverable until the first heartbeat). **No third-party
  client** — the agent's HTTP API is reached with the JDK `HttpClient`. Config keys are
  `freeway.cloud.consul.{agent-host,agent-port,scheme,token,ttl,drain-window}`, declared in the
  module's `ConfigKeys` and contributed to the unknown-key vocabulary. `renew` distinguishes
  "the agent no longer holds it" (404 → `false`, core re-registers) from "could not determine"
  (any other non-2xx → throws, core marks the node unhealthy and logs) rather than treating a
  403 or 5xx as a lost lease; a health entry Consul holds without a routable `Address`/`Port`
  is skipped with a warning instead of aborting discovery for the whole service. The four
  collaborators are package-private — only `ConsulModule` is public, since no public signature
  names the others. 9 tests against a stubbed
  agent plus container replacement, and a gated `ConsulIntegrationTest` (`FREEWAY_TEST_CONSUL`,
  default `127.0.0.1:8500`): adapter round-trip and a real `FreewayApp` whose lifecycle hook
  registers/deregisters through Consul. **Run against a live agent** (Consul 2.0.4 dev agent):
  13/13 green; skipped without the variable, red against a dead address. Four behaviors the
  stub could not catch were found and fixed this way (see the design doc's §3.1). Design:
  `docs/design/consul-adapter.md`.

- **every ext module now contributes its config vocabulary to the unknown-key check** — undertow,
  jetty, hikari and kafka spell their keys in a nested `ConfigKeys` table (full literals, the core
  1.5.6 style) and contribute it from `bind(Binder)`
  (`binder.contribute(KnownKeys.class).add(KnownKeys.of(ConfigKeys.class, prefix))`), like the core
  modules do. The gap this closes runs both ways: a correctly configured ext key was outside every
  vocabulary, and a typo near one could not be suggested. `freeway.kafka.*` becomes a declared
  namespace (twelve keys harvested from `KafkaConfig`; `freeway.kafka.lifecycle` stays outside —
  hook ids are identity strings, not keys). undertow and jetty share `freeway.http` with core
  (both own `freeway.http.websocket.max-frame-size`), hikari shares `freeway.db` — a vocabulary may
  share a prefix, the table must agree with it. With the core's declared-namespace rule, an ext key
  configured while its module is absent is now named (“declared but no module reads this key”)
  instead of silently ignored, and a pinning test per module keeps the vocabulary covering every
  key the module reads (new keys that skip the table turn that test red).

### Changed

- **benchmark migrated to the module-list entry points**: core 1.5.6 moved the composition tree
  (`ModuleNode`) behind `ioc.internal`, so `FreewayApp.create(ModuleNode.app("freeway-benchmark", …))`
  in `BenchApp` and its four test helpers became
  `FreewayApp.create(BenchDbModule.class, DbModule.class, CliModule.class)`. The application root's
  name is no longer an entry-point input, so the startup log's root line reads `application`.
- **benchmark CLI: one cell bookkeeping, one wiring point, no silent unknown flags** — `run` and
  `suite` each carried their own copy of "write the run row → per-round insert + event → pick the
  median round → record dispersion → apply the gates (throw on all-zero, warn on a climbing tail)";
  that now lives in `cli/BenchCell`, shared by both commands and by `suite`'s two shapes (in-JVM and
  forked), which removes the duplicated policy. `BenchRepository` is bound by `BenchDbModule`, so the
  six commands resolve one facade instead of re-deriving it from `Database` + `Coercer`; the two
  directions between `IterationResult` and the wire row `Result` are one method each
  (`toResult`/`from`), replacing `ForkedRunner.toResult` plus `SuiteCommand`'s hand-written copy;
  and `Command.Context` records which options a command read, so the dispatcher warns (never fails)
  about `--flag`s nothing consumed — a typo can no longer silently keep a default and measure a
  different cell. Removed with it: the zero-caller overloads `BenchRunner.run(5-arg)`,
  `BenchRunner.medianIndex(List)` and `Result.median(List)` (the two `List`-only forms were
  test-only spellings of the windowed ones), `RunCommand`'s never-used `modeStr`, and the duplicated
  measurement tail in `run`/`runWs` (now `summarize`). The per-mode load loops stay separate on
  purpose: that is the measurement path, where the risk of merging outweighs the gain. Command
  javadocs now list every flag they read, including that `--pause-millis`/`--taskset-*` apply to the
  forked shape only.

## 1.5.5

### Changed

- **kafka became an explicit plane: `KafkaEvents` replaces `KafkaEventSink` + `publishInbound`** —
  the core removed the bus-to-transport bridge (`EventSink`/`EventBusInbound`/`EventBridgePolicy`
  are gone from `freeway-ioc`), and the durable stream stopped being a shadow of the local bus.
  `KafkaModule` now binds one `KafkaEvents` (producer + subscription table + poller behind the
  `freeway.kafka.lifecycle` hook); entering the plane is a call-site decision:
  `events.send(topic, payload[, key])` publishes, `events.subscribe(prefix, Type.class, handler)`
  receives. The declared type is the inbound allowlist (the `freeway.kafka.allowed-event-types`
  key is gone — unmatched records are skipped unread, no reflection for undeclared classes),
  `send`'s third argument is the partition key and `ce-subject` (`EventBus.Keyed` is gone),
  and the bridge-topic override is gone: the topic you send to is the topic you poll
  (`freeway.kafka.topics` is now purely the poll set; `subscribe` warns when its prefix can match
  nothing polled). Poison stays poison (undecodable records retry then skip/DLQ); a throwing
  handler is isolated and counted, never poison — the record itself decoded fine. The ce- headers
  and `X-Event-*` legacy reads keep wire compat both ways; the package-name denylist
  (`com.jujin.freeway.boot.*`) and the class-channel branch died with the bridge — the only way
  a local event reaches Kafka now is calling `send`. Tests reshaped accordingly
  (`KafkaEventSinkTest` → `KafkaEventsSendTest`, `KafkaSubscriberTest` drives the plane's
  subscription table, `KafkaDeserializationTest` deleted with `resolveEventType`, integration and
  cross-JVM roles now enter the plane by name). **This requires the bridge-removed
  `1.5.5-SNAPSHOT` core in the local repository; 1.5.5 ships core and ext as one train.**

- **all POMs track core `1.5.5-SNAPSHOT`** (parent `freeway-parent` and `freeway.version`), so the
  adaptations below resolve. Building this tree now requires the matching core installed locally
  (`mvn install` in the core repo) or published to the snapshot repository.

- **core deleted `CorsFilter.Builder`, `CorsFilter.DEFAULT`/`HealthFilter.DEFAULT` and the bare-noun
  `StaticResourceMount` withers** — a builder that restates the policy defaults is a second owner of
  the same answer, so the shape is now `defaults()` plus `withX` withers: `Pipelines.disabledCors()`
  and the benchmark's `disabledCors()`/`disabledHealth()` read as
  `CorsFilter.defaults().withEnabled(false)` / `HealthFilter.defaults().withEnabled(false)` instead of
  a constructor call with five `null`s, and `FilterChainBenchmark` uses `defaults()`. No adapter code
  was affected — the `HttpServerConfig` binding and `HttpEngine.secure()` above are the real breaks.
- **core deleted `WebServerBuilder`; the adapters and the testkit assemble through `HttpModule`** —
  the standalone builder was a second assembly root rather than a second entry point: it kept its own
  defaults, appended its own copy of the built-in error mapper and re-derived the TLS verdict, so a
  contract test could pass against a server no application ever got. `TestServers` now composes
  `Freeway.create(new HttpModule(), …)`, binds the engine and the engine contract
  (`HttpServerConfig`) through `.id("adapter").primary()`, contributes the pipeline parts, and returns
  a `TestServer` (the container plus the `HttpServer`) whose `close()` shuts the container down;
  `EngineFixture.start` and the benchmark's `ServerHarness` follow the same shape. Assembling through
  the module also means the container's event sink is live during contracts and benchmarks — measured
  absolute numbers shift slightly, the comparison between engines does not, because every engine pays it.
- **`HttpEngine` gained `secure()`, and both adapters answer it** — the transport verdict moved to the
  component that owns the key material. `UndertowHttpEngine` and `JettyHttpEngine` resolve the shared
  `freeway.http.ssl.*` section the same way their connector builder does, so the scheme a cloud registry
  publishes can no longer disagree with the socket actually serving.
- **core renamed `WebServer` → `HttpServer`, `RequestComponents` → `HttpPipeline`,
  `withErrorMapper` → `withErrorHandlers`; moved `internal.SslReloader` → `engine.SslReloader`;
  pulled `h2Reset*` out of `HttpServerConfig` into `FreewayHttpEngine.Wiring`** — the testkit's
  `TestServer` record, `UndertowFrameProbeTest` and the benchmark harness follow the type rename (the
  harness qualifies the core type as `com.jujin.freeway.http.HttpServer` because it already imports
  `com.sun.net.httpserver.HttpServer`); javadoc references were re-pointed and `Pipelines`' class
  comment now names `HttpModule`. No `withErrorMapper` caller, `SslReloader` reference or `h2Reset*`
  read existed here — and with `h2Reset*` gone, every remaining `HttpServerConfig` field applies to
  every engine, these two included.
- **transport fields an adapter cannot map report at startup** (honor contract: applied or reported,
  never silent) — `UndertowHttpEngine` warns when `freeway.http.server.max-connections` is tuned (the
  default `0` already means unlimited, which Undertow's no-limit default matches) or
  `freeway.http.server.write-timeout` differs from the default; `JettyHttpEngine` warns the same for
  `write-timeout`, the one field it does not map. The comment that documented Undertow's two gaps
  privately is now a startup report.
- **`UndertowWebEngine` → `UndertowHttpEngine`, `JettyWebEngine` → `JettyHttpEngine`** — the types
  implement core's `HttpEngine` and plug into the `HttpServer`/`HttpModule`/`HttpServerConfig`
  family, so "Web" survived only in the adapter type names. The modules follow:
  `UndertowWebEngineModule` → `UndertowHttpEngineModule`, `JettyWebEngineModule` →
  `JettyHttpEngineModule`, and `JettyWebEngineContractTest` → `JettyHttpEngineContractTest` (the
  Undertow twin was already `UndertowHttpContractTest`). The jar's `META-INF/services` registrations
  were rewritten with the new FQCNs. Migration is one find-and-replace on `WebEngine`; every Java
  reference is a compile-time class name, so the compiler reports whatever the sweep misses.
- **Kafka envelope speaks CloudEvents**: the bespoke `X-Event-*` headers are now `ce-` headers per
  the CloudEvents Kafka binding — same logical envelope the WS mesh carries as JSON frames
  (`ce-specversion/id/source/type`, plus `ce-subject` for `Keyed` on the CLASS channel,
  `ce-time`, `ce-datacontenttype`, and the `ce-fwchannel/fworigin/fwtopic` extensions). Kafka has
  no service-registry concept, so `ce-source` names the sending node (`freeway://{origin}`),
  mirroring `ce-fworigin`. One deliberate divergence stays documented, not silent: on the TOPIC
  channel the mesh types by topic string and treats the payload as opaque, while Kafka still stamps
  the payload class (converging that would break typed topic consumers). The log is durable, so
  reads prefer `ce-` and fall back to `X-Event-*` — writes never emit legacy names
  (`legacyEnvelopeHeadersAreStillHonored` pins the fallback row). `README`/`AGENTS.md` header names
  updated; release notes and old CHANGELOG entries describe the past and stay.
- **Kafka bridge carries the sender's trace**: `ce-traceparent`/`ce-tracestate` headers when the
  sending thread holds a trace (same extensions the mesh stamps, via shared `EventTrace`), restored
  around dispatch on receipt — downstream handlers observe the sender's causality; traceless records
  dispatch bare without touching the poll thread's ambient. Trace only, never principal/baggage
  (nothing on the event path authenticates the producer). Requires `freeway-cloud` (the context
  types live there — transports enhance the cloud story, so the dependency direction is declared,
  not smuggled: it also pulls the http stack transitively). Ordering note: the trace wraps the
  `Defer` scope from the outside, because a trace bound inside would be released before the
  deferred drain runs. Async (`publishAsync`/`publishOrdered`) executor threads still drop trace —
  open follow-up, stated not hidden.
- **Kafka self-guard delegates to shared `EventOrigin::isOwn`** — identical semantics (null-safe
  equality, unknown identity never own); the three call sites (mesh fan-out, mesh inbound, Kafka
  consume) finally read as one rule.


### Added

- **Kafka redelivery window (`freeway.kafka.dedup-capacity`, default `0` = off)** — opt-in
  suppression of same-record redelivery (rebalance/restart replays carry the same CE id):
  a bounded insertion-ordered seen-set inside `KafkaEvents`, keyed on the record's CE id,
  consulted after match + successful decode and before dispatch, so poison still throws
  (DLQ path untouched) and unmatched records never occupy the window. Hits return normally
  so offsets advance; `KafkaStats` gains a trailing `duplicatesDropped` counter; a crash
  between claim and commit redelivers into a claimed id (dropped — the documented
  at-most-once hole inside this at-least-once plane). Single-transport only: no shared
  identity is minted, nothing touches the bus (carve-out to rule ②, see the core CHANGELOG).

- **contract pins for the core honor contract** — four contract-typed edges no type enforces, pinned
  so every adapter (and any new engine inheriting the testkit) carries them:
  - `ContextContract.oversizedBodyIsRejectedByTheSharedAccounting` — `maxBodySize` must surface as
    413 through the shared `AbstractHttpContext.readBody`, not a transport's own entity-limit spelling
    or a silent truncation;
  - `CompressionContract.gzipRefusedByQZeroIsNotCompressed` — `gzip;q=0` is a refusal, so negotiation
    must run through the shared `Compression` primitives, not a presence check the adapter wrote;
  - `WebSocketUpgradeContract` (new shared contract, both adapters run it) — a positive control plus
    two negatives proving `ExchangeHandler.websocket(method, path, origin)` is consulted for every
    upgrade candidate: a path no route declared and an origin outside the CORS list must abort the
    handshake;
  - `JettyTransportContractTest.maxConnectionsCapsConcurrencyAndReleasesWhenASlotFrees` — the
    applied half of the per-field config contract. The assertion pins the semantic (nothing beyond
    the cap is ever served, admission resumes when a slot frees), not the mechanism: Jetty's
    `NetworkConnectionLimit` enforces by stopping acceptance while the built-in engine closes the
    excess socket on the spot.
- **Jetty adapter: `freeway.http.jetty.dispatch-io` knob** — mirrors the Undertow adapter's key. The
  root handler used to be an undeclared-BLOCKING `Handler.Abstract`, so every request paid the
  pool hand-off from the connection's producer thread. `false` declares the handler `NON_BLOCKING`
  and runs it inline on the producer (the benchmark's raw-Jetty `keepalive` ping measured ~1.6x for
  that shape); the default stays `true`, because a Freeway handler may legitimately block on body
  reads or database calls, and blocking the shared producer/selector thread is a correctness
  problem. Malformed values keep the safe default, matching the Undertow knob.

## 1.5.3

### Changed

- **ext adapted to core 1.5.3** — version bump across all POMs (`freeway.version` → `1.5.3`, parent
  `1.5.3`). No source changes required: the adapter modules already carry the API adaptations from the
  previous iteration (`Wiring` records, `FindOptions`, `FreewayApp.create`, `SymbolSource` chain,
  `SslContexts` rename, `ErrorHandler` interface). All 24 tests pass, `spotless:check` clean.

### Changed

- **core deleted the container-less `SymbolSource.systemProperties()`; the adapters now build the shared chain
  explicitly** — core collapsed the symbol chain to one implementation: JVM system properties became a
  `SymbolProvider` tier (`SymbolProvider.systemProperties()`) and the chain itself a factory
  (`SymbolSource.of(Coercer, SymbolProvider...)`), so the standalone source that used to switch `${...}` expansion
  off and wire its own private `Coercer` is gone. The three adapters that construct themselves without a container
  now say what they are: `JettyWebEngine` and `UndertowWebEngine` pass the `Coercer` they already receive,
  `HikariPool` passes a plain `CoercerDefault` (it reads one string key and parses no spec). Standalone use is
  therefore the same chain a composed application gets, and a `-D` value containing an unknown `${...}` reference
  fails here exactly as it does under a container instead of being returned verbatim. `freeway-db-hikari` declares
  `freeway-commons` directly for `CoercerDefault`.

- **core deleted the convenience constructors of `HttpServerConfig` and `WebServer`; this repository moved
  with them** — the config now has one canonical constructor plus `defaults()` and per-field withers (the
  nested builder and the four-step delegating ladder are gone, and with them the defaults that had drifted
  to port 0 / grace 0), and `WebServer`'s public four-argument constructor — the one that hard-coded
  `secure = false`, so an ext TLS test's server answered "not TLS" — is gone too. The testkit carries the
  shared shapes (`EngineFixture.defaultConfig()`, plus a new `TestServers.start(...)` for the tests that
  assemble their own engine), and the six adapter test files that hand-built a `RequestComponents` now go
  through `Pipelines` and the builder — the same assembly path an application takes. `Pipelines` gained an
  error-handler compartment so the 413 mapping and the exception-capture assertions survived the move, and
  the benchmark's `ServerHarness` uses the same shape. A stale `target/` hid the benchmark's call site from
  the compiler once, which is why the verification below is a `clean` build.
- **docs: `CLAUDE.md` renamed to `AGENTS.md` and reorganized on the core file's sections** — the
  repository's conventions file now has the same shape as core's: intro (what this repository is,
  where the framework-wide rules live), Build, Module Map, Naming, Design Rules, Testing,
  Regressions to Watch, Commit Rules, Further Reading. The module dependency graph became the
  Module Map table, the kafka/websocket operational notes became the regressions they are, and the
  build section now states the two traps this repository actually has: `spotless:check` is bound to
  `verify` (so `mvn test` skips the format gate, and CI's `verify -Dgpg.skip=true` is not the
  offline loop), and a stale core snapshot or an incremental `target/` hides an ABI break. The
  audit docs' references were updated to the new name.
- **core: the retained `Wiring` constructor is gone, and this repository moved with it** — freeway-cloud
  deleted the 9-argument `CloudHttpClientDefault.Wiring` constructor that existed only to keep
  already-compiled callers working, so `RemoteRpcContract` (the only call site here) now passes the
  tenth argument (`null`, the built-in shutdown grace) with its behavior unchanged. The compile error
  is the migration path; a stale `target/` hides it, so the check that proves the adaptation is a
  `clean` build against the reinstalled core.
- **benchmark: the client's request-pattern constants are deleted** — `RequestPattern.PING` and
  `RequestPattern.JSON` restated request paths and expected bytes that `RequestPattern.of(spec)`
  already derives from the single scenario table, and nothing referenced them: the comment saying they
  existed "for callers that drive GET /ping without a scenario" described a call path the scenario
  table had already replaced.
- **kafka: a two-process bridge test that can only pass through the broker** — `CrossJvmEventTest`
  spawns the publisher and the subscriber as **separate JVMs** (`CrossJvmRole`), connects them with
  nothing but the broker, creates its own bridge topic per run (so parallel runs and stale offsets
  cannot interfere) and asserts both that the class event is rebuilt in the consumer JVM and that
  the string-topic event arrives under its local topic. It is gated by `FREEWAY_TEST_KAFKA` like the
  in-JVM contract test: skipped without a broker, red with a dead address, green against a live one.
  This is the case that would have caught the bridge-topic mismatch on its own.
- **kafka: the bridge contract is now tested by the wire, not by a local shortcut** — the real-broker
  contract test used one bus for both sides, so its `bus.subscribe(...)` assertions were satisfied by
  the synchronous local dispatch at publish time: it passed with the broker carrying nothing (and
  kept passing while the bridge was writing to topics nobody polled). It now runs the publisher and
  the subscriber in **two containers** with distinct origins, so an assertion on the subscriber bus
  can only pass if the record crossed the broker. Reverse-checked: pointing the subscriber at a
  different topic fails all four cases (the old version passed that too). The subscriber also warns
  at startup when `freeway.kafka.allowed-event-types` is empty — nothing is accepted in that state,
  which is indistinguishable from "the broker is silent", and string-topic events need
  `java.lang.String` in the list because that is their type header.
- **kafka: the bridge now writes the topic the subscriber actually polls** — the sink produced to
  the *local dispatch topic* (a string topic such as `orders.created`, or the event's simple class
  name for class dispatch) while `KafkaSubscriber` polls the configured `freeway.kafka.topics` list,
  so a cross-JVM event could never be delivered: the record landed in a topic nobody consumed. The
  sink now produces to the configured bridge topic and stamps the local topic in a new
  `X-Event-Topic` header; the subscriber re-publishes inbound topic events under that header
  (falling back to the Kafka topic name for records from an older producer), so class dispatch
  keeps using the type header and string topics keep their name across the bridge. Verified with
  two JVMs against a real broker: JVM A publishes, JVM B's local subscribers receive both the class
  event and the string-topic event. Two follow-ups are recorded in the audit: the
  `KafkaEventSinkIntegrationTest` passes without the broker carrying anything (its assertions are
  satisfied by the synchronous local dispatch in the same JVM — it needs a second bus to be a real
  wire test), and an empty `freeway.kafka.allowed-event-types` silently drops every consumed record
  (including string-topic payloads, whose type header is `java.lang.String`), which deserves a
  startup warning.
- **testkit: the engine contracts now start their servers the way an application does** —
  `EngineFixture` built its test servers with the raw `WebServer` constructor and an `event -> {}`
  sink, which is not the noop sentinel: `WebServer` therefore kept publishing an event object per
  request for a server nobody observes, and the contracts ran without the default error handler.
  `Pipelines` is now the builder's input (routes plus WebSocket groups, CORS/health disabled) and
  `EngineFixture.start(...)` goes through `WebServerBuilder`, so the shared contracts measure the
  same server shape as production. The six per-adapter test classes still hand-roll their own
  `new WebServer(...)` (they have engine-specific fixtures: TLS properties, transport limits, raw
  WS probes); migrating them is the remaining step and is recorded in the audit.
- **benchmark: the run events have a consumer** — `RunCommand` and `SuiteCommand` publish
  `RunStarted`/`ResultCollected`/`RunCompleted`, but nothing in the module subscribed, so the
  EventBus showcase was publish-only. `BenchEventListener` now consumes them (DEBUG: the console
  already prints the same progress) and is registered under the `bench-progress` id, which is also
  the ordering anchor an embedder adds its own subscriber after. `BenchEventListenerTest` proves
  delivery through the CLI's own container: all three subtypes reach a contributed subscriber.
  Two other audit low items were already gone: the Undertow `wsMaxMessageSize` engine field and the
  `responded()`/`completionCallback()` helpers no longer exist anywhere in the module.
- **benchmark: `bench jmh` puts the microbenchmarks in the same tables as the HTTP runs** — the
  protocol calls the JMH microbenchmarks the decision-grade input, but nothing connected them to the
  CLI: they were a console table, and `BenchmarkResult`'s `score_error`/`unit`/`mode` columns were
  written but never read. The new `jmh` command runs JMH in-process
  (`--include`, `--forks`, `--warmup`, `--iterations`, `--time`), persists one row per benchmark
  method with JMH's own `Score ± Score Error`, unit and mode, and records the JMH parameter block
  on the run row (engine `jmh`, scenario the include pattern, concurrency = forks, requests =
  iterations, warmup, runs = methods measured). `list`, `history` and `compare` therefore read JMH
  scores next to HTTP numbers; no stray `jmh-result.text` is written any more. A NaN score error
  (JMH's "cannot estimate", e.g. a single iteration) persists as 0 rather than failing the row, and
  an `--include` that matches nothing is a usage error naming the flag.
- **benchmark: every bench-table statement lives in one repository** — the five commands each
  hand-wrote their SQL in a different style: `Orm` entities in `run`/`suite`/`compare`, a
  concatenated `WHERE` with a duplicated `db.query` branch in `list`, a param-list builder in
  `history`, and two identical result fetches plus an inline join in `compare`. `BenchRepository`
  now owns them (`insertRun`/`insertResult`/`recordDispersion`, `allRuns`/`findRun`,
  `recentRuns(engine, limit)`, `runsSince(days, engine)`, `resultsSince(days, engine, benchmark)`,
  `resultsFor(runId)`, `previousRunIdFor(candidate)`), so each query has one spelling and the filters
  are testable without a command. `BenchRepositoryTest` covers what the commands previously only
  exercised end-to-end: newest-first ordering and the engine filter, insert-order result reads,
  dispersion landing on the median row, the windowed join's optional filters, and the "best earlier
  matching run" baseline rule. All five commands were re-run against a real SQLite file afterwards.
- **benchmark: a scenario is declared once, and the Undertow echo path works** — the four server
  implementations in `ServerHarness` each carried their own `switch` over the scenario (path, method,
  response bytes, content type), and the client's `RequestPattern` restated the same paths and
  bodies. `ScenarioSpec` is now the one table (method, path, content type, response body, echo/JSON/
  WebSocket flags); the Freeway routes and the JDK, Undertow and Jetty handlers all read it, and
  `RequestPattern.of(spec)` feeds the client. Adding a scenario is one enum constant plus one entry.
  `ServerHarnessTest` pins each engine's real answer against the spec (bytes and content type) and
  the echo path on all four engines — which immediately caught two real defects the old
  per-engine switches hid: Undertow's echo handler did blocking I/O on an I/O thread (UT000126, every
  `undertow-native --scenario=echo_body` request 500'd), and the generalized handler read a request
  body on `GET` scenarios (every Undertow JSON/PING request failed). The echo handler now runs on a
  worker via Undertow's `BlockingHandler`; the fixed-body scenarios keep the non-blocking sender.
- **benchmark: `BenchFork` split by role, and one definition of `--mode`** — the entry class carried
  four jobs in one 291-line file (suite orchestration, fork lifecycle, subprocess entry points,
  classpath discovery). It is now `BenchFork` (93 lines: role dispatch + the server/client child
  bodies), `ForkedRunner` (run loop, pause, median), `BenchProcesses` (JVM/classpath discovery,
  `READY` handshake, log read/cleanup) — and the mode→client-mode→scenario mapping that used to be
  copied in `RunCommand`, `SuiteCommand` and `BenchFork` (with differing defaults and a silent
  fallback) is one type, `BenchMode`. An unknown spelling (`--mode=wl`) now fails naming the flag
  instead of quietly measuring `keepalive`. The benchmark module gains its first tests for this
  code: `BenchModeTest` (aliases, spellings, WS→scenario, rejection) and `BenchProcessesTest`
  (the `READY port=` handshake). Verified by a real two-run fork and a CLI `--mode=ws` run.
- **both engines read TLS from one place, and Undertow stops hand-rolling JSSE** — the adapters each
  resolved the `freeway.http.ssl.*` keys and re-implemented the tri-state activation; Undertow also
  carried its own `KeyStore`/`KeyManagerFactory`/`SSLContext` builder that silently lacked what the
  built-in engine already had (SNI certificate selection, keystore-type detection, the null-vs-empty
  password rule, reload). Both now read `SslSettings.from(symbols)` and Undertow builds its context
  with `SslContexts.build(settings)`, so the three engines load TLS material identically; Jetty
  keeps only its own `ssl.key-password`/`ssl.key-alias` keys. The adapter config tests also share a
  `Symbols.of(Map)` double that resolves `SymbolSpec`s through a coercer like the container chain —
  the previous per-test doubles passed under the container and would have failed on the standalone
  path.
- **jetty: the WebSocket bridge is its own class** — `JettyWebEngine` carried a 110-line nested
  `JettyWebSocketBridge` (upgrade negotiation, frame plumbing, error/close mapping), which made the
  engine file 568 lines and hid the fact that the bridge is a separate collaborator. It is now
  `JettyWebSocketBridge.java`; the engine drops to 427 lines and only starts/stops the transport
  and routes the upgrade. Extraction surfaced a real constraint that is now documented on the
  class: Jetty resolves the listener's lifecycle methods reflectively and fails with
  `IllegalAccessException` when the listener class is not `public`, so the bridge must stay
  `public` — the raw-socket WebSocket probe tests caught exactly that on the first attempt.
- **one copy of every engine contract test** — the two adapters carried near-identical copies of
  three contract suites (`*CompressionTest` and `*RemoteRpcTest` were byte-identical after renaming
  the engine, `*ContextContractTest` differed by a javadoc line break). A new
  `freeway-http-adapter-testkit` module holds them once: `EngineFixture` (config, pipeline, resource
  lookup), `Pipelines`/`HttpClients` helpers, and the `CompressionContract`, `ContextContract` and
  `RemoteRpcContract` suites. Each adapter's test class is now a ~35-line subclass that names its
  engine, so the contract cannot drift between engines and a new adapter gets the whole suite for
  three small classes. ~994 lines of duplicated test code become 86; the suite still runs per
  adapter (jetty 27, undertow 28). The remaining near-copies (`*WebEngineContractTest` 69%,
  `*WebSocketProbeTest` 62%, `*EngineConfigTest` 85%) stay separate: their differences are the
  engine-specific parts (h2c, WS frame limits, adapter-only config keys).
- **the adapters now share three core seams instead of carrying their own copies** — a normalized
  diff of the two HTTP adapters showed three areas that contain no engine API at all: they existed
  because core lacked support for its own public surface. `Compression` (`acceptsGzip` + `gzip`)
  replaces the per-adapter Accept-Encoding/q-value/gzip code and the built-in engine's copy, so all
  three engines decide compression the same way. `AbstractWebSocketSession` replaces the
  request-identification half of both adapter sessions (and of the built-in engine's session):
  correlation id, start time, principal, attributes, method/path/path-variables/query/headers with
  immutable snapshots. `SymbolSource.systemProperties()` replaces the standalone system-property
  source that Jetty, Undertow and HikariCP each declared (22 identical lines ×3). The two adapter
  WebSocket sessions shrink from 232 and 348 lines to 124 and 240, and the shared `closeReason`
  helper now truncates on a UTF-8 code-point boundary — the old byte cut could re-encode to 125
  bytes, over the 123-byte close-frame limit. Engine-specific behaviour is deliberately untouched:
  the transports, per-request dispatch, response mapping, TLS and the documented divergences
  (404 bodies, `readTimeout=0`, header budgets, WS frame limits) stay in each adapter.
- **benchmark: the JMH protocol defaults live in the code, not only in the document** — the
  protocol declares 2 forks, 5×1s warmup, 5×1s measurement and `thrpt`, but no benchmark class
  carried a single strategy annotation, so a plain JMH invocation used JMH's own defaults, and the
  README's example (`-f 0 -wi 5 -i 5`) contradicted the protocol in the other direction. All eight
  benchmark classes now declare `@BenchmarkMode(Mode.Throughput)`, `@OutputTimeUnit(SECONDS)`,
  `@Warmup(5×1s)`, `@Measurement(5×1s)` and `@Fork(2)`, which a plain `org.openjdk.jmh.Main`
  invocation obeys; command-line flags still override them for local iteration, and the README says
  plainly that such a run is reference-only.
- **benchmark harness: assembled by `WebServerBuilder`, so the measured server is the standalone
  one** — `ServerHarness` built its Freeway servers with the raw `WebServer` constructor and a fake
  `event -> {}` sink, which is not the noop sentinel: `WebServer` therefore kept
  `publishEvents = true` and constructed an event object for every request, measured in all three
  Freeway-based engine paths even though nothing observed it. The harness now goes through
  `WebServerBuilder` (the assembly a standalone application uses), which installs the noop sink
  sentinel and appends the default error handler — so the harness no longer passes
  `ErrorHandlers.defaultHandler()` itself, and 413/400 scenarios still return what a real
  application returns. CORS and health remain explicitly disabled, with the reason in the code: the
  scenarios send no `Origin` and probe no health endpoint, so an enabled built-in would add
  per-request work unrelated to what is being compared.
- **benchmark CLI: one table, one number style, one usage-error path** — the five commands each
  formatted their own way (`list` printed bare columns with a `─` rule, `history` and `compare`
  padded their own Markdown, `run` printed raw `%.0f` rates next to `suite`'s `1.20M`), and a bad
  flag surfaced as a stack trace. Now `BenchFormat` owns the formatting: one Markdown renderer with
  numeric columns right-aligned and a bold median row, and `rps()`/`micros()`/`delta()` everywhere,
  so a rate reads `17.3k` in every command. Commands answer to an explicit `Command.name()`
  instead of matching `getSimpleName()` against `"<command>Command"`, so renaming a class can no
  longer silently unhook it, and `CliModule.dispatch` takes just the argument array (the container
  comes from the runtime hook it already captured). A bad flag, an unknown engine/scenario, or a
  non-numeric list is a `UsageException`: one `Error:` line plus a usage hint, exit code 1, no stack
  trace — internal failures keep theirs. `--output` now validates its extension (`run` writes JSON,
  `suite` writes Markdown), which used to be silently ignored: `run --output=report.md` happily wrote
  JSON into a `.md` file. `run` also resolves the engine and scenario before it inserts the run row,
  so a usage error no longer leaves a half-created run behind.
- **benchmark: one package root, and the dependency runs one way** — the module carried two homes
  (`com.jujin.freeway.bench.*` and `com.jujin.freeway.benchmarks.*`) with a cycle between them:
  `BenchFork` imported `bench.cli.BenchRunner` while `BenchRunner` imported
  `benchmarks.ServerHarness`/`client.*`. Now `ServerHarness` is `bench.harness`, `Http11Client` and
  `WsClient` are `bench.client`, `Result` sits in `bench.model` beside the other result types, and
  both `BenchFork` and `BenchRunner` are in `bench.run` — reusing the measurement loop no longer
  means depending on the CLI package. Three JMH classes that only use public API move to
  `bench.jmh`; the five that need package-private engine internals stay in their core packages on
  purpose, each saying so in its javadoc, and the README explains why this module owns no
  `com.jujin.freeway.http` package. `BenchFork`'s subprocess main class is derived from its own
  class now instead of a hardcoded string, and `BenchRunner.stddev` is public because two commands
  use it across the new boundary. `com.jujin.freeway.benchmarks.*`, `bench.cli.BenchRunner` and the
  three old JMH class names are gone — update `exec.mainClass` and any JMH class argument.
- **hikari: `invalidate` destroys, and the HikariCP divergences are stated** — core `1.5.2` adds
  `Pool.invalidate(PooledConnection)`, the pool-level way to say "destroy this connection, do not
  recycle it"; the adapter implements it with `HikariDataSource.evictConnection`, which removes the
  entry and physically closes the connection. Previously the framework could only close the handle,
  and under HikariCP that means rollback + state reset + recycle — a connection whose state could
  not be restored would go back into the pool with `autoCommit` still off. Because HikariCP's proxy
  must not be closed after its entry was evicted (its reset path throws), `release` now recognizes
  an invalidated handle and becomes a no-op, which is what the `Pool` contract promises for the
  invalidate-then-release cleanup order. The class javadoc also records the two `PoolConfig`
  divergences (HikariCP rewrites durations below its own floors and ignores `cleanInterval`), the
  always-zero `longLeased`, and that `close()` does not drain. The adapter tests went from 13 cases
  with tautological assertions to 19 with real ones, and `HikariPoolModule` itself (primary-vs-plain
  pool selection, the leak-detection symbol cascade) now has coverage.
- **kafka: the module is `final` and its runtime hook is namespaced** — `KafkaModule` was the only
  adapter module that was neither `final` nor hook-prefixed: the runtime hook id `"kafka-sink"` is
  now `KafkaModule.LIFECYCLE_HOOK` = `"freeway.kafka.lifecycle"`, matching core's
  `freeway.<module>.<thing>` ids; rename the id in any `before/after` ordering that referenced the
  old string. The javadoc states why its bindings carry no `.id()/.primary()` (`KafkaEventSink` and
  `KafkaSubscriber` have no framework default to outrank, so an application's own binding must fail
  loudly instead of losing silently).
- **aligned with Freeway core `1.5.2-SNAPSHOT`** — `freeway-parent` and the
  `freeway.version` property move together to `1.5.2-SNAPSHOT` (root and all
  five adapter modules, plus the new testkit). The engine RPC tests compile only against the 1.5.2
  API, so the parent and the dependency version cannot drift apart.
- **RPC endpoints are declared, not built per mapping** — core 1.5.2 replaces
  the per-mapping endpoint factory with an `RpcExport` data declaration served
  by a contributed wildcard route, and drops the call bus from the RPC path:
  `RpcEndpoint.route(export, handler, codec)` takes the handler instance and
  stays container-free for standalone assembly. The Jetty and Undertow RPC
  tests therefore feed a `RouteIndex` directly, naming their export and
  dropping the fake container and the bus entirely.
- **no adapter code changes** — the four adapters keep their public surface;
  only the version pins and the two engine RPC tests are touched.
- **module composition is a tree now** — core 1.5.2 deletes
  `ModuleEx.subModules()` and `ModuleTree`: composition is a `ModuleNode` value
  built at the entry point, and a module that only groups others becomes a
  fragment factory. `freeway-benchmark` follows: `BenchDbModule` is a leaf
  (it only contributes `SchemaEntity`), and `BenchApp` composes
  `ModuleNode.app("freeway-benchmark", BenchDbModule.class, DbModule.class,
  CliModule.class)` — modules are named by class, since none of them takes
  constructor arguments.
- **kafka: one home for the keys, and the sink obeys its "must not throw" contract** —
  `KafkaConfig` now declares the twelve `freeway.kafka.*` keys (name, type, default) and resolves
  them in `from(SymbolSource)`, so `KafkaModule` no longer restates a key or a default. The twelve
  `@Value` annotations were dead — the container never calls a static factory — so editing them
  changed nothing and the defaults lived in three places; `suppress-own` is now read strictly, so a
  typo fails naming the key instead of silently disabling own-event suppression. `KafkaEventSink
  .send` swallows a synchronous producer failure and skips a null payload, as the `EventSink`
  contract requires; the DLQ now preserves the record **and then** consults `poison-policy`
  (previously `fail` was unreachable once a DLQ existed, contradicting the README); the wire header
  names live in one `KafkaHeaders` class shared by writer and reader.
- **benchmark: the harness refuses to mislabel an engine, and the regression gate reaches the exit
  code** — `com.sun.net.httpserver.HttpServer` caches its provider once per JVM, so a second bare
  engine in the same invocation would have been measured with the first engine's code and reported
  under the second engine's name; `bare()` now fails naming both engines. `compare` sets exit code
  2 when it reports regressions (contract: 0 = success, 1 = usage error), and a zero-score baseline
  no longer yields ±Infinity. The three Freeway-engine assembly methods collapse into one path, and
  the module has tests for the first time (the provider guard plus a ping smoke test).
- **undertow: `read-timeout=0` means "no deadline", and the header budget matches the built-in
  engine** — the shared contract says `0` disables the timeout, but Undertow reads `0` as "already
  expired" for the request-parse timeout, so a slow or segmented request header was dropped
  mid-request; both socket timeouts now take Undertow's spelling of disabled (`-1`). `MAX_HEADER_SIZE`
  drops from a hardcoded 64 KiB to the built-in engine's 8192, so the same request is no longer
  accepted by one engine and rejected by the other — the comment claiming it "maps the shared
  config" is gone with it. Both are pinned by a raw-socket test that fails on the old mapping.
- **jetty: `close()` keeps the interruption visible** — it swallowed `InterruptedException` (from the
  graceful-shutdown await) without restoring the interrupt flag; Undertow's close already did.
- **undertow: unreachable WebSocket oversize checks removed** — the cap is enforced while Undertow
  fills the buffer (the `getMaxTextBufferSize()`/`getMaxBinaryBufferSize()` overrides), so an
  oversized message fails the read with a 1009 close and never reaches the listener; the manual
  re-checks (plus a javadoc claiming Undertow cannot bound the buffering) could not run. The 1009
  contract stays pinned by `UndertowFrameProbeTest`.
- **benchmark: `Scenario.valueOf(scenario.toUpperCase(Locale.ROOT))`** — under a Turkish locale
  `"ping"` would have uppercased to `"PİNG"` and failed to resolve; the two CLI call sites now spell
  the locale out, matching the rest of the module.
- **benchmark: the reported numbers describe the same server every engine runs** — the scenario
  payloads now come from the client's own `RequestPattern` constants (the bytes the server answers
  with and the bytes the client expects are the same constant, so a mismatch can no longer turn every
  request into a silent "engine 100% error"), the Freeway pipeline carries production's
  `ErrorHandlers.defaultHandler()` so a 413/400 scenario is measured as the response a real
  application returns, and the three engine-assembly methods collapse into one `freewayWith(engine,
  scenario)` path. The `compare` query orders its rows (`ORDER BY id ASC`), so "the last iteration
  wins" no longer depends on the database's return order; a null `commit_sha` no longer NPEs the list
  command; `Http11Client.sendPing()`/the single-arg constructor and the unused `coercer`/`orm` locals
  in two commands are gone.
- **benchmark: one measurement type, one median, no re-query** — the report row
  (`SuiteCommand.SuiteResult`) now holds the shared `BenchRunner.IterationResult` instead of
  restating rps/p50/p95/p99, which also puts `errors` in the suite table and the written report;
  `BenchmarkResult.of(...)` became `forHttpIteration(...)`, filling `unit`/`score_error` inside so no
  call site passes the magic `"req/s"`/`0`; and both commands take the median iteration's id from the
  insert that created it (`orm.insert(...).longKey()`) instead of re-querying the table, sorting and
  updating — the duplicated "stddev + SELECT * + UPDATE" block is gone, and
  `BenchRunner.medianIndex(...)` is the one definition of which iteration represents a run.
- **benchmark: the CLI has tests** — `BenchCliTest` covers the median choice, the row factory, and an
  end-to-end `bench run` (SQLite in-memory) that asserts three persisted iterations, the dispersion on
  exactly one row, and that the marked row is the median iteration (mis-marking it fails the test).
- **benchmark follows the `HttpContextImpl.reset` signature** — core 1.5.2
  narrowed the reset call, so the three HTTP benchmarks drop the position
  argument that no longer exists. Without this the benchmark module does not
  compile against the current core (`mvn clean test` was the real verdict —
  the earlier BUILD SUCCESS came from a stale `target/classes`).
- **spotless** — the two reworked RPC tests are re-flowed to
  google-java-format 1.36.1, the format `verify` enforces.
- **Build**: third-party versions upgraded to latest stable: Undertow
  2.4.3.Final, Jetty 12.1.13, SQLite JDBC 3.53.4.0, H2 2.5.250, SLF4J 2.0.19;
  spotless-maven-plugin 3.10.2, maven-gpg-plugin 3.2.8, benchmark
  exec-maven-plugin 3.6.4. Kafka Clients 4.3.1, HikariCP 7.1.0, JUnit 6.1.3,
  JMH 1.37 and robaho httpserver 1.0.29 were already the latest stable
  releases. The maven-source-plugin and maven-compiler-plugin majors are still
  betas and stay on 3.4.0 / 3.15.0.

## 1.5.1

### Changed

- **aligned with Freeway core `1.5.1`** — `freeway-parent` and the
  `freeway.version` property move to `1.5.1` (root and all five adapter
  modules). No adapter API changes were required: core 1.5.1 is fully
  backward compatible (additive `HttpServerConfig` fields with defaults,
  additive `Http2Connection` overload, docs-only `Extension.asMap` note).
- **adapter knobs resolve through the config cascade** — both HTTP engines
  and the Hikari pool take an injected `SymbolSource`, so `freeway.http.*`
  and `freeway.db.pool.leak-detection` honor CLI, JVM properties, env and
  files instead of JVM properties alone. Direct construction keeps a
  system-properties-only fallback with identical behavior (no test changes).
  Malformed `freeway.http.websocket.max-frame-size` now fails startup
  naming the key instead of silently falling back.
- **HikariCP foreign-release guard** — releasing a connection that belongs
  to another pool fails with an actionable `SqlException` (closing it would
  shut a foreign physical connection); mirrors core `PoolDefault`.
- **modernized idioms** — explicit imports (no wildcards), `Thread.ofPlatform`
  thread factories, named daemon Kafka workers, `Math.floorMod` key buckets,
  collapsed `DatabaseStats` branches.

## 1.5.0

### Changed

- **aligned with Freeway core `1.5.0`** — `freeway-parent` and the
  `freeway.version` property move to `1.5.0` for all adapters.
  `freeway-mq-kafka` config typing migrates from the removed
  `commons.config.ConfigSpec` to `ioc.symbol.SymbolSpec` (same
  `of(key, type, default, parser)` / `key()` / `parse()` shape). Core's
  engine/internal visibility narrowing and the Default/Impl naming
  settlement touch no adapter API — adapters build against the public
  surface only (`CoercerDefault`, `JsonCodecDefault`, `ExchangeMetaDefault`
  keep their 1.4.0 names).

## 1.4.0


### Changed

- **build**: aligned with Freeway core `1.4.0`; typed Kafka config
  resolution migrated from the removed `ConfigValues` to `ConfigSpec`.
- **mq-kafka**: aligned with the core message-domain rename
  `EventBridge` → `EventSink`. `KafkaEventBridge` is now
  `KafkaEventSink` — installed via `EventBus.addEventSink` /
  `removeEventSink`, hook id `kafka-bridge` → `kafka-sink`; inbound
  publishing uses the `EventBusInbound` SPI (`publishInbound(event,
  eventId)` / `publishInbound(topic, payload, eventId)`), which replaces
  the removed `EventBus.publishInboundWithId`. Requires the next core
  release after 1.3.11.

## 1.3.11

### Fixed

- **mq-kafka**: `freeway.kafka.max-retries` / `retry-backoff-ms` /
  `concurrency` went through bare `Integer.parseInt` — a malformed value
  surfaced as a `NumberFormatException` with no context. Parsing now uses
  the core's `ConfigValues` (new in `ioc.symbol`, core ≥ this release's
  dependency baseline) and fails fast naming the key and the rejected raw
  value, matching the `HikariPool` precedent. Regression test pins the
  message shape.

## 1.3.9

### Changed

- **Build**: aligned with the released Freeway core `1.3.9` (was
  `1.3.8-SNAPSHOT`). All adapters build and test against the core release;
  no API breaks — the release is additive on the core side.

### Notes

- **No adaptation needed for the new message-domain APIs** (verified):
  `EventBus.stream()` is a local subscription view and deliberately never
  crosses the MQ bridge; `CallBus` is strictly in-process (its javadoc
  defers remote invocation to freeway-cloud), so there is no Kafka RPC
  bridging to add; the Jetty/Undertow contexts construct the core
  `SseEmitter` directly, so its new reactive pump (`from(Flow.Publisher)`)
  works through both engines without adapter changes.

## 1.3.8-SNAPSHOT

### Changed

- **Build**: aligned with the released Freeway core `1.3.8` (was
  `1.3.8-SNAPSHOT`); Jetty/Undertow
  adapters, WebSocket sessions, contract tests, and the benchmark harness
  aligned with the tightened HTTP SPI and its naming (`HttpContext`,
  `RequestComponents`, `ErrorHandler`, `Http1xParser`).
- **Kafka**: cross-JVM event-bus semantics — outbound envelopes now carry
  `X-Event-Origin` (node identity: `freeway.kafka.client-id`, else a
  per-process UUID) and `X-Event-Channel` (`CLASS`/`TOPIC`); inbound dispatch
  mirrors the channel, so class events re-enter the class channel and topic
  events the topic channel (header-less messages from older producers keep
  topic dispatch). Events are consumed via `EventBus.publishInbound`, so
  inbound traffic is never re-bridged (no queue loop). Own re-broadcast
  events are suppressed by default (`freeway.kafka.suppress-own`, default
  `true`, disable for DLQ replay) to avoid duplicate local delivery in
  publish-and-subscribe-topology nodes.
- **Kafka**: events implementing `EventBus.Keyed` are now published with
  `key()` as the Kafka record key — per-aggregate ordering on the broker and
  key-partitioned parallel consumption (previously every record carried a
  null key, so `freeway.kafka.concurrency` serialized all messages into one
  bucket). Every envelope also carries an `X-Event-Id` UUID for correlation;
  delivery stays at-least-once (documented on `KafkaEventBridge`) —
  consumers needing exactly-once must deduplicate by their own business key.
- **HTTP adapters**: SSL configuration now reads the shared
  `freeway.http.ssl.*` keys of the built-in engine, including the new
  `key-store-type`, `trust-store*`, `client-auth`, `protocols` and `ciphers`
  options (Jetty and Undertow). HTTP/2 over TLS is keyed on
  `freeway.http.ssl.http2` with the core's default of `true` on both
  adapters; the old Jetty-only `freeway.http.http2` remains as the h2c
  (cleartext) toggle and is ignored when TLS is enabled.
- **HTTP adapters**: the shared `HttpServerConfig` knobs are now honored
  where the underlying server supports them — `read-timeout` (Jetty idle
  timeout; Undertow idle + parse timeouts), `backlog`, `receive/send-buffer-size`,
  and `max-connections` (Jetty only, via `NetworkConnectionLimit`).
  Undertow's previous hardcoded 60s/30s idle/parse defaults are replaced by
  the shared 30s default. `write-timeout` and Undertow's `max-connections`
  have no server equivalent and are documented as ignored.
- **HTTP adapters**: gzip response compression implemented with the built-in
  engine's exact semantics (`ResponseFraming` gates, `Vary: Accept-Encoding`,
  compressed `Content-Length`) — enabled by default, min-size 256.
- **Kafka**: `KafkaConfig` now resolves `@Value` on the canonical constructor
  because the refactored IoC `@Value` annotation no longer targets record
  components.
- **DB**: `HikariPool` maps `freeway.db.pool.health-check-timeout` to
  HikariCP's validation timeout.
- **Build**: removed the orphaned `freeway-http-robaho/` directory (stale
  build output from the pre-refactor module that referenced the removed
  `Module2` SPI; it had no sources or POM). The robaho `httpserver` library
  itself stays as a benchmark dependency for the `robaho-native` engine.
- **Docs**: benchmark protocol table updated to the `Http1xParser` naming.
- **CI**: Dependabot refined for Maven and GitHub Actions — weekly Monday
  morning runs, `increase` versioning strategy, and ignore rules for Freeway
  core artifacts, SNAPSHOT versions, and the SLF4J 2.1.0 alpha.

### Fixed

- **Kafka**: consumer close now uses the non-deprecated
  `Consumer.close(CloseOptions)` API with the same 5-second timeout.
- **Undertow**: binary WebSocket frames no longer reference the deprecated
  `org.xnio.Pooled` type (Undertow's `BufferedBinaryMessage#getData()` still
  returns it; the buffers are consumed through local type inference).
- **Kafka tests**: `MockConsumer` construction is marked with a targeted
  deprecation suppression because Kafka 4.3.1 deprecated both public
  constructors without a non-deprecated replacement.
- **Benchmark**: fixed the Javadoc link to `BenchApp` in `CliModule` (the
  reference was unqualified across packages, so Javadoc could not resolve it).

## 1.3.7-SNAPSHOT

### Changed

- **Build**: upgraded to Freeway core `1.3.7-SNAPSHOT` and adapted to its
  breaking rename of `HttpContext.headerSet(...)` to `setHeader(...)` in the
  Jetty/Undertow adapters, contract tests, and benchmark harness.
- **Build**: third-party versions upgraded to latest stable: Jetty 12.1.12,
  JUnit 6.1.3, spotless-maven-plugin 3.9.0 (google-java-format 1.36.1 kept);
  benchmark build plugins: maven-compiler-plugin 3.15.0,
  exec-maven-plugin 3.6.3, maven-dependency-plugin 3.11.0.

## 1.3.6 (2026-08-07)

### Added

- **freeway-benchmark**: JMH-based benchmark module migrated from Freeway core,
  covering HTTP, WebSocket, and DB adapter workloads (`c07c84a`).
- **freeway-http-jetty**: Jetty 12 HTTP engine + WebSocket adapter re-added
  alongside the Undertow adapter.
- **Kafka**: `freeway.kafka.allowed-event-types` allowlist prevents
  deserialization of arbitrary classes; `freeway.kafka.poison-policy` (`skip` |
  `fail`) controls poison-message handling. Unit tests cover topic parsing,
  allowlist resolution, and poison policy parsing.
- **Kafka (breaking)**: the allowlist is empty by default, so typed events are
  now denied until `freeway.kafka.allowed-event-types` is configured; previously
  any class name from the classpath was deserialized.
- **HTTP adapters**: real contract tests for Jetty and Undertow (GET, HEAD
  Content-Length, blocking body echo on a dispatched worker thread).
- **Undertow**: WebSocket receives now enforce
  `freeway.http.websocket.max-frame-size` (default 64 KiB, `0` disables the
  limit); oversized messages are rejected with a 1009 close frame and never
  reach application code. Note: Undertow 2.4 buffers the full message before
  the receive listener runs, so the cap cannot bound the transient buffering
  itself — it bounds message processing and closes the connection.

### Changed

- **Build**: third-party versions centralized in the root POM and upgraded to
  latest stable: Undertow 2.4.2.Final, Jetty 12.1.11, Kafka Clients 4.3.1,
  HikariCP 7.1.0, SQLite JDBC 3.53.2.1, H2 2.4.240, JUnit 6.1.2, SLF4J 2.0.18.
- **Benchmark CLI**: `BenchApp` disables SPI auto-discovery and installs
  `DbModule` explicitly, so the Jetty/Undertow engine modules on the classpath
  no longer collide (duplicate `freeway.db.migration` hook / multiple primary
  `HttpEngine`).
- **BenchRunner**: percentile computation only samples successful requests;
  worker threads replaced with virtual threads; `--mode=ws` requires
  `--scenario=ws_echo`.
- **SuiteCommand**: median lookup queries by `run_id` instead of scanning the
  whole results table; shared `BenchFormat` helper replaces duplicated
  formatting code; unused variables removed.
- **BenchmarkRun**: `gitSha()` result is cached per JVM instead of forking `git`
  for every run.
- **Undertow**: handler execution dispatched from I/O threads to the worker
  pool; worker pool default restored (ioThreads × 8) instead of a single
  thread; graceful shutdown waits in milliseconds instead of truncating to
  whole seconds.
- **Jetty/Undertow**: HEAD responses report the same `Content-Length` as GET
  (RFC 7231 §4.3.2); 204/304 responses omit it.
- **WebSocket adapters**: sends are asynchronous and non-blocking (safe from
  receive/I/O threads); send failures are logged rather than thrown, and
  `close()` initiates the close handshake without waiting.
- **Jetty**: request header snapshots (HTTP + WebSocket sessions) are
  lower-cased for case-insensitive lookup, matching Undertow.
- **Hikari**: `stats()` now reports cumulative borrow wait time and survives
  queries after the pool is closed.

### Fixed

- **Jetty**: SSE now streams events on the open response (`last=false` per
  write) and completes on emitter close; previously every write was sent with
  last-content semantics so only the first write reached the client and later
  events were silently dropped.
- **Jetty**: `freeway.http.websocket.max-frame-size=0` now actually disables
  the message-size limit (previously Jetty's 64 KiB default remained).
- **Jetty/Undertow**: `headerSet` rejects invalid response header names
  (CR/LF/colon/non-ASCII) with `IllegalArgumentException`, closing the
  CR/LF header-name injection path on Undertow and matching core's
  `validateHeaderName`.
- **Tests**: Undertow 1009 oversized-frame probe; Jetty multi-event SSE
  streaming test; response header-name validation tests on both adapters.
- **Kafka**: `close()` now releases the DLQ producer and worker executor even
  when the poll thread outlives the join window (previously leaked non-daemon
  threads hung JVM shutdown); retry backoff is capped at 60 s (an uncapped
  shift overflowed to a negative sleep that livelocked the poll loop); a
  failed DLQ write no longer commits the poison offset — the message is
  redelivered instead of silently lost; poll-loop failures pause briefly
  instead of busy-spinning on the same uncommitted batch.
- **Benchmark**: `bench run` now persists `score_error` (the median row is
  located by DB query instead of an in-memory id that is always 0);
  `--scenario=echo_body` fails fast instead of silently benchmarking GET
  /ping; the WS client counts close frames and payload mismatches as errors;
  the benchmark module's deploy exclusion is corrected (`maven.deploy.skip`
  plus the central-publishing `skipPublishing` property).
- **Undertow**: server options set explicit bounds — 60 s idle, 30 s request
  parse, 64 KiB header budget, and `maxBodySize` propagated to parser-level
  entity/multipart limits (previously Undertow's 2 MiB default silently
  overrode larger configured limits); the parser's `RequestTooBigException` is
  normalized to `BodyTooLargeException` so oversized bodies map to 413 through
  the core exception mapper instead of an unhandled 500; SSE writes are
  non-blocking (a slow SSE client no longer pins a worker thread); WebSocket
  receive errors close the channel; `freeway.http.ssl.key-password` is honored
  (JKS keystores with a separate key password now load).
- **Jetty/Undertow**: WebSocket close reasons are truncated to 123 UTF-8
  bytes (RFC 6455); 205 responses carry no body or Content-Length (matching
  core's 204/205/304 handling).
- **Undertow**: WebSocket send failures are now logged (previously the null
  send callback made failures invisible — the connection silently broke).
- **Kafka**: the producer's `client.id` gets a `-producer` suffix so it is
  distinguishable from the consumer in broker metrics.
- **Tests**: Jetty WebSocket frame probe (handshake, text echo, close,
  oversized-message rejection); 413 payload-too-large boundary tests on
  both adapters; TLS/h2 startup tests on both adapters (self-signed PKCS12
  fixture in test resources).
- **Jetty**: h2 over TLS is fixed — the missing `jetty-alpn-java-server`
  dependency crashed the listener at startup ("No Server ALPNProcessors!")
  and the SSL connector routed to HTTP/1.1 instead of through the ALPN
  factory, so h2 was silently never negotiated. New TLS/h2 tests cover
  HTTPS, h2 via ALPN, and h2c.
- **Build**: CI pins `actions/checkout` and `actions/setup-java` to commit
  SHAs with read-only job permissions.
- **Docs**: README documents the lack of WebSocket send backpressure and that
  `KafkaEventBridge` events carry a null key (keyed fan-out does not apply to
  them).
- **Jetty**: 205 responses now also drop a non-empty body on write (the
  body-allowed guard missed the write-eligibility condition, emitting a
  chunked 205 body; Undertow already dropped it).
- **Undertow**: pooled ByteBuffers are freed after binary and close messages
  (previously leaked one pooled allocation per binary message/close frame);
  the SSE write queue is bounded (a slow client surfaces backpressure as an
  `IOException` from the emitter instead of buffering without bound); the
  oversized-message probe test tolerates close-frame-or-EOF flush ordering.
- **Kafka**: `close()` interrupts the poll thread so it cannot linger in a
  bounded backoff/commit/DLQ send after shutdown, publishing into a closing
  EventBus or hitting the already-closed DLQ producer.
- **Benchmark CLI**: startup crash (`Duplicate contribution id
  freeway.db.migration` caused by double-installed `DbModule`).
- **Benchmark**: percentiles were computed from zero-filled failure slots,
  dropping successful samples.
- **Kafka**: `close()` no longer races `consumer.close()` against the poll
  thread (the consumer is closed from the poll loop only); poison messages are
  logged at error level instead of silently skipped; tombstone records (null
  value) are skipped instead of NPE-ing into the poison path; batch commits are
  bounded by a timeout.
- **Kafka**: allowlist/topics are parsed once per subscriber instead of per
  message; container-level test verifies `@Value` injection of `KafkaConfig`.
- **Jetty**: request handler exceptions now logged at error level instead of
  returning a bare 500; 500 fallback only writes when the response is not yet
  committed; graceful shutdown waits in milliseconds instead of whole seconds.
- **Undertow**: 500 fallback only writes when the response has not started.
- **Benchmark CLI**: command dispatch returns a status code so unknown commands
  exit non-zero *after* the application shuts down cleanly.
- **Benchmark**: timed-out requests are counted as errors; `gitSha()` cache is
  synchronized and now also caches failures (no per-run `git` fork outside a
  repository); history/list show local time; WebSocket close frame is masked.
- **BenchFork**: WebSocket mode selects the `ws_echo` scenario and works
  end-to-end; classpath is derived from the code source so forks work from any
  working directory.
- **Kafka**: `freeway.kafka.client-id` is configurable for producer/consumer;
  unknown `poison-policy` values fail fast; null header values are treated as
  absent.
- **Jetty/Undertow**: WebSocket upgrade 500 fallback respects committed
  responses; 204/304 responses drop a stale `Content-Length`; locale-safe
  header matching in Jetty; echoed `X-Request-Id` is sanitized so a
  correlation id cannot inject response headers.
- **Hikari**: pool construction failures are wrapped in `SqlException`; ignored
  `PoolConfig` fields are documented; tests cover borrow metrics.
- **Compare**: no matching earlier baseline now fails with a clear message
  instead of silently comparing a run against itself.
- **Kafka**: shutdown stops processing an already-polled batch (no publishing
  into a closing EventBus); producer close is bounded to 10s and the bridge is
  closed explicitly by the module; MockConsumer test covers the
  consume/publish/close path.
- **History**: results are fetched via a JOIN over the same time window,
  removing SQLite's per-statement parameter limit; `--days` must be positive.
- **Suite**: `--mode=ws` validates scenarios and engine support up front.
- **Kafka**: `freeway.kafka.properties` passes arbitrary client options
  (TLS/SASL etc.) through to producer and consumer.
- **Kafka**: `freeway.kafka.max-retries` / `retry-backoff-ms` add exponential
  backoff retries; `freeway.kafka.dlq-topic` moves poison messages to a
  dead-letter topic (preserving `X-DLQ-Original-Topic` / `-Offset` / `-Reason`
  headers); `freeway.kafka.concurrency` fans processing out by key while
  preserving per-key ordering.
- **HTTP adapters**: Jetty and Undertow serve HTTPS when
  `freeway.http.ssl.enabled` is set (`key-store` / `key-store-password`, JKS or
  PKCS12); Jetty additionally supports HTTP/2 (`freeway.http.http2`: h2 via
  ALPN under TLS, h2c otherwise) and a configurable WebSocket frame limit
  (`freeway.http.websocket.max-frame-size`); Undertow's I/O-thread dispatch can
  be disabled with `freeway.http.undertow.dispatch-io=false`.
- **HTTP adapters**: `ctx.maxBodySize` is enforced from
  `HttpServerConfig.maxBodySize()` on both Jetty and Undertow.
- **Hikari**: `freeway.db.pool.leak-detection` enables Hikari's leak detection.
- **Build**: GitHub Actions CI (`mvn verify -Dgpg.skip=true` on JDK 25) and
  Dependabot keep the build green and dependencies current; Apache-2.0 license
  headers added to all sources; Spotless (google-java-format) enforces a
  consistent style at `verify`.
- **Docs**: `docs/release.md` documents the snapshot release flow (verify →
  changelog → tag → deploy → benchmark archive).
- **Benchmark**: `compare`/`list`/`history` render local time and tolerate null
  `created_at` rows.
- **Benchmark**: removed dead code (`Result.percentile`,
  `Http11Client` unused fields/overload); imports and fully-qualified names
  cleaned across modules.
- **Build**: added missing XML declaration to the Kafka POM, removed the unused
  `kafka_2.13` test dependency, fixed `ModuleEx {` formatting.
- **Benchmark**: implemented warmup, WebSocket support, score error tracking,
  and regression detection; unified forked and in-process runners (`7253337`).
- **Build**: added SCM override to parent POM (inherited value pointed to the
  wrong repository), fixed test-jar dependency version from
  `${project.version}` to `${freeway.version}` (`c1ef18e`).

## 1.2.1 (2026-06-22)

### Changed

- Adapted to core IoC flush fix (`05c9583`).

## 1.2.0 (2026-06-22)

### Removed

- **freeway-http-robaho**: JDK `HttpServer` + robaho WebSocket adapter.  The adapter's
  abstraction overhead (~20%) came from JDK's `HttpExchange` response serialization,
  per-request object allocations, and eager query-param parsing — all paths that
  `FreewayHttpEngine` (core's built-in raw-socket engine) eliminates entirely.
- **freeway-http-jetty**: Jetty 12 HTTP engine + WebSocket adapter.  Core already
  provides HTTP/2 and WebSocket natively via `FreewayHttpEngine`.

### Changed

- **Undertow**: engine module now binds `HttpEngine` with `primary()`, using the core's
  engine-switching mechanism — the primary binding is what selects the active engine at
  runtime, not a hardcoded default.
- **Undertow**: added `flush()` no-op stub on `UndertowWebSocketSession` —
  Undertow sends frames immediately, no buffering.
- **Undertow**: `statusCode()` renamed to `status()` to match core API.

### Fixed

- **Kafka**: retry on transient producer errors + executor shutdown synchronisation
  (`d114d3f`).
- **Kafka**: poison-pill resilience — recover after fatal errors without broker restart
  (`9dd5cb6`).
- **Undertow**: `onError` protection — guard listener callback against engine-internal
  exceptions (`d114d3f`).
- **WebSocket**: close state machine — single close frame per session, correct handshake
  (`9dd5cb6`, `d114d3f`).
- **WebSocket**: header case normalisation — accept `upgrade`, `Upgrade`, `UPGRADE` etc.
  (`9dd5cb6`).
- **Locale**: `toLowerCase`/`toUpperCase` pinned to `Locale.ROOT` to avoid Turkish `ı`
  bugs (`9dd5cb6`).
- **Core API**: adapted to `shutdownGraceSeconds()` → `shutdownGrace()` returning
  `Duration` (`8abe0a8`).
