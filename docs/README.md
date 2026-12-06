# freeway-ext documentation

Reference material for Freeway's third-party integrations. Framework-wide
documentation lives in the core repository: [`freeway/docs`](https://github.com/dzb/freeway/tree/main/docs).

## Map

| Area | Document |
|---|---|
| Repository conventions | [`AGENTS.md`](../AGENTS.md) |
| Structural consistency audit (1.5.2) | [`audits/structure-consistency-1.5.2.md`](audits/structure-consistency-1.5.2.md) |
| Adapter contract audit (1.5.7) | [`audits/adapter-contracts-1.5.7.md`](audits/adapter-contracts-1.5.7.md) |
| Fleet client/server | [`modules/fleet.md`](modules/fleet.md) · [`modules/fleet-server.md`](modules/fleet-server.md) |
| Fleet follow-up roadmap | [`design/fleet-followups.md`](design/fleet-followups.md) |
| Kubernetes discovery | [`modules/k8s.md`](modules/k8s.md) |
| Consul adapter design | [`design/consul-adapter.md`](design/consul-adapter.md) |
| Benchmark protocol reports | [`benchmarks/`](benchmarks/) |
| Release and publishing steps | [`release.md`](release.md) |
| Release notes | [`releases/`](releases/) |

## Module groups

The repository has three groups, matching [`AGENTS.md`](../AGENTS.md#module-map)
and the [module tables in the root README](../README.md#modules):

| Group | Members |
|---|---|
| Published adapters | `freeway-http-jetty`, `freeway-http-undertow`, `freeway-mq-kafka`, `freeway-fleet-protocol`, `freeway-cloud-fleet`, `freeway-fleet-server`, `freeway-cloud-consul`, `freeway-cloud-k8s`, `freeway-db-hikari` |
| Test infrastructure | `freeway-http-adapter-testkit` (published test-support API), `freeway-logging-testkit` (test-only, not published) |
| Standalone consumers | `benchmark/` (JMH suite and `bench` CLI), `demo/registry-server/`; neither is in the Maven reactor or published; both are built by `build.sh` with Jeno |

## Conventions

- Documentation directories use plural category names (`audits/`, `benchmarks/`,
  `design/`, `releases/`) and lower-case kebab-case file names.
- A document lives in the most specific directory that describes its role; audit
  and benchmark reports are historical records and are not normative contracts.
- Documentation is written in English from Freeway 2.0 on.
